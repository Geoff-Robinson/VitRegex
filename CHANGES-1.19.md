# VitRegex 1.19 - 1 December 2026

A bugfix release. Every fix has tests: the suite now has 1,437 tests (203 new).

## Searching and replacing

- `replace()` with a start position above 1 no longer loses the text before that position.
- A pattern that differs from the last one only by spaces on the end is compiled as a new pattern.
- Compiling an empty pattern no longer spoils the pattern compiled before it.
- After a compile that fails, the calls that use the compiled pattern find nothing.
- `${}` in a replacement text is plain text.
- `getGroup()` is safe after `match()` and `matchPositions()` with the text passed as a plain string.
  After `replace()` the groups are empty.
- `matchPositions()` reports a match of no length at the end of the text, and a match in an empty text.
- After a search that finds nothing, `getGroup()` returns nothing.
- A pattern that ends with `\K` gives every match in `matchAll()` and `replace()`.
  `\K` inside a lookahead or lookbehind no longer moves the start of the match.

## Patterns that did not match and now do

- `\bcolou?r\b` finds `colour`; `\bhttps?://` finds `https://`; `\d+ab+c` finds `1abbc`.
- `(?=.*foo).*bar` matches `bar foo`.
- `hel+o$` matches `hello`; `a|bc$` matches `xa`; `(?<!;)$` matches `x = 1`.
- `(q(?!u))` finds the q at the end of `Iraq`.
- `.x` matches a form feed or vertical tab followed by x.
- `(a|ab)*c` matches `abc`; `^(?:\d+\.?)+\d$` matches `1.23`. A repeated group is matched again in another
  way when the rest of the pattern fails.
- `(?<=foo.*)bar`, `(?<=a\w+)c` and `(?<=a|ab)c` match: a lookbehind of any length.
- `abc$` matches `abc` followed by a final line end (LF, CR or CRLF), as the documentation says.

## Patterns that matched the wrong text

- `end\s+if|if` on `endif` gives `if` (it gave `endif`); `a\d|b` on `ab` gives `b`. A later alternative starts
  where the alternation began.
- `(a(?i)b)c` no longer matches `abC`: an inline modifier ends with the group it is in.
- A group no longer keeps the text of a repetition that was given up.

## Case

- `(?i)` now knows the letters above 127: an e-acute matches an E-acute. Before, only A-Z were matched without
  regard to case. One case mapping is used throughout, the one Windows gives for the system's ANSI code page.

## Reading the pattern

- A `[` inside a character class is an ordinary character: `[^[]+` and `[][]` compile.
- POSIX names of any length; `[:word:]` is new; an unknown name is a compile error.
- A range may end with an escape: `[A-\x5A]`. `\b` inside a class is a backspace.
- Extended mode `(?x)`: a space inside a class is a space; `ab +` means a, then one or more b.
- Braces: `a{ }`, `a{,}` and `a{1,2,3}` are plain text. After `(a){0}` the later groups keep their numbers.
- `(a)\10` with fewer than ten groups is group 1 followed by a literal 0.

## Now refused at compile time

These compiled into a different pattern before, without a message:

- `(?P<name>...)`, `(?'name'...)`, `(?|...)`, `(?R)`, `(?1)`, `(?(1)a|b)`
- a quantifier straight after an opening bracket or after `|`, as in `(*a)` or `a|*b`
- an unknown POSIX name, as in `[[:foo:]]`

## Debug version

- Three trace lines stopped a debug build with "Index out of range" on a match of no length at the end of the
  text (for example `foo\K` on `foo`). Fixed.

## New

- Property `maxFlowSteps` (default 100000): how many times in one search a repeated group may be matched again
  in another way. Past it, repeated groups are matched as in 1.18. It keeps patterns such as `(a+)+$` on a long
  text from taking for ever. It can be changed in code, like `maxRecursionDepth`.
- The matcher uses less stack at each level of recursion, so the default `maxRecursionDepth` of 3500 has more
  room than before.

## Unchanged, and now stated in the documentation

- A backreference to a group that took no part in the match matches the empty string: `(a)?b\1` matches `b`.
- After a match of no length the search goes on one character further.
- `(?m)^` also matches after a line end that ends the text.

## A change to check in your own code

- `$` without `(?m)` now also matches just before a line end that ends the text. A `replace()` of `$` on a text
  that ends with a line end therefore makes two replacements. Use `\z` for "the very end only".
- A pattern with `(?i)` that relied on an accented capital and its small letter being different now matches both.
