# 3. Pattern Syntax Reference

## 3.1 Literals and Special Characters

### Literal Characters

```
Any character in a pattern that is not a metacharacter matches itself. A
sequence of literal characters matches that exact sequence in the text:

  Pattern   Matches
  -------   -----------------------------------------
  hello     The exact text: hello
  abc123    The exact text: abc123
  Hello!    The exact text: Hello! (case sensitive by default)
```

### Metacharacters

```
The following characters have special meaning in a regex pattern. To match
them literally, precede them with a backslash:

  . ^ $ * + ? { } [ ] | ( ) \

Examples of escaping metacharacters:

  Pattern   Matches
  -------   -----------------------------------------
  \d+\.\d+  A decimal number such as: 3.14159
  \$\d+     A dollar amount such as: $42
  \(foo\)   The literal text: (foo)
  1\+1      The literal text: 1+1
```

THE DOT (.)

```
A dot matches any single character except a line break (CR or LF, ASCII 13
and 10). In dot-all mode (?s), a dot matches them too:

  Pattern   Matches
  -------   -----------------------------------------
  a.c       'abc', 'a1c', 'a c', 'a-c', etc.
  .+        One or more of any character but a line break
```

### Consecutive Literals Are Merged

```
VitRegex automatically merges adjacent literal characters into a single
token at compile time, so they are matched as one string, not character by
character. An escaped character such as \. stays a token of its own, but the
literal prefix that the search looks for first joins them again: for
'abc\.txt' it is 'abc.txt'. See section 6.13 for details.
```

## 3.2 Character Classes

A character class enclosed in \[ \] matches exactly one character from the set
defined inside the brackets.

### Basic Classes

```
  Pattern      Matches
  -------      -----------------------------------------------
  [abc]        A single character: a, b, or c
  [0-9]        A single digit: 0 through 9
  [a-z]        A lowercase letter
  [A-Z]        An uppercase letter
  [a-zA-Z]     Any letter, upper or lower case
  [a-zA-Z0-9_] Any word character (same as \w)

Note that special characters generally lose their meaning inside a
character class so:
  [$.*+?]      Matches a literal $, ., *, +, or ?
```

### Negated Classes

```
A caret ^ immediately after the opening bracket negates the class,
it matches any character NOT in the set:

  Pattern    Matches
  -------    -----------------------------------------------
  [^abc]     Any character except a, b, or c
  [^0-9]     Any character that is not a digit
  [^\r\n]    Any character that is not a CR or LF
```

### Combining Ranges and Escapes Inside Classes

```
Escape sequences such as \d, \w, \s, \h and \v, and their negated forms \D, \W,
\S, \H and \V, can also be used inside character classes and combined with ranges.
\R \N \B \A \Z \z \K and \G have no meaning inside a class and are a compile
error there. Any other letter or digit after a \ that has no meaning in a class
is a compile error too, as outside a class (\b inside a class is a backspace):

  Pattern         Matches
  -------         -----------------------------------------------
  [\d\w]          Any digit or word character
  [a-f0-9]        A hexadecimal digit
  [\x41-\x5A]     Uppercase ASCII letters A-Z (via hex codes)
  [\d\s]          A digit or whitespace character
  [^\d\s]         Anything that is not a digit and not whitespace

Tip: to match a literal '-' or ']', place them carefully:

  [-abc]          Matches '-', 'a', 'b', or 'c' (hyphen at the start).
  [abc-]          Matches 'a', 'b', 'c', or '-' (hyphen at the end).
  [\d-/]          Matches a digit, '-' or '/' (a hyphen after a set such as
                  \d or [:alpha:] is an ordinary character).
  [][]            Matches ']' or '[' (closing bracket at the start).
  [^[]            Matches anything except '[' (inside a class '[' is an
                  ordinary character, unless it opens a POSIX name).
```

### Posix Character Classes

```
VitRegex supports (from version 1.05 onwards) standard POSIX character
classes inside bracket expressions. These must be enclosed in their own
set of brackets within the character class.

  [[:digit:]]     Matches any digit (equivalent to [0-9] or \d)
  [[:alpha:]]     Matches any letter (equivalent to [a-zA-Z])
  [[:alnum:]]     Matches any letter or digit (equivalent to [a-zA-Z0-9])
  [[:space:]]     Matches any whitespace character (equivalent to \s)
  [[:blank:]]     Matches space or tab characters only
  [[:lower:]]     Matches any lowercase letter (equivalent to [a-z])
  [[:upper:]]     Matches any uppercase letter (equivalent to [A-Z])
  [[:xdigit:]]    Matches any hexadecimal digit (equivalent to [0-9A-Fa-f])
  [[:punct:]]     Matches any punctuation character
  [[:word:]]      Matches any word character (equivalent to \w)
  [[:cntrl:]]     Matches any control character (codes 0 to 31, and 127)
  [[:graph:]]     Matches any visible ASCII character (codes 33 to 126)
  [[:print:]]     Matches any visible ASCII character or a space (32 to 126)
  [[:ascii:]]     Matches any ASCII character (codes 0 to 127)

A name that is not in this list is a compile error. A ^ straight after
the first colon negates the name: [[:^digit:]] matches any character
that is not a digit. The names may be written in capitals or small letters:
[[:ALPHA:]] is the same as [[:alpha:]].

The POSIX forms [.a.] and [=a=] are not supported, and are a compile error.
To match a [ itself in a class such as [[=>=], write it as \[ .

POSIX classes can be freely mixed with other characters or ranges:

  [A-Z[:digit:]_] Matches an uppercase letter, a digit, or an underscore.
  [^[:space:]]    Matches any non-whitespace character.

POSIX character classes were added to VitRegex for backwards compatibility
with other tools so if users are copying and pasting complex patterns from
UNIX tools (grep, awk, sed), older POSIX documentation, or even some
databases, the patterns will "just work" without requiring manual
translation. Furthermore, some developers apparently find [[:xdigit:]]
easier to read at a glance than [0-9A-Fa-f] when writing hex validators.
```

### Implementation Note

```
Character class bitmaps (32 bytes, 256 bits) are pre-computed by VitRegex
during pattern compilation. At match time, a single bitwise test determines
membership in O(1) time regardless of class complexity. Negated classes have
their bitmap inverted at compile time, so [^abc] is just as fast as [abc].
```

## 3.3 Quantifiers

Quantifiers control how many times the preceding element (character, escape
sequence, character class, or group) must or may repeat.

### Basic Quantifiers

```
  Quantifier  Meaning
  ----------  ---------------------------------------------------
  *           0 or more times (greedy)
  +           1 or more times (greedy)
  ?           0 or 1 time    (greedy)
  {n}         Exactly n times
  {n,}        At least n times
  {n,m}       Between n and m times, inclusive
  {,m}        At most m times

Blanks may stand next to a brace or the comma: {2, 4} is {2,4}.

Examples:

  Pattern     Matches
  -------     -----------------------------------------------
  \d*         Zero or more digits (including empty string)
  \d+         One or more digits: 1, 42, 999
  colou?r     Either: colour  or  color
  \d{4}       Exactly four digits: 2026
  \d{2,4}     Two, three, or four digits
  .{1,100}    One to one hundred characters, but no line breaks
```

GREEDY vs LAZY vs POSSESSIVE

```
Three modes control how a quantifier behaves when there are multiple ways
to satisfy it:

Greedy (default): Match as many characters as possible, then backtrack if
the overall match requires it. This is the standard mode.

  Pattern   Text          Matches
  -------   ----------    -------
  ".+"      "a" "b" "c"  "a" "b" "c"  (the longest possible match)

Lazy (append ?): Match as few characters as possible, then expand if needed.

  Pattern   Text          Matches
  -------   ----------    -------
  ".+?"     "a" "b" "c"  "a"          (the shortest possible match)

Possessive (append +): Match as many as possible and never backtrack,
even if the overall match fails. More efficient but less flexible.

  Pattern   Text          Matches
  -------   ----------    -------
  \d++      123abc        123          (possessive -- no backtracking)

Syntax summary:

  Greedy      Lazy        Possessive   Meaning
  ----------  ----------  ----------   -------
  *           *?          *+           0 or more
  +           +?          ++           1 or more
  ?           ??          ?+           0 or 1
  {n,m}       {n,m}?      {n,m}+       n to m times

A possessive quantifier on a group is the same as an atomic group around the
greedy one: (abc|ab){2,3}+ is (?>(abc|ab){2,3}). The repetitions may still
backtrack into each other until the count is met; it is the finished match
that is never given back.

See section 5.2 and 5.3 for detailed examples of possessive and lazy matching.
```

## 3.4 Anchors

Anchors do not match any characters - instead, they assert that the engine is
currently at a specific position in the string.  In other words Anchors are
"zero-width assertions" - they match a \*position\* in the text, not a character
(so they do \*not\* consume any characters).

```
  ^     Matches the start of the string (or start of a line in Multiline mode).
  $     Matches the end of the string, or just before a line end that ends the
        string (or the end of a line in Multiline mode). See also \z.
  \A    Matches the absolute start of the string ONLY (ignores Multiline mode).
  \z    Matches the absolute end of the string ONLY (ignores Multiline mode).
  \Z    Matches the absolute end of the string, or just before a final newline.
  \G    Matches the position where the previous match ended (or the starting
        position if it is the first match attempt). Enforces contiguous matching.
  \b    Word boundary: the position between a word char (\w) and non-word (\W).
  \B    Non-word boundary: a position that is NOT a word boundary.
        (\b{wb} and the other kinds of boundary with a name are a compile error.)

Examples:
  ^Hello       Matches "Hello" only if it is at the very beginning.
  World$       Matches "World" only if it is at the end (a last line end may follow).
  \AHello      Matches "Hello" strictly at position 1.
  foo\z        Matches "foo" only if it is the very last text in the buffer.
  foo\Z        Matches "foo" even if the file ends with a trailing CRLF/LF.
  \G\d+\s*     Matches contiguous numbers, aborting if non-numbers are found.
  \bcat\b      Matches "cat" as a whole word (not "concatenate").
```

IMPORTANT -- ^ AND SEARCH START POSITION

```
In normal (non-multiline) mode, ^ always anchors to position 1 of the text,
regardless of the pStart parameter passed to findPos() or match(). Even if
you begin searching from position 10, the ^ anchor still only matches at
position 1. To search a substring, extract it first.

In multiline mode (?m), ^ additionally matches immediately after CR or LF
but NOT between a CR and LF pair (which is treated as a single line ending),
and not after a line end that ends the text (as in PCRE and Perl).
```

### Word Boundaries

```
\b matches at any position where one side is a word character (\w) and the
other side is a non-word character (\W) or the start/end of the string:

  Pattern   Text          Matches
  -------   ----------    -------------------------------------------
  \bcat\b   'the cat sat' 'cat' (not part of a longer word)
  \bcat\b   'concatenate' no match (cat is embedded in a word)
  \d+\b     'abc123 def'  '123' (ends at word boundary)

\B is the complement: it matches at any position that is NOT a word boundary.
```

## 3.5 Escape Sequences

```
  Escape   Matches
  ------   ----------------------------------------------------------------
  \d       Any digit: [0-9]
  \D       Any non-digit
  \w       Any word character: [a-zA-Z0-9_]
  \W       Any non-word character
  \s       Whitespace: space (32), tab (9), CR (13), LF (10)
  \S       Non-whitespace
  \h       Horizontal whitespace: space (32), tab (9), NBSP (160)
  \v       Vertical whitespace: LF (10), VT (11), FF (12), CR (13)
  \H       Any character but horizontal whitespace
  \V       Any character but vertical whitespace
  \N       Any character but a line break (CR or LF), even in (?s) mode. A count
           may follow it, as in \N{3}, but \N{U+41} and \N{name} are a compile
           error: write \x41 for a character by its code
  \R       Generic line break: \r\n as a pair, or lone \r or lone \n
  \K       Reset match start -- see section 5.8
  \b       Word boundary (zero-width -- see section 3.4)
  \B       Non-word boundary (zero-width -- see section 3.4)
  \A \z \Z \G  Start and end of the text, and where the last match ended
               (zero-width -- see section 3.4)
  \n       Line feed (ASCII 10)
  \r       Carriage return (ASCII 13)
  \t       Horizontal tab (ASCII 9)
  \a       Bell / alert (ASCII 7)
  \e       Escape character (ASCII 27)
  \f       Form feed (ASCII 12)
  \0       Null character (ASCII 0). A digit straight after it is a compile
           error: \012 is an octal code in some other engines. Use \x0A for
           that character, and \x001 for a null followed by a 1.
  \xNN     Character with hex code NN (e.g. \x41 = 'A', \xFF = char 255)
  \1-\9    Backreference to capturing group N. The pattern must have that group
  \10+     Multi-digit backreferences (e.g. \12 = group 12). A second digit is
           only taken while a group of that number exists: with one group,
           (a)\10 is group 1 followed by a literal 0.
  \k<n>    Named backreference -- \k<groupname>
  \g       Another way to write a backreference (see section 3.10) or a call
           of a group (see section 3.11)
  \p{..}   A character with a property, such as \p{Lu}, a capital letter.
           \P{..} is any other character (see section 3.13)
  \cX      A control character: \cA is character 1, \cZ is character 26
  \Q...\E  Everything between \Q and \E is plain text (see below)

Any other letter after a \ is a compile error, so that a pattern written for
another engine does not quietly mean something else. Any
other character after a \ is that character: \. \- \# \\ and so on.
```

PLAIN TEXT: \\Q...\\E

```
Between \Q and \E no character has a special meaning:

  \Q(a+b)*2\E      finds the text (a+b)*2
  \Q$1.50\E\d*     finds $1.50, with any digits that follow

A quantifier after \E belongs to the last character only: \Qab\E+ is ab+.
Without \E the plain text goes on to the end of the pattern. \Q...\E can be
used inside [...] too. When such a pattern has a mistake in it, the message in
lastError shows it without the \Q and \E, and after that as you wrote it.
```

NOTE ON \\R (GENERIC LINE BREAK)

```
\R is special in that it can match either 1 or 2 characters depending on
what it finds. If the current position has \r followed immediately by \n,
it consumes both (the pair is treated as one line ending). Otherwise it
matches a lone \r or a lone \n. This makes \R suitable for parsing
files with mixed line endings.
```

NOTE ON \\K (RESET MATCH START)

```
\K is zero-width. Everything matched before \K is used to locate the
position but is excluded from the reported match result. This is particularly
useful in replace() when you want to match a prefix for context but only
replace what follows it. See section 5.8 for full details.
```

### Note On Clarion Escaping

```
In Clarion string literals, the backslash \ is NOT special and does NOT
need to be doubled. Write patterns exactly as you would write them in any
other language. Only <, {, and ' need doubling. See Appendix H.
```

## 3.6 Groups and Capturing

Parentheses create groups. Groups serve two purposes: they mark a sub-expression
for repetition, and they capture the matched text for later retrieval.

### Group Types

```
Syntax              Type                Description
------              ----                -----------
(pattern)           Capturing           Captures matched text, assigned a group ID
(?:pattern)         Non-capturing       Groups without capturing; no group ID
(?<name>pattern)    Named capturing     Capturing group with a name
(?>pattern)         Atomic              No backtracking once matched (see 5.2)
```

### Capturing Groups

```
Capturing groups are numbered left-to-right by the position of their opening
parenthesis, starting at 1. Group 0 is always the entire match:

  Pattern: (\d{4})-(\d{2})-(\d{2})
  Text:    2026-02-06

  Group 0: 2026-02-06    (full match)
  Group 1: 2026          (first ( )
  Group 2: 02            (second ( )
  Group 3: 06            (third ( )

Non-participating groups (e.g. an alternative branch that was not taken)
return an empty string from getGroup().
```

### Non-Capturing Groups

```
When you only need grouping for structure or repetition (not capture), use
(?:...) to avoid consuming a group ID:

  (?:red|blue|green)+   matches one or more colour words without capturing
```

### Quantifiers On Groups

```
Any quantifier can follow a closing parenthesis:

  (abc)+          one or more occurrences of 'abc'
  (\d{2}:){3}     three occurrences of two-digits-colon
  (?:foo|bar)?    optional match of either 'foo' or 'bar'
```

### Group Nesting

```
Groups can be nested. Group IDs are assigned to opening parentheses in
left-to-right order:

  Pattern: ((\d+)\.(\d+))
  Group 1: the whole decimal number   (outer group)
  Group 2: the integer part           (first inner group)
  Group 3: the fractional part        (second inner group)
```

### Other Ways to Write a Named Group

```
  (?<year>\d{4})      the usual way
  (?P<year>\d{4})     the same, as in Python
  (?'year'\d{4})      the same, as in .NET

All three make the same group.
```

### Note On Clarion Syntax

```
The < character must be doubled in Clarion string literals. Named groups
written as (?<year>...) in standard regex notation become '(?<<year>...)'
in Clarion code. See Appendix H.
```

## 3.7 Alternation

The pipe character \| acts as an OR operator, separating two or more alternative
patterns. The engine tries each alternative left-to-right and stops at the
first one that allows the overall match to succeed.

```
Pattern         Matches
-------         -----------------------------------------------
cat|dog         'cat' or 'dog'
\d+|[A-Z]+      One or more digits, or one or more uppercase letters
foo|bar|baz     Any one of: foo, bar, or baz
```

### Scope of Alternation

```
Alternation has the lowest precedence. It extends to the nearest enclosing
group boundary (or the start/end of the pattern). To limit its scope, use
a non-capturing group:

  grey|gray               matches 'grey' or 'gray'
  gr(e|a)y                same effect (e or a only)
  grey|gray house         matches 'grey' or 'gray house' (not 'grey house')
  (grey|gray) house       matches 'grey house' or 'gray house'
```

### Alternation Performance

```
VitRegex pre-computes jump indexes for alternation at compile time, so
failed branches skip directly to the next alternative without scanning.
When a list has three or more alternatives and each begins with a plain
character, as in 'error|warning|fatal|info', only the alternatives that
begin with the character found in the text are tried, so a long list of
words costs little more than a short one. This holds under (?i) as well.
The first-character-set optimisation merges the valid starting characters
from all branches, so positions that cannot start any branch are skipped
without even attempting a match.
```

## 3.8 Assertions (Lookahead/Lookbehind)

Assertions are zero-width -- they test a condition at the current position
without consuming any characters.

```
Syntax           Type                 Matches if...
------           ----                 -------------
(?=pattern)      Positive lookahead   pattern matches immediately ahead
(?!pattern)      Negative lookahead   pattern does NOT match ahead
(?<=pattern)     Positive lookbehind  pattern matches immediately behind
(?<!pattern)     Negative lookbehind  pattern does NOT match behind
```

### Examples

```
Pattern            Text              Result
-------            ----              ------
\d+(?= dollars)    '42 dollars'      matches '42' (not ' dollars')
\d+(?! dollars)    '42 euros'        matches '42' (lookahead fails on 'dollars')
(?<=USD)\d+        'USD100'          matches '100' (not 'USD')
(?<!USD)\d+        'EUR200'          matches '200' (no USD before it)
```

### Variable-Length Lookbehind

```
VitRegex supports variable-length lookbehind patterns -- the lookbehind
sub-pattern does not have to match a fixed number of characters. For example:

  (?<=[A-Z]+)\d+    match digits preceded by one or more uppercase letters

The engine analyses the lookbehind sub-pattern at compile time to determine
its minimum and maximum possible lengths. At match time, it tests positions
in that range behind the current point.
```

### Clarion Syntax Reminder

```
The < character must be doubled in Clarion string literals:

  '(?<<=USD)'     means  (?<=USD)   in regex notation
  '(?<<!USD)'     means  (?<!USD)   in regex notation
```

## 3.9 Inline Modifiers

Mode flags can be set within the pattern itself using (?flags) notation. They
affect all tokens that follow them in the same group scope.

```
  Modifier   Meaning
  --------   -----------------------------------------------
  (?i)       Case-insensitive matching
  (?m)       Multiline -- ^ and $ match at line boundaries
  (?s)       Dot-all -- . matches newlines
  (?x)       Extended -- whitespace ignored, # comments. (?xx) is an error
  (?-i)      Disable case-insensitive mode
  (?-m)      Disable multiline mode
  (?-s)      Disable dot-all mode
  (?-x)      Disable extended mode
  (?#...)    A comment: everything up to the next ) is ignored

Modifiers can be combined: (?im) enables both case-insensitive and multiline.
A - turns off the modes after it: (?i-s) turns case-insensitive mode on and
dot-all mode off. Only one - is allowed in a group.

A mode change matches no characters, so a quantifier straight after it, as in
a(?i)+, is a compile error. (Braces there, as in a(?i){2}, are plain text.)

To set a mode for a part of a pattern only, put a : after the letters and the
part before the closing bracket:

  (?i:abc)      abc in capitals or small letters
  (?i:abc)DEF   the same, and then DEF in capitals only
  (?-i:abc)     abc in small letters only, also after (?i)
  (?i-s:a.c)    case-insensitive mode on and dot-all mode off, inside only

Such a group captures nothing, and it may have a quantifier: (?i:ab)+. It is a
short form of (?:(?i)abc): a mode that is set inside a group ends with it.

See section 5.5, 5.6, and 5.7 for detailed explanations with examples.
```

## 3.10 Backreferences

A backreference matches the exact text that was captured by a previous
capturing group in the same match attempt.

```
  Syntax        References
  ------        ----------
  \1 .. \9      Capturing group N by number (multi-digit also supported)
  \10, \12...   Groups 10 and above
  \k<name>      Named capturing group
  \k{name}  \k'name'  \g{name}  (?P=name)
                The same, written in other ways
  \g1  \g{1}    Capturing group 1. \g{1}0 is group 1 and then the digit 0
  \g{-1}        The last group that was opened before this place, \g{-2} the
                one before that. It stays right when groups are added in front

The number of a group that the pattern does not have is a compile error, as in
(a)\2. The group may open later in the pattern.
```

### Examples

```
Pattern           Text         Matches
-------           ----         -------
(\w+) \1          'the the'    'the the' -- group 1 repeated
(\w+) \1          'the cat'    no match -- repeated word not found
(['"]).+\1        '"hello"'    quoted string with matching delimiters
(['"]).+\1        '"hello'''   no match -- mismatched quotes
```

NUMBERED vs NAMED

```
  ! Numbered backreference
  regex.findPos(text, '(\w+) \1', 1)

  ! Named backreference (< doubled in Clarion literal)
  regex.findPos(text, '(?<<word>\w+) \k<<word>', 1)
  ! \k<<name> may also name a group that opens later, inside a repetition
  regex.findPos(text, '(?:\k<<n>b|(?<<n>a))+', 1)    ! 'aab' matches whole
```

IMPORTANT: Backreferences match the actual captured text at that point in the
match, not a re-evaluation of the group pattern. If the group captured 'hello',
the backreference matches the literal text 'hello'. To use the PATTERN of a
group again, call the group (section 3.11).

## 3.11 Recursion and Calling a Group

A pattern can use one of its groups again without writing it twice. This is a
CALL of the group. \\1 matches the same TEXT again; (?1) uses the same PATTERN
again, and the text may differ:

```
Pattern           Text       Matches
-------           ----       -------
(\d\d):\1         '10:45'    no match -- \1 wants 10 again
(\d\d):(?1)       '10:45'    '10:45'  -- (?1) wants any two digits

Syntax                          Calls
------                          -----
(?1)  (?2) ...                  Group 1, group 2 ...
(?-1)                           The last group opened before this place
(?+1)                           The next group opened after this place
(?&name)  (?P>name)  \g<name>  \g'name'
                                The group with that name
\g<1>  \g'1'                    Group 1
(?R)  (?0)                      The whole pattern
```

### Nested Brackets

```
When a group calls itself, or the pattern calls itself with (?R), it can match
things that are nested to any depth. This finds a pair of brackets with all
that is between them:

  \((?:[^()]++|(?R))*+\)

  \(          an opening bracket
  [^()]++     text without brackets, or
  (?R)        another pair of brackets, found by the same pattern
  \)          the closing bracket

  count = regex.matchAllRegex(st, '\((?:[^()]++|(?R))*+\)')
  ! 'f(a,(b)) + g(c)' gives '(a,(b))' and '(c)'

Note the ++ and *+ in it. They keep the search quick, and they let it work on
a long text. Without them a very long text can reach maxRecursionDepth.
Many web pages give the form without the second +, \((?:[^()]+|(?R))*\). It is
very slow where a bracket is not closed, even in a short text, and can reach
maxFlowSteps. Write \((?:[^()]++|(?R))*+\) instead.

To match a whole text this way, call a group and not the whole pattern,
because (?R) would repeat the ^ and $ as well:

  ^(\((?:[^()]++|(?1))*+\))$
```

### Building a Pattern From Parts

```
(?(DEFINE)...) holds groups that match nothing where they stand. They are only
there to be called. This finds an IP address:

  (?(DEFINE)(?<byte>25[0-5]|2[0-4]\d|1?\d?\d))\b(?&byte)(?:\.(?&byte)){3}\b

  regex.findPos(st, '(?(DEFINE)(?<<byte>25[0-5]|2[0-4]\d|1?\d?\d))' & |
                    '\b(?&byte)(?:\.(?&byte)){{3}\b', 1)

A group with {0} after it can be called in the same way.
```

### Good to Know

```
- What a group captures during a call is forgotten when the call ends. After
  (\d\d):(?1) on '10:45', group 1 is still '10'.
- A call uses the modes, such as (?i), of the place where the group stands,
  not those of the place that calls it.
- The quick ways to skip through a text (section 6) are not used for a
  pattern with a call or with a condition. On a long text such a
  pattern is slower than an ordinary one.
- Nesting uses maxRecursionDepth. With the default, several hundred brackets
  inside each other are no problem. When there are too many the search stops
  with no match, recursionExceeded is set and lastError says why.
- A group may call itself before it has matched anything, as in
  (?<sum>(?&sum)\+\d|\d), but only on a short text: when more than about
  700 characters follow, the search can stop with a message. \d(?:\+\d)*
  finds the same and has no such limit.
  In a lookaround, or in an atomic or possessive part, such a call has no end:
  ((?!(?1))|x) stops with a message as well.
- A pattern that calls itself in many ways can take very long on a text that
  does not match. Set maxSearchTime when patterns or texts come from others.
```

## 3.12 Conditions

A condition chooses between two ways to go on:

```
(?(condition)yes|no)    'yes' when the condition holds, or else 'no'
(?(condition)yes)       'yes' when the condition holds, or else nothing

Condition                       Holds when
---------                       ----------
(?(1)...)                       Group 1 took part in the match
(?(-1)...)                      The last group opened before this place did
(?(<name>)...)  (?('name')...)  The group with that name did
(?(?=...)...)   (?(?!...)...)   The lookahead matches here
(?(?<=...)...)  (?(?<!...)...)  The lookbehind matches here
(?(R)...)                       The pattern is inside a call
(?(R1)...)  (?(R&name)...)      It is inside a call of that group
(?(DEFINE)...)                  Never (see section 3.11)
```

### Examples

```
  Pattern                     Text         Matches
  -------                     ----         -------
  ^(\()?\d+(?(1)\))$          '(123)'      yes
                              '123'        yes
                              '(123'       no  -- the ) is missing
  ^(?(?=\d)\d{3}|[a-z]+)$     '123'        yes -- starts with a digit
                              'abcde'      yes
                              '12'         no  -- three digits are needed

In the first one, (\()? is an opening bracket that may be there, and (?(1)\))
asks for the closing bracket only when it was.

When one of the two ways has a | of its own, put it in a group:
(?(1)(?:a|b)|c).
```

## 3.13 Character Properties

\\d, \\w and \[a-z\] know only the plain letters and digits. \\p{...} also knows the
letters above character 127, such as an e with an accent.

```
  Syntax         Matches one character that
  ------         --------------------------
  \p{L}          is a letter of any kind
  \p{Lu}         is a capital letter
  \p{Ll}         is a small letter
  \p{N}  \p{Nd}  is a number / is a digit
  \p{P}          is punctuation
  \p{S}  \p{Sc}  is a symbol / is a currency sign
  \p{Z}  \p{Zs}  is a separator / is a space
  \p{C}  \p{Cc}  is a control or other special character / is a control one
  \p{Greek}      belongs to the Greek script. Others: Latin, Cyrillic, Hebrew,
                 Arabic, Thai, Common
  \p{Any}        is any character at all
  \P{L}          is NOT a letter. \p{^L} is the same
  \pL            is a letter: one letter needs no { }

Long names work as well: \p{Letter}, \p{Uppercase_Letter}, \p{Punctuation}.
Capitals, spaces, _ and - in a name make no difference. All of this can stand
inside [...]: [\p{L}\d_] is a letter, a digit or an underscore.

In a Clarion string literal the { is doubled:

  regex.findPos(st, '\p{{Lu}\p{{Ll}+', 1)      ! a word with a capital

THE CODE PAGE

Which letter a character above 127 is depends on the code page. VitRegex uses
the one of Windows. For a text in another code page, set codePage first:

  regex.codePage = 1253                       ! Greek
  regex.codePage = 0                          ! that of Windows (the default)

VitRegex knows the code pages 874 and 1250 to 1258. In any other one, \p{...}
finds only characters below 128. This includes UTF-8 (65001), where a letter
such as an accented e is two characters.
```
