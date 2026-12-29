# Changelog

The release notes Geoff Robinson wrote for each version, taken from section 14 of the VitRegex manual. Newest first.

## Version 1.22 -- 28th December 2026

This release has new functionality, optimisations and bug fixes.

```
VitRegex.clw                            12818 lines
VitRegex debug version with tracing.clw 13103 lines
```

3572 new tests were added - V1.22 runs 5,334 tests

New in patterns

Many patterns written for Perl, PCRE, .NET or Python now work as they are. The
manual has examples of each form (sections 3.5, 3.6 and 3.10 to 3.13).
- Recursion: a pattern can use itself, or one of its groups, again.
'\\((?:\[^()\]++\|(?R))\*+\\)' finds a pair of brackets with everything between
them, however deep other brackets are nested inside. '(?1)', '(?-1)' and
'(?+1)' call a group by number, '(?&name)', '(?P\>name)' and '\\g\<name\>' by
name.
- Conditions: '(?(1)yes\|no)' goes on with 'yes' when group 1 took part in the
match, and with 'no' when it did not. A condition can also be a group name,
'(?(\<name\>)...)', a lookahead or lookbehind, '(?(?=\\d)...)', or a test for
recursion, '(?(R)...)'.
- '(?(DEFINE)...)' holds groups that are only there to be called, so a long
pattern can be built from named parts.
- '\\p{L}', '\\p{Lu}', '\\p{Greek}' and the like: letters, capitals, digits,
punctuation, currency signs or one script, also above character 127.
'\\P{...}' is the opposite, and both work inside '\[...\]'. The code page is
that of Windows. Set the new property 'codePage' for a text in another one.
- '\\Q...\\E': everything between the two is plain text, so '\\Q(a+b)\*2\\E' needs
no other backslashes.
- '(?P\<name\>...)' and '(?'name'...)' are other ways to write a named group.
'(?P=name)', '\\k{name}' and '\\k'name'' refer to one.
- '\\g1', '\\g{1}', '\\g{name}' and '\\g{-1}' are backreferences. '\\g{-1}' is the
last group that was opened before it.
- '\\cA' to '\\cZ' are the control characters 1 to 26.

Things that went wrong in 1.21
- A possessive group with a minimum of 2 or more now works inside a
lookbehind. '(?\<=(?:a\|ab){2}+)c' could match, or fail to match, in the wrong
place.
- A possessive group with a minimum of 2 or more, as in '^(?:a\|ab\|c){2,}+$',
works on a long text again. In 1.21 it could miss the match when the group
repeated more than about a thousand times. A simpler one such as
'^(?:a\|b){2,}+$' found its match, but with a message that a limit was
reached; the message is gone.
- A negative lookahead or lookbehind that repeats a group with a '\|' in it, as
in '^(?!"(?:\[^"\\\\\]\|\\\\.)\*"$)', works on a long text again when no two of the
alternatives can start with the same character. In 1.21 the search was given
up, with a message.
- 'matchAll()', 'split()' and 'replace()' keep the message in 'lastError' when
one of their searches reached a limit. In 1.21 a later search in the same
call could remove it, so nothing said that a match may have been missed.
- A group that '{0}' removed no longer counts as a second group with the same
name: '(?\<n\>a){0}(?\<n\>b)' and '(?\<n\>a)(?\<n\>b){0}' compile.
- '${0000000001}' in a replacement is group 1. A number with many leading
zeros inserted nothing.

Searching
- When a search reaches 'maxRecursionDepth' it now stops at once and falls
back in the right place. Before, a group later in the pattern, or a counted
group inside a repeated one, could hide the limit. The result was a wrong
match or a missed one, with no message: '^(?:\[a-z\]\|(?:\\d\\d){2})+$' did not
match 1,175 letters.
- '(?\<=\\R)' and '(?\<!\\R)' treat a CR LF as one line end. Before, '(?\<=\\R)'
matched between the two, so a replace could put text inside a line end.
- 'matchAll()' looks for a group name first, and then for a group number, as
'getNamedGroup()' does. A name that starts with a digit, such as '2a', was
taken as the number 2.
- A list with thousands of alternatives, as in '^(?:word1\|word2\|...)$', finds
all its words. Before, each alternative used one level of
'maxRecursionDepth', so words after about the 3,490th were missed, with a
message.
- Very large counts, as in '(?:\[ab\]{65536}){65535}', no longer go wrong when
the longest or shortest possible match is worked out.
- A counted group inside a group with an exact count, as in
'^(?:(?:\\d\\d,){4}\\n){250}$', no longer becomes very slow and then misses the
match when a long text makes it reach 'maxRecursionDepth'.
- A repeated group no longer uses 'maxRecursionDepth' for its repetitions when
each of them can match in one way only. This covers '(?:\\w+,)+',
'(?:\[^\\n\]\*\\n)+' and '(?:(\\d)\|(\[a-z\]))+', for example. A list of thousands of
fields or lines is matched without a message about the limit, also inside a
negative lookahead or lookbehind. The same holds when each repetition ends
with something that repeats and neither the next repetition nor what follows
can begin with one of its characters, as in '^(?:\\w+\\s+)+end' or
'^(?:"\[^"\]\*" \*)+$'.
- A search with no pattern compiled says so in 'lastError'. Before, it found
nothing and 'lastError' was empty. After a compile that failed, the message
of that compile stays, because it says what is wrong with the pattern.
- 'matchAll()' reads a group number as 'replace()' does: leading zeros do not
count, so '0000000001' is group 1 and '00' is the whole match. When the
pattern has no group with the name or number asked for, 'lastError' says so.
Before, a wrong name looked the same as "nothing found".
- '${2}' where a group has the NAME '2' and took no part in the match inserts
nothing, and 'matchAll()' agrees. Before, 'replace()' then inserted group
number 2.
- 'split()' of a plain text such as a comma, and any search that is refused,
no longer keep the groups of the search before.
- 'replace()' keeps the encoding settings of the StringTheory it changes.
Before, they went back to the defaults.
- 'recursionExceeded', 'flowStepsExceeded' and the groups always speak of the
last search, also when that search was refused because its start was 0. The
message about a start of 0, or about a limit, goes away with the next
search, whichever method makes it. Compiling another pattern clears the two
flags as well.
- 'getGroupIndex('')' returns 0. Before, it returned the first group without a
name.
- A lookahead or lookbehind that holds a repeated group and no capturing
group, as in 'a(?=(?:\\w+,)+)x', no longer takes more memory at every place
of the text where it is tried. Before, the memory grew with the square of
the length of the text, so one search of a long text could use up the memory
of the program; the answers were right.
- A reference to a StringTheory that has no object (it is NULL, because 'NEW'
was forgotten, for example) no longer ends the program when it is given as
the text or as the pattern. Nothing is found, and 'lastError' says that the
StringTheory is NULL.
- A repeated group round something that repeats itself, such as '(.\*)+\\d',
'(\\w+)+\\d' or '(a+)+\[bc\]', no longer runs into 'maxFlowSteps' on a short
text. Before, '(.\*)+\\d' found nothing in the 20 characters 'aa---1
AAAAAAaaaaaa', and 'lastError' said that a match may have been missed; now
it finds 'aa---1'. A way of matching that has failed at a place is not tried
there again. This does not hold for a pattern with a backreference, a call
or a condition, nor inside a lookahead, a lookbehind, or an atomic or
possessive group.
- 'matchAll()', 'split()' and 'replace()' take a CR LF as one line end when
they step over an empty match. Before, a pattern that can match nothing,
such as '.\*' or 'x\*', was matched once more between the CR and the LF, so
'replace()' of '.\*' by '\<$0\>' wrote '\<\>' inside the line end. A match that
takes text is still found there.
- New property 'maxSearchTime': the longest time one call may take, in
hundredths of a second. It is 0, no limit, unless you set it. When the time
is up the search stops, 'searchTimedOut' and 'recursionExceeded' are set,
and 'lastError' says so. It is meant for patterns or texts that come from
outside. The searches of one 'matchAll()', 'split()' or 'replace()' count
together.
- A repeated group inside a repeated group, as in '(?:(a\|b)+,)+;', no longer
leaves the warning "a match may have been missed" on a long text when
nothing can have been missed. The warning still comes when it could.
- The message for a start position below 1 says so. Before, it spoke of a
"zero start position" for a negative one too.
- 'getGroup()', 'getNamedGroup()' and 'debugInfo()' no longer end the program
when the memory of the text that was searched, a long one, has been released
since. They give nothing, and 'lastError' says why. After a plain 'free()'
the StringTheory object keeps its memory, so the old characters may still be
given. Read the groups before you free or change the text.
- 'match()' with a text and a pattern in strings has no default for the start
position any more. It could never be used: Clarion took a call without a
start for another form of 'match()'. No call needs to be changed.

Reading the pattern
- New: '(?i:...)' sets a mode for one group only, as in Perl, PCRE and .NET.
'(?i:error) \\d+' finds 'Error 12', and the rest of the pattern keeps its own
modes. 'm', 's' and 'x' work in the same way, several letters may stand
together, and a '-' turns modes off: '(?i-s:...)', '(?-i:...)'. The group
captures nothing. Before, this was an error.
- More than 1000 brackets inside each other are an error. Before, many
thousands of them could end the program.
- '\\k\<name\>' works when several groups share the name: it means the one that
took part in the match. Before, it always meant the first of them, so
'(?:(?\<q\>")\|(?\<q\>'))\\w+\\k\<q\>' left the closing quote out of ''abc''.
- A comment between a character and its quantifier no longer changes what is
repeated. In 'ab(?#note)\*' the '\*' repeats the 'b'. Before, it repeated
'ab'.
- A blank or a comment may stand between a quantifier and its '+' or '?':
'(?x) a + +' is 'a++', and 'a+(?#note)?' is 'a+?'. Before, this was an
error.
- 'a{0}{2}' is an error, as 'a{2}{3}' is. Before, the '{2}' was read as plain
text.
- '\\0' followed by a digit is an error. Before, '\\012' quietly meant a null
and then '12', where other engines read an octal code. Write '\\x0A' for the
character, or '\\x001' for a null and a '1'.
- '\\N{' is an error when no count follows, as in '\\N{U+41}' or '\\N{name}',
which mean a character by its number or name in Perl. Before, they were read
as '\\N' and then plain text. '\\N{3}' is three characters, as before.
- The message for '\\x' without two hex digits after it says where it stands.
Before, it said "at end of pattern" also when it was not at the end.
- '\[:cntrl:\]', '\[:graph:\]', '\[:print:\]' and '\[:ascii:\]' are added to the POSIX
names.
- '\\b{wb}', '\\B{sb}' and the like are an error. In Perl and PCRE2 they are
other kinds of word boundary. Before, they were read as '\\b' and then the
plain text '{wb}'. For that text write '\\b\\{wb}'.
- '(?xx)' is an error. In Perl and PCRE2 it also skips blanks inside '\[...\]'.
Before, it was read as '(?x)'.
- A backreference to a group the pattern does not have, as in '(a)\\2', is an
error. Before, it never matched, without a message. A group that opens later
in the pattern is still allowed, as in '(?:\\2\|(a))(b)'.
- '\[\[.a.\]\]' and '\[\[=a=\]\]' are an error, and so are the empty '\[\[..\]\]' and
'\[\[==\]\]'. Before, they were quietly read as something else. In a class that
holds a '\[', such as '\[\[=\>=\]', write it as '\\\['.
- A hyphen straight after a set is an ordinary character, as in Perl:
'\[\\d--/\]' is a digit, a hyphen or a slash. Before, '--/' was read as a
range, so it matched a dot too.
- A hyphen just before a POSIX name is an ordinary character, as in Perl: '\[
-\[:alpha:\]\]' is a blank, a hyphen or a letter. Before, it was read as a
range.
- '\[\[:^upper:\]\]' and '\[\[:^lower:\]\]' without regard to case mean "not a
letter". Before, they matched every character.
- A blank after a POSIX name, as in '\[\[:digit :\]\]', is an error, as any other
unknown name is. It is an error after a hyphen too: '\[+-\[:digit :\]\]' was
read as a set of single characters.
- A pattern that ends with '(?' gives the message "Incomplete (? construct at
end of pattern". Before, the message spoke of a '?' with nothing to repeat.
- The message about a group name used twice gives the place where the second
group starts. Before, it gave the place where the name ends.

Replacements
- '${' starts a group name only when a name and a closing brace follow. A name
cannot hold a blank, '$', '{', '}' or '\\'. Anything else stays as text:
before, `'${ $1 ${n}!'` lost everything up to the closing brace.

Speed
- A pattern that starts with something repeated without limit, such as
'\\w+\\d', '.\*X', '\\s+$' or 'a+\\d', is much faster on a long run of characters
that does not match. Before, twice the text took four times as long. This
also holds when the repeated part is captured or stands in a group, as in
'(\\w+)\\d' or '(?\<name\>\[a-z\]+)\\s\*=', when an optional part comes first, as in
'\\s\*\\w+\\d', and when the pattern has alternatives, as in '"\[^"\]\*"\|\\w+='.
- A pattern that starts with a repeated group, such as '(?:ab)+\\d', '(?:\[a-z\]+
)+\\d' or '(?:\\w+\\.)+\\d', is much faster on a text that does not match.
- A pattern that starts with fixed text and has more fixed text further on,
such as 'a\\d+b\\d+c', is much faster on a long text that holds the start many
times and no whole match.
- A pattern that starts with '\\b', '\\B', '\\K', a lookbehind, a lookahead or a
multi-line '^', such as '\\b\[A-Z\]\\w+', '(?\<=\\$)\\d+' or '(?m)^#\\w+', is about
two to three times faster on a long text. It is now tried only where the
text has a character the match can begin with.
- A pattern that starts with a group inside a group, such as '((a\|b)c)',
'((Mr\|Mrs\|Ms)\\.?) (\\w+)' or '(?:(?:Mon\|Tues)day\|Sunday)', is tried only
where the text has a character the match can begin with. It is much faster
on a long text with few matches.
- A lookbehind without an upper limit, such as '(?\<=\\w+=)' or '(?\<=name:\\s\*)',
is much faster on a long text. It looks back only where the characters
before can end it, only as far as the characters can belong to it, and it
tries only the places where it can start. When it begins with something that
repeats, as '\\w+' in '(?\<=\\w+==)' or '(?:ab)+' in '(?\<=(?:ab)+=)', only the
least number of repetitions is looked for, because that is enough. On a word
of 8,000 letters '(?\<=\\w+==)\\d' stopped with a message about
'maxMatchSteps'; it now takes no time that can be measured.
- A lookbehind that begins with '^' or '\\A', such as '(?\<=^\[^=\]\*)' or
'(?m)(?\<=^\[^,\]\*,)', is tried only from the start of the text, or with a
multi-line '^' only from the start of a line. It is much faster on a long
line.
- Patterns such as '(?:(?:\\d{1,3}\\.){3}\\d{1,3};)+!' no longer become very slow
when a long text makes them reach 'maxRecursionDepth'.
- A group that is matched once, or an optional one, costs much less, with or
without a capture. Everyday patterns such as '(\\w+)=(\\S+)', '(\\w+) (\\w+)' or
'(\\d+)-(\\d+)-(\\d+)' take about half the time, or less.
- A class, '\\d', '\\w', '\\s' and the like, or a dot, without a quantifier is
matched about twice as fast, and so are several of them in a row, as in
'\\d\\d\\d\\d-\\d\\d-\\d\\d'.
- A repeated character that is followed by a single character, such as
'"\[^"\]\*"', '\\w+@' or '.\*?;', is faster where it does not match, because the
next character of the text is looked at first. This also holds when the
repeated character is captured, when the next character is, or when optional
characters stand between the two, as in '(\\w+)=(\\d+)', '"(\[^"\]\*)":',
'\\w+\\s\*=' or '(\[a-z\]+)(\\d+)'.
- A search that fails on a repeated group is about twice as fast when each
repetition can match in one way only: '"(?:\[^"\\\\\]\|\\\\.)\*"' on a text with a
quote that is never closed did the work twice.
- A repeated group that can match in more than one way, or that is lazy or has
a count, is faster: '(\\w+ )\*?fox', '(?:\\w+\\s+){5}fox', '(?:(\\w+)\\s+){3}' and
'((\\w+),)\*x\\d' take a quarter to a half less time.
- A group that captures nothing round a single character, with the quantifier
on the group, as in '(?:\\w)+', '(?:\\d){4}' or '(?:.)+?', is matched as
'\\w+', '\\d{4}' and '.+?' are: three to seven times faster on a long text.
The same holds for '(?\>\\d+)', which is matched as '\\d++'.
- Brackets that only group, with no quantifier, no '\|' and no capture, as in
'(?:\\w+)=\\S+', cost nothing: the pattern is matched as it would be without
them. They use no recursion depth any more, so a very long pattern made of
them no longer runs into 'maxRecursionDepth'.
- A list of alternatives inside a group, as in '\\w+(?:=x\|\\.y\|:z)' or
'\\d(?:us\|ms\|ns)', is tried about a third faster where none of them matches.
- A list of three or more words, such as 'error\|warning\|fatal\|info' or
'\\b(?:if\|else\|end\|loop\|while)\\b', is much faster when the list is long. At
each place only the words that begin with the character found there are
tried, so a long list takes little longer than a short one. Before, the time
grew with the number of words. This holds when every alternative begins with
a plain character, also under '(?i)'.
- '\\b' and '\\B' are tested faster. A pattern that asks for a word boundary at
many places of a long text, such as '\\b\[a-z\]\\b' or '\\b\\w+\\b\\d', takes about
a third less time.
- A backreference that is tried very often, as in '(\["'\]).\*?\\1',
'\<(\\w+)\>.\*?\</\\1\>' or '(\\w)\\1' on a long text, is a little faster.
- A group that is repeated by a backreference up to the end of the text, as in
'(\\w+)\\1$', is much faster on a long text. Before, 6,000 characters could
take 40 seconds.
- A repeated group that is followed by something the text does not have, such
as '(?:\\w+,)+;', '(?:(?:a\|b)+,)+;' or '(?:\\w+,)\*;', is much faster on a long
text. When everything after the end of one repetition has been tried and has
failed, a later start that comes to the same end does not try it again. No
place is left out as a start.
- A group that only chooses between single characters, as in '(?:a\|b)+' or
'(a\|b\|\\d)', is matched as the class '\[ab\]' or '\[ab\\d\]' is.
- Brackets round the whole pattern, as in '(?:.+foo\|\\z)', no longer make it
slower than the same pattern without them.
- A pattern with the end of the text as one of its alternatives, as in
'.{2,}foo$\|\\z', is much faster on a very long line.
- A pattern that can only end at the end of the text, such as '(\\w+)\\s\*$',
'\\d{4}$', '\\s+\\z' or 'yes$\|no$', is not tried from the start of a long text
any more, only as far back as a match can reach. On 256 KB such a search
took up to a second and now takes no time that can be measured. This does
not apply to '$' in multi-line mode, or to a pattern that can take every
character, such as '\\S+\\s\*$'.
- A pattern that starts with a lookbehind that ends with fixed text, such as
'(?\<=user=)\\w+' or '(?\<=\\d\\d cm)\\w+', searches for that text and tries only
the place after it. With alternatives, as in '(?\<=user=\|name=)\\w+', it
searches for what all of them end with.
- Fixed text is also searched for when it follows '\\b', '\\B', a multi-line
'^', '\\K' or a lookaround, as in '\\bERROR\\b', '(?m)^Subject: ' or
'(?i)\\bthe\\b': two to five times faster on ordinary text.
- A pattern that starts with fixed text and then something repeated without
limit that could take that text too, such as 'a\\w+\\d' or 'ab\\w\*!', is much
faster on a long run of characters that does not match.
- When one place of a search reaches 'maxRecursionDepth' in a repeated group
and the search goes on, the places after it stay fast.
- A place where no match can start is not tried, so a limit that only such a
place would have reached is not reached, and its message does not come.
- 'matchAll()', 'split()' and 'replace()' stay fast after one of their
searches reached a limit, and a search that reaches one ends sooner.
- Long patterns compile much faster: a list of 5,000 alternatives takes about
0.1 second instead of 5.
- A pattern that holds very many '{' that open no quantifier and have no '}'
near them compiles in a time that grows with its length, not with the square
of it.
- An object that searches many large texts with different patterns uses less
memory: a buffer of more than 64 KB is given back after use.

Debugging
- 'debugInfo()' also shows 'lastError', the three limit flags and the modes
('i', 's', 'm') of each token, and says when no pattern is compiled. Its
file name may hold a whole path, such as 'C:\\logs\\myregex'.
- 'debugInfo()' says 'group 1 has no name' for a group without a name. Before,
it showed 'group 1 name = ' with nothing after it.
- Debug version: in 'replace()', a trace line that was meant to show where the
text is in memory wrote the whole text instead, once for every '$1' of every
match. It now shows the address.
- Debug version: four trace lines of 'tryMatch' were tagged
'\[Vitregex.tryMatch\]', with a small r. They are now tagged
'\[VitRegex.tryMatch\]' like the others, so a filter on that tag shows them
all.
- Debug version: new property 'traceMaxChars'. Set it to show only that many
characters of the text in the trace lines that show the whole text. It is 0,
no limit, unless you set it.
- Debug version: it no longer opens a message box when it finds a token
without characters, which should never happen. 'lastError' and the trace say
so.

Documentation
- The advice on 'maxRecursionDepth' is corrected: the default of 3500 is close
to what the normal stack can hold, so a higher value such as 4096 needs a
larger stack. To limit the time of a search, lower 'maxMatchSteps' and
'maxFlowSteps'.
- Several examples did less than they said, and are corrected: the phone
number check on a fixed STRING (it needs 'clip'), the dates with one-digit
days and months, the CSV loop, the numbers with thousand separators, the
times, and the IP addresses.
- The replace example with named groups had no start position, so it replaced
nothing. It is corrected.
- New: always give the start position with a pattern in a string, use 'clip'
on a replacement in a STRING, where 'split()' begins, and when to read the
groups (before the text is changed).
- New: how to use VitRegex in an application of several DLLs. The lines for
the export list are in the new file 'VitRegex exports.txt'.
- The error message list is complete.

## Version 1.21 -- 21st December 2026

This is a bugfix release.

```
VitRegex.clw                            8858 lines
VitRegex debug version with tracing.clw 9145 lines
```

124 new tests were added - V1.21 runs 1,761 tests

Thanks to Mark Sarson, whose careful reviews of 1.20 and of this release found
most of what it fixes, with a test for each.

Searching and replacing
- A VitRegex object made with 'NEW' now works. It started with
'maxRecursionDepth' and 'maxFlowSteps' at 0 (an object made with 'NEW' does
not get the starting values of the class data), so almost no pattern could
match: 'b.' did not find 'abc'. A local or global object was not affected.
- A pattern whose first alternative starts with something that may repeat or
be left out, as in '\\s\*foo\|(?\>bar)' or 'x?y\|(b)++c', no longer goes wrong
when that alternative fails: an atomic or possessive group in a later
alternative could end the match in the wrong place, lose its captures or
miss the match, and could read outside its list of positions.
- A possessive quantifier on a group with a minimum of 2 or more, as in
'(?:a\|ab){2}+c', works as the atomic group around the greedy one,
'(?\>(?:a\|ab){2})c', as in PCRE: the repetitions may backtrack into each
other until the count is met. Before, each repetition kept the first way it
matched, so '(?:a\|ab){2}+c' did not find 'abac'.
- When a repeated group reaches 'maxRecursionDepth' and is matched one
repetition at a time, 'lastError' now says so: the match found may not be
the first one, or a match may have been missed. Before, nothing said so, and
'(?:a\|ab)+$' on 2,000 times 'ab' silently reported a match starting at 1669.
Such a message is cleared when the next search starts. A group whose
repetitions match one way only, as '(?:ab)', gives the same answer that way,
so it gives no message.
- A search without regard to case now works in a program that declares a
VitRegex object as a global. Such an object can be made before VitRegex's
own data is set up, and the case tables were then left blank: every search
with '(?i)', in every VitRegex object of the program, could miss a match or
give a wrong one. '(?i)a+b' did not find 'AAB', and '(?i)cat\|dog\|fish' found
"The Dog barked" at position 1.
- A pattern with a '\|' at the top level no longer misses a match when a '.'
follows something that may be left out. '\\s\*.\|x' and '\\n?.\|x' on a line feed
followed by 'y' found the match one place too late, and '(\\n\|.)\|y' on a line
feed found none.
- A pattern with a '\|' at the top level no longer misses a match when the
alternative before the '\|' holds ten or more runs of plain text:
'a1.b2.c3.d4.e5.f6.g7.h8.i9.j0.\|k' now finds 'k'.
- A negative lookahead or lookbehind no longer gives a wrong match when what
is inside it reaches 'maxRecursionDepth' or 'maxFlowSteps'. A repeated group
that reaches one of these limits is matched one repetition at a time, and
that can miss a match. Inside '(?!...)' or '(?\<!...)' a missed match becomes
a wrong one, so the search now gives no match there, and 'recursionExceeded'
and 'lastError' say why. This is only when the limit is reached by what is
inside the lookaround (a limit passed earlier in the search does not change
it), and only when a repetition of the group that met it could match in more
than one way, as '(?:a\|ab)' can: a group such as '(?:ab)' matches one way
only, and matching it one repetition at a time gives the same answer. 1.20
did this only when the limit was not handled by matching one repetition at a
time, as in '^(?!(?:a\|ab)+c)' on a long text.
- '$' and '\\Z' no longer match between the CR and the LF of a CR LF that ends
the text. '$' on 'a' CR LF now matches twice, before the CR and at the end,
as multiline '$' already did.
- 'matchAll()' asked for a group by a name that several groups share now gives
the group of that name that took part in each match. Before, it always gave
the first group of that name, so '(?\<v\>\\d+)\|(?\<v\>\[A-Z\]+)' on '12 AB' gave
'12' and an empty line.
- After 'match()' is refused because the start is 0, 'getGroup()' gives
nothing. Before, it could read the groups of the previous match out of text
that had already been replaced or freed.
- 'split()' after a pattern that failed to compile returns 0, as 'matchAll()'
and 'replace()' do. Before, it returned 1 and the whole text.
- A backreference inside a lookbehind to a group that a lookahead before it
captured, as in 'a(?=(b))(?\<=\\1)b', compares the captured text. Before, it
was taken as a group that took no part, and matched empty.
- A pattern that holds nothing to match, such as '(?i)' or 'a{0}' alone,
matches the empty text, as in PCRE. Before, it never matched.
- A loop of 'findPos()' or 'matchPositions()' calls over one text with a
pattern without regard to case is much faster on a long text: each call
lowered the whole text again. 8,192 matches in 229 KB took 8 seconds.
- A group repeated very many times, when it is matched one repetition at a
time, no longer slows down with the square of the count: its list of
positions now at least doubles when it grows.
- Multiline '^' no longer matches after a line end that ends the text, as in
PCRE and Perl: '(?m)^$' on 'a' LF finds nothing, and 'matchAll' of '(?m)^'
on two lines that each end with a line end gives 2, not 3.

Captures
- A possessive optional group that takes no part in a later repetition keeps
what it captured in an earlier one: '(?:(a)?+b)+' on 'abb' gives group 1
'a', as '(?:(a)?b)+' already did.
- In a possessive repeated group, a backreference to the group itself sees
what the group captured in the repetition before: '(b\|\\1)++' on 'b' gives
group 1 'b', and '(\\1 ){3}+' does not match three spaces, as in PCRE.

Replacements
- '${0}' is the whole match, as '$0' is.
- A group number too large for any group, such as '$4294967297' or
'${4294967297}', inserts nothing. Before, a number that large wrapped round
and could insert the whole match or another group. '${...}' holding anything
but digits, as '${1.5}', is a name, not a group number.
- 'getNamedGroup()' takes a name of digits only as a group number, as before,
but no longer '1.5', '+1' or a number too large for any group.
- 'getNamedGroup('')' returns nothing. Before, it returned the first group
without a name.

Reading the pattern
- A named group removed by '{0}' keeps its name, so '(?\<n\>a){0}\\k\<n\>'
compiles, as '(a){0}\\1' does. Before, it was refused.
- '\\N' is any character but a line break, as in PCRE: a '.' that never matches
CR or LF, even in '(?s)' mode.
- '\\H' and '\\V' outside a class are the negated sets, as they already were
inside a class: '\\H' is any character but a space, a tab or a no-break
space, and '\\V' is any character but LF, VT, FF or CR. Before, they were the
letters H and V.
- '(?i-s)' turns some modes on and others off in one group, as in PCRE, .NET
and JavaScript.
- A count with leading zeros is read by its value: 'a{0000001}' is 'a{1}'.
Before, it was refused as too large.
- In extended mode '(?x)', a vertical tab and a form feed are skipped too, as
a space, a tab, CR and LF are.
- A pattern now compiles much faster when it repeats text many times before
'$'. 'a{999999}$' took minutes.

Now refused at compile time

These compiled before, into a pattern that could never match, or into a
different pattern:
- an escaped letter or digit that VitRegex does not know, such as '\\p{L}',
'\\Q...\\E', '\\g' or '\\c'. Before, the letter was taken as plain text, and
only 'lastError' held a warning. The same inside a class: '\[\\p{L}\]' was
quietly the characters 'p', '{', 'L' and '}'.
- '\\k' not followed by '\<name\>'. Before, it was the letter 'k'.
- an invalid '\\x' escape at the end of a range in a class, as in '\[\\t-\\xZZ\]'.
Before, it was accepted and the rest of the class was dropped.
- a quantifier straight after a mode change, as in 'a(?i)+'. Before, it
repeated the 'a'. A counted quantifier there, as in 'a(?i){2}', is plain
text, as it is after an opening bracket.
- a second '-' in a mode group, as in '(?i-s-m)'.

New
- Property 'maxMatchSteps' (default 10,000,000, as PCRE's 'match\_limit'): how
many steps a search may take at one place of the text. Past it the search
stops with no match, 'recursionExceeded' is set and 'lastError' says why.
'maxFlowSteps' bounds the backtracking into repeated groups; this bounds
everything else, such as '(?:a\|a){30}b', which ran for hours, or
'a\*a\*a\*a\*a\*a\*a\*a\*c' on a long line.

Code
- VitRegex compiles with Clarion 12. Two messages held '{0}' in a string
literal, which Clarion 12 refuses (and Clarion 10 and 11 dropped from the
message).

A change to check in your own code
- Multiline '^' no longer matches after a line end that ends the text (see
above). A loop over the lines of a text that ends with a line end now stops
at the last line, and no longer finds an empty one after it.
- An escaped letter or digit that VitRegex does not know is now a compile
error, inside a class too. It used to be taken as the character, with a
warning in 'lastError' (or, in a class, without one). If a pattern of yours
has one, write the character without the '\\'.

## Version 1.20 -- 20th December 2026

This is a bugfix release with stricter checking of patterns.

```
VitRegex.clw                            8452 lines
VitRegex debug version with tracing.clw 8739 lines
```

200 new tests were added - V1.20 runs 1,637 tests

Searching and replacing
- A match that has to hold many positions at once no longer goes wrong.
'.\*\\R+' on a line of 128 characters or more, or 'c{200}(?:ab)++' on 200
c's and 'ab', gave the wrong end of the match. The list of positions now
grows in one step to the size it needs.
- 'maxFlowSteps' is counted at each place in the text, not over the whole
search. Before, a long text could use up the limit early and miss a later
match: '(a\|ab)+c' did not find the 'abc' after 50,000 times 'ab '. Once
one place passes the limit, the rest of that search matches repeated
groups as in 1.18, as before.
- A search no longer reports a match it reached while the recursion limit
stood. When the body of a negative lookahead or lookbehind reached
'maxRecursionDepth' it was taken as not matching, so a search could
return a match that is not one. Now the search gives no match, and
'recursionExceeded' and 'lastError' say why.
- A group with an exact count, as '(?:ab){2000}', is matched one repetition
at a time when it reaches 'maxRecursionDepth', as '\*', '+' and '{n,m}'
already were. Before, it gave no match.
- The case tables that every VitRegex object shares were filled by the
first object made, so two threads making their first objects at the same
moment could both fill them. They are now filled once when the program
starts, before any thread can make a VitRegex object.
- In a code page where Windows lowers two letters of one case set to
different letters, a literal without regard to case, a class holding it
and the first-character shortcut could disagree on what matches. They now
use one case key for every character of a set. In Windows-1252 nothing
changes.
- 'matchAll()' asked for a group, and 'split()', no longer go one place too
far after a match that ends with '\\K': '(f)oo\\K' on 'foofoo' gives group
1 twice, and 'split()' of 'ooo' at 'o\\K' gives 'o', 'o', 'o' and an empty
part.
- 'matchAll()', 'split()' and 'replace()' no longer take one empty match
twice after a '\\K': 'o?\\K' on 'xo' gives two matches, and 'replace()'
with '-' gives '-xo-'.

Patterns that did not match and now do
- A quantifier on a backreference repeats the captured text: '(a)\\1\*b'
matches 'ab', and '(a)\\1{2}b' matches 'aaab'. The lazy and possessive
forms work too. Before, the quantifier was ignored.
- A lookbehind that holds a backreference, as in '(ab)(?\<=\\1)c', matches.
- '(?:a\|ab){2}(?:x)\*c' matches 'aabc': a counted group followed by a
repeated group keeps count of its repetitions.
- An empty alternative goes on to the next alternative when the rest of the
pattern fails: '(\|a)b' and 'x(?:\|y)z'.
- A pattern that starts with a group in which nothing takes a character, as
'()b' or '(\\b)a', finds its match.

Patterns that matched the wrong text
- 'a\|{0}b' and '({3}a)': a counted quantifier straight after an opening
bracket or a '\|' is plain text. Before, it removed the bracket or the '\|'
and the pattern ran as a different one.
- Inside a lookbehind, '\\b', '\\B', '$', '\\z' and '\\Z' look at the character
that really follows. Before, they took the end of the lookbehind for the
end of the text, so '(?\<=foo\\b)bar' matched 'foobar'.
- A group inside a lookahead or lookbehind keeps nothing when the
lookaround is refused or what follows it fails: '(?=(a))ab\|c' on 'ac'
gives the match 'c' with group 1 empty.
- A '\\K' inside an atomic group, or inside a group matched one repetition
at a time, no longer moves the start of the match when that repetition is
given up: '(?\>a\\K)?ab' on 'ab' finds 'ab'.
- A group inside an atomic group, or inside a possessive or repeated group,
no longer keeps the text of a repetition that was given up: '(?\>(a\|b))\*b'
on 'ab' gives group 1 'a', and '(?:(?\>(a))x\|ab)' on 'ab' gives group 1
empty.
- An optional group reached again in a repetition keeps what it captured
when that last repetition is given up: '(?:(\\d+)?,)+' on '1,2,x' gives
group 1 '2'.

Reading the pattern
- A class range may start with an escape and end with an escaped character:
'\[\\x20-\\/\]' and '\[\\t-\\\\\]' are ranges. '\\b' and '\\0' can end such a range
too. Before, these were read as three single characters.
- An escaped character in a class is that character, as in PCRE: '\[\\\\/\]'
matches '\\' and '/'. Before, an escaped backslash that was not the last
character in the class took the character after it as an escape of its
own.
- '\[\[:^digit:\]\]' is any character but a digit: a '^' after the colon
negates a POSIX name, as in PCRE and Perl.
- '\\k\<name\>' may name a group that opens later in the pattern, as in PCRE2
and .NET: '(?:\\k\<n\>b\|(?\<n\>a))+' matches 'aab'. It was a compile error.
- In a class, '\\H' and '\\V' are the negated sets, as '\\D', '\\W' and '\\S'
are: '\[\\H\]' matches any character but a space, a tab or a no-break space.
Before, they were the letters H and V.
- A blank between two digits in braces is plain text, as in PCRE2: 'a{1 2}'
matches the text 'a{1 2}'. Before, it was read as a quantifier. Blanks
next to a brace or the comma are still allowed: 'a{1, 2}'.

Now refused at compile time

These compiled before, into a pattern that could never match or into a
different pattern, without a message:
- a quantifier on a position ('^ $ \\b \\B \\A \\z \\Z \\G \\K'), as in '\\b+'
- a comment '(?#' with no closing ')'
- '\\k\<name' with no closing '\>', and '\\k\<\>' with no name
- one name given to two groups, unless the two are in different
alternatives: '(?\<n\>a\|b)(?\<n\>c)' was accepted whenever a '\|' stood
anywhere before the second group
- a .NET balancing group, '(?\<name-other\>...)' or '(?\<-other\>...)', which
was compiled as an ordinary group called 'name-other'
- a POSIX name that holds anything but letters, as in '\[\[:al1:\]\]'
- a quantifier straight after a quantifier, as in 'a\*\*', 'a{2}\*' or
'a{2}{3}' (the second replaced the first)
- a quantifier on a lookahead or lookbehind, as in '(?=a)?' or '(?\<=a){2}',
and '{0}' on one (see below)
- '\\R', '\\N', '\\B', '\\A', '\\Z', '\\z', '\\K' and '\\G' inside a class, which
have no meaning there
- a group name that holds anything but letters, digits and '\_' (see below)

New
- Property 'flowStepsExceeded': TRUE after a search that passed
'maxFlowSteps' at one place, so a caller can tell that a match may have
been missed ('lastError' says so too). After 'matchAll', 'split' and
'replace', this flag and 'recursionExceeded' tell what any of their
searches met, not only the last.

Code
- The source has been tidied by VitTransform's default rules: a search for
one character uses 'findByte', a test of one character against several
values is a 'CASE', locals that are always set before they are read are
'AUTO', and the comments line up. No method does anything different, and
the recursion depth the stack allows is the same.
- About 80 lines that could never run are removed: an extra-repetitions
phase in the closing bracket for '{n,}' and '{n,m}', which another part
of the matcher handles. A stray label that did nothing is removed too.

A change to check in your own code
- A group name may hold only letters, digits and '\_', as in PCRE, .NET and
JavaScript. A name such as '(?\<a.b\>x)' or '(?\<my name\>x)', and a
'\\k\<name\>' backreference with such a name, is now a compile error. Rename
the group, for example to '(?\<a\_b\>x)'.
- In a class, '\[\\\\n\]' now means a backslash or an 'n'; it was a line feed.
'\[\\\\/\]' now also matches a backslash.
- A group that takes no part in a later repetition keeps what it captured
in an earlier one, as in PCRE2: '(?:(a)?b)+' on 'abb' gives group 1 'a'.
1.19 gave nothing.
- A quantifier on a lookahead or lookbehind is a compile error. It used to
be ignored: '(?=a)?b' did not match 'b', because the lookahead stayed
required. A lookaround matches no characters, so it cannot be repeated.
- The patterns listed under "Now refused at compile time" no longer
compile. Check the result of the compile where a pattern comes from a
user or a file.

## Version 1.19 -- 1st December 2026 -- bugfix release

```
VitRegex.clw                            7932 lines
VitRegex debug version with tracing.clw 8222 lines
```

Searching and replacing
- fix: replace() with a start position above 1 lost the text before that
position. The text before pStart is now kept as it is.
- fix: a pattern that differed from the previously compiled one only by
spaces on the end was taken to be the same pattern and was not compiled.
- fix: compiling an empty pattern made the next compile of the pattern
before it return false. An empty pattern now leaves nothing compiled.
- fix: after a compile that failed, the calls that use the compiled pattern
(findPos, match, matchAll, split, replace without a pattern) searched with
the part of the pattern read before the error. They now find nothing.
- fix: ${} in a replacement text is plain text (it made a bad slice).
- fix: getGroup after match() or matchPositions() with the text passed as a
plain string could read memory that had been released. These overloads
now keep a copy of the text, as findPos already did. After replace() the
groups are empty (the text they pointed into has been replaced).
- fix: matchPositions could not report a match of no length at the end of
the text, nor a match in an empty text.
- fix: after a search that found nothing, getGroup could still return text
from an attempt that had failed, or from the search before.
- findPos with a start position more than one past the end returns 0.
- a pattern that ends with \\K (foo\\K): matchAll and replace now carry on
from the \\K, so 'foofoo' gives two matches. \\K inside a lookahead or
lookbehind no longer moves the reported start of the match (it could
make matchAll loop for ever).

Shortcuts that rejected text the pattern matches
- fix: a required text was joined across an optional or repeated character,
so \\bcolou?r\\b did not find 'colour', \\bhttps?:// did not find
'https://' and \\d+ab+c did not find '1abbc'. A required text now ends at
an optional character, after a character that may repeat, and at an
optional group.
- fix: text inside a lookahead or lookbehind was required to come after the
text before it, so (?=.\*foo).\*bar did not match 'bar foo'. The contents of
an assertion are no longer used as required text.
- fix: the end-of-text shortcut for patterns ending in $ rejected hel+o$ on
'hello', a\|bc$ on 'xa' and (?\<!;)$ on 'x = 1'. It now stops at a character
that may repeat, is not used when the pattern has an alternation at the
top level, and never takes the contents of a lookaround.
- fix: the minimum-length shortcut counted the contents of a lookaround
inside a group, so (q(?!u)) did not find the q at the end of 'Iraq'.
- fix: the first-character shortcut said a dot cannot match a vertical tab
or a form feed. It can (only CR and LF are excluded).
- fix: the required texts of one pattern could be shown for the next one
when that was a plain literal.

Reading the pattern
- fix: a \[ inside a character class is an ordinary character. \[^\[\]+ and
\[\]\[\] did not compile. A \[ only has a special meaning in a class when it
opens a POSIX name such as \[:digit:\].
- POSIX names may be of any length; \[:word:\] is added; a name that is not
known is now a compile error (it was read as single characters).
- fix: a range that ends with an escape, \[A-\\x5A\], was read as "A to
backslash". \\b inside a class is a backspace.
- fix: extended mode (?x) removed spaces inside a character class, and put
a quantifier written after a space on the whole run of letters before it
("ab +" was (ab)+). In extended mode each letter is now its own token.
- fix: an inline modifier (?i) (?m) (?s) (?x) inside a group now ends with
that group: (a(?i)b)c no longer matches 'abC'.
- a group form that is not supported - (?P\<name\>..) (?'name'..) (?\|..)
(?R) (?1) (?(1)a\|b) - is now a compile error. Before, it was compiled
into a different pattern without a word. A quantifier straight after an
opening bracket or after \| is a compile error too.
- fix: braces. a{ } a{,} and a{1,2,3} are plain text (a{ } removed the a).
A ? or + after {0} no longer lands on the token before. After (a){0} the
groups that follow keep their numbers and are captured.
- backreferences: \\1 to \\9 are always backreferences; a further digit is
taken only while a group of that number exists, so (a)\\10 is group 1
followed by a literal 0.
A backreference to a group that took no part in the match matches the
empty string (unchanged, now stated in the documentation).

Matching
- fix: when a token in the middle of an alternative failed, the next
alternative was tried from the place of the failure and not from where
the alternation began, and the match reported included the part of the
first alternative that had matched: end\\s+if\|if on 'endif' gave 'endif'
at 1 (now 'if' at 4), a\\d\|b on 'ab' gave 'ab' (now 'b').
Only the first token of an alternative goes on to the next alternative
now (new method getBranchAlt).
- fix: a repeated group - (..)\* (..)+ (..){n,m} and lazy groups - took the
first way each repetition could match and never tried another, so
(a\|ab)\*c did not match 'abc' and ^(?:\\d+\\.?)+\\d$ did not match '1.23'.
When the rest of the pattern fails, the repetitions are now matched again
in other ways ("Strategy 4" in tryMatch). Two guards: if the recursion
limit is reached, or more than maxFlowSteps (a new property, default 100000)
repetitions have been closed in one search, the group is matched
the previous way, so a long run of repetitions still matches and a
pattern such as (a+)+$ cannot take for ever.
- fix: a group could keep the text of a repetition that was given up.
- fix: variable-length lookbehind. The end limit was only applied to the
first token of the contents, so (?\<=foo.\*)bar and (?\<=a\\w+)c did not
match, and (?\<=a\|ab)c did not try its second alternative.
- $ (without (?m)) now also matches just before a line end that ends the
text (LF, CR or CRLF), as the documentation has always said and as \\Z
does: abc$ matches 'abc\<10\>'.

Stack
- tryMatch uses less stack at each level of recursion than 1.18 (the
places where it called itself to try the next alternative are now one
routine), so the default maxRecursionDepth of 3500 has more room.

Case
- (?i) now knows the letters above 127 (an e-acute matches an E-acute).
Until now only A-Z were matched without regard to case. One case mapping
is used throughout the engine - literals, character classes,
backreferences and the searches for a prefix, a suffix or a required
text: the one Windows gives for the system's ANSI code page
(CharLowerBuffA / CharUpperBuffA).

Debug version (the lines that start with ?)
- fix: three trace lines (in findPos, matchAll and split) sliced the text of
the match without looking whether the match had any length, so a match of
no length at the end of the text stopped a debug build with "Index out of
range" (foo\\K on 'foo'). They now trace "Zero Width Match".

- 203 tests added

## Version 1.18 -- 21st April 2026

```
VitRegex.clw                            7377 lines
VitRegex debug version with tracing.clw 7678 lines
```

- change to allow leniency where group name is given as a number.
Some regex engines allow an alternative syntax ${1} as a numbered
reference so that has been implemented now in VitRegex in addition to the
normal $1 form.

- fix bug where variable lookbehind was not constraining end position.
The lookbehind sub-match needed a hard end position constraint passed into
tryMatch. This required a new optional parameter on tryMatch such that the
candidate start position \*and\* the required end position are both enforced.

- lots more tests added

## Version 1.17 -- 16th April 2026

```
VitRegex.clw                            7356 lines
VitRegex debug version with tracing.clw 7652 lines
```

- minor optimisation in findPos - code on pure-literal fast path was checking
for kAnchorPos but pure literal patterns cannot contain \\K, so kAnchorPos
is always 0 here so simplified code.

- improved analyseLiteralSuffix to look inside closing groups.  Previously
the backward scan in analyseLiteralSuffix did a break on any non-literal
token, including ")". This has been improved to prepend mandatory
non-alternating groups containing only simple literals.  This is similar
to what we did recently in analyseLiteralPrefix, but in reverse order.

- fix problem where {n,0} quantifier became {n,} (infinite) whereas it
should have thrown an error of max \< min where min \> 0

- improvement/optimisation: analyseMinLength called scanForAlternation
without an upper bound and hence potentially did more work than needed.
(it still got the correct answer but could take longer)

- optimisation: analyseFirstCharSet, in the non-top-level-alternation scan
loop (non-alternation path) it previously bailed out on \\K, \\z, and \\Z
whereas these can in fact be optimised as the first character is known.

- When a group has a {0} or {0,0} quantifier (meaning it would never match
anything as zero repetitions required and zero allowed), we remove the
group and issue a warning message. Previously we also decremented
self.groupCounter when we deleted the "zero times" group. Note that
following groups retain their position numbers and this is their
"groupID". There is a check near the start of MatchAll that checks the
(optional) groupNumber passed in to make sure it doesn't exceed
self.groupCounter. Hence I have decided it is best \*not\* to decrement
self.groupCounter when deleting any dodgy "zero times" groups so that
subsequent groups will always still work fine and not be rejected as
having too high an ID. Note: Improved warning message when {0} is
applied to a group so it now explicitly notes that group numbers after
the removed group are unaffected.

- when skipping zero-width tokens be sure to include E ('$')

- added zeroWidthTokenBitmap to speed checking for zero width tokens
so:

```
  case z
  of 78 orof 69 orof 66 orof 86 orof 75 orof 80 orof 84 orof 74 orof 70
```

replaced by:

```
  if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
```

- in v1.07 change for PCRE compatibility, we altered ^ and $ (multiline)
to correctly treat only \<10\> and \<13\> as line separators but . (when
\~dotAll) still excluded 10 to 13 (LF, VT, FF, CR).  This was altered to
only specifically exclude 13 (CR) and 10 (LF) for both consistency and
PCRE compatibility.

## Version 1.16 -- 13th April 2026

```
   VitRegex.clw                            7118 lines
   VitRegex debug version with tracing.clw 7416 lines

- where there were invalid character-class ranges like [z-a] or [7-4] or
  [\x61-\x41] the code silently matched nothing as the bitmap setting loop
  would not execute and those characters were silently excluded. I decided
  that this could lead to hard-to-diagnose bugs for users so the compiler
  has been changed to throw an error and the compilation fails hence forcing
  the user (programmer) to correct the regex.  The message is of the form:
   [VitRegex.compileRegex] Invalid character class range:
          start ('zz') > end ('xx') in: <regex>
  where zz and xx are the decimal values of the characters.
```

- in extended mode comments are skipped (ie. between # and EOL).  The code
for this has been tightened up to consume LF after CR in CRLF typical
Windows style EOL character pair.

- also in extended mode we now skip unescaped whitespace (space, tab, CR,
LF) inside character classes \*
* Reversed in 1.19: in extended mode a blank inside a character class is
  kept, as in PCRE.

- previously nested named groups with the same name were not reported as a
compile error.  We now check for duplicate named groups outside of
alternation and give a compile error when found.  Note that PCRE allows
duplicate named groups in alternation branches ((?\<n\>...) \| (?\<n\>...))
which seems reasonable so we have adopted the same approach here.

- new helper method mergeTokenFirstChars(pTarget) which ORs current token's
first-char bits into passed pTarget (32-byte bitmap).  This is called from
four places in analyseFirstCharSet and serves to remove code duplication
and guarantee a consistent approach across all paths. Note: all paths use
tmpBitmap as the intermediate accumulator and the caller ORs tmpLongs into
mergedLongs. For the 'G' group cases in the top-level alternation path,
each inner branch is OR'd into tmpBitmap via the helper (since the helper
itself uses OR, multiple inner branches accumulate correctly), then the
outer merge handles tmpBitmap -\> mergedBitmap as normal.

- improvements to required tokens search logic where a prefix is found
in order to more often avoid going into tryMatch due to earlier rejection.

- if start position for split() is beyond the end of the data (including
empty data) simply return one blank line

- performance improvements in split() where splitting on a pure literal but
not starting at position 1.  We can use st.findChars directly in a loop
rather than falling back to using vr.findPos (which has more overheads,
including initialiseMatchGroups, the recursion depth reset, all the
optimisation checks, and the tryMatch call itself).  Also when doing a
noCase split, we can still use st.findChars but on the lowered text copy.

- enhancement to analyseLiteralPrefix so that phase 2 now handles both bare
literals (as before) \*and\* mandatory non-alternating groups containing
only simple literals. So (A) (B) can now yield prefix "A B" not just "A "

- enhancements in findPos when searching for required tokens.  We store
the position of the first one found so we do not have to search again
for all the required tokens if a subsequent search starts prior to
this first required token match in the haystack.

- added further comments in the code to aid future maintenance

- in the debug/tracing version there are traces for each call of tryMatch.
There are 53 of these:\
5 from findPos and 48 recursive calls from tryMatch itself.\
These 53 calls have had some descriptive comments added to aid tracing
the code.

- change mergeTokenFirstChars to use 8 long operations rather than 32 byte
operations for 'C' character classes.

- new optimisation in analyseRequiredToken as I realised that nextAltIndex
on the opening ( token is already set by linkPatterns (Pass 3) to the
position of the first \| directly inside the group. If it is \> 0 there is
alternation whereas if it is 0 there is none. This enables us to avoid
calls to scanForAlternation for every mandatory group it encounters.
scanForAlternation does a linear scan of the group contents so it is
good to avoid this by short-circuiting it in the common case where a
group does not contain alternation.

## Version 1.15 -- 1st April 2026

```
VitRegex.clw                            7090 lines
VitRegex debug version with tracing.clw 7359 lines
```

- do not do analyseLiteralSuffix when in multiline mode as it is not used as
$ matches line endings not just absolute end.  Computing suffix might risk
spuriously clearing literalPrefix when prefix=suffix.  While this would not
create a wrong answer it would remove an optimisation and slow things down.

- fixed missed optimisation in analyseFirstCharSet, non-alternating group
section - needed to add one so
`x = self.patterns.linkIndex + 1` rather than `x = self.patterns.linkIndex`
as the loop was fetching the assertion's closing ) token (type G), which
is \*not\* in the consuming-token case list hence the correct first
character set was never computed.  Note this was a performance miss, not
a correctness bug - the engine still produced correct results, just
without the position-skipping optimisation.

## Version 1.14 -- 31st March 2026

```
VitRegex.clw                            7068 lines
VitRegex debug version with tracing.clw 7337 lines
```

- in analyseFirstCharSet, the test for "of 81" ('Q') was lumped in with
simple zero-width tokens that just need tokenPos += 1. But 'Q' assertions
have a body that extends to its linkIndex. So just incrementing tokenPos by
one walked INTO the assertion content, not past it, causing the first
character of the assertion's body to be mistakenly used as the first char
of the branch. Kudos to Claude for noticing this bug.  It was introduced
in vers 1.04 and had been hiding in plain sight since then. (I've now
added specific tests for this to guard against any future regression).

- in yesterday's Version 1.13 in the new "of 71 code",
self.scanForAlternation(tokenPos + 1) was not bounded by (closingPos - 1)
and could therefore potentially find an outer \| and take the "alternating
group" path for a non-alternating group like "(cat)" in "(cat)\|dog".
- note this did \*not\* create a bug as the alternating path has
getNextAlt(x, closingPos) properly bounded so it was ultimately handled
correctly, if somewhat serendipidously rather than by design.  You gotta
get lucky some times \<g\>. Still, I decided it was better to "do it right"
so have added an extra parameter, pEndPos, to scanForAlternation.

```
So:
    scanForAlternation    Procedure(long pStartPos), bool
is now
    scanForAlternation    Procedure(long pStartPos, long pEndPos=0), bool
```

so when pEndPos is zero (the default when not supplied), which is the case
when currently called from analyseLiteralPrefix, analyseFirstCharSet (the
non-"of 71" paths) and findPos, it will continue to scan to the end of
the pattern as before.

## Version 1.13 -- 30th March 2026

```
VitRegex.clw                            7034 lines
VitRegex debug version with tracing.clw 7303 lines
```

- fixed an "off by one" error in POSIX character classes inside bracket
expressions that was introduced in vers 1.05 - we were advancing one
character too few for the next loop iteration.

- previously in analyseFirstCharSet I had a statement at the bottom
"Non-alternating groups would require recursive analysis - skip for now"
This was intended as something to come back to at a later date (and that
later date is now). That's a roundabout way of saying I had forgotten all
about it until now \<g\>.  The code has now been extended to cover this as
previously a non-alternating group with something like say "(\\d+)foo" or
"(\[A-Z\]+):" as the first token meant the first-character optimisation
was not done but completely skipped. We now do this by looking at the
first token inside the group.

- found another similar comment in analyseFirstCharSet:

  ```
  ! Merge this token's first chars into merged set
  ! (Simplified: just handle literals and char classes for now)
  ```

  This meant that patterns like \\d, \\w, \\R, etc were not optimised as the
group-alternation only handled L (literals) and C (Character classes).
The code has now been expanded to do a full optimisation.

- and found yet another similar earlier comment again in analyseFirstCharSet:

  ```
  ! Groups are complex - could contain alternation, optional elements, etc.
  ! For now, skip optimisation if branch starts with a group
  ! (Could be enhanced later to recursively analyse the group)
  ```

  So again the time has come to flesh this out for a fuller optimisation.
Note that this is in the top-level alternation branch-scanning loop
(where scanForAlternation(1) is true), and up to now it aborted entirely
whenever a top-level branch started with a group so things like
"(cat\|dog)\|fish" or "(\\d+)\|abc" were not optimised - but they are now.

## Version 1.12 -- 29th March 2026

```
   VitRegex.clw                            6566 lines
   VitRegex debug version with tracing.clw 6836 lines

- changes in linkPatterns() to replace queue       (StackQ)
                                  with vitDynaLong (bracketPos)
- minor formatting changes and fixes here and there throughout
```

## Version 1.11 -- 28th March 2026

```
VitRegex.clw                            6568 lines
VitRegex debug version with tracing.clw 6837 lines
```

- lowered default maxRecursionDepth from 4096 to 3500.
- on stress testing VitRegex I found that (for some currently unknown
reason) there seems to be a \*lower\* stack limit in programs compiled in
release mode compared to debug mode.  Note this is irrespective of the
stack size set in the IDE under Project Options. (Hence I am reducing the
default maxRecursionDepth to reduce likelihood of exhausting the stack
when user compiles in release mode.)
- remember you can alter the maxRecursionDepth in code if you think a
higher or lower limit is required - see docs S4.1 and S6.9

## Version 1.10 -- 27th March 2026

```
VitRegex.clw                            6557 lines
VitRegex debug version with tracing.clw 6826 lines
```

- removed MatchesQueue from tryMatch (which is recursive and so a new
queue was created at each level of recursion)
- MatchesQueue was replaced by new Class VitDynaLong which is a dynamic
array of longs which expands if and when needed.
- this VitDynaLong class has simple set and get methods.
- the new posArray (of type VitDynaLong) is at the VitRegex level of
scope and so no new object is required for each call of tryMatch.
- tryMatch altered to have an extra parameter startMatchIdx which is
the number of entries in the VitDynaLong object \*prior\* to tryMatch
being called.
- further tryMatch and findPos debug tracing added (only visible in
the debug/tracing version)
- minor formatting changes in debugInfo

## Version 1.09 -- 24th March 2026

```
VitRegex.clw                            6484 lines
VitRegex debug version with tracing.clw 6693 lines
```

- cache lowerText when findPos is repeatedly called from matchAll where
there is a noCase search.  So rather than get ST from pool and copy text
and lower it on each call to findPos, it is done just once in matchAll.
- there is a new bool class property lowerTextNeeded which is set at compile
time to alert us if a lowered copy of the text (haystack) is required.
- applied the same lowerText optimisation to both Replace() and Split()
- improvements in greedy backtracking in tryMatch: added branchEnd to cap
patternEnd to current branch.

## Version 1.08 -- 22nd March 2026

```
VitRegex.clw                            6396 lines
VitRegex debug version with tracing.clw 6601 lines
```

- changes in tryMatch to replace six bools with one byte.
bools are equated to long so this change reduces 24 bytes to one and while
a saving of 23 bytes sounds like no big deal, you need to remember that
tryMatch is recursive.  We have a maximum recursion depth (that you can
alter) where the default for maxRecursionDepth is 4096.  So at a depth of
4096 this would save 94,208 bytes - so no longer trivial - and hence
relieves pressure on the stack (and even more so if you decide to increase
the allowable recursion depth).
See the 7 bitmap equates in VitRegex.inc all prefixed tM\_ for "tryMatch".

There are two potential downsides with this change:

```
- slightly longer runtime as we need to isolate and set or get individual
  bits.  Clarion's bit operations are so fast that this time is negligible.
  Furthermore we (that's the royal "we") have been able to combine some
  checks by pre-merging bitmaps so using
     tM_atomicOrLazy equate(2Ch) ! bits 2|3|5
                                 ! qIsLazy | qIsAtomic | isAtomicGroup
  where, for example, we previously had three checks
      ~qIsAtomic and ~isAtomicGroup and ~qIsLazy
  we can now do it in one check
      ~band(flags, TM_atomicOrLazy)
  so it is possible that on balance things net out timewise or even
  possible that the new code is actually a *tiny* bit faster.
```

- more complex code.  Unfortunately a side effect of optimising is often
  an increase in code complexity which makes things harder to understand
  and therefore maintain. To mitigate this it is often good to increase
  comment density (both for others and your future self). Here I have
  maintained the old "equivalent" code as a comment to the right on each
  line so one can (hopefully) quickly understand what is going on.

## Version 1.07 -- 21st March 2026

```
VitRegex.clw                            6353 lines
VitRegex debug version with tracing.clw 6558 lines
```

- Change to allow \\Z to handle a trailing lone CR (for old Mac files)
- Claude informed me that "most" regex engines' multiline mode only treats
\\n (10) and \\r (13) as line separators for ^/$, not VT (11) or FF (12).
VitRegex previously allowed for LF, VT, FF, CR so this has been changed
to just CR 13 and LF 10 for modern PCRE compatibility.
- in the previous version we did an optimisation on Lazy \\R backtracking. I
realised we could do exactly the same on Greedy case and implemented it.
- in previous version (1.06) there was a change "check escaped literals are
in list '\\\[\](){{}.\*+?\|^$' otherwise give warning but still treat
following char as a literal".  I now have found in
  https://en.wikipedia.org/wiki/Perl_Compatible_Regular_Expressions
that "any non-alpha-numeric character may be escaped to mean its literal
value by prefixing a \\ (backslash) before the character." so the warning
has been relaxed and only now occurs for alpha-numeric chars (that haven't
already been processed due to having a special meaning).

## Version 1.06 -- 16th March 2026

```
VitRegex.clw                            6339 lines
VitRegex debug version with tracing.clw 6544 lines
```

- Change to returnStToPool to return null rather than set object ref to null
and also free value and lines queue on returning object to the pool
- optimisation of setting bitmaps for character classes - more cases where
we now do it in longs rather than bytes (so 8 operations rather than 32)
- check escaped literals are in list '\\\[\](){{}.\*+?\|^$' otherwise give
warning but still treat following char as a literal
- optimise some code relating to recently added POSIX support
- some code cleanup and combining of separate tests
- now testing for Trailing backslash at end of pattern which will now
make compile fail with error:\
  '\[VitRegex.compileRegex\] Trailing backslash at end of pattern'
- check that pStart=1 before calling st.split() on pure literal noCase path
- optimisation: findPos:  remove redundant get(self.patterns, 1)
- optimisation: tryMatch: lazy \\R re-walked from textPos every iteration,
but we can just use scanPos which is already tracking the exact
cumulative position.
- optimisation: ESCAPE SEQUENCES: use pre-calculated global bitmaps wherever
possible and add missing cases ('H', 'I', 'X', 'Y', 'Z')
- optimisation: analyseMinLength: in several places where it was getting
complex this simply threw up its arms and said "to complex" and took a
minimal conservative count.  This is now more sophisticated and uses
analyseSubPatternLengths to accurately calculate lengths for nested groups.
Note this does \*not\* alter the seach results but speeds things up by
allowing findPos to reject any text that is "too short" immediately.

## Version 1.05 -- 15th March 2026

```
VitRegex.clw                            6296 lines
VitRegex debug version with tracing.clw 6501 lines
```

- Added support for POSIX character classes inside bracket expressions.
- Supported classes: \[:digit:\], \[:alpha:\], \[:alnum:\], \[:space:\], \[:blank:\],
\[:lower:\], \[:upper:\], \[:xdigit:\], \[:punct:\].
- Optimised POSIX compilation using pre-calculated 256-bit bitmaps.
- further improvements to documenation

## Version 1.04 -- 14th March 2026

```
VitRegex.clw                            6241 lines
VitRegex debug version with tracing.clw 6445 lines
```

Added four new anchors as suggested by MarkS (thanks!)
- Added \\A (absolute start anchor)
- Added \\z (absolute end anchor)
- Added \\Z (end or before final newline anchor)
- Added \\G (contiguous/previous-match-end anchor)
- Updated various methods to handle new anchors.
- lots of improvements to documentation

## Version 1.03 -- 2026-03-11 optimisations and bugfixes

```
VitRegex.clw                            6118 lines
VitRegex debug version with tracing.clw 6332 lines
```

- couple of fixes and minor optimisations
- added remainingIters to groupStackQType used for iterations remaining
where we have {n} exact repeats
- further code comments on search strategies so I don't forget

## Version 1.02 -- 2026-03-11 enhancements and bugfixes

```
VitRegex.clw                            5888 lines
VitRegex debug version with tracing.clw 6092 lines
```

- limit quantifier specs to less than a million (999999 is plenty)
- fix:  \[\]\] means "character class containing \]" as the first character
  inside \[...\] should be treated as the literal \], not the closing
  bracket. Fixed so now \[\]\] matches \] and \[^\]\] matches anything except \]
- analyseMinLength previously bailed out when it hit top-level alternation
considering it "too complex".  This is fixed now to track minimum length
across \*all\* branches and use the smallest.
- fix: regex ^a(bc+\|b\[eh\])g\|.h$ on 'abh' should match bh
- fix: potential "nested groups" catastrophic backtracking problem

## Version 1.01 -- 2026-03-10 bugfix release

```
VitRegex.clw                            5816 lines
VitRegex debug version with tracing.clw 6018 lines
```

thanks to MarkS who used GitHub Copilot to analyse the code and
found a bug with a stale patterns queue buffer.  Appreciated.
Various other minor enhancements and some dead code removed.

## Version 1.00 -- 2026-03-05 First public release

```
VitRegex.clw                            5928 lines
VitRegex debug version with tracing.clw 6131 lines

Features:
  - Full backtracking regex engine
  - Greedy, lazy, and possessive quantifiers
  - Capturing and non-capturing groups
  - Named capturing groups (?<name>...)
  - Atomic groups (?>...)
  - Backreferences \1-\9 and multi-digit \10+
  - Named backreferences \k<name>
  - Character classes with bitmaps
  - Escape sequences: \d \D \w \W \s \S \h \v \R \b \B \xNN
  - Anchors: ^ $ \b \B
  - Alternation |
  - Lookahead and lookbehind assertions (variable-length)
  - Inline modifiers: (?i) (?m) (?s) (?x) and their negations, also for one
    group only: (?i:...)
  - \K escape sequence: resets the reported match start position
  - All performance optimisations described in section 6
  - matchAll / matchAllRegex with position and group filter modes
  - split() with zero-width match handling
  - replace() with pre-compiled template
  - debugInfo() diagnostic dump
  - and much more...
```

## Version beta 1 - 2026-02-06

```
VitRegex.clw                            2318 lines
VitRegex debug version with tracing.clw 2358 lines

    early beta with very limited circulation
```
