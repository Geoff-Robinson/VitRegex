# VitRegex 1.21 - 21 December 2026

A bugfix release. Every fix has tests: the suite now has 1,761 tests (124 new).

Thanks to Mark Sarson, whose careful reviews of 1.20 and of this release found most of what it fixes, with a test for each.

## Searching and replacing

- A VitRegex object made with `NEW` now works. It started with `maxRecursionDepth` and `maxFlowSteps` at 0 (an object made with `NEW` does not get the starting values of the class data), so almost no pattern could match: `b.` did not find `abc`. A local or global object was not affected.
- A pattern whose first alternative starts with something that may repeat or be left out, as in `\s*foo|(?>bar)` or `x?y|(b)++c`, no longer goes wrong when that alternative fails: an atomic or possessive group in a later alternative could end the match in the wrong place, lose its captures or miss the match, and could read outside its list of positions.
- A possessive quantifier on a group with a minimum of 2 or more, as in `(?:a|ab){2}+c`, works as the atomic group around the greedy one, `(?>(?:a|ab){2})c`, as in PCRE: the repetitions may backtrack into each other until the count is met. Before, each repetition kept the first way it matched, so `(?:a|ab){2}+c` did not find `abac`.
- When a repeated group reaches `maxRecursionDepth` and is matched one repetition at a time, `lastError` now says so: the match found may not be the first one, or a match may have been missed. Before, nothing said so, and `(?:a|ab)+$` on 2,000 times `ab` silently reported a match starting at 1669. Such a message is cleared when the next search starts. A group whose repetitions match one way only, as `(?:ab)`, gives the same answer that way, so it gives no message.
- A search without regard to case now works in a program that declares a VitRegex object as a global. Such an object can be made before VitRegex's own data is set up, and the case tables were then left blank: every search with `(?i)`, in every VitRegex object of the program, could miss a match or give a wrong one. `(?i)a+b` did not find `AAB`, and `(?i)cat|dog|fish` found "The Dog barked" at position 1.
- A pattern with a `|` at the top level no longer misses a match when a `.` follows something that may be left out. `\s*.|x` and `\n?.|x` on a line feed followed by `y` found the match one place too late, and `(\n|.)|y` on a line feed found none.
- A pattern with a `|` at the top level no longer misses a match when the alternative before the `|` holds ten or more runs of plain text: `a1.b2.c3.d4.e5.f6.g7.h8.i9.j0.|k` now finds `k`.
- A negative lookahead or lookbehind no longer gives a wrong match when what is inside it reaches `maxRecursionDepth` or `maxFlowSteps`. A repeated group that reaches one of these limits is matched one repetition at a time, and that can miss a match. Inside `(?!...)` or `(?<!...)` a missed match becomes a wrong one, so the search now gives no match there, and `recursionExceeded` and `lastError` say why. This is only when the limit is reached by what is inside the lookaround (a limit passed earlier in the search does not change it), and only when a repetition of the group that met it could match in more than one way, as `(?:a|ab)` can: a group such as `(?:ab)` matches one way only, and matching it one repetition at a time gives the same answer. 1.20 did this only when the limit was not handled by matching one repetition at a time, as in `^(?!(?:a|ab)+c)` on a long text.
- `$` and `\Z` no longer match between the CR and the LF of a CR LF that ends the text. `$` on `a` CR LF now matches twice, before the CR and at the end, as multiline `$` already did.
- `matchAll()` asked for a group by a name that several groups share now gives the group of that name that took part in each match. Before, it always gave the first group of that name, so `(?<v>\d+)|(?<v>[A-Z]+)` on `12 AB` gave `12` and an empty line.
- After `match()` is refused because the start is 0, `getGroup()` gives nothing. Before, it could read the groups of the previous match out of text that had already been replaced or freed.
- `split()` after a pattern that failed to compile returns 0, as `matchAll()` and `replace()` do. Before, it returned 1 and the whole text.
- A backreference inside a lookbehind to a group that a lookahead before it captured, as in `a(?=(b))(?<=\1)b`, compares the captured text. Before, it was taken as a group that took no part, and matched empty.
- A backreference with `?` or `*` to a group the pattern does not have, as in `a\5?b`, never matches, as `a\5b` already did. Before, it matched as if it were not there.
- A pattern that holds nothing to match, such as `(?i)` or `a{0}` alone, matches the empty text, as in PCRE. Before, it never matched.
- A loop of `findPos()` or `matchPositions()` calls over one text with a pattern without regard to case is much faster on a long text: each call lowered the whole text again. 8,192 matches in 229 KB took 8 seconds.
- A group repeated very many times, when it is matched one repetition at a time, no longer slows down with the square of the count: its list of positions now at least doubles when it grows.
- Multiline `^` no longer matches after a line end that ends the text, as in PCRE and Perl: `(?m)^$` on `a` LF finds nothing, and `matchAll` of `(?m)^` on two lines that each end with a line end gives 2, not 3.

## Captures

- A possessive optional group that takes no part in a later repetition keeps what it captured in an earlier one: `(?:(a)?+b)+` on `abb` gives group 1 `a`, as `(?:(a)?b)+` already did.
- In a possessive repeated group, a backreference to the group itself sees what the group captured in the repetition before: `(b|\1)++` on `b` gives group 1 `b`, and `(\1 ){3}+` does not match three spaces, as in PCRE.

## Replacements

- `${0}` is the whole match, as `$0` is.
- A group number too large for any group, such as `$4294967297` or `${4294967297}`, inserts nothing. Before, a number that large wrapped round and could insert the whole match or another group. `${...}` holding anything but digits, as `${1.5}`, is a name, not a group number.
- `getNamedGroup()` takes a name of digits only as a group number, as before, but no longer `1.5`, `+1` or a number too large for any group.
- `getNamedGroup('')` returns nothing. Before, it returned the first group without a name.

## Reading the pattern

- A named group removed by `{0}` keeps its name, so `(?<n>a){0}\k<n>` compiles, as `(a){0}\1` does. Before, it was refused.
- `\N` is any character but a line break, as in PCRE: a `.` that never matches CR or LF, even in `(?s)` mode.
- `\H` and `\V` outside a class are the negated sets, as they already were inside a class: `\H` is any character but a space, a tab or a no-break space, and `\V` is any character but LF, VT, FF or CR. Before, they were the letters H and V.
- `(?i-s)` turns some modes on and others off in one group, as in PCRE, .NET and JavaScript.
- A count with leading zeros is read by its value: `a{0000001}` is `a{1}`. Before, it was refused as too large.
- In extended mode `(?x)`, a vertical tab and a form feed are skipped too, as a space, a tab, CR and LF are.
- A pattern now compiles much faster when it repeats text many times before `$`. `a{999999}$` took minutes.

## Now refused at compile time

These compiled before, into a pattern that could never match, or into a different pattern:

- an escaped letter or digit that VitRegex does not know, such as `\p{L}`, `\Q...\E`, `\g` or `\c`. Before, the letter was taken as plain text, and only `lastError` held a warning. The same inside a class: `[\p{L}]` was quietly the characters `p`, `{`, `L` and `}`.
- `\k` not followed by `<name>`. Before, it was the letter `k`.
- an invalid `\x` escape at the end of a range in a class, as in `[\t-\xZZ]`. Before, it was accepted and the rest of the class was dropped.
- a quantifier straight after a mode change, as in `a(?i)+`. Before, it repeated the `a`. A counted quantifier there, as in `a(?i){2}`, is plain text, as it is after an opening bracket.
- a second `-` in a mode group, as in `(?i-s-m)`.

## New

- Property `maxMatchSteps` (default 10,000,000, as PCRE's `match_limit`): how many steps a search may take at one place of the text. Past it the search stops with no match, `recursionExceeded` is set and `lastError` says why. `maxFlowSteps` bounds the backtracking into repeated groups; this bounds everything else, such as `(?:a|a){30}b`, which ran for hours, or `a*a*a*a*a*a*a*a*c` on a long line.

## Code

- VitRegex compiles with Clarion 12. Two messages held `{0}` in a string literal, which Clarion 12 refuses (and Clarion 10 and 11 dropped from the message).

## A change to check in your own code

- Multiline `^` no longer matches after a line end that ends the text (see above). A loop over the lines of a text that ends with a line end now stops at the last line, and no longer finds an empty one after it.
- An escaped letter or digit that VitRegex does not know is now a compile error, inside a class too. It used to be taken as the character, with a warning in `lastError` (or, in a class, without one). If a pattern of yours has one, write the character without the `\`.
