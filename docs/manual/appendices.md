# Appendices

## A. Character Class Reference

```
Syntax           Matches
------           -------------------------------------------------------
[abc]            Any one of: a, b, c
[^abc]           Any character except: a, b, c
[a-z]            Character in range a to z (ASCII order)
[A-Z]            Character in range A to Z
[0-9]            Character in range 0 to 9 (same as \d)
[a-zA-Z]         Any letter
[a-zA-Z0-9_]     Any word character (same as \w)
[\d\s]           Any digit or whitespace
[\x41-\x5A]      Characters from hex 41 (A) to hex 5A (Z)
[^0-9]           Any non-digit
[^ \t\r\n]       Any non-whitespace (simple)

\d               Any digit (0-9)
\D               Any non-digit
\w               Any word character (a-z, A-Z, 0-9, _)
\W               Any non-word character
\s               Any whitespace character (space, tab, \r, \n)
\S               Any non-whitespace character
\h               Any horizontal whitespace (space, tab, no-break space 160)
\H               Any non-horizontal whitespace
\v               Any vertical whitespace (\r, \n, \f, \v)
\V               Any non-vertical whitespace

POSIX CLASSES (Must be used inside standard brackets, e.g., [[:digit:]])
-------------   -------------------------------------------------------
[:digit:]       Any digit (0 through 9)
[:alpha:]       Any letter (a-z, A-Z)
[:alnum:]       Any letter or digit
[:space:]       Any whitespace (space, tab, \r, \n)
[:blank:]       Space or tab only
[:lower:]       Any lowercase letter (a-z)
[:upper:]       Any uppercase letter (A-Z)
[:xdigit:]      Any hexadecimal digit (0-9, A-F, a-f)
[:punct:]       Any punctuation character (!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~)
[:word:]        Any word character (a-z, A-Z, 0-9, _)
[:cntrl:]       Any control character (0 to 31, and 127)
[:graph:]       Any visible ASCII character (33 to 126)
[:print:]       Any visible ASCII character or a space (32 to 126)
[:ascii:]       Any ASCII character (0 to 127)

Note: POSIX classes can be combined or negated inside the outer brackets:
[[:alpha:]0-9_] Matches any letter, digit, or underscore
[^[:digit:]]    Matches any non-digit

COMBINING ELEMENTS

A character class can contain any mix of:
  - Individual characters:  [aeiou]
  - Ranges:                 [a-z]
  - Escape sequences:       [\d\w\s]
  - Hex escapes:            [\x00-\x1F]

Elements are ORed -- the class matches if ANY element matches.

SPECIAL BEHAVIOUR INSIDE [ ]

  ]    Must be first (after optional ^) to be literal: []abc] or [^]abc]
  -    Must be first, last, or after a range end to be literal: [-abc] or [abc-]
  ^    Only special as the very first character; literal elsewhere: [a^b]
  \    Always starts an escape sequence

BITMAP IMPLEMENTATION

All character classes are stored as 32-byte (256-bit) bitmaps.
Class complexity does not affect matching speed.
```

## B. Quantifier Reference

```
Quantifier  Greedy  Lazy   Possessive  Meaning
----------  ------  -----  ----------  -----------------------------
zero+       *       *?     *+          0 or more
one+        +       +?     ++          1 or more
optional    ?       ??     ?+          0 or 1
exact       {n}     {n}?   {n}+        Exactly n times
minimum     {n,}    {n,}?  {n,}+       At least n times
range       {n,m}   {n,m}? {n,m}+      Between n and m times

NOTES
  - Greedy: match as many as possible, yield back as needed
  - Lazy:   match as few as possible, expand as needed
  - Possessive: match as many as possible, NEVER yield back
  - Possessive quantifiers cannot be combined with lazy (no *+?)

QUANTIFIER PLACEMENT
  Quantifiers apply to the immediately preceding element:
  - A single character or escape:  \d+   a*   .?
  - A character class:             [abc]{3}   [a-z]*
  - A group:                       (\w+)+   (?:foo|bar)?

  A quantifier cannot follow another quantifier: a** a+* a{2}* and a{2}{3}
  are compile errors (*? and *+ are the lazy and possessive forms). Nor can
  it be put on a position (^ $ \b \B \A \z \Z \G \K) or on a lookahead or
  lookbehind, which match no characters.
```

## C. Escape Sequence Reference

```
CHARACTER ESCAPES

Escape   Char     ASCII   Notes
------   ----     -----   ----------------------------------------
\n       LF       10      Line feed / newline
\r       CR       13      Carriage return
\t       TAB      9       Horizontal tab
\a       BEL      7       Bell / alert
\e       ESC      27      Escape
\f       FF       12      Form feed
\0       NUL      0       Null character (not before a digit: see section 3.5)
\xNN     --       --      Hex code; NN = two hex digits (00-FF)

CLASS ESCAPES (match a category of character)

Escape   Token    Matches
------   -----    ------------------------------------------------
\d       D        Digits: 0-9
\D       X        Non-digits
\w       W        Word chars: a-z A-Z 0-9 _
\W       Y        Non-word chars
\s       S        Whitespace: space tab CR LF
\S       Z        Non-whitespace
\h       H        Horizontal whitespace: space tab NBSP(160)
\v       I        Vertical whitespace: LF VT FF CR
\H       C        Not horizontal whitespace (a class token, as [^\h])
\V       C        Not vertical whitespace (a class token, as [^\v])
\N       A        Any character but CR or LF, even in (?s) mode
\R       U        Generic line break: \r\n pair, lone \r, lone \n

ASSERTION ESCAPES (zero-width)

Escape   Matches
------   ----------------------------------------------------------------
\b       Word boundary (transition between \w and \W, or text edge)
\B       Non-word boundary
\A \z \Z \G   Start and end of the text, and where the last match ended
         (see Appendix D)
\K       Reset match start -- text before \K excluded from reported match
         (see section 5.8 for full documentation)

BACKREFERENCE ESCAPES

Escape      Matches
------      ----------------------------------------------------------------
\1 -- \9    Text captured by group N in the current match
\10, \11    Groups 10 and above, when the pattern has that many groups so far;
            otherwise \1 followed by a literal digit
\k<name>    Text captured by named group (< doubled in Clarion literals)
\g{N}       Group N; \gN is the same, \g{-1} the last group opened before it
\k{name}  \k'name'  \g{name}  (?P=name)
            The same as \k<name>

CALLS OF A GROUP AND CONDITIONS (see sections 3.11 and 3.12)

(?R) (?1) (?-1) (?+1) (?&name) (?P>name) \g<name>
            The pattern of a group, or of the whole, used again
(?(1)a|b)   a when group 1 took part in the match, otherwise b

PROPERTIES, PLAIN TEXT, CONTROL CHARACTERS (see sections 3.13 and 3.5)

\p{Lu}      A character with this property; \P{Lu} one without it
\Q...\E     Plain text
\cX         Control character

A backreference to a group that took no part in the match (an optional group
that was skipped, or a group in another alternative) matches the empty string:
(a)?b\1 matches 'b'. A reference to a group number the pattern does not have
is a compile error.

NOTE ON BACKSLASH IN CLARION

In Clarion string literals, \ is NOT special and does NOT need to be doubled.
Write '\d+' not '\\d+'.
```

## D. Anchor Reference

```
Anchors are zero-width: they do *not* consume characters but rather they
                        assert a position in the text.

Syntax   Matches
------   -------------------------------------------------------
^        Start of string (or start of line if (?m) is active)
$        End of string (or end of line if (?m) is active)
\A       Absolute start of string (ignores (?m) Multiline mode)
\z       Absolute end of string (ignores (?m) Multiline mode)
\Z       Absolute end of string, or just before a final newline (\n, \r or \r\n)
\G       Position where the previous match ended (enforces contiguous matches)
\b       Word boundary (between \w and \W characters)
\B       Non-word boundary (position between two \w or two \W chars)

Note on \A and \G:

If findPos() is called with a pStart > 1, \A will *always* fail because
the engine is not at the absolute start of the buffer. However, \G will
successfully anchor to the exact pStart position passed to findPos().
(One exception: a lookbehind may look back past pStart, so an \A inside a
lookbehind can match. (?<=\Ab)a finds the a of 'ba' with a pStart of 2.)

CARET ^ BEHAVIOUR

Normal mode:    Matches only at position 1, regardless of pStart.
Multiline (?m): Also matches immediately after CR or LF
                (but not between CR and LF of a CRLF pair), except after a
                line end that ends the string (as in PCRE and Perl).

DOLLAR $ BEHAVIOUR

Normal mode:    Matches at the end of the string, or just before a line end
                (LF, CR or CRLF) that ends the string.
                (Never between the CR and LF of that CRLF. \Z matches at
                the same places.)
Multiline (?m): Also matches immediately before CR or LF
                (but not between CR and LF of a CRLF pair).

WORD BOUNDARY \b

A \b assertion matches at any position where one side is in [a-zA-Z0-9_]
and the other side is not (or is the start/end of the text). It does not
consume a character. \B is the complement.
```

## E. Assertion Reference

```
Syntax           Type                 Consumes  Meaning
------           ----                 --------  --------------------------
(?=pattern)      Positive lookahead   No        Ahead must match pattern
(?!pattern)      Negative lookahead   No        Ahead must NOT match
(?<=pattern)     Positive lookbehind  No        Behind must match pattern
(?<!pattern)     Negative lookbehind  No        Behind must NOT match

CLARION SYNTAX

The < character is doubled in Clarion string literals:

  Standard notation    Clarion string literal
  -----------------    ----------------------
  (?<=USD)             '(?<<=USD)'
  (?<!USD)             '(?<<!USD)'
  (?<year>\d+)         '(?<<year>\d+)'

NESTING

Assertions can be nested inside other assertions:
  (?=.*(?<=\d))    lookahead that itself contains a lookbehind

Multiple assertions at the same position are all evaluated independently:
  (?<=USD)(?<!\$USD)\d+    two conditions that both must pass

VARIABLE-LENGTH LOOKBEHIND

The lookbehind sub-pattern may have variable length (e.g. quantified
elements). The engine computes min/max lengths at compile time and tests
each possible length at match time, working from shortest to longest.
```

## F. Modifier Reference

```
Syntax   Enables                           Disables with
------   -------                           -------------
(?i)     Case-insensitive matching         (?-i)
(?m)     Multiline ^ and $                 (?-m)
(?s)     Dot-all (. matches \n)            (?-s)
(?x)     Extended (ignore whitespace)      (?-x)

COMBINING MODIFIERS

Multiple flags can be set in one token:
  (?im)     enable both case-insensitive and multiline
  (?-im)    disable both
  (?i-m)    enable the first, disable the second
  (?i:...)  for the part inside these brackets only

SCOPE

Modifiers affect all tokens that follow them at the same group depth. They
take effect at compile time, not at match time.

CASE-INSENSITIVE DETAIL

When (?i) is active, literal tokens are stored in lowercase and character class
bitmaps include both cases. The text is not changed: each character is compared
through a table that gives its lower case (see section 5.6).

From version 1.19 the letters above 127 are matched without regard to case too
(an e-acute matches an E-acute). One case mapping is used for literals,
character classes and backreferences: the one Windows gives for the system's
ANSI code page. Before 1.19 only A-Z were.

EXTENDED MODE DETAIL

In (?x) mode: spaces, tabs, line ends, vertical tabs and form feeds are silently
dropped from the pattern.
A # character causes everything to its right up to the next newline to be
discarded. To include a literal space, use '\ ' (backslash-space) or [ ].
Character classes ([...]) are NOT affected by extended mode -- spaces inside
[ ] are still matched.
```

## G. Replacement Syntax Reference

```
Token        Substituted with
-----        ------------------------------------------------------------------
$0           Full match text (same as group 0)
$&           Full match text (alternative to $0)
$1 -- $9     Text of capturing group N
$10+         Multi-digit group numbers (greedy -- $12 means group 12)
${name}      Text of named capturing group. An unknown name inserts nothing. ${
             followed by anything that is not a name and a } stays as text.
${1}         Text of group 1, the same as $1 - use it when a digit follows: ${1}2
${0}         The full match, the same as $0
$$           A literal dollar sign

Spaces at the end of the replacement are put into the text too. Use clip() when
the replacement is in a STRING variable.

A backslash has no special meaning in a replacement: '\$1' is a backslash
followed by group 1. Write $$ for a dollar sign.

NOTE ON \K AND REPLACEMENTS

When \K is used in the pattern, $0 (the full match) contains only the text
from the \K position onward. The prefix matched before \K is not part of the
replacement scope and is automatically preserved in the output:

  Pattern:     'ID-\K\d+'    Replacement: 'XXXXX'
  Input:       'ID-12345'
  Output:      'ID-XXXXX'    ('ID-' preserved, digits replaced)

CLARION SYNTAX

In Clarion string literals, { must be doubled:

  Standard replacement   Clarion string literal
  --------------------   ----------------------
  ${year}                '${{year}'
  $1/$2/$3               '$1/$2/$3'   (no doubling needed for / or digits)
  $$                     '$$'

EXAMPLES

  Input text: 'John Smith'
  Pattern:    '(\w+) (\w+)'

  Replacement '$2, $1'    => 'Smith, John'
  Replacement '$0 ($1)'   => 'John Smith (John)'
  Replacement '[$&]'      => '[John Smith]'
  Replacement '$$10.00'   => '$10.00'  (literal dollar then '10.00')

PRE-COMPILATION

The replacement template is parsed into a binary token list once before
the search loop. This means you pay parsing cost once regardless of how
many replacements are made. See section 6.11.
```

## H. Clarion String Escaping Reference

```
This appendix explains which characters must be doubled inside Clarion string
literals when writing regex patterns, and which must not be.

CHARACTERS THAT MUST BE DOUBLED

Character  Reason                  Example
---------  ------                  -----------------------------------------------
'          String delimiter        'it''s alive'   (apostrophe in a string)
<          Embed expression start  '(?<<year>\d+)' (< in named group)
{          Embed expression start  '\d{{4}'        ({4} quantifier)

CHARACTERS THAT MUST NOT BE DOUBLED

Character  Note
---------  --------------------------------------------------------
\          Not special in Clarion strings -- write \d not \\d
>          Not special -- write > directly
}          Not special -- write } directly
.  *  +    Not special -- write directly
^  $  |    Not special -- write directly
(  )  [  ] Not special -- write directly

COMPLETE TRANSLATION TABLE

Regex notation          Clarion string literal
--------------          ----------------------
\d{4}                   '\d{{4}'
(?<year>\d{4})          '(?<<year>\d{{4})'
(?<=USD)                '(?<<=USD)'
(?<!USD)                '(?<<!USD)'
\k<name>                '\k<<name>'
it's                    'it''s'   (apostrophe doubled)
{n,m} quantifier        '{{n,m}'
${name} replacement     '${{name}'
[<>{}]                  '[<<>{{}]'   (only < { doubled, not > })
```

## I. ASCII Character Code Reference

```
Commonly needed character codes for use with \xNN escapes:

Code   Hex   Character    Code   Hex   Character
----   ---   ---------    ----   ---   ---------
0      00    NUL          32     20    Space
7      07    BEL          33     21    !
8      08    BS           34     22    "
9      09    TAB          35     23    #
10     0A    LF           36     24    $
11     0B    VT           37     25    %
12     0C    FF           38     26    &
13     0D    CR           39     27    '
27     1B    ESC          40     28    (
28     1C    FS           41     29    )
29     1D    GS           42     2A    *
30     1E    RS           43     2B    +
31     1F    US           44     2C    ,
                          45     2D    -
                          46     2E    .
                          47     2F    /

Code   Hex   Character    Code   Hex   Character
----   ---   ---------    ----   ---   ---------
48-57  30-39  0 to 9      91     5B    [
65-90  41-5A  A to Z      92     5C    \
97-122 61-7A  a to z      93     5D    ]
58     3A    :            94     5E    ^
59     3B    ;            95     5F    _
60     3C    <            96     60    `
61     3D    =            123    7B    {
62     3E    >            124    7C    |
63     3F    ?            125    7D    }
64     40    @            126    7E    ~
                          127    7F    DEL
                          160    A0    NBSP (matched by \h)
```

## J. Unicode Considerations

VitRegex operates on byte values (ASCII and extended ASCII, codes 0-255). \\p{...}
and \\P{...} work for the characters of the Windows code pages (section 3.13).

### UTF-8 Text

```
UTF-8 encodes characters outside ASCII as sequences of 2, 3, or 4 bytes in
the range 0x80-0xFF. VitRegex will treat each byte individually.

WHAT WORKS WITH UTF-8:
  - Patterns that match only ASCII characters work correctly on UTF-8 text.
  - Literal ASCII strings, \d, \w (ASCII range only), and ^ $ \b anchors
    all behave as expected when the match is within the ASCII range.
  - Splitting on ASCII delimiters, replacing ASCII tokens, and extracting
    ASCII sub-strings all work correctly.

WHAT DOES NOT WORK WITH UTF-8:
  - \w does not include accented letters or non-Latin scripts.
  - Character ranges like [a-z] do not include accented variants.
  - . matches one byte, not one Unicode code point. A 3-byte UTF-8 character
    would require .{3} to match, which is impractical.
  - [^...] can unexpectedly match individual bytes of a multi-byte character.
  - \b word boundaries do not recognise non-ASCII word characters.
  - Case-insensitive (?i) knows only the ASCII letters A-Z / a-z in UTF-8
    text. The letters above 127 that it knows are those of the ANSI code page
    (see Appendix F), one byte each, and a UTF-8 letter is two bytes or more.

PRACTICAL GUIDANCE:
  - For data that is reliably ASCII or contains non-ASCII only in fields you
    do not need to inspect with the regex, VitRegex is fully usable.
  - For full Unicode support, a dedicated Unicode-aware library would likely
    be required. VitRegex handles one-byte characters only (see section 3.13).
    Having said that,
    VitRegex uses Capesoft's StringTheory and StringTheory has various methods
    to convert text including st.toAnsi() so you could try pre-processing the
    Unicode text prior to searching with VitRegex (note: this is just an idea
    and not yet tested at all).
```

### Windows-1252 and Other 8-Bit Encodings

```
VitRegex works naturally with single-byte encodings like Windows-1252.
Each character value 0-255 maps to one position in the bitmap, and
character classes, ranges, and escape sequences all work byte-for-byte.
The \h escape includes NBSP (160 = 0xA0) which is correct for Windows-1252.
```

## K. Performance Benchmarks

The following are approximate indicative figures (made up by Claude) for a modern
mid-range PC with Clarion 11, to give a sense of relative performance. Actual
results will vary with CPU, input length, pattern complexity, and match density.

IOW YMMV. \<g\>

```
SCENARIO                             APPROXIMATE THROUGHPUT
---------                            ----------------------
Pure literal search (fast path)      ~200-500 MB/s (uses StringTheory findChars)
Simple fixed pattern (\d+)           ~50-150 MB/s
Pattern with prefix fast-forward     ~100-400 MB/s (depends on prefix density)
Complex pattern, frequent matches    ~10-50 MB/s
Complex pattern, rare matches        ~50-200 MB/s (optimisations kick in)
replace() with simple template       ~20-80 MB/s

FACTORS THAT HELP PERFORMANCE:
  - Patterns with a clear literal prefix (including escaped metacharacters
    such as \. which are coalesced into the prefix)
  - Use of possessive quantifiers and atomic groups
  - Anchored patterns (^ reduces search space)
  - Reusing compiled patterns (avoid recompiling in loops)
  - First character sets that are small (few valid starting chars)

FACTORS THAT HURT PERFORMANCE:
  - Patterns beginning with .* or .*? (no prefix optimisation possible)
  - Complex alternation with many branches sharing no first character
  - Deeply nested quantified groups on non-matching text (backtracking)
  - Very long texts with rare matches and no prefix to fast-forward on
```

## L. Migration Guide

This section is for users migrating from other Clarion regex solutions or from
regex in other languages.

### Migrating From Hand-Coded Parsing

```
If you are replacing manual parsing code (loops with instring(), sub(), etc.):

  OLD:  Find the position of '://' then extract up to the next space
  NEW:  regex.match(url, 'https?://\S+', 1)

Common replacements:
  instring() + sub()        ->  findPos() + getGroup()
  Multiple instring() tests ->  One findPos() with an alternation pattern
  Repeated prefix tests     ->  One pattern with | for each prefix
```

### Migrating From Clarion's Match and Strpos

```
Clarion's match() and strPos() use non-standard curly braces{} rather than
parentheses() for grouping and only provide very basic functionality.

VitRegex uses more standard syntax and provides many things people who have
come from other languages/platforms have come to expect over the years.
Clarion's match() just gives a true/false as to whether a string matches
a regex whereas StrPos() gives you the start position (only) of the match.
VitRegex can give you the start and end of a match using matchPositions() and
you can decide via your regex whether you want greedy or lazy quantifiers
(ie. '.*' vs '.*?')   And so much more.  I refer you to this manual.  ha ha.
```

### Migrating From Other Regex Libraries

```
VitRegex is broadly PCRE-compatible. Claude lists some differences from other flavours:

PCRE / PCRE2:
  - Recursion, calls of a group, conditions, \p{...} and \Q...\E are supported
    from version 1.22. \p{...} knows the Windows code pages, not UTF-8.
  - A condition on a named group is written (?(<name>)...) or (?('name')...),
    not (?(name)...).
  - VitRegex does not support: (?|...), \X, \N{U+41} and (*VERB) control verbs.
  - A backreference to a group that took no part in the match matches the
    empty text in VitRegex. In PCRE and Perl it does not match.
  - Without (?s) a dot does not match a CR in VitRegex, so that lines ending
    with CR LF are handled well. In most other engines it does. Where a pattern from
    elsewhere has .*\n write .*\R
  - Variable-length lookbehind is supported by VitRegex (PCRE2 only; PCRE1 requires
    fixed length).
  - \K and \R and \G are supported by VitRegex.

  - A counted group whose contents can match nothing: the engines do not agree
    what the count means there. (b||a){2,3} on 'ab' matches 'ab' in VitRegex
    and Perl, and 'a' in PCRE2. Write the group so that it always takes a
    character, here (b|a){0,3}, and all of them agree.

  - Possessive quantifiers on \d, \w and the like are supported: \d++ works.

JavaScript (ECMAScript):
  - $ also matches before a line end that ends the text: ^\d+$ accepts '123'
    followed by an LF. Write \z for the very end.
  - [] and [^] are errors, and []abc] is a set that holds a ].
  - \v is any vertical space here, and only the vertical tab there. \s does not
    hold the vertical tab and the form feed.
  - VitRegex uses \d{n,m} braces; in JavaScript these are the same.
  - Named groups use (?<name>...) syntax (same as modern JavaScript but remember to double < to '<<').
  - Lookbehind is supported in VitRegex (not available in older JS engines).
  - No need to use the /g flag -- matchAllRegex() handles global matching.

Python:
  - \Z is \z here. VitRegex reads \Z as PCRE does: also before a last line end.
  - \v and \s differ as they do for JavaScript.

.NET:
  - Groups with a name are counted together with the others, from left to
    right. In .NET they get the last numbers.
  - [a-z-[aeiou]], a set without some characters, is not supported. It is read
    as a set and then plain text. Write (?![aeiou])[a-z].
  - Named groups use (?<name>...) (same as .NET).
  - Balancing groups (?<name-other>...) are not supported.
  - A group name holds only letters, digits and _.
  - Option groups work: (?i:abc) and (?i-s:abc). The letter n of .NET is not
    supported.

POSIX (grep, awk):
  - VitRegex implements both Perl/PCRE syntax *and* POSIX syntax for
    character classes, so [:digit:], [:alpha:], [:alnum:], [:space:],
    [:blank:], [:lower:], [:upper:], [:xdigit:], [:punct:], [:word:],
    [:cntrl:], [:graph:], [:print:], [:ascii:] are all supported
  - In POSIX ERE, + and ? are standard; in VitRegex they are too.
  - POSIX BRE \( \) escaping is not used; VitRegex uses unescaped ( ).
```

### Clarion-Specific Migration Notes

```
When writing patterns as Clarion string literals, remember:

  - \  does NOT need doubling (unlike C, Java, etc. string literals)
  - {  MUST be doubled:  '\d{{4}'  for \d{4}
  - <  MUST be doubled:  '(?<<year>...)'  for (?<year>...)
  - '  MUST be doubled for apostrophes inside string literals

This is the reverse of most languages where \ must be doubled. Clarion
treats \ as a non-special character in string literals, which actually
makes regex patterns cleaner to write in most cases - but the doubling
of { and < is a nuisance so it's swings and roundabouts.
```

## M. MIT License

Copyright (c) 2026 Geoffrey Robinson

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
