# 5. Advanced Features

## 5.1 Named Groups

Named capturing groups give a human-readable name to a group, making complex
patterns easier to read and maintain.

### Syntax

```
Standard notation:  (?<name>pattern)
In Clarion literal: '(?<<name>pattern)'   (< is doubled)

A name holds only letters, digits and _ (as in PCRE, .NET and
JavaScript). Any other character in it, such as a space, a dot or a -,
is a compile error.
```

### Declaring Named Groups

```
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
```

### Accessing Named Groups

```
By name (recommended):

  regex.findPos('Published: 2026-02-06', 1)
  year  = regex.getNamedGroup('year')
  month = regex.getNamedGroup('month')
  day   = regex.getNamedGroup('day')

By resolved number (if you need the index for other purposes):

  yearIdx = regex.getGroupIndex('year')    ! => 1
  year    = regex.getGroup(yearIdx)
```

### Using Named Groups in Replacements

```
In a replacement template, reference named groups as ${name}. In Clarion
string literals, { must be doubled:

  regex.replace(st, '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})',
                '${{d}/${{m}/${{y}', 1)

Do not leave out the 1 at the end, the start position. Without it Clarion takes
the pattern for the replacement text, and nothing is replaced.
```

### Named Groups in Alternation

```
When the same name is used in multiple branches of an alternation, only one
branch will match. getNamedGroup() returns the group that took part, and
\k<name> later in the pattern means that same group:

  regex.compileRegex('(?<<val>\d+)|(?<<val>[A-Z]+)')
  ! After matching, getNamedGroup('val') returns whichever branch matched
```

## 5.2 Atomic Groups and Possessive Quantifiers

Both atomic groups and possessive quantifiers prevent the engine from revisiting
a sub-expression once it has succeeded. They improve performance and prevent
catastrophic backtracking at the cost of some flexibility.

### Possessive Quantifiers

```
Append + to any quantifier to make it possessive:

  \d++         one or more digits, possessive
  [a-z]*+      zero or more lowercase letters, possessive
  (\w+)++      one or more word-character groups, possessive

Example -- why it matters:

  Pattern  '\d++X'   on text '123A'

  With greedy \d+:      engine tries 123, then 12, then 1, then fails
  With possessive \d++: engine grabs 123, sees 'A' not 'X', fails immediately
                        (no backtracking -- faster failure)
```

### Atomic Groups

```
An atomic group (?>...) has the same effect as a possessive quantifier but
applied to a group:

  (?>red|blue|green)    match one of these words, no backtracking

This is particularly useful when an alternation has already succeeded and you
know no other branch should be tried:

  Pattern: (?>Mon|Tue|Wed|Thu|Fri|Sat|Sun)day
  Text:    'Friday'

  Without atomic: engine might try Mon-, backtrack, try Tue-, etc.
  With atomic:    engine matches 'Fri' (in order), commits, then matches 'day'
```

### When to Use Possessive / Atomic

```
Use them when:
  - You know exactly how much text a sub-expression should consume
  - A greedy quantifier is matching a large span and you want to prevent it
    from giving characters back
  - You have observed catastrophic backtracking on non-matching inputs

See section 10 (Limitations and Best Practices) for further guidance.
```

## 5.3 Lazy vs Greedy Quantifiers

Greedy quantifiers (the default) match as many characters as possible, then
yield characters back one at a time as needed. Lazy quantifiers do the opposite:
they match as few characters as possible, then expand one at a time.

### Comparison Example

```
Text:     'Start "first" and "second" end'
Greedy:   '".*"'   matches  '"first" and "second"'  (too much)
Lazy:     '".*?"'  matches  '"first"'  then  '"second"'  (what you want)
```

### Choosing Greedy or Lazy

```
Greedy is usually the right choice when the overall structure is clear and
backtracking will be minimal.

Lazy is useful when you want the shortest possible match, especially when the
pattern ends with something that could also appear inside the match.

A better alternative in many cases is an explicit exclusion:

  '"[^"]+"'      match a quoted string with no quotes inside (fastest)
  '".*?"'        match lazy -- workable but performs more backtracking
  '".*"'         match greedy -- often matches too much
```

### Multiple Lazy Quantifiers

```
With multiple lazy quantifiers, the leftmost one expands first:

  Pattern: '.+? .+?'   Text: 'a b c d'
  Matches: 'a b'    (leftmost .+? gets 'a', rightmost gets 'b')
```

## 5.4 Lookahead and Lookbehind

This section expands on section 3.8 with practical examples.

POSITIVE LOOKAHEAD (?=...)

```
Use when you want to match text that is FOLLOWED BY something, without
including the follower in the match:

  '\w+(?=\(\))'       match a function name followed by ()
  '\d+(?=\s*kg)'      match a number followed by 'kg' (with optional space)
  '[A-Z]\w*(?=:)'     match a word followed by a colon (e.g. a label)
```

NEGATIVE LOOKAHEAD (?!...)

```
Use when you want to match text that is NOT followed by something:

  '\bcat(?!fish)'     match 'cat' but not when followed by 'fish'
  '(?<<![\d.])\d+\b(?!\.\d)'
                      match a whole number that is not a part of a decimal
```

POSITIVE LOOKBEHIND (?\<=...)

```
Use when you want to match text that is PRECEDED BY something, without
including the predecessor in the match:

  '(?<<=\$)\d+'        match digits preceded by a dollar sign
  '(?<<=\bDr\.? )\w+'  match a name after a title
```

NEGATIVE LOOKBEHIND (?\<!...)

```
Use when you want to match text NOT preceded by something:

  '(?<<!\d)\d+'        match a digit run NOT preceded by another digit
  '(?<<![A-Z])[A-Z]'  match a capital letter not preceded by a capital
```

### Combining Assertions

```
Assertions can be combined -- a position can be tested from multiple
directions simultaneously:

  '(?<<=USD)(?<<!\$USD)\d+'   digits preceded by 'USD' but not by '$USD'

Each assertion is tested independently at the current position, and all must
pass for the engine to proceed.
```

### Variable-Length Lookbehind

```
VitRegex supports lookbehinds whose content does not have a fixed length:

  '(?<<=\d+\.)\d+'     digits preceded by any number of digits and a dot

The engine computes minimum and maximum lengths of the lookbehind at compile
time and tests each possible length at match time, the shortest first.

A lookbehind without an upper limit, such as (?<=name:\s*), is quick on most
texts: VitRegex looks back only when the character before the current place can
end the lookbehind, only as far as the characters can belong to it, and it tries
only the places where the lookbehind can start. When it begins with something
that repeats, as in (?<=\w+=) or (?<=.*=), only the least number of repetitions
is looked for. One that begins with ^ or \A is tried only from the start of the
text, and with a multi-line ^ only from the start of a line. It still reads
everything from there to the current place each time, so one that can hold
every character of a very long line, such as (?<=^[^=]*), can be slow when the
pattern is tried at many places of that line. There, give the repeat an upper
limit, as in (?<=^[^=]{0,100}), or use \K.
```

COMPARISON WITH \\K

```
For the common case of "match something preceded by a fixed prefix, and
exclude the prefix from the result", \K is often simpler than a lookbehind:

  Lookbehind: '(?<<=Price:\s*)\d+'    -- variable-length, more complex
  \K form:    'Price:\s*\K\d+'        -- often easier to read

The practical difference: lookbehind asserts a condition without consuming,
while \K consumes the prefix but then resets the reported match start.
Both give the same reported match text in simple cases. See section 5.8.
```

## 5.5 Extended Mode

In extended mode (?x), whitespace and comments can be freely added to a pattern
to improve readability.

### How It Works

```
- Whitespace characters (space, tab, CR, LF, VT, FF) are ignored everywhere in the
  pattern except inside character classes or when escaped. They may also stand
  between a quantifier and its + or ? : \d + + is \d++ .
- A # character starts a comment that continues to the end of the line.
- Literal spaces or hashes must be escaped: '\ ' or '\#', or put inside [ ].
```

### Example

```
  Without extended mode:

    '(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})'

  With extended mode (?x) using a StringTheory for multi-line clarity:

    st.setValue('(?x)               # enable extended mode' & crlf & |
                '(?<<year>  \d{{4}) # four digit year'      & crlf & |
                '-                  # separator'            & crlf & |
                '(?<<month> \d{{2}) # two digit month'      & crlf & |
                '-                  # separator'            & crlf & |
                '(?<<day>   \d{{2}) # two digit day')
    regex.compileRegex(st)

NOTES: The (?x) flag must appear at the point in the pattern where you want
       extended mode to begin. It can be disabled later with (?-x) if needed.

       in this example crlf is just a variable or equate with '<13,10>'
```

## 5.6 Case Insensitive Matching

In case-insensitive mode (?i), uppercase and lowercase letters are treated as
equivalent during matching.

### How It Works

```
When (?i) is active at compile time, VitRegex lowercases the text of literal
tokens before storing them, and character class bitmaps hold both cases. At
match time the text is compared through a table that gives the lower case of
each character.

matchAll, split and replace make one lowered copy of the text for the search
of literal prefixes and required text, so that is done once for a call.
```

### Example

```
  pos = regex.findPos('Hello World', '(?i)hello world', 1)
  ! pos = 1   (matches despite case difference)
```

### Partial Case Insensitivity

```
(?i) affects only the tokens that follow it. You can mix case-sensitive and
case-insensitive sections:

  'PREFIX-(?i)[a-z]+-(?-i)\d+'

In the above, PREFIX- is matched case-sensitively, then one or more letters
case-insensitively, then digits case-sensitively again.
```

## 5.7 Multiline and DotAll Modes

MULTILINE MODE (?m)

```
In normal mode, ^ matches only at position 1 and $ matches only at the end
of the string (or before a trailing newline).

In multiline mode, ^ additionally matches after CR or LF, and $
additionally matches before CR or LF. Note that a CRLF pair
is treated as a single line boundary (^ and $ match at the boundary,
not between the CR and LF).

EXAMPLE

  st.setValue('Line one' & crlf & 'Line two' & crlf & 'Line three')
  count = regex.matchAllRegex(st, '(?m)^\w+')
  ! matches: 'Line', 'Line', 'Line'  (first word of each line)
```

DOTALL MODE (?s)

```
In normal mode, the dot . does not match CR or LF (ASCII 13 and 10). In
dot-all mode, the dot matches every character including CR and LF.

EXAMPLE

  ! Without (?s), .+ stops at the first newline
  regex.match(text, '.+', 1)

  ! With (?s), .+ spans multiple lines
  regex.match(text, '(?s).+', 1)

PRACTICAL USE

Dotall is often combined with lazy matching to extract multi-line blocks:

  '(?s)<<div>.+?<</div>'    extract content of <div> tags including newlines
```

## 5.8 Reset Match Start (\\K)

\\K is a zero-width assertion that resets the reported start position of the
match to wherever \\K appears in the pattern. Text matched before \\K is still
used to locate the correct position (it must be present for the match to
succeed), but it is excluded from the match result returned to the caller.

### How It Works

```
Without \K:

  Pattern 'Price: \d+'  on text 'The Price: 42'
  Matches 'Price: 42'  (the prefix is included in the result)

With \K:

  Pattern 'Price: \K\d+'  on text 'The Price: 42'
  Matches '42'  (the prefix located the position but is not part of the result)

The reported match start position (matchGroups[1].startPos and the return
value of findPos()) reflects the \K reset position, not the original start
of the overall match.
```

### Practical Uses

```
Replacing only the part after a fixed prefix:

  st.setValue('ID-12345 and ID-67890')
  regex.replace(st, 'ID-\K\d+', 'XXXXX', 1)
  ! Result: 'ID-XXXXX and ID-XXXXX'
  ! The 'ID-' prefix is preserved because \K means only the digits are replaced

Extracting values after labels:

  stResult.setValue(regex.match(st, 'Price:\s*\K[\d.]+', 1))
  ! Returns '42.50' from 'Price: 42.50'

Case-insensitive prefix, case-sensitive extraction:

  stResult.setValue(regex.match(st, '(?i)prefix-(?-i)\Kdata', 1))
```

MULTIPLE \\K IN A PATTERN

```
If \K appears more than once in a pattern, the last one encountered along the
successful match path sets the final reported start position:

  Pattern 'aa\Kbb\Kcc'  on 'aabbcc'  =>  reports 'cc' starting after second \K

This matches PCRE2 behaviour.
```

\\K AND CAPTURING GROUPS

```
Groups that appear before \K still capture normally. Only the reported outer
match start is affected, not the captures themselves:

  Pattern '(\w+)\s+\K(\w+)'  on 'hello world'
  getGroup(0) = 'world'    (reported match starts at \K position)
  getGroup(1) = 'hello'    (group 1 captured before \K, still available)
  getGroup(2) = 'world'    (group 2)
```

\\K vs LOOKBEHIND

```
\K and positive lookbehind (?<=...) both allow you to exclude a leading
context from the match result. The key differences are:

  Feature              \K                  Lookbehind (?<=...)
  -------              --                  -------------------
  Syntax               inline in pattern   separate assertion group
  Variable length      yes                 yes (VitRegex supports this)
  Prefix in output     excluded            excluded
  Groups before it     captured normally   groups inside it are captured
  Use in replace()     prefix preserved    prefix preserved
  Readability          often simpler       more explicit about intent

For simple fixed-prefix cases, \K is typically more concise. For complex
conditions that must hold behind the current position without being consumed,
lookbehind may be clearer.
```

### Internal Implementation Note

```
kAnchorPos (a property on the VitRegex object) is set to the current text
position each time \K is encountered during TryMatch. It is reset to 0 at
the start of each findPos() call and before each individual match attempt,
so a failed attempt does not leave a stale value affecting the next one.
```

### Example Test Cases

```
  ! Basic \K: reported start is after the prefix
  matchPos = regex.findPos(st, 'foo\Kbar', 1)  ! => 4 (not 1)

  ! match() returns only the part after \K
  stResult.setValue(regex.match(st, 'a+\Kb+', 1))  ! 'aaabbb' => 'bbb'

  ! replace() preserves prefix, replaces suffix
  st.setValue('ID-111 and ID-222 and ID-333')
  regex.replace(st, 'ID-\K\d+', 'XXX', 1)
  ! Result: 'ID-XXX and ID-XXX and ID-XXX'

  ! matchAll with \K
  st.setValue('abc123 abc456 abc789')
  count = regex.matchAllRegex(st, 'abc\K\d+')
  ! count = 3, results: '123', '456', '789'
```
