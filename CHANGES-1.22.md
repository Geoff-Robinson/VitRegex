# VitRegex 1.22 - 28 December 2026

New functionality, optimisations and bug fixes. Everything has tests: the suite now has 5,334 tests (3572 new).

## New in patterns

Many patterns written for Perl, PCRE, .NET or Python now work as they are. The manual has examples of each form (sections 3.5, 3.6 and 3.10 to 3.13).

- Recursion: a pattern can use itself, or one of its groups, again. `\((?:[^()]++|(?R))*+\)` finds a pair of brackets with everything between them, however deep other brackets are nested inside. `(?1)`, `(?-1)` and `(?+1)` call a group by number, `(?&name)`, `(?P>name)` and `\g<name>` by name.
- Conditions: `(?(1)yes|no)` goes on with `yes` when group 1 took part in the match, and with `no` when it did not. A condition can also be a group name, `(?(<name>)...)`, a lookahead or lookbehind, `(?(?=\d)...)`, or a test for recursion, `(?(R)...)`.
- `(?(DEFINE)...)` holds groups that are only there to be called, so a long pattern can be built from named parts.
- `\p{L}`, `\p{Lu}`, `\p{Greek}` and the like: letters, capitals, digits, punctuation, currency signs or one script, also above character 127. `\P{...}` is the opposite, and both work inside `[...]`. The code page is that of Windows. Set the new property `codePage` for a text in another one.
- `\Q...\E`: everything between the two is plain text, so `\Q(a+b)*2\E` needs no other backslashes.
- `(?P<name>...)` and `(?'name'...)` are other ways to write a named group. `(?P=name)`, `\k{name}` and `\k'name'` refer to one.
- `\g1`, `\g{1}`, `\g{name}` and `\g{-1}` are backreferences. `\g{-1}` is the last group that was opened before it.
- `\cA` to `\cZ` are the control characters 1 to 26.

## Things that went wrong in 1.21

- A possessive group with a minimum of 2 or more now works inside a lookbehind. `(?<=(?:a|ab){2}+)c` could match, or fail to match, in the wrong place.
- A possessive group with a minimum of 2 or more, as in `^(?:a|ab|c){2,}+$`, works on a long text again. In 1.21 it could miss the match when the group repeated more than about a thousand times. A simpler one such as `^(?:a|b){2,}+$` found its match, but with a message that a limit was reached; the message is gone.
- A negative lookahead or lookbehind that repeats a group with a `|` in it, as in `^(?!"(?:[^"\\]|\\.)*"$)`, works on a long text again when no two of the alternatives can start with the same character. In 1.21 the search was given up, with a message.
- `matchAll()`, `split()` and `replace()` keep the message in `lastError` when one of their searches reached a limit. In 1.21 a later search in the same call could remove it, so nothing said that a match may have been missed.
- A group that `{0}` removed no longer counts as a second group with the same name: `(?<n>a){0}(?<n>b)` and `(?<n>a)(?<n>b){0}` compile.
- `${0000000001}` in a replacement is group 1. A number with many leading zeros inserted nothing.

## Searching

- When a search reaches `maxRecursionDepth` it now stops at once and falls back in the right place. Before, a group later in the pattern, or a counted group inside a repeated one, could hide the limit. The result was a wrong match or a missed one, with no message: `^(?:[a-z]|(?:\d\d){2})+$` did not match 1,175 letters.
- `(?<=\R)` and `(?<!\R)` treat a CR LF as one line end. Before, `(?<=\R)` matched between the two, so a replace could put text inside a line end.
- `matchAll()` looks for a group name first, and then for a group number, as `getNamedGroup()` does. A name that starts with a digit, such as `2a`, was taken as the number 2.
- A list with thousands of alternatives, as in `^(?:word1|word2|...)$`, finds all its words. Before, each alternative used one level of `maxRecursionDepth`, so words after about the 3,490th were missed, with a message.
- Very large counts, as in `(?:[ab]{65536}){65535}`, no longer go wrong when the longest or shortest possible match is worked out.
- A counted group inside a group with an exact count, as in `^(?:(?:\d\d,){4}\n){250}$`, no longer becomes very slow and then misses the match when a long text makes it reach `maxRecursionDepth`.
- A repeated group no longer uses `maxRecursionDepth` for its repetitions when each of them can match in one way only. This covers `(?:\w+,)+`, `(?:[^\n]*\n)+` and `(?:(\d)|([a-z]))+`, for example. A list of thousands of fields or lines is matched without a message about the limit, also inside a negative lookahead or lookbehind. The same holds when each repetition ends with something that repeats and neither the next repetition nor what follows can begin with one of its characters, as in `^(?:\w+\s+)+end` or `^(?:"[^"]*" *)+$`.
- A search with no pattern compiled says so in `lastError`. Before, it found nothing and `lastError` was empty. After a compile that failed, the message of that compile stays, because it says what is wrong with the pattern.
- `matchAll()` reads a group number as `replace()` does: leading zeros do not count, so `0000000001` is group 1 and `00` is the whole match. When the pattern has no group with the name or number asked for, `lastError` says so. Before, a wrong name looked the same as "nothing found".
- `${2}` where a group has the NAME `2` and took no part in the match inserts nothing, and `matchAll()` agrees. Before, `replace()` then inserted group number 2.
- `split()` of a plain text such as a comma, and any search that is refused, no longer keep the groups of the search before.
- `replace()` keeps the encoding settings of the StringTheory it changes. Before, they went back to the defaults.
- `recursionExceeded`, `flowStepsExceeded` and the groups always speak of the last search, also when that search was refused because its start was 0. The message about a start of 0, or about a limit, goes away with the next search, whichever method makes it. Compiling another pattern clears the two flags as well.
- `getGroupIndex('')` returns 0. Before, it returned the first group without a name.
- A lookahead or lookbehind that holds a repeated group and no capturing group, as in `a(?=(?:\w+,)+)x`, no longer takes more memory at every place of the text where it is tried. Before, the memory grew with the square of the length of the text, so one search of a long text could use up the memory of the program; the answers were right.
- A reference to a StringTheory that has no object (it is NULL, because `NEW` was forgotten, for example) no longer ends the program when it is given as the text or as the pattern. Nothing is found, and `lastError` says that the StringTheory is NULL.
- A repeated group round something that repeats itself, such as `(.*)+\d`, `(\w+)+\d` or `(a+)+[bc]`, no longer runs into `maxFlowSteps` on a short text. Before, `(.*)+\d` found nothing in the 20 characters `aa---1  AAAAAAaaaaaa`, and `lastError` said that a match may have been missed; now it finds `aa---1`. A way of matching that has failed at a place is not tried there again. This does not hold for a pattern with a backreference, a call or a condition, nor inside a lookahead, a lookbehind, or an atomic or possessive group.
- `matchAll()`, `split()` and `replace()` take a CR LF as one line end when they step over an empty match. Before, a pattern that can match nothing, such as `.*` or `x*`, was matched once more between the CR and the LF, so `replace()` of `.*` by `<$0>` wrote `<>` inside the line end. A match that takes text is still found there.
- New property `maxSearchTime`: the longest time one call may take, in hundredths of a second. It is 0, no limit, unless you set it. When the time is up the search stops, `searchTimedOut` and `recursionExceeded` are set, and `lastError` says so. It is meant for patterns or texts that come from outside. The searches of one `matchAll()`, `split()` or `replace()` count together.
- A repeated group inside a repeated group, as in `(?:(a|b)+,)+;`, no longer leaves the warning "a match may have been missed" on a long text when nothing can have been missed. The warning still comes when it could.
- The message for a start position below 1 says so. Before, it spoke of a "zero start position" for a negative one too.
- `getGroup()`, `getNamedGroup()` and `debugInfo()` no longer end the program when the memory of the text that was searched, a long one, has been released since. They give nothing, and `lastError` says why. After a plain `free()` the StringTheory object keeps its memory, so the old characters may still be given. Read the groups before you free or change the text.
- `match()` with a text and a pattern in strings has no default for the start position any more. It could never be used: Clarion took a call without a start for another form of `match()`. No call needs to be changed.

## Reading the pattern

- New: `(?i:...)` sets a mode for one group only, as in Perl, PCRE and .NET. `(?i:error) \d+` finds `Error 12`, and the rest of the pattern keeps its own modes. `m`, `s` and `x` work in the same way, several letters may stand together, and a `-` turns modes off: `(?i-s:...)`, `(?-i:...)`. The group captures nothing. Before, this was an error.
- More than 1000 brackets inside each other are an error. Before, many thousands of them could end the program.
- `\k<name>` works when several groups share the name: it means the one that took part in the match. Before, it always meant the first of them, so `(?:(?<q>")|(?<q>'))\w+\k<q>` left the closing quote out of `'abc'`.
- A comment between a character and its quantifier no longer changes what is repeated. In `ab(?#note)*` the `*` repeats the `b`. Before, it repeated `ab`.
- A blank or a comment may stand between a quantifier and its `+` or `?`: `(?x) a + +` is `a++`, and `a+(?#note)?` is `a+?`. Before, this was an error.
- `a{0}{2}` is an error, as `a{2}{3}` is. Before, the `{2}` was read as plain text.
- `\0` followed by a digit is an error. Before, `\012` quietly meant a null and then `12`, where other engines read an octal code. Write `\x0A` for the character, or `\x001` for a null and a `1`.
- `\N{` is an error when no count follows, as in `\N{U+41}` or `\N{name}`, which mean a character by its number or name in Perl. Before, they were read as `\N` and then plain text. `\N{3}` is three characters, as before.
- The message for `\x` without two hex digits after it says where it stands. Before, it said "at end of pattern" also when it was not at the end.
- `[:cntrl:]`, `[:graph:]`, `[:print:]` and `[:ascii:]` are added to the POSIX names.
- `\b{wb}`, `\B{sb}` and the like are an error. In Perl and PCRE2 they are other kinds of word boundary. Before, they were read as `\b` and then the plain text `{wb}`. For that text write `\b\{wb}`.
- `(?xx)` is an error. In Perl and PCRE2 it also skips blanks inside `[...]`. Before, it was read as `(?x)`.
- A backreference to a group the pattern does not have, as in `(a)\2`, is an error. Before, it never matched, without a message. A group that opens later in the pattern is still allowed, as in `(?:\2|(a))(b)`.
- `[[.a.]]` and `[[=a=]]` are an error, and so are the empty `[[..]]` and `[[==]]`. Before, they were quietly read as something else. In a class that holds a `[`, such as `[[=>=]`, write it as `\[`.
- A hyphen straight after a set is an ordinary character, as in Perl: `[\d--/]` is a digit, a hyphen or a slash. Before, `--/` was read as a range, so it matched a dot too.
- A hyphen just before a POSIX name is an ordinary character, as in Perl: `[ -[:alpha:]]` is a blank, a hyphen or a letter. Before, it was read as a range.
- `[[:^upper:]]` and `[[:^lower:]]` without regard to case mean "not a letter". Before, they matched every character.
- A blank after a POSIX name, as in `[[:digit :]]`, is an error, as any other unknown name is. It is an error after a hyphen too: `[+-[:digit :]]` was read as a set of single characters.
- A pattern that ends with `(?` gives the message "Incomplete (? construct at end of pattern". Before, the message spoke of a `?` with nothing to repeat.
- The message about a group name used twice gives the place where the second group starts. Before, it gave the place where the name ends.

## Replacements

- `${` starts a group name only when a name and a closing brace follow. A name cannot hold a blank, `$`, `{`, `}` or `\`. Anything else stays as text: before, `${ $1 ${n}!` lost everything up to the closing brace.

## Speed

- A pattern that starts with something repeated without limit, such as `\w+\d`, `.*X`, `\s+$` or `a+\d`, is much faster on a long run of characters that does not match. Before, twice the text took four times as long. This also holds when the repeated part is captured or stands in a group, as in `(\w+)\d` or `(?<name>[a-z]+)\s*=`, when an optional part comes first, as in `\s*\w+\d`, and when the pattern has alternatives, as in `"[^"]*"|\w+=`.
- A pattern that starts with a repeated group, such as `(?:ab)+\d`, `(?:[a-z]+ )+\d` or `(?:\w+\.)+\d`, is much faster on a text that does not match.
- A pattern that starts with fixed text and has more fixed text further on, such as `a\d+b\d+c`, is much faster on a long text that holds the start many times and no whole match.
- A pattern that starts with `\b`, `\B`, `\K`, a lookbehind, a lookahead or a multi-line `^`, such as `\b[A-Z]\w+`, `(?<=\$)\d+` or `(?m)^#\w+`, is about two to three times faster on a long text. It is now tried only where the text has a character the match can begin with.
- A pattern that starts with a group inside a group, such as `((a|b)c)`, `((Mr|Mrs|Ms)\.?) (\w+)` or `(?:(?:Mon|Tues)day|Sunday)`, is tried only where the text has a character the match can begin with. It is much faster on a long text with few matches.
- A lookbehind without an upper limit, such as `(?<=\w+=)` or `(?<=name:\s*)`, is much faster on a long text. It looks back only where the characters before can end it, only as far as the characters can belong to it, and it tries only the places where it can start. When it begins with something that repeats, as `\w+` in `(?<=\w+==)` or `(?:ab)+` in `(?<=(?:ab)+=)`, only the least number of repetitions is looked for, because that is enough. On a word of 8,000 letters `(?<=\w+==)\d` stopped with a message about `maxMatchSteps`; it now takes no time that can be measured.
- A lookbehind that begins with `^` or `\A`, such as `(?<=^[^=]*)` or `(?m)(?<=^[^,]*,)`, is tried only from the start of the text, or with a multi-line `^` only from the start of a line. It is much faster on a long line.
- Patterns such as `(?:(?:\d{1,3}\.){3}\d{1,3};)+!` no longer become very slow when a long text makes them reach `maxRecursionDepth`.
- A group that is matched once, or an optional one, costs much less, with or without a capture. Everyday patterns such as `(\w+)=(\S+)`, `(\w+) (\w+)` or `(\d+)-(\d+)-(\d+)` take about half the time, or less.
- A class, `\d`, `\w`, `\s` and the like, or a dot, without a quantifier is matched about twice as fast, and so are several of them in a row, as in `\d\d\d\d-\d\d-\d\d`.
- A repeated character that is followed by a single character, such as `"[^"]*"`, `\w+@` or `.*?;`, is faster where it does not match, because the next character of the text is looked at first. This also holds when the repeated character is captured, when the next character is, or when optional characters stand between the two, as in `(\w+)=(\d+)`, `"([^"]*)":`, `\w+\s*=` or `([a-z]+)(\d+)`.
- A search that fails on a repeated group is about twice as fast when each repetition can match in one way only: `"(?:[^"\\]|\\.)*"` on a text with a quote that is never closed did the work twice.
- A repeated group that can match in more than one way, or that is lazy or has a count, is faster: `(\w+ )*?fox`, `(?:\w+\s+){5}fox`, `(?:(\w+)\s+){3}` and `((\w+),)*x\d` take a quarter to a half less time.
- A group that captures nothing round a single character, with the quantifier on the group, as in `(?:\w)+`, `(?:\d){4}` or `(?:.)+?`, is matched as `\w+`, `\d{4}` and `.+?` are: three to seven times faster on a long text. The same holds for `(?>\d+)`, which is matched as `\d++`.
- Brackets that only group, with no quantifier, no `|` and no capture, as in `(?:\w+)=\S+`, cost nothing: the pattern is matched as it would be without them. They use no recursion depth any more, so a very long pattern made of them no longer runs into `maxRecursionDepth`.
- A list of alternatives inside a group, as in `\w+(?:=x|\.y|:z)` or `\d(?:us|ms|ns)`, is tried about a third faster where none of them matches.
- A list of three or more words, such as `error|warning|fatal|info` or `\b(?:if|else|end|loop|while)\b`, is much faster when the list is long. At each place only the words that begin with the character found there are tried, so a long list takes little longer than a short one. Before, the time grew with the number of words. This holds when every alternative begins with a plain character, also under `(?i)`.
- `\b` and `\B` are tested faster. A pattern that asks for a word boundary at many places of a long text, such as `\b[a-z]\b` or `\b\w+\b\d`, takes about a third less time.
- A backreference that is tried very often, as in `(["']).*?\1`, `<(\w+)>.*?</\1>` or `(\w)\1` on a long text, is a little faster.
- A group that is repeated by a backreference up to the end of the text, as in `(\w+)\1$`, is much faster on a long text. Before, 6,000 characters could take 40 seconds.
- A repeated group that is followed by something the text does not have, such as `(?:\w+,)+;`, `(?:(?:a|b)+,)+;` or `(?:\w+,)*;`, is much faster on a long text. When everything after the end of one repetition has been tried and has failed, a later start that comes to the same end does not try it again. No place is left out as a start.
- A group that only chooses between single characters, as in `(?:a|b)+` or `(a|b|\d)`, is matched as the class `[ab]` or `[ab\d]` is.
- Brackets round the whole pattern, as in `(?:.+foo|\z)`, no longer make it slower than the same pattern without them.
- A pattern with the end of the text as one of its alternatives, as in `.{2,}foo$|\z`, is much faster on a very long line.
- A pattern that can only end at the end of the text, such as `(\w+)\s*$`, `\d{4}$`, `\s+\z` or `yes$|no$`, is not tried from the start of a long text any more, only as far back as a match can reach. On 256 KB such a search took up to a second and now takes no time that can be measured. This does not apply to `$` in multi-line mode, or to a pattern that can take every character, such as `\S+\s*$`.
- A pattern that starts with a lookbehind that ends with fixed text, such as `(?<=user=)\w+` or `(?<=\d\d cm)\w+`, searches for that text and tries only the place after it. With alternatives, as in `(?<=user=|name=)\w+`, it searches for what all of them end with.
- Fixed text is also searched for when it follows `\b`, `\B`, a multi-line `^`, `\K` or a lookaround, as in `\bERROR\b`, `(?m)^Subject: ` or `(?i)\bthe\b`: two to five times faster on ordinary text.
- A pattern that starts with fixed text and then something repeated without limit that could take that text too, such as `a\w+\d` or `ab\w*!`, is much faster on a long run of characters that does not match.
- When one place of a search reaches `maxRecursionDepth` in a repeated group and the search goes on, the places after it stay fast.
- A place where no match can start is not tried, so a limit that only such a place would have reached is not reached, and its message does not come.
- `matchAll()`, `split()` and `replace()` stay fast after one of their searches reached a limit, and a search that reaches one ends sooner.
- Long patterns compile much faster: a list of 5,000 alternatives takes about 0.1 second instead of 5.
- A pattern that holds very many `{` that open no quantifier and have no `}` near them compiles in a time that grows with its length, not with the square of it.
- An object that searches many large texts with different patterns uses less memory: a buffer of more than 64 KB is given back after use.

## Debugging

- `debugInfo()` also shows `lastError`, the three limit flags and the modes (`i`, `s`, `m`) of each token, and says when no pattern is compiled. Its file name may hold a whole path, such as `C:\logs\myregex`.
- `debugInfo()` says `group 1 has no name` for a group without a name. Before, it showed `group 1 name = ` with nothing after it.
- Debug version: in `replace()`, a trace line that was meant to show where the text is in memory wrote the whole text instead, once for every `$1` of every match. It now shows the address.
- Debug version: four trace lines of `tryMatch` were tagged `[Vitregex.tryMatch]`, with a small r. They are now tagged `[VitRegex.tryMatch]` like the others, so a filter on that tag shows them all.
- Debug version: new property `traceMaxChars`. Set it to show only that many characters of the text in the trace lines that show the whole text. It is 0, no limit, unless you set it.
- Debug version: it no longer opens a message box when it finds a token without characters, which should never happen. `lastError` and the trace say so.

## Documentation

- The advice on `maxRecursionDepth` is corrected: the default of 3500 is close to what the normal stack can hold, so a higher value such as 4096 needs a larger stack. To limit the time of a search, lower `maxMatchSteps` and `maxFlowSteps`.
- Several examples did less than they said, and are corrected: the phone number check on a fixed STRING (it needs `clip`), the dates with one-digit days and months, the CSV loop, the numbers with thousand separators, the times, and the IP addresses.
- The replace example with named groups had no start position, so it replaced nothing. It is corrected.
- New: always give the start position with a pattern in a string, use `clip` on a replacement in a STRING, where `split()` begins, and when to read the groups (before the text is changed).
- New: how to use VitRegex in an application of several DLLs. The lines for the export list are in the new file `VitRegex exports.txt`.
- The error message list is complete.
