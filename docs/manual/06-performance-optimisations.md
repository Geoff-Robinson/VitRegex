# 6. Performance Optimisations

VitRegex applies a series of compile-time analyses that enable search-time
shortcuts.  All of these run automatically - absolutely no configuration is
required so these are listed here mainly for your interest (and, if you are a
code nerd, enjoyment \<g\>). Or perhaps as a guide in case you ever decide to
study the VitRegex code.

These optimisations work in layers and combined can make VitRegex 1000x to
10,000x faster than a naive brute force implementation on real-world patterns!

## 6.1 Pattern Compilation Caching

VitRegex stores the text of the last compiled pattern. Before any compilation,
the requested pattern is compared to this cached string. If they match, the
existing compiled token list and all pre-computed optimisation data are reused
without any parsing or analysis.

### Impact

```
When you call findPos(), match(), replace() etc. inside a loop with the same
pattern string, the expensive compilation cost is paid only on the very first
iteration:

  ! This is efficient -- pattern compiles once, matches N times
  loop x = 1 to records(filesQ)
    get(filesQ, x)
    if regex.findPos(clip(filesQ.name), '\.log$', 1)
      ! process log file
    end
  end

(clip: a fixed STRING is searched with the spaces that fill it, and with them
'.log' is not at the end.)

of course it is even more efficient to do the compile outside the loop as
it then does not need to check if it is the same pattern:

  regex.compileRegex('\.log$')
  loop x = 1 to records(filesQ)
    get(filesQ, x)
    if regex.findPos(clip(filesQ.name))
      ! process log file
    end
  end

but the point here is that if you do the version specifying the regex
pattern within the loop you will not be greatly punished.

Hint

If you switch between two patterns in a loop, each switch incurs a
recompilation. In that situation, it is far better to use two separate
regex objects so each pattern is only compiled once.
```

## 6.2 Pure Literal Detection

If the entire compiled pattern consists of a single literal string with no
quantifiers, metacharacters, groups, or assertions, VitRegex bypasses the regex
engine entirely and delegates to StringTheory's findChars() for the search.

```
Pattern 'hello world'     -- pure literal, uses fast path
Pattern 'hello\s+world'   -- not pure literal, uses regex engine
```

A pattern with an escaped character in it, such as 'abc\\.txt', is not a pure
literal, but the search still jumps with findChars() to each place where its
literal prefix 'abc.txt' stands. See section 6.13 for details.

The fast path is the most efficient possible path for fixed-string searching.

## 6.3 Literal Prefix Optimisation

If the pattern begins with a required literal prefix (characters that must
appear at the start of every valid match), VitRegex extracts that prefix and
uses findChars() to jump directly to candidate positions in the text before
attempting a full regex match.

```
Pattern '\d{{4}-\d{{2}-\d{{2}' -- no literal prefix (starts with a quantified \d)
Pattern 'ERROR:\s*\d+'         -- prefix is 'ERROR:'  -- skips to those positions
Pattern 'http://[^\s]+'        -- prefix is 'http://' -- jumps to those positions
Pattern 'abc\.txt\s'           -- prefix is 'abc.txt' (escaped dot coalesced)
Pattern '\bERROR\b'            -- prefix is 'ERROR'   (\b, \B, \K, a lookaround
                                  and ^ in multiline mode take no character)
Pattern '(?<=user=)\w+'        -- the text 'user=' is searched for, and only the
                                  place after it is tried
```

For a 1 MB log file containing 'ERROR:' only 50 times but tested against
10,000 line starts, this optimisation can reduce work by a factor of 200.

## 6.4 Literal Suffix Optimisation

If the pattern ends with a required literal suffix AND is anchored with $ at
the end, VitRegex performs a single memory comparison against the end of the
text before attempting any recursive matching. If the text does not end with
that suffix, the search fails immediately in O(1) time.

```
Pattern '\d+\.log$'    -- suffix is '.log', anchored -- fast rejection
```

## 6.5 Required Token Analysis

For patterns where a literal string is guaranteed to appear somewhere within
every valid match (but is not necessarily at the very start), VitRegex
performs a pre-flight scan for that string before starting the recursive
engine. Up to 10 such required tokens are tracked.

```
Pattern '(\d+) bottles of (\w+)'
  Required token: ' bottles of '
  If this string is not found anywhere in the text, the pattern cannot
  match and the search fails immediately.
```

This is particularly effective at avoiding catastrophic backtracking on
non-matching inputs.

## 6.6 First Character Set Filtering

VitRegex builds a 256-bit bitmap (32 bytes) of all characters that can legally
appear as the first character of a match. During the exhaustive search loop,
each candidate starting position is tested against this bitmap in O(1) time.
Positions whose character is not in the set are skipped without entering the
recursive matching engine.

For top-level alternations, the first-character bitmaps of all branches are
merged, so only positions that could start any branch are tested.

```
Pattern '[0-9][A-F]+'     -- only positions starting with a digit are tested
Pattern 'cat|dog|bird'    -- only positions with c, d, or b are tested
Pattern '\b[0-9]+'        -- \b takes no character: only positions with a
                             digit are tested
Pattern '(?<=\$)[0-9]+'   -- the same for a lookbehind or a lookahead at the
                             start
Pattern '((cat|dog)s)'    -- groups inside groups are followed: only positions
                             with c or d are tested
```

## 6.7 Minimum Match Length

VitRegex analyses the compiled pattern to determine the minimum number of
characters that any successful match must consume. When the remaining text is
shorter than this minimum, the search loop terminates early.

```
Pattern '\d{{4}-\d{{2}-\d{{2}'   -- minimum match length = 10
If fewer than 10 characters remain, no match is possible.
```

## 6.8 Bitmap Character Classes

Every character class (\[...\]) is stored internally as a 256-bit bitmap (32
bytes), pre-computed during compilation. At match time, testing whether a
character is in the class requires only a single byte fetch and bit test,
regardless of how complex the class definition is.

Negated classes (\[^...\]) have their bitmaps inverted at compile time, so they
are exactly as fast as normal classes at match time.

The \\d, \\w, \\s, \\h, and \\v escape sequences also use pre-built bitmaps.

## 6.9 Recursion Depth Guard

The recursive matching engine tracks its recursion depth. If the depth exceeds
maxRecursionDepth (default 3500), this prevents stack overflow on pathological
inputs:

```
- A repeated group (* + {n} {n,} {n,m}) that reaches the limit is matched one
  repetition at a time instead, so a long run of repetitions still matches.
  The match may then start later than the first one, or one may be missed;
  lastError says so. A group of which each repetition can match in one way
  only, as in (?:[a-z]|\d)* or (?:\w+,)+, is matched one repetition at a time
  from the start: the answer is the same, its repetitions use no depth, and
  there is no message.
- Anywhere else the search stops and gives no match, also when another way
  through the pattern could have matched: a match found while the limit
  stood is not reported, because the part that reached it was not finished.
  recursionExceeded is TRUE and lastError says "Pattern too complex".
```

You can adjust this limit (see section 4.1).

## 6.10 StringTheory Object Pooling

Each compiled token includes a StringTheory object to hold its value (e.g. the
literal text, the assertion type string). Rather than allocating and freeing
these objects on every compilation, VitRegex maintains a pool of pre-allocated
objects that are reused across compileRegex() calls. An object that held a large
text (more than 64 KB) gives that memory back first.

This reduces heap activity and is particularly beneficial when the same object
is used to compile many different patterns over its lifetime.

## 6.11 Template Pre-Compilation

The replacement template passed to replace() (e.g. `'$1 $2'`, `'${{name}'`) is
analysed and converted to a binary token list before the search loop begins.
Substitution tokens (`$1`, `$2`, `${name}`, etc.) are resolved to their types and
indices once, not once per match.

For a replace() call that makes thousands of substitutions, this eliminates
the overhead of re-parsing the template on every replacement.

## 6.12 Memory Compare Optimisation

For pattern elements that are long literal strings, VitRegex uses direct memory
comparison (equivalent to memcmp) rather than character-by-character looping.
This leverages the CPU's ability to compare multiple bytes at once and is
particularly effective for long required prefixes identified by the literal
prefix optimisation.

## 6.13 Literal Coalescing with Escape Sequences

During pattern compilation, VitRegex merges consecutive literal characters
into a single token. An escape sequence that means a single literal character
makes a token of its own, but it is joined with its neighbours in the literal
prefix that the search looks for first. These escapes are:

```
Escaped metacharacters:   \. \* \+ \? \( \) \[ \] \{ \} \| \^ \$ \\
Single-char escapes:      \n \r \t \a \e \f \0
Hex escapes:              \xNN
```

### What This Means in Practice

```
A pattern like 'report\.csv' is compiled as three literal tokens: 'report',
'.' and 'csv'. The joined prefix gives:

  - Prefix extraction: 'report\.csv\s+\d+' yields prefix 'report.csv'
    for fast-forward optimisation.
  - Memory comparison: each merged literal is compared in one operation
    rather than character by character.

Escape sequences that are NOT single characters (\d \w \s \b \K \R etc.)
correctly terminate the coalescing sequence and are compiled as their own
tokens.
```
