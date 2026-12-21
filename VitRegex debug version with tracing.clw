!===============================================================================
! VitRegex.clw - Powerful Regular Expression Engine for Clarion
!
! Copyright (c) 2026 Geoff Robinson (vitessegr AT gmail DOT com)
!
! written with some assistance from Claude and Gemini
!
! released under The MIT License (MIT)
!
! Permission is hereby granted, free of charge, to any person obtaining a copy
! of this software and associated documentation files (the "Software"), to deal
! in the Software without restriction, including without limitation the rights
! to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
! copies of the Software, and to permit persons to whom the Software is
! furnished to do so, subject to the following conditions:
!
! The above copyright notice and this permission notice shall be included in
! all copies or substantial portions of the Software.
!
! THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
! IMPLIED, INCLUDING BUT not LIMITED to THE WARRANTIES OF MERCHANTABILITY,
! FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
! THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
! LIABILITY, WHETHER IN AN ACTION of CONTRACT, TORT OR OTHERWISE, ARISING
! FROM, OUT of OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
! IN THE SOFTWARE.
!
!===============================================================================
! requires Capesoft's StringTheory
!===============================================================================
!
! 2026-12-21 version 1.21 - bugfix release.
!  Every fix has tests: the suite now has 1,761 tests (124 new).
!
!  Thanks to Mark Sarson, whose careful reviews of 1.20 and of this release
!  found most of what it fixes, with a test for each.
!
!  Searching and replacing
!  - A VitRegex object made with 'NEW' now works. It started with
!    'maxRecursionDepth' and 'maxFlowSteps' at 0 (an object made with 'NEW'
!    does not get the starting values of the class data), so almost no pattern
!    could match: 'b.' did not find 'abc'. A local or global object was not
!    affected.
!  - A pattern whose first alternative starts with something that may repeat or
!    be left out, as in '\s*foo|(?>bar)' or 'x?y|(b)++c', no longer goes wrong
!    when that alternative fails: an atomic or possessive group in a later
!    alternative could end the match in the wrong place, lose its captures or
!    miss the match, and could read outside its list of positions.
!  - A possessive quantifier on a group with a minimum of 2 or more, as in
!    '(?:a|ab){2}+c', works as the atomic group around the greedy one,
!    '(?>(?:a|ab){2})c', as in PCRE: the repetitions may backtrack into each
!    other until the count is met. Before, each repetition kept the first way
!    it matched, so '(?:a|ab){2}+c' did not find 'abac'.
!  - When a repeated group reaches 'maxRecursionDepth' and is matched one
!    repetition at a time, 'lastError' now says so: the match found may not be
!    the first one, or a match may have been missed. Before, nothing said so,
!    and '(?:a|ab)+$' on 2,000 times 'ab' silently reported a match starting at
!    1669. Such a message is cleared when the next search starts. A group whose
!    repetitions match one way only, as '(?:ab)', gives the same answer that
!    way, so it gives no message.
!  - A search without regard to case now works in a program that declares a
!    VitRegex object as a global. Such an object can be made before VitRegex's
!    own data is set up, and the case tables were then left blank: every search
!    with '(?i)', in every VitRegex object of the program, could miss a match
!    or give a wrong one. '(?i)a+b' did not find 'AAB', and '(?i)cat|dog|fish'
!    found "The Dog barked" at position 1.
!  - A pattern with a '|' at the top level no longer misses a match when a '.'
!    follows something that may be left out. '\s*.|x' and '\n?.|x' on a line
!    feed followed by 'y' found the match one place too late, and '(\n|.)|y' on
!    a line feed found none.
!  - A pattern with a '|' at the top level no longer misses a match when the
!    alternative before the '|' holds ten or more runs of plain text:
!    'a1.b2.c3.d4.e5.f6.g7.h8.i9.j0.|k' now finds 'k'.
!  - A negative lookahead or lookbehind no longer gives a wrong match when what
!    is inside it reaches 'maxRecursionDepth' or 'maxFlowSteps'. A repeated
!    group that reaches one of these limits is matched one repetition at a
!    time, and that can miss a match. Inside '(?!...)' or '(?<!...)' a missed
!    match becomes a wrong one, so the search now gives no match there, and
!    'recursionExceeded' and 'lastError' say why. This is only when the limit
!    is reached by what is inside the lookaround (a limit passed earlier in the
!    search does not change it), and only when a repetition of the group that
!    met it could match in more than one way, as '(?:a|ab)' can: a group such
!    as '(?:ab)' matches one way only, and matching it one repetition at a time
!    gives the same answer. 1.20 did this only when the limit was not handled
!    by matching one repetition at a time, as in '^(?!(?:a|ab)+c)' on a long
!    text.
!  - '$' and '\Z' no longer match between the CR and the LF of a CR LF that
!    ends the text. '$' on 'a' CR LF now matches twice, before the CR and at
!    the end, as multiline '$' already did.
!  - 'matchAll()' asked for a group by a name that several groups share now
!    gives the group of that name that took part in each match. Before, it
!    always gave the first group of that name, so '(?<v>\d+)|(?<v>[A-Z]+)' on
!    '12 AB' gave '12' and an empty line.
!  - After 'match()' is refused because the start is 0, 'getGroup()' gives
!    nothing. Before, it could read the groups of the previous match out of
!    text that had already been replaced or freed.
!  - 'split()' after a pattern that failed to compile returns 0, as
!    'matchAll()' and 'replace()' do. Before, it returned 1 and the whole text.
!  - A backreference inside a lookbehind to a group that a lookahead before it
!    captured, as in 'a(?=(b))(?<=\1)b', compares the captured text. Before, it
!    was taken as a group that took no part, and matched empty.
!  - A backreference with '?' or '*' to a group the pattern does not have, as
!    in 'a\5?b', never matches, as 'a\5b' already did. Before, it matched as if
!    it were not there.
!  - A pattern that holds nothing to match, such as '(?i)' or 'a{0}' alone,
!    matches the empty text, as in PCRE. Before, it never matched.
!  - A loop of 'findPos()' or 'matchPositions()' calls over one text with a
!    pattern without regard to case is much faster on a long text: each call
!    lowered the whole text again. 8,192 matches in 229 KB took 8 seconds.
!  - A group repeated very many times, when it is matched one repetition at a
!    time, no longer slows down with the square of the count: its list of
!    positions now at least doubles when it grows.
!  - Multiline '^' no longer matches after a line end that ends the text, as in
!    PCRE and Perl: '(?m)^$' on 'a' LF finds nothing, and 'matchAll' of '(?m)^'
!    on two lines that each end with a line end gives 2, not 3.
!
!  Captures
!  - A possessive optional group that takes no part in a later repetition keeps
!    what it captured in an earlier one: '(?:(a)?+b)+' on 'abb' gives group 1
!    'a', as '(?:(a)?b)+' already did.
!  - In a possessive repeated group, a backreference to the group itself sees
!    what the group captured in the repetition before: '(b|\1)++' on 'b' gives
!    group 1 'b', and '(\1 ){3}+' does not match three spaces, as in PCRE.
!
!  Replacements
!  - '${0}' is the whole match, as '$0' is.
!  - A group number too large for any group, such as '$4294967297' or
!    '${4294967297}', inserts nothing. Before, a number that large wrapped
!    round and could insert the whole match or another group. '${...}' holding
!    anything but digits, as '${1.5}', is a name, not a group number.
!  - 'getNamedGroup()' takes a name of digits only as a group number, as
!    before, but no longer '1.5', '+1' or a number too large for any group.
!  - 'getNamedGroup('')' returns nothing. Before, it returned the first group
!    without a name.
!
!  Reading the pattern
!  - A named group removed by '{0}' keeps its name, so '(?<n>a){0}\k<n>'
!    compiles, as '(a){0}\1' does. Before, it was refused.
!  - '\N' is any character but a line break, as in PCRE: a '.' that never
!    matches CR or LF, even in '(?s)' mode.
!  - '\H' and '\V' outside a class are the negated sets, as they already were
!    inside a class: '\H' is any character but a space, a tab or a no-break
!    space, and '\V' is any character but LF, VT, FF or CR. Before, they were
!    the letters H and V.
!  - '(?i-s)' turns some modes on and others off in one group, as in PCRE, .NET
!    and JavaScript.
!  - A count with leading zeros is read by its value: 'a{0000001}' is 'a{1}'.
!    Before, it was refused as too large.
!  - In extended mode '(?x)', a vertical tab and a form feed are skipped too,
!    as a space, a tab, CR and LF are.
!  - A pattern now compiles much faster when it repeats text many times before
!    '$'. 'a{999999}$' took minutes.
!
!  Now refused at compile time
!
!  These compiled before, into a pattern that could never match, or into a
!  different pattern:
!  - an escaped letter or digit that VitRegex does not know, such as '\p{L}',
!    '\Q...\E', '\g' or '\c'. Before, the letter was taken as plain text, and
!    only 'lastError' held a warning. The same inside a class: '[\p{L}]' was
!    quietly the characters 'p', '{', 'L' and '}'.
!  - '\k' not followed by '<name>'. Before, it was the letter 'k'.
!  - an invalid '\x' escape at the end of a range in a class, as in
!    '[\t-\xZZ]'. Before, it was accepted and the rest of the class was
!    dropped.
!  - a quantifier straight after a mode change, as in 'a(?i)+'. Before, it
!    repeated the 'a'. A counted quantifier there, as in 'a(?i){2}', is plain
!    text, as it is after an opening bracket.
!  - a second '-' in a mode group, as in '(?i-s-m)'.
!
!  New
!  - Property 'maxMatchSteps' (default 10,000,000, as PCRE's 'match_limit'):
!    how many steps a search may take at one place of the text. Past it the
!    search stops with no match, 'recursionExceeded' is set and 'lastError'
!    says why. 'maxFlowSteps' bounds the backtracking into repeated groups;
!    this bounds everything else, such as '(?:a|a){30}b', which ran for hours,
!    or 'a*a*a*a*a*a*a*a*c' on a long line.
!
!  Code
!  - VitRegex compiles with Clarion 12. Two messages held '{0}' in a string
!    literal, which Clarion 12 refuses (and Clarion 10 and 11 dropped from the
!    message).
!
!  A change to check in your own code
!  - Multiline '^' no longer matches after a line end that ends the text (see
!    above). A loop over the lines of a text that ends with a line end now
!    stops at the last line, and no longer finds an empty one after it.
!  - An escaped letter or digit that VitRegex does not know is now a compile
!    error, inside a class too. It used to be taken as the character, with a
!    warning in 'lastError' (or, in a class, without one). If a pattern of
!    yours has one, write the character without the '\'.
!
! 2026-12-20 version 1.20 - bugfix release with stricter checking of patterns.
!  Every fix has tests: the suite now has 1,637 tests (200 new).
!
!  Searching and replacing
!  - A match that has to hold many positions at once no longer goes wrong.
!    '.*\R+' on a line of 128 characters or more, or 'c{200}(?:ab)++' on 200
!    c's and 'ab', gave the wrong end of the match. The list of positions now
!    grows in one step to the size it needs.
!  - 'maxFlowSteps' is counted at each place in the text, not over the whole
!    search. Before, a long text could use up the limit early and miss a later
!    match: '(a|ab)+c' did not find the 'abc' after 50,000 times 'ab '. Once
!    one place passes the limit, the rest of that search matches repeated
!    groups as in 1.18, as before.
!  - A search no longer reports a match it reached while the recursion limit
!    stood. When the body of a negative lookahead or lookbehind reached
!    'maxRecursionDepth' it was taken as not matching, so a search could
!    return a match that is not one. Now the search gives no match, and
!    'recursionExceeded' and 'lastError' say why.
!  - A group with an exact count, as '(?:ab){2000}', is matched one repetition
!    at a time when it reaches 'maxRecursionDepth', as '*', '+' and '{n,m}'
!    already were. Before, it gave no match.
!  - The case tables that every VitRegex object shares were filled by the
!    first object made, so two threads making their first objects at the same
!    moment could both fill them. They are now filled once when the program
!    starts, before any thread can make a VitRegex object.
!  - In a code page where Windows lowers two letters of one case set to
!    different letters, a literal without regard to case, a class holding it
!    and the first-character shortcut could disagree on what matches. They now
!    use one case key for every character of a set. In Windows-1252 nothing
!    changes.
!  - 'matchAll()' asked for a group, and 'split()', no longer go one place too
!    far after a match that ends with '\K': '(f)oo\K' on 'foofoo' gives group
!    1 twice, and 'split()' of 'ooo' at 'o\K' gives 'o', 'o', 'o' and an empty
!    part.
!  - 'matchAll()', 'split()' and 'replace()' no longer take one empty match
!    twice after a '\K': 'o?\K' on 'xo' gives two matches, and 'replace()'
!    with '-' gives '-xo-'.
!
!  Patterns that did not match and now do
!  - A quantifier on a backreference repeats the captured text: '(a)\1*b'
!    matches 'ab', and '(a)\1{2}b' matches 'aaab'. The lazy and possessive
!    forms work too. Before, the quantifier was ignored.
!  - A lookbehind that holds a backreference, as in '(ab)(?<=\1)c', matches.
!  - '(?:a|ab){2}(?:x)*c' matches 'aabc': a counted group followed by a
!    repeated group keeps count of its repetitions.
!  - An empty alternative goes on to the next alternative when the rest of the
!    pattern fails: '(|a)b' and 'x(?:|y)z'.
!  - A pattern that starts with a group in which nothing takes a character, as
!    '()b' or '(\b)a', finds its match.
!
!  Patterns that matched the wrong text
!  - 'a|{0}b' and '({3}a)': a counted quantifier straight after an opening
!    bracket or a '|' is plain text. Before, it removed the bracket or the '|'
!    and the pattern ran as a different one.
!  - Inside a lookbehind, '\b', '\B', '$', '\z' and '\Z' look at the character
!    that really follows. Before, they took the end of the lookbehind for the
!    end of the text, so '(?<=foo\b)bar' matched 'foobar'.
!  - A group inside a lookahead or lookbehind keeps nothing when the
!    lookaround is refused or what follows it fails: '(?=(a))ab|c' on 'ac'
!    gives the match 'c' with group 1 empty.
!  - A '\K' inside an atomic group, or inside a group matched one repetition
!    at a time, no longer moves the start of the match when that repetition is
!    given up: '(?>a\K)?ab' on 'ab' finds 'ab'.
!  - A group inside an atomic group, or inside a possessive or repeated group,
!    no longer keeps the text of a repetition that was given up: '(?>(a|b))*b'
!    on 'ab' gives group 1 'a', and '(?:(?>(a))x|ab)' on 'ab' gives group 1
!    empty.
!  - An optional group reached again in a repetition keeps what it captured
!    when that last repetition is given up: '(?:(\d+)?,)+' on '1,2,x' gives
!    group 1 '2'.
!
!  Reading the pattern
!  - A class range may start with an escape and end with an escaped character:
!    '[\x20-\/]' and '[\t-\\]' are ranges. '\b' and '\0' can end such a range
!    too. Before, these were read as three single characters.
!  - An escaped character in a class is that character, as in PCRE: '[\\/]'
!    matches '\' and '/'. Before, an escaped backslash that was not the last
!    character in the class took the character after it as an escape of its
!    own.
!  - '[[:^digit:]]' is any character but a digit: a '^' after the colon
!    negates a POSIX name, as in PCRE and Perl.
!  - '\k<name>' may name a group that opens later in the pattern, as in PCRE2
!    and .NET: '(?:\k<n>b|(?<n>a))+' matches 'aab'. It was a compile error.
!  - In a class, '\H' and '\V' are the negated sets, as '\D', '\W' and '\S'
!    are: '[\H]' matches any character but a space, a tab or a no-break space.
!    Before, they were the letters H and V.
!  - A blank between two digits in braces is plain text, as in PCRE2: 'a{1 2}'
!    matches the text 'a{1 2}'. Before, it was read as a quantifier. Blanks
!    next to a brace or the comma are still allowed: 'a{1, 2}'.
!
!  Now refused at compile time
!  These compiled before, into a pattern that could never match or into a
!  different pattern, without a message:
!  - a quantifier on a position ('^ $ \b \B \A \z \Z \G \K'), as in '\b+'
!  - a comment '(?#' with no closing ')'
!  - '\k<name' with no closing '>', and '\k<>' with no name
!  - one name given to two groups, unless the two are in different
!    alternatives: '(?<n>a|b)(?<n>c)' was accepted whenever a '|' stood
!    anywhere before the second group
!  - a .NET balancing group, '(?<name-other>...)' or '(?<-other>...)', which
!    was compiled as an ordinary group called 'name-other'
!  - a POSIX name that holds anything but letters, as in '[[:al1:]]'
!  - a quantifier straight after a quantifier, as in 'a**', 'a{2}*' or
!    'a{2}{3}' (the second replaced the first)
!  - a quantifier on a lookahead or lookbehind, as in '(?=a)?' or '(?<=a){2}',
!    and '{0}' on one (see below)
!  - '\R', '\N', '\B', '\A', '\Z', '\z', '\K' and '\G' inside a class, which
!    have no meaning there
!  - a group name that holds anything but letters, digits and '_' (see below)
!
!  New
!  - Property 'flowStepsExceeded': TRUE after a search that passed
!    'maxFlowSteps' at one place, so a caller can tell that a match may have
!    been missed ('lastError' says so too). After 'matchAll', 'split' and
!    'replace', this flag and 'recursionExceeded' tell what any of their
!    searches met, not only the last.
!
!  Code
!  - The source has been tidied by VitTransform's default rules: a search for
!    one character uses 'findByte', a test of one character against several
!    values is a 'CASE', locals that are always set before they are read are
!    'AUTO', and the comments line up. No method does anything different, and
!    the recursion depth the stack allows is the same.
!  - About 80 lines that could never run are removed: an extra-repetitions
!    phase in the closing bracket for '{n,}' and '{n,m}', which another part
!    of the matcher handles. A stray label that did nothing is removed too.
!
!  A change to check in your own code
!  - A group name may hold only letters, digits and '_', as in PCRE, .NET and
!    JavaScript. A name such as '(?<a.b>x)' or '(?<my name>x)', and a
!    '\k<name>' backreference with such a name, is now a compile error. Rename
!    the group, for example to '(?<a_b>x)'.
!  - In a class, '[\\n]' now means a backslash or an 'n'; it was a line feed.
!    '[\\/]' now also matches a backslash.
!  - A group that takes no part in a later repetition keeps what it captured
!    in an earlier one, as in PCRE2: '(?:(a)?b)+' on 'abb' gives group 1 'a'.
!    1.19 gave nothing.
!  - A quantifier on a lookahead or lookbehind is a compile error. It used to
!    be ignored: '(?=a)?b' did not match 'b', because the lookahead stayed
!    required. A lookaround matches no characters, so it cannot be repeated.
!  - The patterns listed under "Now refused at compile time" no longer
!    compile. Check the result of the compile where a pattern comes from a
!    user or a file.
!
! 2026-12-01 version 1.19 - bugfix release
!
!  Searching and replacing
!  - fix: replace() with a start position above 1 lost the text before that
!    position. The text before pStart is now kept as it is.
!  - fix: a pattern that differed from the previously compiled one only by
!    spaces on the end was taken to be the same pattern and was not compiled.
!  - fix: compiling an empty pattern made the next compile of the pattern
!    before it return false. An empty pattern now leaves nothing compiled.
!  - fix: after a compile that failed, the calls that use the compiled pattern
!    (findPos, match, matchAll, split, replace without a pattern) searched with
!    the part of the pattern read before the error. They now find nothing.
!  - fix: ${} in a replacement text is plain text (it made a bad slice).
!  - fix: getGroup after match() or matchPositions() with the text passed as a
!    plain string could read memory that had been released. These overloads
!    now keep a copy of the text, as findPos already did. After replace() the
!    groups are empty (the text they pointed into has been replaced).
!  - fix: matchPositions could not report a match of no length at the end of
!    the text, nor a match in an empty text.
!  - fix: after a search that found nothing, getGroup could still return text
!    from an attempt that had failed, or from the search before.
!  - findPos with a start position more than one past the end returns 0.
!  - a pattern that ends with \K (foo\K): matchAll and replace now carry on
!    from the \K, so 'foofoo' gives two matches. \K inside a lookahead or
!    lookbehind no longer moves the reported start of the match (it could
!    make matchAll loop for ever).
!
!  Shortcuts that rejected text the pattern matches
!  - fix: a required text was joined across an optional or repeated character,
!    so \bcolou?r\b did not find 'colour', \bhttps?:// did not find
!    'https://' and \d+ab+c did not find '1abbc'. A required text now ends at
!    an optional character, after a character that may repeat, and at an
!    optional group.
!  - fix: text inside a lookahead or lookbehind was required to come after the
!    text before it, so (?=.*foo).*bar did not match 'bar foo'. The contents of
!    an assertion are no longer used as required text.
!  - fix: the end-of-text shortcut for patterns ending in $ rejected hel+o$ on
!    'hello', a|bc$ on 'xa' and (?<!;)$ on 'x = 1'. It now stops at a character
!    that may repeat, is not used when the pattern has an alternation at the
!    top level, and never takes the contents of a lookaround.
!  - fix: the minimum-length shortcut counted the contents of a lookaround
!    inside a group, so (q(?!u)) did not find the q at the end of 'Iraq'.
!  - fix: the first-character shortcut said a dot cannot match a vertical tab
!    or a form feed. It can (only CR and LF are excluded).
!  - fix: the required texts of one pattern could be shown for the next one
!    when that was a plain literal.
!
!  Reading the pattern
!  - fix: a [ inside a character class is an ordinary character. [^[]+ and
!    [][] did not compile. A [ only has a special meaning in a class when it
!    opens a POSIX name such as [:digit:].
!  - POSIX names may be of any length; [:word:] is added; a name that is not
!    known is now a compile error (it was read as single characters).
!  - fix: a range that ends with an escape, [A-\x5A], was read as "A to
!    backslash". \b inside a class is a backspace.
!  - fix: extended mode (?x) removed spaces inside a character class, and put
!    a quantifier written after a space on the whole run of letters before it
!    ("ab +" was (ab)+). In extended mode each letter is now its own token.
!  - fix: an inline modifier (?i) (?m) (?s) (?x) inside a group now ends with
!    that group: (a(?i)b)c no longer matches 'abC'.
!  - a group form that is not supported - (?P<name>..) (?'name'..) (?|..)
!    (?R) (?1) (?(1)a|b) - is now a compile error. Before, it was compiled
!    into a different pattern without a word. A quantifier straight after an
!    opening bracket or after | is a compile error too.
!  - fix: braces. a{ } a{,} and a{1,2,3} are plain text (a{ } removed the a).
!    A ? or + after {0} no longer lands on the token before. After (a){0} the
!    groups that follow keep their numbers and are captured.
!  - backreferences: \1 to \9 are always backreferences; a further digit is
!    taken only while a group of that number exists, so (a)\10 is group 1
!    followed by a literal 0.
!    A backreference to a group that took no part in the match matches the
!    empty string (unchanged, now stated in the documentation).
!
!  Matching
!  - fix: when a token in the middle of an alternative failed, the next
!    alternative was tried from the place of the failure and not from where
!    the alternation began, and the match reported included the part of the
!    first alternative that had matched: end\s+if|if on 'endif' gave 'endif'
!    at 1 (now 'if' at 4), a\d|b on 'ab' gave 'ab' (now 'b').
!    Only the first token of an alternative goes on to the next alternative
!    now (new method getBranchAlt).
!  - fix: a repeated group - (..)* (..)+ (..){n,m} and lazy groups - took the
!    first way each repetition could match and never tried another, so
!    (a|ab)*c did not match 'abc' and ^(?:\d+\.?)+\d$ did not match '1.23'.
!    When the rest of the pattern fails, the repetitions are now matched again
!    in other ways ("Strategy 4" in tryMatch). Two guards: if the recursion
!    limit is reached, or more than maxFlowSteps (a new property, default
!    100000) repetitions have been closed in one search, the group is matched
!    the previous way, so a long run of repetitions still matches and a
!    pattern such as (a+)+$ cannot take for ever.
!  - fix: a group could keep the text of a repetition that was given up.
!  - fix: variable-length lookbehind. The end limit was only applied to the
!    first token of the contents, so (?<=foo.*)bar and (?<=a\w+)c did not
!    match, and (?<=a|ab)c did not try its second alternative.
!  - $ (without (?m)) now also matches just before a line end that ends the
!    text (LF, CR or CRLF), as the documentation has always said and as \Z
!    does: abc$ matches 'abc<10>'.
!
!  Stack
!  - tryMatch uses less stack at each level of recursion than 1.18 (the
!    places where it called itself to try the next alternative are now one
!    routine), so the default maxRecursionDepth of 3500 has more room.
!
!  Case
!  - (?i) now knows the letters above 127 (an e-acute matches an E-acute).
!    Until now only A-Z were matched without regard to case. One case mapping
!    is used throughout the engine - literals, character classes,
!    backreferences and the searches for a prefix, a suffix or a required
!    text: the one Windows gives for the system's ANSI code page
!    (CharLowerBuffA / CharUpperBuffA).
!
!  Debug version (the lines that start with ?)
!  - fix: three trace lines (in findPos, matchAll and split) sliced the text of
!    the match without looking whether the match had any length, so a match of
!    no length at the end of the text stopped a debug build with "Index out of
!    range" (foo\K on 'foo'). They now trace "Zero Width Match".
!
!  - 203 tests added
!
!
! 2026-04-21 version 1.18
!  - change to allow leniency where group name is given as a number.
!    Some regex engines allow an alternative syntax ${1} as a numbered
!    reference so that has been implemented now in VitRegex in addition to the
!    normal $1 form.
!
!  - fix bug where variable lookbehind was not constraining end position.
!    The lookbehind sub-match needed a hard end position constraint passed into
!    tryMatch. This required a new optional parameter on tryMatch such that the
!    candidate start position *and* the required end position are both enforced.
!
!  - lots more tests added
!
!
! 2026-04-16 version 1.17
!  - minor optimisation in findPos - code on pure-literal fast path was checking
!    for kAnchorPos but pure literal patterns cannot contain \K, so kAnchorPos
!    is always 0 here so simplified code.
!
!  - improved analyseLiteralSuffix to look inside closing groups.  Previously
!    the backward scan in analyseLiteralSuffix did a break on any non-literal
!    token, including ")". This has been improved to prepend mandatory
!    non-alternating groups containing only simple literals.  This is similar
!    to what we did recently in analyseLiteralPrefix, but in reverse order.
!
!  - fix problem where {n,0} quantifier became {n,} (infinite) whereas it
!    should have thrown an error of max < min where min > 0
!
!  - improvement/optimisation: analyseMinLength called scanForAlternation
!    without an upper bound and hence potentially did more work than needed.
!    (it still got the correct answer but could take longer)
!
!  - optimisation: analyseFirstCharSet, in the non-top-level-alternation scan
!    loop (non-alternation path) it previously bailed out on \K, \z, and \Z
!    whereas these can in fact be optimised as the first character is known.
!
!  - When a group has a {0} or {0,0} quantifier (meaning it would never match
!    anything as zero repetitions required and zero allowed), we remove the
!    group and issue a warning message. Previously we also decremented
!    self.groupCounter when we deleted the "zero times" group. Note that
!    following groups retain their position numbers and this is their
!    "groupID". There is a check near the start of MatchAll that checks the
!    (optional) groupNumber passed in to make sure it doesn't exceed
!    self.groupCounter. Hence I have decided it is best *not* to decrement
!    self.groupCounter when deleting any dodgy "zero times" groups so that
!    subsequent groups will always still work fine and not be rejected as
!    having too high an ID. Note: Improved warning message when {0} is
!    applied to a group so it now explicitly notes that group numbers after
!    the removed group are unaffected.
!
!  - when skipping zero-width tokens be sure to include E ('$')
!
!  - added zeroWidthTokenBitmap to speed checking for zero width tokens
!    so:
!
!    case z
!    of 78 orof 69 orof 66 orof 86 orof 75 orof 80 orof 84 orof 74 orof 70
!
!    replaced by:
!
!    if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
!
!  - in v1.07 change for PCRE compatibility, we altered ^ and $ (multiline)
!    to correctly treat only <10> and <13> as line separators but . (when
!    ~dotAll) still excluded 10 to 13 (LF, VT, FF, CR).  This was altered to
!    only specifically exclude 13 (CR) and 10 (LF) for both consistency and
!    PCRE compatibility.
!
!
! 2026-04-13 version 1.16
!  - where there were invalid character-class ranges like [z-a] or [7-4] or
!    [\x61-\x41] the code silently matched nothing as the bitmap setting loop
!    would not execute and those characters were silently excluded. I decided
!    that this could lead to hard-to-diagnose bugs for users so the compiler
!    has been changed to throw an error and the compilation fails hence forcing
!    the user (programmer) to correct the regex.  The message is of the form:
!     [VitRegex.compileRegex] Invalid character class range:
!            start ('zz') > end ('xx') in: <regex>
!    where zz and xx are the decimal values of the characters.
!
!  - in extended mode comments are skipped (ie. between # and EOL).  The code
!    for this has been tightened up to consume LF after CR in CRLF typical
!    Windows style EOL character pair.
!
!  - also in extended mode we now skip unescaped whitespace (space, tab, CR,
!    LF) inside character classes
!
!  - previously nested named groups with the same name were not reported as a
!    compile error.  We now check for duplicate named groups outside of
!    alternation and give a compile error when found.  Note that PCRE allows
!    duplicate named groups in alternation branches ((?<n>...) | (?<n>...))
!    which seems reasonable so we have adopted the same approach here.
!
!  - new helper method mergeTokenFirstChars(pTarget) which ORs current token's
!    first-char bits into passed pTarget (32-byte bitmap).  This is called from
!    four places in analyseFirstCharSet and serves to remove code duplication
!    and guarantee a consistent approach across all paths. Note: all paths use
!    tmpBitmap as the intermediate accumulator and the caller ORs tmpLongs into
!    mergedLongs. For the 'G' group cases in the top-level alternation path,
!    each inner branch is OR'd into tmpBitmap via the helper (since the helper
!    itself uses OR, multiple inner branches accumulate correctly), then the
!    outer merge handles tmpBitmap -> mergedBitmap as normal.
!
!  - improvements to required tokens search logic where a prefix is found
!    in order to more often avoid going into tryMatch due to earlier rejection.
!
!  - if start position for split() is beyond the end of the data (including
!    empty data) simply return one blank line
!
!  - performance improvements in split() where splitting on a pure literal but
!    not starting at position 1.  We can use st.findChars directly in a loop
!    rather than falling back to using vr.findPos (which has more overheads,
!    including initialiseMatchGroups, the recursion depth reset, all the
!    optimisation checks, and the tryMatch call itself).  Also when doing a
!    noCase split, we can still use st.findChars but on the lowered text copy.
!
!  - enhancement to analyseLiteralPrefix so that phase 2 now handles both bare
!    literals (as before) *and* mandatory non-alternating groups containing
!    only simple literals. So (A) (B) can now yield prefix "A B" not just "A "
!
!  - enhancements in findPos when searching for required tokens.  We store
!    the position of the first one found so we do not have to search again
!    for all the required tokens if a subsequent search starts prior to
!    this first required token match in the haystack.
!
!  - added further comments in the code to aid future maintenance
!
!  - in the debug/tracing version there are traces for each call of tryMatch.
!    There are 53 of these:
!         5 from findPos and 48 recursive calls from tryMatch itself.
!    These 53 calls have had some descriptive comments added to aid tracing
!    the code.
!
!  - change mergeTokenFirstChars to use 8 long operations rather than 32 byte
!    operations for 'C' character classes.
!
!  - new optimisation in analyseRequiredToken as I realised that nextAltIndex
!    on the opening ( token is already set by linkPatterns (Pass 3) to the
!    position of the first | directly inside the group. If it is > 0 there is
!    alternation whereas if it is 0 there is none. This enables us to avoid
!    calls to scanForAlternation for every mandatory group it encounters.
!    scanForAlternation does a linear scan of the group contents so it is
!    good to avoid this by short-circuiting it in the common case where a
!    group does not contain alternation.
!
! 2026-04-01 version 1.15
!  - do not do analyseLiteralSuffix when in multiline mode as it is not used as
!    $ matches line endings not just absolute end.  Computing suffix might risk
!    spuriously clearing literalPrefix when prefix=suffix.  While this would not
!    create a wrong answer it would remove an optimisation and slow things down.
!
!  - fixed missed optimisation in analyseFirstCharSet, non-alternating group
!    section - needed to add one so
!       x = self.patterns.linkIndex + 1
!    rather than
!       x = self.patterns.linkIndex
!    as the loop was fetching the assertion's closing ) token (type G), which
!    is *not* in the consuming-token case list hence the correct first
!    character set was never computed.  Note this was a performance miss, not
!    a correctness bug - the engine still produced correct results, just
!    without the position-skipping optimisation.
!
! 2026-03-31 version 1.14
!  - in analyseFirstCharSet, the test for "of 81" ('Q') was lumped in with
!    simple zero-width tokens that just need tokenPos += 1. But 'Q' assertions
!    have a body that extends to its linkIndex. So just incrementing tokenPos by
!    one walked INTO the assertion content, not past it, causing the first
!    character of the assertion's body to be mistakenly used as the first char
!    of the branch. Kudos to Claude for noticing this bug.  It was introduced
!    in vers 1.04 and had been hiding in plain sight since then. (I've now
!    added specific tests for this to guard against any future regression).
!
!  - in yesterday's Version 1.13 in the new "of 71 code",
!    self.scanForAlternation(tokenPos + 1) was not bounded by (closingPos - 1)
!    and could therefore potentially find an outer | and take the "alternating
!    group" path for a non-alternating group like "(cat)" in "(cat)|dog".
!  - note this did *not* create a bug as the alternating path has
!    getNextAlt(x, closingPos) properly bounded so it was ultimately handled
!    correctly, if somewhat serendipidously rather than by design.  You gotta
!    get lucky some times <g>. Still, I decided it was better to "do it right"
!    so have added an extra parameter, pEndPos, to scanForAlternation.
!
!    So:
!        scanForAlternation    Procedure(long pStartPos), bool
!    is now
!        scanForAlternation    Procedure(long pStartPos, long pEndPos=0), bool
!
!    so when pEndPos is zero (the default when not supplied), which is the case
!    when currently called from analyseLiteralPrefix, analyseFirstCharSet (the
!    non-"of 71" paths) and findPos, it will continue to scan to the end of
!    the pattern as before.
!
! 2026-03-30 version 1.13
!  - fixed an "off by one" error in POSIX character classes inside bracket
!    expressions that was introduced in vers 1.05 - we were advancing one
!    character too few for the next loop iteration.
!
!  - previously in analyseFirstCharSet I had a statement at the bottom
!    "Non-alternating groups would require recursive analysis - skip for now"
!    This was intended as something to come back to at a later date (and that
!    later date is now). That's a roundabout way of saying I had forgotten all
!    about it until now <g>.  The code has now been extended to cover this as
!    previously a non-alternating group with something like say "(\d+)foo" or
!    "([A-Z]+):" as the first token meant the first-character optimisation
!    was not done but completely skipped. We now do this by looking at the
!    first token inside the group.
!
!  - found another similar comment in analyseFirstCharSet:
!     ! Merge this token's first chars into merged set
!     ! (Simplified: just handle literals and char classes for now)
!    This meant that patterns like \d, \w, \R, etc were not optimised as the
!    group-alternation only handled L (literals) and C (Character classes).
!    The code has now been expanded to do a full optimisation.
!
!  - and found yet another similar earlier comment again in analyseFirstCharSet:
!     ! Groups are complex - could contain alternation, optional elements, etc.
!     ! For now, skip optimisation if branch starts with a group
!     ! (Could be enhanced later to recursively analyse the group)
!    So again the time has come to flesh this out for a fuller optimisation.
!    Note that this is in the top-level alternation branch-scanning loop
!    (where scanForAlternation(1) is true), and up to now it aborted entirely
!    whenever a top-level branch started with a group so things like
!    "(cat|dog)|fish" or "(\d+)|abc" were not optimised - but they are now.
!
! 2026-03-29 version 1.12
!  - changes in linkPatterns() to replace queue       (StackQ)
!                                    with vitDynaLong (bracketPos)
!  - minor formatting changes and fixes here and there throughout
!
! 2026-03-28 version 1.11
!  - lowered default maxRecursionDepth from 4096 to 3500.
!  - on stress testing VitRegex I found that (for some currently unknown
!    reason) there seems to be a *lower* stack limit in programs compiled in
!    release mode compared to debug mode.  Note this is irrespective of the
!    stack size set in the IDE under Project Options. (Hence I am reducing the
!    default maxRecursionDepth to reduce likelihood of exhausting the stack
!    when user compiles in release mode.)
!  - remember you can alter the maxRecursionDepth in code if you think a
!    higher or lower limit is required - see docs S4.1 and S6.9
!
! 2026-03-27 version 1.10
!  - removed MatchesQueue from tryMatch (which is recursive and so a new
!    queue was created at each level of recursion)
!  - MatchesQueue was replaced by new Class VitDynaLong which is a dynamic
!    array of longs which expands if and when needed.
!  - this VitDynaLong class has simple set and get methods.
!  - the new posArray (of type VitDynaLong) is at the VitRegex level of
!    scope and so no new object is required for each call of tryMatch.
!  - tryMatch altered to have an extra parameter startMatchIdx which is
!    the number of entries in the VitDynaLong object *prior* to tryMatch
!    being called.
!  - further tryMatch and findPos debug tracing added (only visible in
!    the debug/tracing version)
!  - minor formatting changes in debugInfo
!
! 2026-03-24 version 1.09
!  - cache lowerText when findPos is repeatedly called from matchAll where
!    there is a noCase search.  So rather than get ST from pool and copy text
!    and lower it on each call to findPos, it is done just once in matchAll.
!  - there is a new bool class property lowerTextNeeded which is set at compile
!    time to alert us if a lowered copy of the text (haystack) is required.
!  - applied the same lowerText optimisation to both Replace() and Split()
!  - improvements in greedy backtracking in tryMatch: added branchEnd to cap
!    patternEnd to current branch.
!
! 2026-03-22 version 1.08
!  - changes in tryMatch to replace six bools with one byte.
!    bools are equated to long so this change reduces 24 bytes to one and while
!    a saving of 23 bytes sounds like no big deal, you need to remember that
!    tryMatch is recursive.  We have a maximum recursion depth (that you can
!    alter) where the default for maxRecursionDepth is 4096.  So at a depth of
!    4096 this would save 94,208 bytes - so no longer trivial - and hence
!    relieves pressure on the stack (and even more so if you decide to increase
!    the allowable recursion depth).
!    See the 7 bitmap equates in VitRegex.inc all prefixed tM_ for "tryMatch".
!
!    There are two potential downsides with this change:
!
!    - slightly longer runtime as we need to isolate and set or get individual
!      bits.  Clarion's bit operations are so fast that this time is negligible.
!      Furthermore we (that's the royal "we") have been able to combine some
!      checks by pre-merging bitmaps so using
!         tM_atomicOrLazy equate(2Ch) ! bits 2|3|5
!                                     ! qIsLazy | qIsAtomic | isAtomicGroup
!      where, for example, we previously had three checks
!          ~qIsAtomic and ~isAtomicGroup and ~qIsLazy
!      we can now do it in one check
!          ~band(flags, tM_atomicOrLazy)
!      so it is possible that on balance things net out timewise or even
!      possible that the new code is actually a *tiny* bit faster.
!
!    - more complex code.  Unfortunately a side effect of optimising is often
!      an increase in code complexity which makes things harder to understand
!      and therefore maintain. To mitigate this it is often good to increase
!      comment density (both for others and your future self). Here I have
!      maintained the old "equivalent" code as a comment to the right on each
!      line so one can (hopefully) quickly understand what is going on.
!
! 2026-03-21 version 1.07
!  - Change to allow \Z to handle a trailing lone CR (for old Mac files)
!  - Claude informed me that "most" regex engines' multiline mode only treats
!    \n (10) and \r (13) as line separators for ^/$, not VT (11) or FF (12).
!    VitRegex previously allowed for LF, VT, FF, CR so this has been changed
!    to just CR 13 and LF 10 for modern PCRE compatibility.
!  - in the previous version we did an optimisation on Lazy \R backtracking. I
!    realised we could do exactly the same on Greedy case and implemented it.
!  - in previous version (1.06) there was a change "check escaped literals are
!    in list '\[](){{}.*+?|^$' otherwise give warning but still treat
!    following char as a literal".  I now have found in
!      https://en.wikipedia.org/wiki/Perl_Compatible_Regular_Expressions
!    that "any non-alpha-numeric character may be escaped to mean its literal
!    value by prefixing a \ (backslash) before the character." so the warning
!    has been relaxed and only now occurs for alpha-numeric chars (that haven't
!    already been processed due to having a special meaning).
!
! 2026-03-16 version 1.06
!  - Change to returnStToPool to return null rather than set object ref to null
!    and also free value and lines queue on returning object to the pool
!  - optimisation of setting bitmaps for character classes - more cases where
!    we now do it in longs rather than bytes (so 8 operations rather than 32)
!  - check escaped literals are in list '\[](){{}.*+?|^$' otherwise give
!    warning but still treat following char as a literal
!  - optimise some code relating to recently added POSIX support
!  - some code cleanup and combining of separate tests
!  - now testing for Trailing backslash at end of pattern which will now
!    make compile fail with error:
!        '[VitRegex.compileRegex] Trailing backslash at end of pattern'
!  - check that pStart=1 before calling st.split() on pure literal noCase path
!  - optimisation: findPos:  remove redundant get(self.patterns, 1)
!  - optimisation: tryMatch: lazy \R re-walked from textPos every iteration,
!    but we can just use scanPos which is already tracking the exact
!    cumulative position.
!  - optimisation: ESCAPE SEQUENCES: use pre-calculated global bitmaps wherever
!    possible and add missing cases ('H', 'I', 'X', 'Y', 'Z')
!  - optimisation: analyseMinLength: in several places where it was getting
!    complex this simply threw up its arms and said "too complex" and took a
!    minimal conservative count.  This is now more sophisticated and uses
!    analyseSubPatternLengths to accurately calculate lengths for nested groups.
!    Note this does *not* alter the seach results but speeds things up by
!    allowing findPos to reject any text that is "too short" immediately.
!
! 2026-03-15 version 1.05
!  - Added support for POSIX character classes inside bracket expressions.
!  - Supported classes: [:digit:], [:alpha:], [:alnum:], [:space:], [:blank:],
!    [:lower:], [:upper:], [:xdigit:], [:punct:].
!  - Optimised POSIX compilation using pre-calculated 256-bit bitmaps.
!
! 2026-03-14 version 1.04
!  - added new anchors as suggested by MarkS.
!   \A (absolute start anchor),
!   \z (absolute end anchor),
!   \Z (end or before final newline anchor),
!   \G (contiguous/previous-match-end anchor)
!
! 2026-03-13 version 1.03
!  - couple of fixes and minor optimisations
!  - added remainingIters to groupStackQType used for iterations remaining
!    where we have {n} exact repeats
!
! 2026-03-11 version 1.02
!  - limit quantifier specs to less than a million (999999 is plenty)
!  - fix:  []] means "character class containing ]" as the first character
!          inside [...] should be treated as the literal ], not the closing
!          bracket. Fixed so now []] matches ] and [^]] matches anything except ]
!  - analyseMinLength previously bailed out when it hit top-level alternation
!    considering it "too complex".  This is fixed now to track minimum length
!    across *all* branches and use the smallest.
!  - fix: regex ^a(bc+|b[eh])g|.h$ on 'abh' should match bh
!  - fix: potential "nested groups" catastrophic backtracking problem
!
! 2026-03-10 version 1.01 - bugfix release (thanks to MarkS.)
!
! 2026-03-05 version 1.0 - first public release
!
! 2026-02-06 version initial beta 1
!
MEMBER

  Include('VitRegex.inc'),ONCE
  Include('StringTheory.inc'),ONCE

  map
    module ('')
      vrToLower (byte char), byte, name('Cla$isftoLower'),dll(DLL_Mode)
      vrToUpper (byte char), byte, name('Cla$isftoUpper'),dll(DLL_Mode)
      vrMemCmp  (long buf1,  long buf2, unsigned count), long, name('_memcmp'),dll(DLL_Mode)
      vrMemiCmp (long buf1,  long buf2, unsigned count), long, name('_memicmp'),dll(DLL_Mode) ! case insensitive
      vrMemSet  (long dest,  long char, unsigned count), long, proc, name('_memset'),dll(DLL_Mode)
     !vrMemCpy  (long dest,  long src,  unsigned count),pascal,name('RtlMoveMemory')
    end
    module ('user32')
      vrCharLowerBuff (long lpsz, ulong cch), ulong, pascal, raw, proc, name('CharLowerBuffA')
      vrCharUpperBuff (long lpsz, ulong cch), ulong, pascal, raw, proc, name('CharUpperBuffA')
    end
    vrFoldInit ()                                       ! fills foldLower and foldUpper (once)
    vrFoldCmp  (long buf1, long buf2, long count), long ! case insensitive compare: 0 = the same
    vrFindNoCase (*string pText, long pStart, *string pNeedle), long
    vrLowerSt  (StringTheory pSt)                       ! lower case in place
  end

! Case mapping. ONE mapping is used everywhere a pattern is matched without regard to case: the one Windows gives
! for the system's ANSI code page, so that (?i) knows the accented letters too (in Windows-1252 an e-acute and an
! E-acute, for instance). foldLower[c+1] is the case key of character c (its lower case - see vrFoldInit for a code page
! where Windows lowers two letters of one case set to different letters), foldUpper[c+1] its upper case.
foldLower            string(256),static
foldUpper            string(256),static
foldMixed            byte(0),static                     ! a case set whose letters Windows lowers to different letters: vrLowerSt maps each byte by foldLower too

! The case tables are filled when the program (or the DLL that holds VitRegex) starts: Clarion constructs this
! module-level object then, on the main thread, before any thread can make a VitRegex object. After that the tables
! are only read, so they need no lock. A VitRegex object declared GLOBAL in the program can be constructed before
! this module's data is set up, which then blanks the tables again: so this object always fills them, and an
! object's constructor fills them too while they are blank (judged by the upper case of a, which every ANSI code
! page has as A).
vrFoldStart          class
Construct              procedure()
                     end

! Pre-calculated character class bitmaps (256 bits = 32 bytes)
wordCharBitmap       string('<0,0,0,0,0,0,255,3,254,255,255,135,254,255,255,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
wordCharLongs        long,dim(8),over(wordCharBitMap)
digitBitmap          string('<0,0,0,0,0,0,255,3,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
digitLongs           long,dim(8),over(digitBitMap)
whitespaceBitmap     string('<0,38,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
whitespaceLongs      long,dim(8),over(whitespaceBitmap)
hWhitespaceBitmap    string('<0,2,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0>'),static
hWhitespaceLongs     long,dim(8),over(hWhitespaceBitmap)
vWhitespaceBitmap    string('<0,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
vWhitespaceLongs     long,dim(8),over(vWhitespaceBitmap)

! Zero-width token bitmap for fast isZeroWidthToken check
! Covers: N(^) E($) B(\b) V(\B) K(\K) P(\A) T(\z) J(\Z) F(\G)
zeroWidthTokenBitmap string('<0,0,0,0,0,0,0,0,100,76,81,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static

! POSIX specific bitmaps
alphaBitmap          string('<0,0,0,0,0,0,0,0,254,255,255,7,254,255,255,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
alnumBitmap          string('<0,0,0,0,0,0,255,3,254,255,255,7,254,255,255,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
lowerBitmap          string('<0,0,0,0,0,0,0,0,0,0,0,0,254,255,255,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
upperBitmap          string('<0,0,0,0,0,0,0,0,254,255,255,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
xdigitBitmap         string('<0,0,0,0,0,0,255,3,126,0,0,0,126,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
blankBitmap          string('<0,2,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
punctBitmap          string('<0,0,0,0,254,255,0,252,1,0,0,248,1,0,0,120,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static

!===============================================================================
! vrFoldInit - fill the two case tables from Windows (system ANSI code page)
!===============================================================================
vrFoldInit  Procedure()
lowTab  string(256),auto
upTab   string(256),auto
keyTab  string(256),auto
setOf   byte,dim(256),auto ! the smallest code of each character's case set
mixed   byte,dim(256)      ! 1 at the smallest code of a set whose members Windows lowers to different letters
x       long,auto
k       long,auto
moved   long,auto
  code
  loop x = 1 to 256
    lowTab[x] = chr(x - 1)
  end
  upTab = lowTab
  vrCharLowerBuff(address(lowTab), 256)
  vrCharUpperBuff(address(upTab), 256)
  lowTab[1] = chr(0) ! character 0 stays character 0
  upTab[1] = chr(0)
  ! the case sets: a character, its lower case and its upper case belong together
  loop x = 1 to 256
    setOf[x] = x - 1
  end
  loop
    moved = false
    loop x = 1 to 256
      k = setOf[x]
      if setOf[val(lowTab[x]) + 1] < k then k = setOf[val(lowTab[x]) + 1].
      if setOf[val(upTab[x]) + 1] < k then k = setOf[val(upTab[x]) + 1].
      if setOf[x] <> k then setOf[x] = k ; moved = true.
      if setOf[val(lowTab[x]) + 1] <> k then setOf[val(lowTab[x]) + 1] = k ; moved = true.
      if setOf[val(upTab[x]) + 1] <> k then setOf[val(upTab[x]) + 1] = k ; moved = true.
    end
    if ~moved then break.
  end
  loop x = 1 to 256
    if lowTab[x] <> lowTab[setOf[x] + 1] then mixed[setOf[x] + 1] = 1.
  end
  ! the key: the Windows lower case, or in a mixed set the set's smallest code
  k = false
  loop x = 1 to 256
    if mixed[setOf[x] + 1]
      keyTab[x] = chr(setOf[x])
      k = true
    else
      keyTab[x] = lowTab[x]
    end
  end
  foldMixed = k
  foldLower = keyTab
  foldUpper = upTab

!===============================================================================
! vrFoldStart.Construct - fill the case tables when the program starts
!===============================================================================
vrFoldStart.Construct  Procedure()
  code
  vrFoldInit() ! always: see the note above vrFoldStart

!===============================================================================
! vrFoldCmp - compare two pieces of memory without regard to case
!===============================================================================
! Returns 0 when they are the same, not 0 when they differ (as _memicmp does).
! _memicmp is asked first: it is fast and knows A-Z. Only when it says "differ"
! are the bytes looked at through the case table, which also knows the letters
! above 127 - and that look stops at the first byte that really differs.
!===============================================================================
vrFoldCmp  Procedure(long buf1, long buf2, long count)
x   long,auto
b1  byte,auto
b2  byte,auto
  code
  if vrMemiCmp(buf1, buf2, count) = 0 then return 0.
  loop x = 0 to count - 1
    peek(buf1 + x, b1)
    peek(buf2 + x, b2)
    if b1 <> b2 and foldLower[b1 + 1] <> foldLower[b2 + 1] then return 1.
  end
  return 0

!===============================================================================
! vrFindNoCase - find a lowered text in a text, without regard to case
!===============================================================================
! Returns the first place at or after pStart where pNeedle (already lowered by vrLowerSt) stands in pText without
! regard to case, or 0. It looks only as far as that place, so a loop of findPos calls along one text costs as much
! as one walk over it (lowering a copy of the text on every call made such a loop slow with the square of the
! length).
!===============================================================================
vrFindNoCase  Procedure(*string pText, long pStart, *string pNeedle)
x     long,auto
last  long,auto
first string(1),auto
  code
  last = size(pText) - size(pNeedle) + 1
  if pStart < 1 then pStart = 1.
  first = pNeedle[1]
  loop x = pStart to last
    if foldLower[val(pText[x]) + 1] <> first then cycle.
    if size(pNeedle) = 1 or vrFoldCmp(address(pText) + x, address(pNeedle) + 1, size(pNeedle) - 1) = 0 then return x.
  end
  return 0

!===============================================================================
! vrLowerSt - lower case a StringTheory value in place, by the same mapping
!===============================================================================
vrLowerSt  Procedure(StringTheory pSt)
x  long,auto
  code
  if pSt._dataEnd < 1 then return.
  vrCharLowerBuff(address(pSt.valuePtr), pSt._dataEnd)
  if foldMixed ! a set Windows lowers to different letters: to its key
    loop x = 1 to pSt._dataEnd
      pSt.valuePtr[x] = foldLower[val(pSt.valuePtr[x]) + 1]
    end
  end

!===============================================================================
! VitRegex.construct - Constructor
!===============================================================================
! Initializes all queues and StringTheory objects.
!===============================================================================
vitRegex.construct Procedure()
!===============================================================================
  code
  self.maxRecursionDepth = 3500                ! an object made with NEW does not get the initial values of the CLASS data,
  self.maxFlowSteps      = 100000              ! so the limits are set here as well (with 0 almost no pattern could match)
  self.maxMatchSteps     = 10000000
  self.stPool           &= new stPoolQType     ! Object pool for StringTheory reuse
  self.patterns         &= new patternQType    ! Compiled pattern tokens
  self.matchGroups      &= new matchGroupQType ! Match results (remember: [1]=Group 0, [2]=Group 1, etc.)
  self.groupStack       &= new groupStackQType ! Backtracking stack
  self.posArray         &= new VitDynaLong     ! dynamic array of position longs
  self.capArray         &= new VitDynaLong     ! the captures saved by the match of a group one repetition at a time

  self.lastError        &= new StringTheory    ! Error messages
  self.compiledPattern  &= new StringTheory    ! Stores original pattern
  self.stTmp            &= new StringTheory    ! Temp workspace
  self.groupNames       &= new StringTheory    ! Named groups ([1]=name for Group 1, [2]=Group 2, etc.)
  self.literalPrefix    &= new StringTheory
  self.literalSuffix    &= new StringTheory
  self.requiredToken    &= new StringTheory
  if foldUpper[98] <> 'A' then vrFoldInit().   ! the case tables are still blank (see the note above vrFoldStart)

!===============================================================================
! VitRegex.destruct - Destructor
!===============================================================================
! Cleans up all allocated memory.
! IMPORTANT: Disposes stPool LAST to ensure pattern values are returned first.
!===============================================================================
vitRegex.destruct Procedure()
!===============================================================================
x long,auto
  code
  ! Free pattern values (RETURNS StringTheory objects to pool)
  self.freePatterns()
  dispose(self.patterns)

  ! Dispose queues
  dispose(self.matchGroups)
  dispose(self.groupStack)

  ! Dispose VitDynaLong objects
  dispose(self.posArray)
  dispose(self.capArray)

  ! Dispose StringTheory objects
  dispose(self.lastError)
  dispose(self.compiledPattern)
  dispose(self.stTmp)
  dispose(self.groupNames)
  dispose(self.literalPrefix)
  dispose(self.literalSuffix)
  dispose(self.requiredToken)
  dispose(self.passedText)
  dispose(self.lowerText)

  ! Clear out stPool LAST (after all pattern values returned)
  loop x = 1 to records(self.stPool)
    get(self.stPool,x)
    dispose(self.stPool.st)
  end
  dispose(self.stPool)

!===============================================================================
! VitRegex.freePatterns - Release Pattern Memory
!===============================================================================
! RETURNS all StringTheory objects in patterns to the pool for reuse.
! This is a memory optimisation to avoid constant allocation/deallocation.
!===============================================================================
vitRegex.freePatterns  Procedure()
!===============================================================================
x long,auto
  code
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)
    ! Return the StringTheory to the pool (don't dispose it)
    self.patterns.value &= self.returnStToPool(self.patterns.value)
  end
  free(self.patterns)

!===============================================================================
! VitRegex.initialiseMatchGroups - Reset Match Positions
!===============================================================================
! Clears startPos and endPos but KEEPS groupID intact.
! Used before each match attempt to reset state while preserving structure.
!===============================================================================
vitRegex.initialiseMatchGroups  Procedure()
!===============================================================================
x             long,auto
  code
  loop x = 1 to records(self.matchGroups)
    get(self.matchGroups, x)
    self.matchGroups.startPos = 0    ! Reset to "not matched"
    self.matchGroups.endPos = 0      ! Reset to "not matched"
    put(self.matchGroups)
  end

!===============================================================================
! VitRegex.start - Reset All State
!===============================================================================
! Prepares the engine for a new pattern compilation.
! Clears all previous state including patterns, groups, and mode flags.
!===============================================================================
vitRegex.start  Procedure()
!===============================================================================
  code
  self.freePatterns()                  ! Return StringTheory objects to pool
  free(self.matchGroups)               ! Clear match results
  free(self.groupStack)                ! Clear backtracking stack

  self.compiledPattern._dataEnd = 0    ! free()     ! Clear stored pattern
  self.lastError._dataEnd = 0          ! free()     ! Clear errors
  self.groupNames.freeLines()          ! Clear named groups lines

  ! Reset counters and flags
  self.groupCounter = 0
  self.reqdTok1Pos  = 0
  self.noCase       = false
  self.multiLine    = false
  self.dotAll       = false
  self.extendedMode = false

  self.literalPrefix._dataEnd = 0      ! free()
  self.literalPrefixNoCase  = false
  self.literalSuffix._dataEnd = 0      ! free()
  self.literalSuffixNoCase  = false
  self.requiredToken.free(true)        ! value and the lines queue (the required tokens are kept in the lines)
  self.requiredTokenNoCase :=: false   ! clear the array
  self.minMatchLength = 0              ! Reset minimum match length
  clear(self.firstCharSet,-1)          ! Reset first character set bitmap
  self.hasFirstCharSet = false         ! Reset first char set flag
  self.isPureLiteral   = false
  self.lowerTextNeeded = false

!===============================================================================
! VitRegex.compileRegex (overloads)
!===============================================================================
vitRegex.compileRegex  Procedure(string pRegex)
!===============================================================================
  code
  return self.compileRegex(pRegex)

vitRegex.compileRegex  Procedure(StringTheory pRegex)
  code
  return self.compileRegex(pRegex.getValuePtr())

!===============================================================================
! VitRegex.compileRegex - Main Pattern Compiler
!===============================================================================
! Converts a regex pattern string into internal token-based representation.
!
! COMPILATION PROCESS:
! 1. Parse pattern character by character
! 2. Identify tokens (literals, special chars, groups, etc.)
! 3. Handle escape sequences (\d, \w, \s, etc.)
! 4. Process inline modifiers (?i), (?m), (?s), (?x)
! 5. Track groups and assign group IDs
! 6. Store named groups with proper indexing
! 7. Build patterns queue with all tokens
!
! INDEXING:
!   - matchGroups[1] = Group 0 (full match) - created here
!   - matchGroups[2] = Group 1 - created when first group compiled
!   - groupNames[1] = name for Group 1 (not Group 0!)
!   - groupNames is padded with empty lines to align with groupID
!
! RETURNS true on success, false on error (check lastError for details)
!===============================================================================
vitRegex.compileRegex  Procedure(*string pRegex)
!===============================================================================
x                        long, auto
y                        long, auto
z                        long, auto
len                      long, auto
c                        string(1),auto
b                        byte,over(c)
c1                       string(1),auto
b1                       byte,over(c1)
tokenType                string(1),auto
tokenValue               StringTheory,static,thread
inEscapeSequence         long(false)
bracketCount             long(0)
quantEnd                 long,auto
isAtomic                 bool,auto
thisGroupID              long,auto
thisGroupName            StringTheory,static,thread
isCapturing              bool,auto
isAssertion              bool,auto
isNegated                bool,auto
assertionType            string(3),auto
foundGroup               long,auto
refNum                   long,auto
nameEnd                  long,auto
hx1                      long,auto
hx2                      long,auto
closingBracket           long,auto
! keyBits / keyBytes: the case keys of a class's members
keyBits                  string(32),auto
keyBytes                 byte,dim(32),over(keyBits)
tmpBitmap                string(32),auto
tmpBitmapBytes           byte,dim(32),over(tmpBitmap)
tmpBitmapLongs           long,dim(8),over(tmpBitmap)
posixMap                 &string
flagStack                vitDynaLong ! the four modes in force at each open bracket
dupAlt                   bool,auto   ! two groups of one name: a | between them at their level
nmPos                    long,auto   ! a place in a group name: letters, digits and _ only
fwdNames                 bool(false) ! a \k<name> read before its group: looked up when the whole pattern is read
quantRecs                long(0)     ! the number of tokens when the last quantifier was read: a quantifier straight after it repeats nothing
afterModifier            bool(false) ! the last thing read was a mode change such as (?i): a quantifier straight after it has nothing to repeat
lineBreakDot             bool(false) ! the token is \N: a dot that never matches a line break
modOff                   bool,auto   ! in (?i-s): the flags after the - are turned off
afterDigit               long,auto   ! in braces: 1 just after a digit, 2 after a digit and a blank
lookEnd                  bool,auto   ! set by isLookaroundEnd: token y is the ) of a lookahead or lookbehind
nest                     long,auto   ! isLookaroundEnd: brackets open between token y and the token looked at
lookTok                  long,auto   ! isLookaroundEnd: the token looked at
  code
? self.stTmp.trace('================================')
? self.stTmp.trace('[VitRegex] Compiling pRegex: ' & pRegex)

  if ~address(pRegex) or size(pRegex) < 1
    self.start()                                                                         ! nothing is compiled now: the pattern compiled before this one is forgotten
    self.lastError.setValue('[VitRegex.compileRegex] Empty Regex sent to compile')
    self.lastError.trace()
    self.compilerRetCode = false
    return false
  end

  len = size(pRegex)

  ! Check if already compiled (optimisation to save re-doing it unnecessarily)
  ! The comparison is exact: a pattern that differs only by trailing spaces is a different pattern.
  if self.compiledPattern._dataEnd = len and self.compiledPattern.equals(pRegex, st:SimpleCompare) then return self.compilerRetCode.

  ! Reset all state
  self.start()

  ! Create matchGroups[1] for Group 0 (the full match)
  clear(self.matchGroups)
  add(self.matchGroups)        ! Position [1] = Group 0

  !-----------------------------------------------------------------------------
  ! MAIN COMPILATION loop - Process each character
  !-----------------------------------------------------------------------------
  loop x = 1 to len
    c = pRegex[x]

    ! Initialize token variables for this character
    tokenType = ''
    tokenValue._dataEnd = 0    !free()
    thisGroupID = 0
    thisGroupName._dataEnd = 0 !free()
    isCapturing = true
    isAtomic    = false
    isAssertion = false
    assertionType = ''

    !---------------------------------------------------------------------------
    ! ESCAPE SEQUENCE PROCESSING
    !---------------------------------------------------------------------------
    ! Handles backslash sequences like \d, \w, \s, \xNN, \k<Name>, etc.
    !---------------------------------------------------------------------------
    if inEscapeSequence
      case b                                                                             ! b is effectively val(c) as it is a byte over string(1)
      ! Digit class: \d matches [0-9]
      of 100 ; tokenType = 'D' ; tokenValue.setValue('\d')                               ! 'd'
      ! Word char class: \w matches [a-zA-Z0-9_]
      of 119 ; tokenType = 'W' ; tokenValue.setValue('\w')                               ! 'w'
      ! Whitespace class: \s matches space, tab, CR, LF
      of 115 ; tokenType = 'S' ; tokenValue.setValue('\s')                               ! 's'
      ! Word boundary: \b (zero-width assertion)
      of 98 ;  tokenType = 'B' ; tokenValue.setValue('\b')                               ! 'b'
      ! Generic line break: \R matches any newline sequence
      of 82 ;  tokenType = 'U' ; tokenValue.setValue('\R')                               ! 'R'
      ! NEGATED versions (uppercase)
      of 68 ;  tokenType = 'X' ; tokenValue.setValue('\D')                               ! 'D'  ! Non-digit
      of 87 ;  tokenType = 'Y' ; tokenValue.setValue('\W')                               ! 'W'  ! Non-word
      of 83 ;  tokenType = 'Z' ; tokenValue.setValue('\S')                               ! 'S'  ! Non-whitespace
      of 66 ;  tokenType = 'V' ; tokenValue.setValue('\B')                               ! 'B'  ! Non-word boundary
      of 75 ;  tokenType = 'K' ; tokenValue.setValue('\K')                               ! Reset match start: \K
      of 65 ;  tokenType = 'P' ; tokenValue.setValue('\A')                               ! 'A' - Absolute start anchor \A
      of 122 ; tokenType = 'T' ; tokenValue.setValue('\z')                               ! 'z' - Absolute end anchor \z
      of 90 ;  tokenType = 'J' ; tokenValue.setValue('\Z')                               ! 'Z' - End or before final newline \Z
      of 71 ;  tokenType = 'F' ; tokenValue.setValue('\G')                               ! 'G' - Contiguous/previous match end \G

      !-------------------------------------------------------------------------
      ! BACKREFERENCES: \1 through \9 (and \10, \11 etc)
      !-------------------------------------------------------------------------
      of 49 to 57                                                                        ! '1' to '9'
        tokenType = 'R'
        ! Multi-digit backreferences (\10, \12 ...) - but do not blindly
        ! max-munch every following digit.  PCRE rule: \1-\9 are always
        ! backreferences; a further digit is only absorbed while the running
        ! group number stays within the count of capturing groups seen so far
        ! (self.groupCounter).  Any surplus digits are left in the stream and
        ! the main loop then treats them as ordinary literals.
        ! e.g. (a)\10  with 1 group  ->  backref \1 followed by literal '0'
        !      ((..)x10 groups)\10   ->  single backref to group 10
        ! Note: VitRegex does not implement octal escapes, so where PCRE would
        ! fall back to octal for an out-of-range \NN we fall back to literals.
        y      = x                                                                       ! y = last digit position consumed so far
        refNum = val(pRegex[x]) - 48                                                     ! first digit always belongs to the backref
        loop while y < len
          case val(pRegex[y+1])
          of 48 to 57
            z = refNum * 10 + (val(pRegex[y+1]) - 48)
            if z > self.groupCounter then break.                                         ! would exceed groups seen so far - stop
            refNum = z
            y += 1
          else
            break
          end
        end
        tokenValue.setValue(pRegex[x : y])
        x = y

      !-------------------------------------------------------------------------
      ! STANDARD ESCAPES (\n, \r, \t, etc)
      !-------------------------------------------------------------------------
      of 110 ; tokenType = 'L' ; tokenValue.setValue('<10>')                             ! 'n' (Line Feed)
      of 114 ; tokenType = 'L' ; tokenValue.setValue('<13>')                             ! 'r' (Carriage Return)
      of 116 ; tokenType = 'L' ; tokenValue.setValue('<9>')                              ! 't' (Tab)
      of 97  ; tokenType = 'L' ; tokenValue.setValue('<7>')                              ! 'a' (Bell)
      of 101 ; tokenType = 'L' ; tokenValue.setValue('<27>')                             ! 'e' (Escape)
      of 102 ; tokenType = 'L' ; tokenValue.setValue('<12>')                             ! 'f' (Form Feed)
      of 48  ; tokenType = 'L' ; tokenValue.setValue('<0>')                              ! '0' (Null)

      ! Horizontal whitespace: \h matches space, tab, NBSP
      of 104 ; tokenType = 'H' ; tokenValue.setValue('\h')                               ! 'h'

      ! Vertical whitespace: \v matches LF, VT, FF, CR
      of 118 ; tokenType = 'I' ; tokenValue.setValue('\v')                               ! 'v'

      ! Any character but a line break: \N is a dot that never matches CR or LF, whatever (?s) says
      of 78 ;  tokenType = 'A' ; tokenValue.setValue('.') ;  lineBreakDot = true

      ! Not horizontal and not vertical whitespace: \H and \V are the classes [^\h] and [^\v]
      of 72                                                                              ! 'H'
        tokenType = 'C' ; tokenValue.setValue('\H')                                      ! (the class [\H], which is the same set)
        loop hx1 = 1 to 8
          tmpBitmapLongs[hx1] = bxor(hWhitespaceLongs[hx1], -1)
        end
      of 86                                                                              ! 'V'
        tokenType = 'C' ; tokenValue.setValue('\V')
        loop hx1 = 1 to 8
          tmpBitmapLongs[hx1] = bxor(vWhitespaceLongs[hx1], -1)
        end

      !-------------------------------------------------------------------------
      ! Hex Escape: \xNN
      !-------------------------------------------------------------------------
      ! Converts hex digits to character: \x41 = 'A'
      ! Highly optimised manual parser using bshift etc
      !-------------------------------------------------------------------------
      of 120                                                                             ! 'x' (hex)
        if x + 2 <= len
          hx1 = val(pRegex[x+1])
          hx2 = val(pRegex[x+2])

          ! Validate hex digits to prevent out-of-bounds calculations

          if ((hx1 >= 48 and hx1 <= 57) or (hx1 >= 65 and hx1 <= 70) or (hx1 >= 97 and hx1 <= 102)) and |
             ((hx2 >= 48 and hx2 <= 57) or (hx2 >= 65 and hx2 <= 70) or (hx2 >= 97 and hx2 <= 102))
            tokenType = 'L'
            if hx1 >= 97 then hx1 -= 87; elsif hx1 >= 65 then hx1 -= 55; else hx1 -= 48.
            if hx2 >= 97 then hx2 -= 87; elsif hx2 >= 65 then hx2 -= 55; else hx2 -= 48.
            tokenValue.setValue(chr(bshift(hx1, 4) + hx2))                               ! note: bshift 4 to multiply by 16
            x += 2                                                                       ! Skip the two hex digits
          else
            ! Invalid hex digits after \x - compile error
            self.lastError.setValue('[VitRegex.compileRegex] Invalid hex escape \x' & pRegex[x+1 : x+2] & ' at position ' & x-1 & ' in: ' & pRegex)
            self.lastError.trace()
            self.compilerRetCode = false
            return false
          end
        else
          ! \x at end of pattern with no digits - compile error
          self.lastError.setValue('[VitRegex.compileRegex] Incomplete hex escape at end of pattern in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end

      !-------------------------------------------------------------------------
      ! Named Backreference: \k<Name>
      !-------------------------------------------------------------------------
      ! References a previously captured named group
      ! Syntax: \k<groupname>
      !-------------------------------------------------------------------------
      of 107                                                                             ! 'k'
        if x < len and pRegex[x+1] = '<<'
          nameEnd = self.stTmp.findByte(62, x+2,,pRegex)                                 ! '>'
          if nameEnd > x+2
            ! A name holds only letters, digits and _
            loop nmPos = x+2 to nameEnd-1
              if ~self.isWordChar(pRegex[nmPos]) then break.
            end
            if nmPos < nameEnd
              self.lastError.setValue('[VitRegex.compileRegex] A group name may hold only letters, digits and _, at position ' & x-1 & ' in: ' & pRegex)
              self.lastError.trace()
              self.compilerRetCode = false
              return false
            end
            ! Extract the group name
            thisGroupName.setValue(pRegex[x+2 : nameEnd-1])

            ! Look up the group ID for this name
            foundGroup = self.getGroupIndex(thisGroupName.getValuePtr())
            if foundGroup
              ! Create backreference token with the group number
              tokenType = 'R'
              tokenValue.setValue(foundGroup)
              x = nameEnd
            else
              ! A group opened later in the pattern: the name is kept, behind a ?, and looked up at the end
              tokenType = 'R'
              tokenValue.setValue('?' & thisGroupName.getValue())
              x = nameEnd
              fwdNames = true
            end
            thisGroupName._dataEnd = 0                                                   !free()
          else
            ! No closing > found, or no name - compilation error
            self.lastError.setValue('[VitRegex.compileRegex] Named backreference at position ' & x-1 & ' has no name or no closing > in: ' & pRegex)
            self.lastError.trace()
            self.compilerRetCode = false
            return false
          end
        else
          ! Not followed by < : \k is only a named backreference
          self.lastError.setValue('[VitRegex.compileRegex] \k at position ' & x-1 & ' is not followed by <<name> in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end

      ! All other escaped characters: a letter or digit not handled above is refused, so that a pattern
      ! written for another engine (\p{L}, \Q...\E) does not quietly mean something else. Any other
      ! character escaped is that character.
      else
        if band(val(alNumBitmap[bshift(b, -3) + 1]), bshift(1, band(b, 7)))
          self.lastError.setValue('[VitRegex.compileRegex] Unknown escape sequence \' & c & ' at position ' & x-1 & ' in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end
        tokenType = 'L'
        tokenValue.setValue(c)
      end
      inEscapeSequence = false

    else
      !-------------------------------------------------------------------------
      ! EXTENDED MODE HANDLING: (?x)
      !-------------------------------------------------------------------------
      ! In extended mode:
      ! - Whitespace is ignored (unless escaped or in character class)
      ! - # starts a comment that continues to end of line
      ! This allows more readable regex patterns
      !-------------------------------------------------------------------------
      if self.extendedMode
        ! Skip whitespace characters
        case b                                                                           ! inlined code for: if self.isWhiteSpace(c) then cycle.
        of 32 orof 9 orof 13 orof 10 orof 11 orof 12                                     ! space tab CR LF VT FF
          cycle
        of 35                                                                            ! #
          ! Handle comments: # to end of line
          loop while x < len
            x += 1
            ! Stop at CR or LF
            c = pRegex[x]
            case b                                                                       ! val(pRegex[x])
            of 13                                                                        ! CR - also consume following LF if present (CRLF)
              if x < len and pRegex[x+1] = '<10>'
                x += 1
              end
              break
            of 10                                                                        ! LF
              break
            end
          end
          cycle
        end
      end

      !-------------------------------------------------------------------------
      ! quantifiers: * + ? {n,m}
      !-------------------------------------------------------------------------
      ! These modify the PREVIOUS token to repeat
      ! * = 0 or more (greedy)
      ! + = 1 or more (greedy)
      ! ? = 0 or 1 (greedy)
      ! *? = 0 or more (lazy - minimal matching)
      ! +? = 1 or more (lazy)
      ! ?? = 0 or 1 (lazy)
      ! *+ = 0 or more (possessive - no backtracking)
      ! ++ = 1 or more (possessive)
      ! ?+ = 0 or 1 (possessive)
      !-------------------------------------------------------------------------
      case b                                                                             ! val(c)
      of 42 orof 43 orof 63                                                              ! '*' orof '+' orof '?'
        y = records(self.patterns)
        if afterModifier                                                                 ! straight after (?i) and the like: a mode change cannot repeat
          self.lastError.setValue('[VitRegex.compileRegex] Quantifier "' & c & '" at position ' & x & ' has nothing to repeat in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end
        if y > 0
          ! Modify the PREVIOUS token's quantifiers
          get(self.patterns, y)

          ! ... which must be something that can repeat: not an opening bracket, not a | and not a position (^ $ \b \B \A \z \Z \G \K)
          if self.patterns.tokenType = 'O' or self.patterns.tokenType = 'Q' or           |
             instring(self.patterns.tokenType, 'NEBVKPTJF', 1, 1)           or           |
             (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
            self.lastError.setValue('[VitRegex.compileRegex] Quantifier "' & c & '" at position ' & x & ' has nothing to repeat in: ' & pRegex)
            self.lastError.trace()
            self.compilerRetCode = false
            return false
          end
          do isLookaroundEnd
          if quantRecs = y or lookEnd                                                    ! straight after a quantifier (a**), or on a lookaround ((?=a)?)
            self.lastError.setValue('[VitRegex.compileRegex] Quantifier "' & c & '" at position ' & x & ' has nothing to repeat in: ' & pRegex)
            self.lastError.trace()
            self.compilerRetCode = false
            return false
          end

          case b                                                                         !val(c)
          of 42 ; self.patterns.quantMin = 0 ; self.patterns.quantMax = -1               ! '*'  ! -1 means infinite
          of 43 ; self.patterns.quantMin = 1 ; self.patterns.quantMax = -1               ! '+'  ! -1 means infinite
          of 63 ; self.patterns.quantMin = 0 ; self.patterns.quantMax = 1                ! '?'
          end

          ! Check for lazy (?) or possessive modifier
          if x < len and pRegex[x+1] = '?'
            ! Lazy QUANTIFIER: match as few as possible
            self.patterns.isLazy = true
            x += 1
          elsif x < len and pRegex[x+1] = '+'
            ! Possessive QUANTIFIER: no backtracking allowed
            self.patterns.isAtomic = true
            x += 1
          end
          put(self.patterns)
          quantRecs = y
        else
          ! Quantifier at start of pattern with no preceding token - compile error
          self.lastError.setValue('[VitRegex.compileRegex] Quantifier "' & c & '" at position ' & x & ' has no preceding token in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end
        cycle                                                                            ! Don't create a new token for quantifiers

      !-------------------------------------------------------------------------
      ! COUNTED QUANTIFIER: {n,m}
      !-------------------------------------------------------------------------
      ! {n} = exactly n times
      ! {n,} = n or more times
      ! {n,m} = between n and m times
      ! Can be made lazy with ? or possessive with +
      !-------------------------------------------------------------------------
      of 123                                                                             ! {                                                    ! this is '{{' where {{ represents a single {
        y = records(self.patterns)
        ! A counted quantifier straight after an opening bracket, a | or a mode change such as (?i) has nothing to
        ! repeat: it is literal text, as at the start
        if afterModifier then y = 0.
        if y > 0
          get(self.patterns, y)
          if self.patterns.tokenType = 'O' or self.patterns.tokenType = 'Q' or           |
             (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
            y = 0
          end
        end
        if y > 0
          loop quantEnd = x+1 to len
            if pRegex[quantEnd] <> '}' then cycle.
            if quantEnd > x+1
              ! Extract the quantifier value(s)
              tokenValue.setValue(pRegex[x+1 : quantEnd-1])
              ! Validate it's actually numeric before treating as quantifier
              if not tokenValue.isAll('0123456789 ,') then break.
              ! ... with at least one number, at most one comma and no blank between two digits: a{{ } a{{,}
              ! a{{1,2,3} and a{{1 2} are plain text
              hx1 = 0
              hx2 = 0
              afterDigit = 0
              loop z = x+1 to quantEnd-1
                case val(pRegex[z])
                of 48 to 57
                  if afterDigit = 2 then hx2 = 2.                                        ! a blank between two digits: not a quantifier
                  hx1 += 1
                  afterDigit = 1
                of 44
                  hx2 += 1
                  afterDigit = 0
                of 32
                  if afterDigit then afterDigit = 2.
                end
              end
              if hx1 = 0 or hx2 > 1 then break.

              ! Extract the QUANTIFIER value(s)
              tokenValue.split(',',,,,st:clip,st:left)                                   ! Split on comma

              ! Note we modify the PREVIOUS token
              get(self.patterns, y)
              do isLookaroundEnd
              if instring(self.patterns.tokenType, 'NEBVKPTJF', 1, 1) or quantRecs = y or lookEnd ! a position (^ $ \b \B \A \z \Z \G \K), a quantifier, a lookaround cannot repeat
                self.lastError.setValue('[VitRegex.compileRegex] Quantifier "' & pRegex[x : quantEnd] & '" at position ' & x & ' has nothing to repeat in: ' & pRegex)
                self.lastError.trace()
                self.compilerRetCode = false
                return false
              end

              ! First number is the minimum
              ! guard against overflow - say quantifiers must be under a million
              tokenValue.setValueFromLine(1)
              loop while tokenValue._dataEnd > 1 and tokenValue.valuePtr[1] = '0'        ! leading zeros do not count: {{0000001} is {{1}
                tokenValue.RemoveFromPosition(1,1)
              end
              if tokenValue._dataEnd > 6                                                 ! more than 999999 so a million or more
                self.lastError.setValue('[VitRegex.compileRegex] Minimum quantifier is too large (must be under a million): (' & |
                      tokenValue.getvalue() & ') at position ' & x & ' in: ' & pRegex)
                self.lastError.trace()
                self.compilerRetCode = false
                return false
              end

              if tokenValue._dataEnd
                self.patterns.quantMin = tokenValue.valuePtr[1 : tokenValue._dataEnd]
              else
                self.patterns.quantMin = 0
              end

              ! Handle the different forms
              case tokenValue.records()
              of 1                                                                       ! {n} - exact count
                self.patterns.quantMax = self.patterns.quantMin
              of 2                                                                       ! {n,m} or {n,}
                tokenValue.setValueFromLine(2)
                loop while tokenValue._dataEnd > 1 and tokenValue.valuePtr[1] = '0'      ! leading zeros do not count: {{0000001} is {{1}
                  tokenValue.RemoveFromPosition(1,1)
                end
                if tokenValue._dataEnd > 6                                               ! more than 999999 so a million or more
                  self.lastError.setValue('[VitRegex.compileRegex] Maximum quantifier is too large (must be under a million): (' & |
                        tokenValue.getvalue() & ') at position ' & x & ' in: ' & pRegex)
                  self.lastError.trace()
                  self.compilerRetCode = false
                  return false
                end

                if tokenValue._dataEnd
                  self.patterns.quantMax = tokenValue.valuePtr[1 : tokenValue._dataEnd]
                  if self.patterns.quantMax < self.patterns.quantMin
                    ! Invalid quantifier: min > max
                    self.lastError.setValue('[VitRegex.compileRegex] Invalid quantifier: min (' & self.patterns.quantMin & ') > max (' & self.patterns.quantMax & ') at position ' & x & ' in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end
                else
                  self.patterns.quantMax = -1                                            ! {n,} means infinite
                end
              end
              x = quantEnd

              ! Check for lazy or possessive modifier
              if x < len and pRegex[quantEnd+1] = '?'
                self.patterns.isLazy = true
                x += 1
              elsif x < len and pRegex[quantEnd+1] = '+'
                self.patterns.isAtomic = true
                x += 1
              end

              ! {0} or {0,0} - token can never match anything, remove it entirely. eg. a{0}b is equivalent to b
              if self.patterns.quantMin = 0 and self.patterns.quantMax = 0

                if self.patterns.tokenType = 'G' and                                     |
                   self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'

                  self.lastError.setValue('[VitRegex.compileRegex] Warning: {{0} quantifier finishing at position ' & x & |
                                          ' makes preceding group impossible - group removed in: ' & pRegex             & |
                                          ' Note: group numbers after this are unaffected.')
                  self.lastError.trace()

                  !---------------------------------------------------------------------
                  ! The {0} was applied to a GROUP - find and delete the entire group.
                  ! linkIndex is not yet set (linkPatterns hasn't run), so scan backwards
                  ! using a nesting counter to find the matching opening bracket.
                  !---------------------------------------------------------------------
                  hx1 = 1                                                                ! nesting counter: start at 1 (we need to find the ( that matches this ))
                  z = y - 1
                  loop while z >= 1
                    get(self.patterns, z)
                    if self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1
                      case val(self.patterns.value.valuePtr[1])
                      of 41                                                              ! ')'
                        hx1 += 1                                                         ! nested closer - go deeper
                      of 40                                                              ! '('
                        hx1 -= 1
                        if hx1 = 0 then break.                                           ! found matching opener
                      end
                    elsif self.patterns.tokenType = 'Q'
                      ! Assertion opener also increments bracketCount at compile time
                      hx1 -= 1
                      if hx1 = 0 then break.
                    end
                    z -= 1
                  end

                  ! z now points to the matching opening bracket (or 0 if not found - shouldn't happen)
                  if z < 1 then z = y.                                                   ! safety fallback: delete at least the ) we have

                  !-------------------------------------------------------------------
                  ! Forward pass z..y: clean up any capturing groups being deleted
                  ! (handles nested capturing groups inside the removed group)
                  !-------------------------------------------------------------------
                  loop hx2 = z to y
                    get(self.patterns, hx2)
                    if self.patterns.tokenType = 'G'         and                         |
                       self.patterns.value._DataEnd = 1      and                         |
                       self.patterns.value.valuePtr[1] = '(' and                         |
                       self.patterns.groupID > 0
                      ! Capturing group: its matchGroups entry STAYS (it will never be filled), because
                      ! every group is looked up by its number: removing the row would move the groups after it
                      ! (its name stays too, so that \k<name> is allowed as \1 is: it matches empty, as for any group that took no part)
                      !self.groupCounter -= 1  note: decided not to reduce groupCounter as subsequent groups have not been renumbered
                    end
                  end

                  !-------------------------------------------------------------------
                  ! Delete all tokens y down to z (reverse order preserves positions)
                  !-------------------------------------------------------------------
                  loop hx2 = y to z by -1
                    get(self.patterns, hx2)
                    self.patterns.value &= self.returnStToPool(self.patterns.value)
                    delete(self.patterns)
                  end

                  ! The matched ( and ) were already counted in bracketCount and then
                  ! balanced back to zero, so bracketCount needs no adjustment.

                else
                  !-------------------------------------------------------------------
                  ! Simple non-group token (literal, character class, etc.) - just delete it
                  !-------------------------------------------------------------------
                  self.lastError.setValue('[VitRegex.compileRegex] Warning: {{0} quantifier finishing at position ' & x & |
                                          ' makes preceding token impossible - token removed in: ' & pRegex)
                  self.lastError.trace()

                  self.patterns.value &= self.returnStToPool(self.patterns.value)
                  delete(self.patterns)
                end
                ! (x stays past a ? or + that followed the {{0}: it belonged to the removed token)
              else
                put(self.patterns)
              end
              quantRecs = records(self.patterns)
            end
            break
          end
          if x < quantEnd                                                                ! didn't consume as quantifier - fall through to literal
            tokenType = 'L'
            tokenValue.setValue('{{')
          else
            cycle
          end
        else
          ! Quantifier at start of pattern with no preceding token - strictly speaking this is a compile error
!          self.lastError.setValue('[VitRegex.compileRegex] Quantifier "{{"' & ' at position ' & x & ' has no preceding token in: ' & pRegex)
!          self.lastError.trace()
!          self.compilerRetCode = false
!          return false
          ! first token in pattern queue so cannot be quantifier for prev token - decided to be flexible and *not* to throw error
          tokenType = 'L'
          tokenValue.setValue('{{')
        end

      !-------------------------------------------------------------------------
      ! BACKSLASH: Start escape sequence
      !-------------------------------------------------------------------------
      of 92 ; inEscapeSequence = true                                                    ! '\'

      !-------------------------------------------------------------------------
      ! DOT: Match any character (except newline unless (?s) mode)
      !-------------------------------------------------------------------------
      of 46 ; tokenType = 'A' ;       tokenValue.setValue('.')                           ! <dot>

      !-------------------------------------------------------------------------
      ! CHARACTER CLASS: [...]
      !-------------------------------------------------------------------------
      ! [abc] = match a, b, or c
      ! [^abc] = match anything except a, b, or c
      ! [a-z] = match any letter from a to z
      ! Special chars lose meaning inside [...] except ^ at start and -
      !-------------------------------------------------------------------------

      of 91                                                                              ! '['
        y = x

        ! Find the closing ] allowing for POSIX names like [[:digit:]]
        loop
          y += 1
          if y > len
            y = 0
            break
          end

          ! Ignore escaped characters
          if pRegex[y] = '\'
            y += 1
            cycle
          end

          case val(pRegex[y])
          of 91                                                                          ! '['
            ! A [ inside a class is an ordinary character ([^[]+ is "anything but a ["), unless it
            ! opens a POSIX name such as [:digit:] - then step over the name to its closing :]
            ! (the ] of that :] does not close the class)
            if y < len and pRegex[y+1] = ':'
              z = y + 2
              if z <= len and pRegex[z] = '^' then z += 1.                               ! [:^name:] is the name negated
              loop while z <= len
                case val(pRegex[z])
                of 58 orof 91 orof 92 orof 93                                            ! the name ends at a : (and is no name at a [ \ or ])
                  break
                end
                z += 1
              end
              if z > y + 2 and (pRegex[y+2] <> '^' or z > y + 3) and z < len and pRegex[z] = ':' and pRegex[z+1] = ']' then y = z + 1.
            end
          of 93                                                                          ! ']'
            ! ] as the FIRST char inside [ (or first after [^) is a literal, not a closer.
            ! Standard regex rule: []] matches ] and [^]] matches anything except ]
            if y = x + 1 then cycle.                                                     ! ] immediately after [
            if y = x + 2 and pRegex[x+1] = '^' then cycle.                               ! ] immediately after [^
            break
          end
        end

        if y and y > x+1
          ! Save closing bracket position NOW - x and y are reused as scratch vars in the bitmap loop below
          closingBracket = y
          ! Create character class token
          tokenType = 'C'
          tokenValue.setValue(pRegex[x+1 : y-1])                                         ! Everything between [ and ]
?         self.stTmp.trace('[VitRegex.compileRegex] Found Character Class: ' & tokenValue.getValue())

          ! A \ before a letter or digit that has no meaning in a class is refused, as outside a class: [\p{L}] would
          ! otherwise quietly be the characters p { L and }
          nmPos = 1
          loop while nmPos < tokenValue._dataEnd
            if tokenValue.valuePtr[nmPos] = '\'
              c1 = tokenValue.valuePtr[nmPos + 1]
              if band(val(alNumBitmap[bshift(b1, -3) + 1]), bshift(1, band(b1, 7))) and ~instring(c1, 'dwshvDWSHVbnrtaef0xRNBAZzKG', 1, 1)
                self.lastError.setValue('[VitRegex.compileRegex] Unknown escape sequence \' & c1 & ' inside a character class in: ' & pRegex)
                self.lastError.trace()
                self.compilerRetCode = false
                return false
              end
              nmPos += 2                                                                 ! (so that the second \ of \\ is not read as an escape)
            else
              nmPos += 1
            end
          end

          !---------------------------------------------------------------------
          ! BITMAP OPTIMISATION GENERATION
          !---------------------------------------------------------------------

          ! 1. Initialize local Bitmap to all BINARY ZEROS
          clear(tmpBitmap, -1)

          ! 2. Check for Negation
          if tokenValue.valuePtr[1] = '^'
            isNegated = true
            hx1 = 2                                                                      ! Skip the ^
          else
            isNegated = false
            hx1 = 1
          end

          ! 3. Scan the class string and set bits
!---------
! bit fiddling notes:
!  bshift(x, -3) + 1      calculates byte index (1-based) (note -3 does divide by 8)
!  band(x, 7)             gets bit position
!  bshift(1, band(x, 7))  creates bit mask
!---------
          loop while hx1 <= tokenValue._dataEnd

            ! (extended mode does not reach inside a class: a space in [ ] is a space)

            !-------------------------------------------------------------------
            ! CHECK FOR POSIX CHARACTER CLASS: [:name:] eg. [:digit:]
            !-------------------------------------------------------------------
            posixMap &= null
            if hx1 < tokenValue._dataEnd and tokenValue.valuePtr[hx1] = '[' and tokenValue.valuePtr[hx1+1] = ':'
              y = hx1 + 2                                                                ! y = where the name starts, after a ^ that negates it
              if y <= tokenValue._dataEnd and tokenValue.valuePtr[y] = '^' then y += 1.
              z = y                                                                      ! z steps over the name, to its :
              loop while z <= tokenValue._dataEnd
                case val(tokenValue.valuePtr[z])
                of 58 orof 91 orof 92 orof 93                                            ! : [ \ ]
                  break
                end
                z += 1
              end
              if z > y and z < tokenValue._dataEnd and tokenValue.valuePtr[z] = ':' and tokenValue.valuePtr[z+1] = ']'
                case lower(tokenValue.valuePtr[y : z-1])
                of 'digit'  ; posixMap &= digitBitmap
                of 'alpha'  ; posixMap &= alphaBitmap
                of 'alnum'  ; posixMap &= alnumBitmap
                of 'space'  ; posixMap &= whitespaceBitmap
                of 'blank'  ; posixMap &= blankBitmap
                of 'lower'  ; posixMap &= lowerBitmap
                of 'upper'  ; posixMap &= upperBitmap
                of 'punct'  ; posixMap &= punctBitmap
                of 'xdigit' ; posixMap &= xdigitBitmap
                of 'word'   ; posixMap &= wordCharBitmap
                else
                  ! a name that is not known is refused, not read as a set of single characters
                  self.lastError.setValue('[VitRegex.compileRegex] Unknown POSIX class [:' & tokenValue.valuePtr[hx1+2 : z-1] & ':] in: ' & pRegex)
                  self.lastError.trace()
                  self.compilerRetCode = false
                  return false
                end
                loop hx2 = 1 to 32
                  tmpBitmapBytes[hx2] = bor(tmpBitmapBytes[hx2], choose(y > hx1 + 2, bxor(val(posixMap[hx2]), 255), val(posixMap[hx2])))
                end
                hx1 = z + 2                                                              ! past the closing :]
                cycle
              end
            end

            !-------------------------------------------------------------------
            ! HANDLE ESCAPE SEQUENCES
            !-------------------------------------------------------------------
            if tokenValue.valuePtr[hx1] = '\'
              if hx1 < tokenValue._dataEnd
                case val(tokenValue.valuePtr[hx1+1])
                !---------------------------------------------------------------
                ! CLASS ESCAPES - Cannot be used in ranges
                !---------------------------------------------------------------
                of 119                                                                   ! 'w' - \w
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], wordCharLongs[hx2])
                  end
                  hx1 += 2
                  cycle

                of 115                                                                   ! 's' - \s
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], whitespaceLongs[hx2])
                  end
                  hx1 += 2
                  cycle

                of 100                                                                   ! 'd' - \d
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], digitLongs[hx2])
                  end
                  hx1 += 2
                  cycle

                of 104                                                                   ! 'h' - \h
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], hWhitespaceLongs[hx2])
                  end
                  hx1 += 2
                  cycle

                of 118                                                                   ! 'v' - \v
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], vWhitespaceLongs[hx2])
                  end
                  hx1 += 2
                  cycle

                of 83                                                                    ! 'S' - \S = non-whitespace (inverted \s)
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], bxor(whitespaceLongs[hx2], -1))
                  end
                  hx1 += 2
                  cycle

                of 68                                                                    ! 'D' - \D = non-digit (inverted \d)
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], bxor(digitLongs[hx2], -1))
                  end
                  hx1 += 2
                  cycle

                of 87                                                                    ! 'W' - \W = non-word (inverted \w)
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], bxor(wordCharLongs[hx2], -1))
                  end
                  hx1 += 2
                  cycle

                of 72                                                                    ! 'H' - \H = not horizontal whitespace (inverted \h)
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], bxor(hWhitespaceLongs[hx2], -1))
                  end
                  hx1 += 2
                  cycle

                of 86                                                                    ! 'V' - \V = not vertical whitespace (inverted \v)
                  loop hx2 = 1 to 8
                    tmpBitmapLongs[hx2] = bor(tmpBitmapLongs[hx2], bxor(vWhitespaceLongs[hx2], -1))
                  end
                  hx1 += 2
                  cycle

                of 82  orof 78 orof 66 orof 65 orof 90 orof 122 orof 75 orof 71          ! \R \N \B \A \Z \z \K \G have no meaning inside a class
                  self.lastError.setValue('[VitRegex.compileRegex] \' & tokenValue.valuePtr[hx1+1] & ' cannot be used inside a character class in: ' & pRegex)
                  self.lastError.trace()
                  self.compilerRetCode = false
                  return false

                !---------------------------------------------------------------
                ! SINGLE-CHARACTER ESCAPES - Can be used in ranges
                !---------------------------------------------------------------
                of 98                                                                    ! 'b' - \b inside a class = Backspace (8)
                  hx2 = 8
                  z = 2                                                                  ! Escape sequence length

                of 110                                                                   ! 'n' - \n = Line Feed (10)
                  hx2 = 10
                  z = 2

                of 114                                                                   ! 'r' - \r = Carriage Return (13)
                  hx2 = 13
                  z = 2

                of 116                                                                   ! 't' - \t = Tab (9)
                  hx2 = 9
                  z = 2

                of 97                                                                    ! 'a' - \a = Bell (7)
                  hx2 = 7
                  z = 2

                of 101                                                                   ! 'e' - \e = Escape (27)
                  hx2 = 27
                  z = 2

                of 102                                                                   ! 'f' - \f = Form Feed (12)
                  hx2 = 12
                  z = 2

                of 48                                                                    ! '0' - \0 = Null (0)
                  hx2 = 0
                  z = 2

                of 120                                                                   ! 'x' - \xNN = Hex escape inside character class
                  if hx1 + 3 <= tokenValue._dataEnd
                    ! Get the two hex digits
                    x = val(tokenValue.valuePtr[hx1+2])
                    y = val(tokenValue.valuePtr[hx1+3])

                    ! Validate hex digits
                    if ((x >= 48 and x <= 57) or (x >= 65 and x <= 70) or (x >= 97 and x <= 102)) and |
                       ((y >= 48 and y <= 57) or (y >= 65 and y <= 70) or (y >= 97 and y <= 102))

                      ! Convert hex to decimal
                      if x >= 97 then x -= 87; elsif x >= 65 then x -= 55; else x -= 48.
                      if y >= 97 then y -= 87; elsif y >= 65 then y -= 55; else y -= 48.

                      hx2 = bshift(x, 4) + y                                             ! The character value
                      z = 4                                                              ! Escape sequence length (\xNN)
                    else
                      ! Invalid hex - give compile error
                      self.lastError.setValue('[VitRegex.compileRegex] Invalid hex escape inside character class in: ' & pRegex)
                      self.lastError.trace()
                      self.compilerRetCode = false
                      return false
                    end
                  else
                    ! Invalid hex - give compile error
                    self.lastError.setValue('[VitRegex.compileRegex] Incomplete hex escape inside character class in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end
                else
                  ! Other escape like \|, \[, \], \\ - the character itself, which may start a range
                  hx2 = val(tokenValue.valuePtr[hx1+1])
                  z = 2
                end

                !---------------------------------------------------------------
                ! CHECK FOR RANGE after single-char escape
                !---------------------------------------------------------------
                ! At this point: hx2 = start char value, z = escape length
                ! Check if followed by '-' indicating a range
                !---------------------------------------------------------------
                if hx1 + z < tokenValue._dataEnd and tokenValue.valuePtr[hx1 + z] = '-'
                  ! This is a range! Parse the end value
                  y = hx1 + z + 1                                                        ! Position after the '-'

                  ! Check if range end is also an escape sequence
                  if tokenValue.valuePtr[y] = '\' and y < tokenValue._dataEnd
                    case val(tokenValue.valuePtr[y+1])
                    of 110 ; x = 10                                                      ! \n
                    of 114 ; x = 13                                                      ! \r
                    of 116 ; x = 9                                                       ! \t
                    of 97  ; x = 7                                                       ! \a
                    of 101 ; x = 27                                                      ! \e
                    of 102 ; x = 12                                                      ! \f
                    of 98  ; x = 8                                                       ! \b (a backspace in a class)
                    of 48  ; x = 0                                                       ! \0
                    of 120                                                               ! \xNN
                      if y + 3 <= tokenValue._dataEnd
                        ! Parse hex escape for range end
                        x = val(tokenValue.valuePtr[y+2])
                        z = val(tokenValue.valuePtr[y+3])

                        if ((x >= 48 and x <= 57) or (x >= 65 and x <= 70) or (x >= 97 and x <= 102)) and |
                           ((z >= 48 and z <= 57) or (z >= 65 and z <= 70) or (z >= 97 and z <= 102))
                          ! Valid hex
                          if x >= 97 then x -= 87; elsif x >= 65 then x -= 55; else x -= 48.
                          if z >= 97 then z -= 87; elsif z >= 65 then z -= 55; else z -= 48.
                          x = bshift(x, 4) + z                                           ! Range end value

                          if hx2 > x
                            self.lastError.setValue('[VitRegex.compileRegex] Invalid character class range: start (' & hx2 & ') > end (' & x & ') in: ' & pRegex)
                            self.lastError.trace()
                            self.compilerRetCode = false
                            return false
                          end

                          ! Create range from hx2 to x
                          loop z = hx2 to x
                            tmpBitmapBytes[bshift(z, -3) + 1] =                          |
                              bor(tmpBitmapBytes[bshift(z, -3) + 1], bshift(1, band(z, 7)))
                            if self.noCase
                              tmpBitmapBytes[bshift(val(foldUpper[z + 1]), -3) + 1] =    |
                                bor(tmpBitmapBytes[bshift(val(foldUpper[z + 1]), -3) + 1], bshift(1, band(val(foldUpper[z + 1]), 7)))
                              tmpBitmapBytes[bshift(val(foldLower[z + 1]), -3) + 1] =    |
                                bor(tmpBitmapBytes[bshift(val(foldLower[z + 1]), -3) + 1], bshift(1, band(val(foldLower[z + 1]), 7)))
                            end
                          end
                          hx1 = y + 4                                                    ! Skip entire range including ending \xNN
                          cycle
                        else
                          ! Invalid hex at range end - a compile error, as on the other \x paths
                          self.lastError.setValue('[VitRegex.compileRegex] Invalid hex escape inside character class in: ' & pRegex)
                          self.lastError.trace()
                          self.compilerRetCode = false
                          return false
                        end
                      else
                        x = -1                                                           ! Invalid hex
                      end
                    of 100 orof 119 orof 115 orof 104 orof 118 orof 68 orof 87 orof 83 orof 72 orof 86 |
                    orof 82 orof 78 orof 66 orof 65 orof 90 orof 122 orof 75 orof 71
                      x = -1                                                             ! a set (\d \w \s \h \v \D \W \S \H \V) or an escape refused in a class cannot end a range: the - is an ordinary character
                    else
                      x = val(tokenValue.valuePtr[y+1])                                  ! an escaped ordinary character, as in [\x20-\/]
                    end

                    if x >= 0                                                            ! (-1 = not a range; \0 = 0 is a real end)

                      if hx2 > x
                        self.lastError.setValue('[VitRegex.compileRegex] Invalid character class range: start (' & hx2 & ') > end (' & x & ') in: ' & pRegex)
                        self.lastError.trace()
                        self.compilerRetCode = false
                        return false
                      end

                      ! Create range from hx2 to x
                      loop z = hx2 to x
                        tmpBitmapBytes[bshift(z, -3) + 1] =                              |
                          bor(tmpBitmapBytes[bshift(z, -3) + 1], bshift(1, band(z, 7)))
                        if self.noCase
                          tmpBitmapBytes[bshift(val(foldUpper[z + 1]), -3) + 1] =        |
                            bor(tmpBitmapBytes[bshift(val(foldUpper[z + 1]), -3) + 1], bshift(1, band(val(foldUpper[z + 1]), 7)))
                          tmpBitmapBytes[bshift(val(foldLower[z + 1]), -3) + 1] =        |
                            bor(tmpBitmapBytes[bshift(val(foldLower[z + 1]), -3) + 1], bshift(1, band(val(foldLower[z + 1]), 7)))
                        end
                      end
                      hx1 = y + 2                                                        ! Skip entire range
                      cycle
                    end
                  else
                    ! Range end is a literal character
                    x = val(tokenValue.valuePtr[y])

                    if hx2 > x
                      self.lastError.setValue('[VitRegex.compileRegex] Invalid character class range: start (' & hx2 & ') > end (' & x & ') in: ' & pRegex)
                      self.lastError.trace()
                      self.compilerRetCode = false
                      return false
                    end

                    ! Create range from hx2 to x
                    loop z = hx2 to x
                      tmpBitmapBytes[bshift(z, -3) + 1] =                                |
                        bor(tmpBitmapBytes[bshift(z, -3) + 1], bshift(1, band(z, 7)))
                      if self.noCase
                        tmpBitmapBytes[bshift(val(foldUpper[z + 1]), -3) + 1] =          |
                          bor(tmpBitmapBytes[bshift(val(foldUpper[z + 1]), -3) + 1], bshift(1, band(val(foldUpper[z + 1]), 7)))
                        tmpBitmapBytes[bshift(val(foldLower[z + 1]), -3) + 1] =          |
                          bor(tmpBitmapBytes[bshift(val(foldLower[z + 1]), -3) + 1], bshift(1, band(val(foldLower[z + 1]), 7)))
                      end
                    end
                    hx1 = y + 1                                                          ! Skip entire range
                    cycle
                  end
                end

                !---------------------------------------------------------------
                ! NOT A RANGE - Just set single character bit
                !---------------------------------------------------------------
                tmpBitmapBytes[bshift(hx2, -3) + 1] =                                    |
                  bor(tmpBitmapBytes[bshift(hx2, -3) + 1], bshift(1, band(hx2, 7)))
                if self.noCase
                  tmpBitmapBytes[bshift(val(foldUpper[hx2 + 1]), -3) + 1] =              |
                    bor(tmpBitmapBytes[bshift(val(foldUpper[hx2 + 1]), -3) + 1], bshift(1, band(val(foldUpper[hx2 + 1]), 7)))
                  tmpBitmapBytes[bshift(val(foldLower[hx2 + 1]), -3) + 1] =              |
                    bor(tmpBitmapBytes[bshift(val(foldLower[hx2 + 1]), -3) + 1], bshift(1, band(val(foldLower[hx2 + 1]), 7)))
                end
                hx1 += z                                                                 ! Skip the escape sequence
                cycle
              end
            end

            !-------------------------------------------------------------------
            ! CHECK FOR LITERAL CHARACTER RANGE: a-z, 0-9, etc.
            !-------------------------------------------------------------------
            ! y = the character value the range ends with
            ! z = how many characters of the class the range takes (0 = this is not a range)
            z = 0
            if hx1 + 2 <= tokenValue._dataEnd and tokenValue.valuePtr[hx1+1] = '-'
              y = val(tokenValue.valuePtr[hx1+2])
              z = 3
              if y = 92 and hx1 + 3 <= tokenValue._dataEnd                               ! the range ends with an escape, as in [A-\x5A]
                z = 4
                case val(tokenValue.valuePtr[hx1+3])
                of 110 ; y = 10                                                          ! \n
                of 114 ; y = 13                                                          ! \r
                of 116 ; y = 9                                                           ! \t
                of 97  ; y = 7                                                           ! \a
                of 101 ; y = 27                                                          ! \e
                of 102 ; y = 12                                                          ! \f
                of 98  ; y = 8                                                           ! \b
                of 48  ; y = 0                                                           ! \0
                of 120                                                                   ! \xNN
                  z = 0
                  if hx1 + 5 <= tokenValue._dataEnd
                    x = val(tokenValue.valuePtr[hx1+4])
                    y = val(tokenValue.valuePtr[hx1+5])
                    if ((x >= 48 and x <= 57) or (x >= 65 and x <= 70) or (x >= 97 and x <= 102)) and |
                       ((y >= 48 and y <= 57) or (y >= 65 and y <= 70) or (y >= 97 and y <= 102))
                      if x >= 97 then x -= 87; elsif x >= 65 then x -= 55; else x -= 48.
                      if y >= 97 then y -= 87; elsif y >= 65 then y -= 55; else y -= 48.
                      y = bshift(x, 4) + y
                      z = 6
                    end
                  end
                  if z = 0
                    self.lastError.setValue('[VitRegex.compileRegex] Invalid hex escape inside character class in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end
                of 100 orof 119 orof 115 orof 104 orof 118 orof 68 orof 87 orof 83 orof 72 orof 86 |
                orof 82 orof 78 orof 66 orof 65 orof 90 orof 122 orof 75 orof 71
                  z = 0                                                                  ! a set (\d \w \s \h \v \D \W \S \H \V) or an escape refused in a class cannot end a range: the - is an ordinary character
                else
                  y = val(tokenValue.valuePtr[hx1+3])                                    ! an escaped ordinary character, as in [+-\]]
                end
              end
            end

            if z

              if val(tokenValue.valuePtr[hx1]) > y
                self.lastError.setValue('[VitRegex.compileRegex] Invalid character class range: start (' & val(tokenValue.valuePtr[hx1]) & ') > end (' & y & ') in: ' & pRegex)
                self.lastError.trace()
                self.compilerRetCode = false
                return false
              end

              ! Loop through the range
              loop hx2 = val(tokenValue.valuePtr[hx1]) to y
                ! Set bit for this char
                tmpBitmapBytes[bshift(hx2,-3) + 1] =                                     |
                  bor(tmpBitmapBytes[bshift(hx2,-3) + 1], bshift(1, band(hx2, 7)))

                ! Handle Case Insensitivity
                if self.noCase
                  tmpBitmapBytes[bshift(val(foldUpper[hx2 + 1]),-3) + 1] =               |
                    bor(tmpBitmapBytes[bshift(val(foldUpper[hx2 + 1]),-3) + 1], bshift(1, band(val(foldUpper[hx2 + 1]), 7)))
                  tmpBitmapBytes[bshift(val(foldLower[hx2 + 1]),-3) + 1] =               |
                    bor(tmpBitmapBytes[bshift(val(foldLower[hx2 + 1]),-3) + 1], bshift(1, band(val(foldLower[hx2 + 1]), 7)))
                end
              end
              hx1 += z                                                                   ! Skip a-z
            else
              !-----------------------------------------------------------------
              ! LITERAL CHARACTER (not part of range)
              !-----------------------------------------------------------------
              hx2 = val(tokenValue.valuePtr[hx1])

              ! Set bit for this char
              tmpBitmapBytes[bshift(hx2,-3) + 1] =                                       |
                bor(tmpBitmapBytes[bshift(hx2,-3) + 1], bshift(1, band(hx2, 7)))

              ! Handle Case Insensitivity
              if self.noCase
                tmpBitmapBytes[bshift(val(foldUpper[hx2 + 1]),-3) + 1] =                 |
                  bor(tmpBitmapBytes[bshift(val(foldUpper[hx2 + 1]),-3) + 1], bshift(1, band(val(foldUpper[hx2 + 1]), 7)))
                tmpBitmapBytes[bshift(val(foldLower[hx2 + 1]),-3) + 1] =                 |
                  bor(tmpBitmapBytes[bshift(val(foldLower[hx2 + 1]),-3) + 1], bshift(1, band(val(foldLower[hx2 + 1]), 7)))
              end
              hx1 += 1
            end
          end

          ! 3b. Without regard to case: every character of a member's case set belongs to the class
          if self.noCase
            keyBits = all('<0>', 32)
            loop hx1 = 0 to 255
              if band(tmpBitmapBytes[bshift(hx1, -3) + 1], bshift(1, band(hx1, 7)))
                hx2 = val(foldLower[hx1 + 1])
                keyBytes[bshift(hx2, -3) + 1] = bor(keyBytes[bshift(hx2, -3) + 1], bshift(1, band(hx2, 7)))
              end
            end
            loop hx1 = 0 to 255
              hx2 = val(foldLower[hx1 + 1])
              if band(keyBytes[bshift(hx2, -3) + 1], bshift(1, band(hx2, 7)))
                tmpBitmapBytes[bshift(hx1, -3) + 1] = bor(tmpBitmapBytes[bshift(hx1, -3) + 1], bshift(1, band(hx1, 7)))
              end
            end
          end

          ! 4. Handle Negation (Invert the whole bitmap)
          if isNegated
            loop hx1 = 1 to 32
              tmpBitmapBytes[hx1] = bxor(tmpBitmapBytes[hx1], 255)                       ! flip the bits
            end
          end

          x = closingBracket
        else
          ! No closing ] found - compile error
          self.lastError.setValue('[VitRegex.compileRegex] Unterminated character class "[" at position ' & x & ' in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end

      !-------------------------------------------------------------------------
      ! OPENING PARENTHESIS: Group or Special Construct
      !-------------------------------------------------------------------------
      ! ( = capturing group
      ! (?: = non-capturing group
      ! (?> = atomic group (no backtracking)
      ! (?= = positive lookahead
      ! (?! = negative lookahead
      ! (?<= = positive lookbehind
      ! (?<! = negative lookbehind
      ! (?<Name> = named capturing group
      ! (?i) = case insensitive mode
      ! (?m) = multiline mode
      ! (?s) = dotall mode
      ! (?x) = extended mode
      ! (?-i) = turn off case insensitive
      !-------------------------------------------------------------------------
      of 40                                                                              ! '('
        if x + 2 <= len and pRegex[x+1] = '?'
          ! Special construct starting with (?
          case val(pRegex[x+2])

          !---------------------------------------------------------------------
          ! NON-CAPTURING GROUP: (?:...)
          !---------------------------------------------------------------------
          of 58 ; isCapturing = false ; x += 2                                           ! <colon>

          !---------------------------------------------------------------------
          ! ATOMIC GROUP: (?>...)
          !---------------------------------------------------------------------
          of 62 ; isCapturing = false ; isAtomic = true ; x += 2                         ! '>'

          !---------------------------------------------------------------------
          ! INLINE MODIFIERS: (?i), (?m), (?s), (?x) or combinations (?im) etc
          !---------------------------------------------------------------------
          ! Change matching mode - these affect all subsequent pattern elements
          !---------------------------------------------------------------------
          of 105 orof 109 orof 115 orof 120                                              ! 'i' orof 'm' orof 's' orof 'x'
            ! Scan forward consuming all modifier chars until we hit )
            y = x + 2
            modOff = false
            loop while y <= len
              case val(pRegex[y])
              of 105 ; self.noCase       = choose(~modOff)                               ! on, or off after a -
              of 109 ; self.multiLine    = choose(~modOff)
              of 115 ; self.dotAll       = choose(~modOff)
              of 120 ; self.extendedMode = choose(~modOff)
              of 45                                                                      ! '-' as in (?i-s): the flags after it are turned off
                if modOff                                                                ! only one - is allowed
                  self.lastError.setValue('[VitRegex.compileRegex] Invalid modifier syntax at position ' & y & ' in: ' & pRegex)
                  self.lastError.trace()
                  self.compilerRetCode = false
                  return false
                end
                modOff = true
              of 41                                                                      ! ')' - closes the modifier group
                x = y
                break
              else
                ! Unknown char or unterminated - compile error
                self.lastError.setValue('[VitRegex.compileRegex] Invalid modifier syntax at position ' & y & ' in: ' & pRegex)
                self.lastError.trace()
                self.compilerRetCode = false
                return false
              end
              y += 1
            end
            if y > len                                                                   ! Loop exhausted without finding )
              self.lastError.setValue('[VitRegex.compileRegex] Unterminated modifier group in: ' & pRegex)
              self.lastError.trace()
              self.compilerRetCode = false
              return false
            end
            afterModifier = true                                                         ! (a quantifier straight after this has nothing to repeat)
            cycle

          !---------------------------------------------------------------------
          ! TURN OFF MODIFIERS: (?-i), (?-m), (?-is) etc
          !---------------------------------------------------------------------
          of 45                                                                          ! '-'
            y = x + 3
            loop while y <= len
              case val(pRegex[y])
              of 105 ; self.noCase       = false                                         ! 'i'
              of 109 ; self.multiLine    = false                                         ! 'm'
              of 115 ; self.dotAll       = false                                         ! 's'
              of 120 ; self.extendedMode = false                                         ! 'x'
              of 41                                                                      ! ')' - end of modifier group
                x = y
                break
              else
                ! Unknown char or unterminated - compile error
                self.lastError.setValue('[VitRegex.compileRegex] Invalid modifier syntax at position ' & y & ' in: ' & pRegex)
                self.lastError.trace()
                self.compilerRetCode = false
                return false
              end
              y += 1
            end
            if y > len                                                                   ! Loop exhausted without finding )
              self.lastError.setValue('[VitRegex.compileRegex] Unterminated modifier group in: ' & pRegex)
              self.lastError.trace()
              self.compilerRetCode = false
              return false
            end
            afterModifier = true                                                         ! (a quantifier straight after this has nothing to repeat)
            cycle

          !---------------------------------------------------------------------
          ! INLINE COMMENT: (?#...)
          !---------------------------------------------------------------------
          ! Everything between (?# and the closing ) is ignored completely.
          ! Allows readable pattern documentation without affecting matching.
          !---------------------------------------------------------------------
          of 35                                                                          ! '#'
            ! Find the closing ) - note: backslash has no special meaning inside comments
            y = self.stTmp.findByte(41, x+3,,pRegex)                                     ! ')'
            if y = 0
              ! No closing ) found - compilation error
              self.lastError.setValue('[VitRegex.compileRegex] Comment (?# at position ' & x & ' has no closing ) in: ' & pRegex)
              self.lastError.trace()
              self.compilerRetCode = false
              return false
            end
            x = y                                                                        ! Skip entire comment including closing )
            cycle                                                                        ! Do not create any token

          !---------------------------------------------------------------------
          ! POSITIVE LOOKAHEAD: (?=...)
          !---------------------------------------------------------------------
          ! Matches if pattern ahead matches, but doesn't consume characters
          !---------------------------------------------------------------------
          of 61                                                                          ! '='
            isAssertion = true
            assertionType = '='
            x += 2

          !---------------------------------------------------------------------
          ! NEGATIVE LOOKAHEAD: (?!...)
          !---------------------------------------------------------------------
          ! Matches if pattern ahead does not match
          !---------------------------------------------------------------------
          of 33                                                                          ! '!'
            isAssertion = true
            assertionType = '!'
            x += 2

          !---------------------------------------------------------------------
          ! LOOKBEHIND AND NAMED GROUPS: (?<...
          !---------------------------------------------------------------------
          ! (?<=...) = positive lookbehind
          ! (?<!...) = negative lookbehind
          ! (?<Name>...) = named capturing group
          !---------------------------------------------------------------------
          of 60                                                                          ! < ie.'<<' where '<<' represents a single <
            if x + 3 <= len
              case val(pRegex[x+3])
              of 61 orof 33                                                              ! '=' orof '!'
                ! Lookbehind assertion
                isAssertion = true
                assertionType = '<<' & pRegex[x+3]                                       ! <= or <!
                x += 3
              else
                ! Named capturing group: (?<Name>...)
                y = x+2
                loop
                  y = self.stTmp.findByte(62, y+1,,pRegex)                               ! '>'
                  if ~y
                    ! No closing > found - compile error
                    self.lastError.setValue('[VitRegex.compileRegex] Named group missing closing > in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end
                  if pRegex[y-1] = '\' then cycle.                                       ! Escaped > so keep looking

                  if y = x + 3 or ~pRegex[x+3 : y-1]
                    ! Empty name: (?<>) or (?<    >) - compile error
                    self.lastError.setValue('[VitRegex.compileRegex] Empty named group (no name between << and >) at position ' & x & ' in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end

                  if self.stTmp.findByte(45, x+3, y-1, pRegex)                           ! '-'
                    ! A .NET balancing group: (?<<name-other>...) or (?<<-other>...)
                    self.lastError.setValue('[VitRegex.compileRegex] Balancing groups (?<<name-other>...) are not supported, at position ' & x & ' in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end

                  ! A name holds only letters, digits and _
                  loop nmPos = x+3 to y-1
                    if ~self.isWordChar(pRegex[nmPos]) then break.
                  end
                  if nmPos < y
                    self.lastError.setValue('[VitRegex.compileRegex] A group name may hold only letters, digits and _, at position ' & x & ' in: ' & pRegex)
                    self.lastError.trace()
                    self.compilerRetCode = false
                    return false
                  end

                  ! Extract the group name
                  thisGroupName.setValue(pRegex[x+3 : y-1])
                  isCapturing = true
                  x = y
?                 self.stTmp.trace('[VitRegex.compileRegex] Found Named Group: ' & thisGroupName.getValue())
                  break
                end
              end
            else
              ! (?< at end of pattern with nothing after - compile error
              self.lastError.setValue('[VitRegex.compileRegex] Incomplete (?<< construct at end of pattern in: ' & pRegex)
              self.lastError.trace()
              self.compilerRetCode = false
              return false
            end

          !---------------------------------------------------------------------
          ! ANY OTHER (?... FORM IS NOT SUPPORTED: refuse it
          !---------------------------------------------------------------------
          ! e.g. (?P<<name>...) (?'name'...) (?|...) (?R) (?1) (?(1)a|b)
          !---------------------------------------------------------------------
          else
            self.lastError.setValue('[VitRegex.compileRegex] Unsupported group syntax (?' & pRegex[x+2] & ' at position ' & x & ' in: ' & pRegex)
            self.lastError.trace()
            self.compilerRetCode = false
            return false
          end
        end

        !-----------------------------------------------------------------------
        ! CREATE GROUP TOKEN
        !-----------------------------------------------------------------------
        if isAssertion
          ! Zero-width assertion token (Q)
          tokenType = 'Q'
          tokenValue.setValue(assertionType)
        else
          ! Regular group token (G)
          tokenType = 'G'
          tokenValue.setValue('(')
          if isCapturing
            ! Assign a group ID for capturing groups
            self.groupCounter += 1
            thisGroupID = self.groupCounter
          else
            ! Non-capturing group has groupID = 0
            thisGroupID = 0
          end
        end
        bracketCount += 1
        ! Remember the modes in force here: (?i) (?m) (?s) (?x) inside the group end with the group
        flagStack.set(bracketCount, self.noCase + 2 * self.multiLine + 4 * self.dotAll + 8 * self.extendedMode)

      !-------------------------------------------------------------------------
      ! CLOSING PARENTHESIS: )
      !-------------------------------------------------------------------------
      of 41                                                                              ! ')'
        if bracketCount > 0
          tokenType = 'G'
          tokenValue.setValue(')')
          z = flagStack.get(bracketCount)                                                ! back to the modes in force before the group
          self.noCase       = band(z, 1)
          self.multiLine    = band(bshift(z, -1), 1)
          self.dotAll       = band(bshift(z, -2), 1)
          self.extendedMode = band(bshift(z, -3), 1)
          bracketCount -= 1
        else
          ! Unmatched ) - compile error
          self.lastError.setValue('[VitRegex.compileRegex] Unmatched closing parenthesis at position ' & x & ' in: ' & pRegex)
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end

      !-------------------------------------------------------------------------
      ! ANCHORS
      !-------------------------------------------------------------------------

      of 94 ;  tokenType = 'N' ; tokenValue.setValue('^')                                ! '^'  ! Start of line/string
      of 36 ;  tokenType = 'E' ; tokenValue.setValue('$')                                ! '$'  ! End of line/string

      !-------------------------------------------------------------------------
      ! ALTERNATION: |
      !-------------------------------------------------------------------------
      ! Matches left side OR right side
      !-------------------------------------------------------------------------
      of 124 ; tokenType = 'O' ; tokenValue.setValue('|')                                ! '|'

      !-------------------------------------------------------------------------
      ! DEFAULT: Literal character (COALESCING OPTIMISATION)
      !-------------------------------------------------------------------------
      else
        tokenType = 'L'
        tokenValue.setValue(c)

        ! Look ahead to grab consecutive literals
        ! (not in extended mode: there a blank or a comment may stand between a character and its
        !  quantifier, as in "ab +", so each character stays a token of its own)
        loop while x < len and ~self.extendedMode
           ! 1. Peek at next char (candidate to merge)
           c1 = pRegex[x+1]

           ! 2. Stop if next char is special (start of new token type)
           if (self.extendedMode and c1='#') or self.stTmp.containsByte(b1,'\[](){{}.*+?|^$') ! note b1 is over c1
              break
           end

           ! Stop if Extended Mode and whitespace
           ! We must break here so the main loop can process (and ignore) the whitespace
           if self.extendedMode
              case b1
              of 32 orof 13 orof 10 orof 9                                               ! space CR LF tab
                 break
              end
           end

           ! 3. Stop if the next char is followed by a quantifier!
           if x + 2 <= len
              case val(pRegex[x+2])
              of 42 orof 43 orof 63 orof 123                                             ! * + ? {
                 break
              end
           end

           ! 4. Safe to merge - append to current token
           tokenValue.append(c1)
           x += 1
        end
      end
    end

    !---------------------------------------------------------------------------
    ! ADD TOKEN to PATTERNS queue
    !---------------------------------------------------------------------------
    if tokenType
      afterModifier = false
      clear(self.patterns)

      if tokenType = 'C'
        self.patterns.bitmap = tmpBitmap
      end

      ! === OPTIMISATION: PRE-LOWERCASE LITERALS ===
      ! If case-insensitive, lower the pattern NOW so we don't have to do it
      ! repeatedly inside the tight matching loop.
      if tokenType = 'L' and self.noCase
         vrLowerSt(tokenValue)
      end
      ! ============================================

      self.patterns.tokenType = tokenType
      self.patterns.value &= self.getStFromPool()                                        ! Get StringTheory from pool
      self.patterns.value.setValue(tokenValue)
      self.patterns.quantMin = 1
      self.patterns.quantMax = 1
      self.patterns.isLazy   = false
      self.patterns.groupID  = thisGroupID
      self.patterns.noCase = self.noCase                                                 ! Capture current mode
      self.patterns.isAtomic = isAtomic
      self.patterns.linkIndex = 0                                                        ! Initialize link index
      self.patterns.nextAltIndex = 0                                                     ! Initialize next alternation index
      self.patterns.tokenDotAll   = choose(self.dotAll and ~lineBreakDot)                ! (\N never matches a line break)
      lineBreakDot = false
      self.patterns.tokenMultiLine = self.multiLine
      add(self.patterns)

      !-------------------------------------------------------------------------
      ! REGISTER CAPTURING GROUP
      !-------------------------------------------------------------------------
      ! If this is a capturing group, create entries in matchGroups and groupNames
      !-------------------------------------------------------------------------
      if thisGroupId
        ! Handle named groups
        if thisGroupName._dataEnd
?         self.stTmp.trace('adding name entry for groupId ' & thisGroupId)

          ! Explicitly pad groupNames to ensure the index matches the GroupID
          ! This is necessary because groupNames[N] must correspond to Group N
          loop while self.groupNames.records() < thisGroupId
             self.groupNames.addLine('')
          end

          ! Check for duplicate named group outside of alternation
          if self.getGroupIndex(thisGroupName.getValuePtr()) > 0
            if ~self.scanForAlternation(1)
              self.lastError.setValue('[VitRegex.compileRegex] Duplicate named group ''' & |
                                       thisGroupName.getValue() & ''' at position ' & x  & |
                                       ' in: ' & pRegex)
              self.lastError.trace()
              self.compilerRetCode = false
              return false
?           else
?             ! Duplicate name inside alternation is allowed (so as to be PCRE compatible)
?             self.stTmp.trace('[VitRegex.compileRegex] Duplicate named group ''' & |
?                               thisGroupName.getValue() & ''' allowed inside alternation')
            end
          end
          self.groupNames.setLine(thisGroupId, thisGroupName.valuePtr[1 : thisGroupName._dataEnd])
        end

        ! Add matchGroup entry for this group
        ! REMEMBER: matchGroups[1] = Group 0, matchGroups[2] = Group 1, etc.
        clear(self.matchGroups)
        self.matchGroups.groupId = thisGroupId
        add(self.matchGroups)
?       self.stTmp.trace('added match group entry ' & records(self.matchGroups) & ' with groupId = ' & thisGroupId)
      end
    end
  end                                                                                    ! end of main compilation loop x = 1 to len

  ! Check for trailing backslash on pattern
  if inEscapeSequence
    self.lastError.setValue('[VitRegex.compileRegex] Trailing backslash at end of pattern in: ' & pRegex)
    self.lastError.trace()
    self.compilerRetCode = false
    return false
  end

  ! Check for unmatched opening parentheses
  if bracketCount > 0
    self.lastError.setValue('[VitRegex.compileRegex] ' & bracketCount & ' unmatched opening parenthesis "(" in: ' & pRegex)
    self.lastError.trace()
    self.compilerRetCode = false
    return false
  end

  ! A \k<name> read before its group was opened: every group is known now
  if fwdNames
    loop x = 1 to records(self.patterns)
      get(self.patterns, x)
      if self.patterns.tokenType = 'R' and self.patterns.value._dataEnd > 1 and self.patterns.value.valuePtr[1] = '?'
        thisGroupName.setValue(self.patterns.value.valuePtr[2 : self.patterns.value._dataEnd])
        foundGroup = self.getGroupIndex(thisGroupName.getValuePtr())
        if ~foundGroup
          self.lastError.setValue('[VitRegex.compileRegex] Named backreference not found: ' & thisGroupName.getValue())
          self.lastError.trace()
          self.compilerRetCode = false
          return false
        end
        self.patterns.value.setValue(foundGroup)
        put(self.patterns)
      end
    end
    thisGroupName._dataEnd = 0
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATIONS - we spend time during regex compile to save time in searching
  !-----------------------------------------------------------------------------
  self.linkPatterns()                                                                    ! Link Brackets and Alternations. do this one FIRST (others rely on it)

  ! A name given to two groups is allowed only where the two are different alternatives: a | between them at the
  ! level of the closest group that holds both (or at the top level)
  loop y = 1 to self.groupNames.records() - 1
    if ~self.groupNames.getLine(y) then cycle.
    loop z = y + 1 to self.groupNames.records()
      if self.groupNames.getLine(z) <> self.groupNames.getLine(y) then cycle.
      hx1 = 0
      hx2 = 0
      loop x = 1 to records(self.patterns)
        get(self.patterns, x)
        if self.patterns.groupID = y then hx1 = x.
        if self.patterns.groupID = z then hx2 = x ; break.
      end
      if ~hx1 or ~hx2 then cycle.
      dupAlt = false
      loop x = hx1 to hx2 - 1
        get(self.patterns, x)
        if self.patterns.tokenType = 'O'
          dupAlt = true                                                                  ! a | at the level walked
        elsif self.patterns.tokenType = 'Q' or (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
          if self.patterns.linkIndex > x then x = self.patterns.linkIndex.               ! a group the second is not in: skipped whole
        elsif self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
          dupAlt = false                                                                 ! out of a group the second is not in: its | do not count
        end
      end
      if ~dupAlt
        self.lastError.setValue('[VitRegex.compileRegex] Duplicate named group ''' & self.groupNames.getLine(y) & ''' outside of alternation in: ' & pRegex)
        self.lastError.trace()
        self.compilerRetCode = false
        return false
      end
    end
  end
  self.analyseLiteralPrefix()                                                            ! look for prefix optimisation opportunities

  !-----------------------------------------------------------------------------
  ! PURE LITERAL DETECTION
  !-----------------------------------------------------------------------------
  ! If we extracted a literal prefix AND the pattern is just that single literal,
  ! we can skip TryMatch entirely and use direct string search
  !-----------------------------------------------------------------------------
  if self.literalPrefix._dataEnd > 0 and records(self.patterns) = 1
    get(self.patterns, 1)
    if self.patterns.tokenType = 'L' and                                                 |
       self.patterns.quantMin = 1    and                                                 |
       self.patterns.quantMax = 1
      self.isPureLiteral = true
      self.minMatchLength = self.literalPrefix._dataEnd
?     self.stTmp.trace('[VitRegex.compileRegex] Pure literal detected: "' & |
?                       self.literalPrefix.getValue() & '" NoCase=' & self.literalPrefixNoCase)
    end
  end

  ! we run extra analysis unless it's a pure literal (as we do a simple search in that case)
  if ~self.isPureLiteral
    self.analyseLiteralSuffix()
    self.analyseRequiredToken()                                                          ! look for required token optimisation opportunities
    self.analyseMinLength()                                                              ! calculate minimum match length
    self.analyseFirstCharSet()                                                           ! calculate first character set
  end

  if self.requiredToken.records() = 0                    and                             |
     self.literalPrefixNoCase = self.literalSuffixNoCase and                             |
     self.literalPrefix.equals(self.literalSuffix)
  ! check if prefix and suffix the same as there is no point searching both - do not move this code higher up!
    self.literalPrefix._dataEnd = 0                                                      ! free()
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: Pre-calculate Lookbehind Lengths
  !-----------------------------------------------------------------------------
  ! This allows O(1) checking in TryMatch instead of re-scanning
  !-----------------------------------------------------------------------------
  loop x = 1 to records(self.patterns)
?   self.stTmp.trace('[VitRegex.compileRegex] Pre-calculate Lookbehind Lengths loop x = ' & x & ' of ' & records(self.patterns))

    get(self.patterns, x)

    ! If this is a Lookaround node ('Q')
    if self.patterns.tokenType = 'Q'
      ! Calculate min/max length of the pattern inside the lookaround
      ! We pass x+1 (start of content) and linkIndex-1 (end of content)

      self.analyseSubPatternLengths(x + 1, self.patterns.linkIndex - 1, hx1, hx2)        ! last 2 parms are min and max lengths

      get(self.patterns, x)                                                              ! reget this as queue position likely moved
      self.patterns.minLen = hx1
      self.patterns.maxLen = hx2
      put(self.patterns)                                                                 ! and update
    end
  end

  ! Store the compiled pattern for future reference
  self.compiledPattern.setValue(pRegex)

? self.stTmp.trace('finished compile of ' & pRegex)
? self.debugInfo(self.stTmp,true,false)  ! put debug info into self.stTmp

  self.lowerTextNeeded = self.literalPrefixNoCase
  if ~self.lowerTextNeeded
    ! check if at least one required token is case-insensitive
    loop x = 1 to maximum(self.requiredTokenNoCase, 1)
      if self.requiredTokenNoCase[x]
        self.lowerTextNeeded = true
        break
      end
    end
  end

  self.compilerRetCode = true
  return true

isLookaroundEnd  routine ! lookEnd: is token y the ) that closes a lookahead or lookbehind?
  lookEnd = false
  get(self.patterns, y)
  if self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
    nest = 1
    loop lookTok = y - 1 to 1 by -1
      get(self.patterns, lookTok)
      if self.patterns.tokenType = 'Q'
        nest -= 1
        if nest = 0 then lookEnd = true ; break.
      elsif self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1
        case val(self.patterns.value.valuePtr[1])
        of 41 ; nest += 1
        of 40 ; nest -= 1 ; if nest = 0 then break.
        end
      end
    end
  end
  get(self.patterns, y)

!===============================================================================
! VitRegex.linkPatterns - Link Brackets and Alternations
!===============================================================================
! Post-compilation optimisation.
! Scans the pattern queue and links:
! 1. Opening brackets '(' or 'Q' to their matching closing bracket ')'
! 2. Closing brackets ')' back to their opening bracket (for debugging)
! 3. Alternation operators '|' to the end of their level
! 4. Chain Alternations: Links '(' and '|' to the *next* '|' (nextAltIndex)
!
! This speeds up TryMatch.
!===============================================================================
vitRegex.linkPatterns Procedure()
!===============================================================================
bracketPos vitDynaLong
maxPos     long(0)
x          long,auto
y          long,auto
lvl        long,auto
  code
  !-----------------------------------------------------------------------------
  ! PASS 1: Link Brackets ( and )
  !-----------------------------------------------------------------------------
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)

    ! Determine if this is an opening structure (Group or Assertion)
    if self.patterns.tokenType = 'Q' or                                  |
       (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
    ! Push Opening Bracket
      maxPos += 1
      bracketPos.set(maxPos,x)                                           ! Push (add to end of array)

    elsif self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
      if maxPos > 0
        y = bracketPos.get(maxPos)
        maxPos -= 1                                                      ! Pop Closing Bracket

        ! Link Opening to Closing
        get(self.patterns, y)
        self.patterns.linkIndex = x
        put(self.patterns)
?       self.stTmp.trace('[VitRegex.linkPatterns] Linked Open ' & y & ' to Close ' & x)

        ! Link Closing to Opening (useful for debugging)
        get(self.patterns, x)
        self.patterns.linkIndex = y
        put(self.patterns)
      else
?        self.stTmp.trace('[VitRegex.linkPatterns] Error: Unmatched closing bracket at ' & x)
      end
    end
  end

  !-----------------------------------------------------------------------------
  ! PASS 2: Link Alternations | (Jump to End)
  !-----------------------------------------------------------------------------
  ! For each '|', we need to:
  ! 1. Find the end of the current alternation level (linkIndex) -> Where to jump if Left match succeeds
  !-----------------------------------------------------------------------------
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)

    if self.patterns.tokenType = 'O'                                     ! '|'

      !-------------------------------------------------------------------------
      ! FIND END OF LEVEL (for linkIndex)
      !-------------------------------------------------------------------------
      ! Scan forward to find the closing bracket of this level
      !-------------------------------------------------------------------------
      lvl = 0
      y = x + 1

      loop while y <= records(self.patterns)
        get(self.patterns, y)

        if (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(') or |
           self.patterns.tokenType = 'Q'
          ! Opening bracket - use pre-calculated link to skip entire group
          if self.patterns.linkIndex > y
            y = self.patterns.linkIndex
          else
            lvl += 1                                                     ! defensive code - this should not happen
            self.lastError.setValue('[VitRegex.linkPatterns] Warning: expect every opening ( and Q token will have matching linkIndex')
            self.lastError.trace()
          end

        elsif self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
          if lvl = 0
            ! Found end of our level (closing bracket)
            break
          else
            lvl -= 1
          end
        end

        y += 1
      end

      ! y now points to closing bracket (or RECORDS+1 if at top level)
      get(self.patterns, x)
      self.patterns.linkIndex = y
      put(self.patterns)
    end
  end

  !-----------------------------------------------------------------------------
  ! PASS 3: Chain Alternations (nextAltIndex)
  !-----------------------------------------------------------------------------
  ! For '(' and '|' AND 'Q', find the NEXT '|' at the same level.
  ! This allows TryMatch to jump directly to the next alternative on failure
  ! without scanning.
  !-----------------------------------------------------------------------------
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)

    ! Only interested in Group Starts (G='(', Q) or Alternation Operators (O)
    if self.patterns.tokenType = 'Q' or self.patterns.tokenType = 'O' or |
       (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
       ! Scan forward for the next '|' at this level
       y = x + 1
       lvl = 0

       loop while y <= records(self.patterns)
         get(self.patterns, y)

         ! Check nesting
         if (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(') OR |
            self.patterns.tokenType = 'Q'
            ! Use linkIndex to skip nested groups entirely (Faster)
            if self.patterns.linkIndex > y
               y = self.patterns.linkIndex
            else
               lvl += 1
            end
         elsif self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
            if lvl = 0
               break                                                     ! End of group, no '|' found
            else
               lvl -= 1
            end
         elsif self.patterns.tokenType = 'O'
            if lvl = 0
               ! Found next alternation at same level!
               ! Restore x record
               get(self.patterns, x)
               self.patterns.nextAltIndex = y
               put(self.patterns)
               break
            end
         end

         y += 1
       end
       ! Restore x record loop continues
       get(self.patterns, x)
    end
  end

!===============================================================================
! VitRegex.getNextAlt - Find Next Alternation at Same Level
!===============================================================================
! Finds the next | (alternation) token at the same nesting level.
! Used to skip to the next alternative when one branch fails.
!
! OPTIMISATION:
! 1. Checks if the PREVIOUS token has a calculated nextAltIndex.
! 2. Else scans forward skipping nested groups using linkIndex.
!
! Returns: Position of next | at same level, or 0 if none found
!===============================================================================
vitRegex.getNextAlt Procedure(long pStart, long pEnd)
!===============================================================================
x   long,auto
  code
  !-----------------------------------------------------------------------------
  ! OPTIMISATION: Use Pre-calculated Jump
  !-----------------------------------------------------------------------------
  ! TryMatch is typically called where pStart is the first token of a branch.
  ! Therefore, pStart-1 should be the Opening Bracket '(' or the previous '|' or 'Q'.
  ! We calculated nextAltIndex for these tokens in LinkPatterns (Pass 3).
  !-----------------------------------------------------------------------------
  if pStart > 1
    get(self.patterns, pStart - 1)
    if ~errorcode() and self.patterns.nextAltIndex > 0
       ! Ensure the jump is within our current scope
       if self.patterns.nextAltIndex <= pEnd
          return self.patterns.nextAltIndex
       end
    end
  end

  !-----------------------------------------------------------------------------
  ! FALLBACK: Linear Scan
  !-----------------------------------------------------------------------------
  ! If we are in the middle of a branch or optimisation wasn't possible
  !-----------------------------------------------------------------------------
  x = pStart

  loop while x <= pEnd
    get(self.patterns, x)

    if self.patterns.tokenType = 'O'
      return x
    elsif (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(') |
       or self.patterns.tokenType = 'Q'
      ! Skip entire group/assertion if we're not already inside it
      if self.patterns.linkIndex > x and self.patterns.linkIndex <= pEnd
        x = self.patterns.linkIndex
      end
    elsif self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
      return 0                          ! we hit unmatched closing bracket ? left current group scope
    end

    x += 1
  end
  return 0                              ! No alternation found

!===============================================================================
! VitRegex.getBranchAlt - The next alternative, for the matcher
!===============================================================================
! What tryMatch asks when the token at pStart has failed (or what follows it has).
!
! Only the FIRST token of an alternative may go on to the next alternative, because
! the next alternative has to be tried at the text position where this one began.
! A token further along is at a later text position: when it fails it answers "no",
! the failure travels back to the first token of its alternative, and that token
! tries the next alternative from the right place.
!   end\s+if|if on 'endif': when \s+ fails, 'if' must be tried at 1, not at 4.
! The first token of an alternative is the one after a | or after an opening bracket
! (or the first token of the pattern).
!
! Returns: Position of the next | of this level, or 0 if there is none or if the
!          token at pStart is not the first of its alternative
!===============================================================================
vitRegex.getBranchAlt Procedure(long pStart, long pEnd)
!===============================================================================
  code
  if pStart > 1
    get(self.patterns, pStart - 1)
    if errorcode() then return 0.
    if self.patterns.tokenType <> 'O' and self.patterns.tokenType <> 'Q' and |
       ~(self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
      return 0
    end
  end
  return self.getNextAlt(pStart, pEnd)

!===============================================================================
! VitRegex.analyseRequiredToken - Scan for Required Token Optimisation
!===============================================================================
! Scans the pattern for a literal that MUST exist for the pattern to match.
! If found, Match() will scan for this token before attempting recursive match.
! This prevents "Catastrophic Backtracking" on non-matching strings.
! Note that required tokens are stored in the lines queue of self.requiredToken.
!
! LIMITATIONS:
!   - Cannot use literals inside Alternations (unless in all branches - complex and not done yet)
!   - Cannot use literals inside Negative assertions
!   - Cannot use literals inside Optional groups
!===============================================================================
vitRegex.analyseRequiredToken Procedure()
x                long,auto
z                long,auto
skipTo           long(0)
linkIdx          long,auto
tokenCount       long(0)
prefixCharCount  long,auto
currentNoCase    bool(false) ! Track case sensitivity for the accumulation
  code
  self.requiredToken.free(true)

  ! With an alternation at the top level no text is required by every alternative. (This is checked first:
  ! the walk below stops after 10 tokens, and may never reach the |.)
  if self.scanForAlternation(1) then return.

  ! Skip tokens that are part of the literal prefix
  ! We must advance prefixCharCount until it accounts for all literalPrefix._dataEnd
  ! characters, cycling past each token that contributes to the prefix.
  ! For group tokens we sum the literals inside them to count their contribution.
  ! For literal tokens we count directly.
  ! We stop (break) as soon as prefixCharCount >= literalPrefix._dataEnd.

  prefixCharCount = 0
  if self.literalPrefix._dataEnd > 0
    loop x = 1 to records(self.patterns)
      get(self.patterns, x)
      case val(self.patterns.tokenType)

      of 76                                       ! 'L' - literal
        if self.patterns.quantMin = 0 then break.
        prefixCharCount += self.patterns.quantMin * self.patterns.value._DataEnd
        if prefixCharCount < self.literalPrefix._dataEnd
          skipTo = x
          cycle                                   ! need more chars - keep going
        end
        skipTo = x                                ! this token completes the prefix
        break

      of 71                                       ! 'G' - group opening bracket
        if self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '('
          if self.patterns.linkIndex > x
            linkIdx = self.patterns.linkIndex     ! save BEFORE inner loop changes self.patterns
            ! Sum mandatory literals inside the group to count its prefix contribution
            loop z = x + 1 to linkIdx - 1
              get(self.patterns, z)
              if self.patterns.tokenType = 'L' and self.patterns.quantMin >= 1
                prefixCharCount += self.patterns.quantMin * self.patterns.value._DataEnd
              end
            end
            skipTo = linkIdx                      ! skip up to and including closing )
            if prefixCharCount >= self.literalPrefix._dataEnd then break.
            x = linkIdx                           ! advance outer loop past the closing )
            cycle                                 ! x becomes linkIdx+1 after cycle
          end
        end
        break                                     ! closing ) or unrecognised - stop

      else
        break                                     ! any other token type - stop
      end
    end
  end

  loop x = skipTo + 1 to records(self.patterns)
    ! Stop if we have collected the maximum allowed tokens - we stop currently at 10 tokens (adequate for all practical patterns)
    if tokenCount >= maximum(self.requiredTokenNoCase,1) then break.

    ! Skip contents of optional/negative blocks
    if x <= skipTo then cycle.                    ! do not remove!!! Note: skipTo is updated inside the loop and the check
                                                  !                  suppresses tokens that fall inside blocks that were skipped.

    get(self.patterns, x)

    ! Alternation (|) kills global requirement analysis
    if self.patterns.tokenType = 'O'
      self.requiredToken.free(true)               ! true clears lines queue
      return
    end

    ! Assertions (Q)
    case val(self.patterns.tokenType)
    of 81                                         ! 'Q'
      ! An assertion consumes nothing: what it looks at may overlap the text matched before or after it,
      ! so its contents cannot be required "in order". Skip the contents of every assertion.
      if self.patterns.linkIndex > x then skipTo = self.patterns.linkIndex.
      cycle

    of 71                                         ! 'G'     ! Groups (G)
      ! Opening bracket
      if self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '('
        linkIdx = self.patterns.linkIndex
        ! *** Save nextAltIndex NOW before self.patterns is moved to closing bracket.
        ! nextAltIndex on the opening ( was pre-calculated by linkPatterns Pass 3 so
        ! it is the position of the first | directly inside this group (at the group's
        ! own top level), or 0 if no such | exists. This gives us an O(1) pre-screen
        ! that replaces the O(n) scanForAlternation call below.
        z = self.patterns.nextAltIndex
        if linkIdx > x
          get(self.patterns, linkIdx)             ! Get closing bracket

          ! Check min occurrences
          if self.patterns.quantMin = 0
            ! Optional group - skip it. The literals before it and after it are not next to each other.
            do flushRun
            skipTo = linkIdx
            cycle
          end

          ! Mandatory group containing alternation: we cannot extract required
          ! literals from inside it (different branches have different literals).
          ! Flush any current accumulation and skip the entire group so the
          ! analysis can continue looking for literals AFTER the group.
          ! Use pre-calculated nextAltIndex (saved in z) instead of scanForAlternation.
          if z > 0                                ! alternation exists inside group (O(1) check)
            do flushRun
            skipTo = linkIdx
            cycle
          end
          ! Group is mandatory and non-alternating, process contents
          ! Restore current record (Opening bracket)
          get(self.patterns, x)
        end
      end
    end

    ! Accumulate consecutive literals. A run is only text that must appear as one piece: it ends at
    ! anything that is not a literal, at an optional literal (x? x*) and after a literal that may
    ! repeat (x+ x{2,5}), because more of it may stand between this literal and the next.
    if self.patterns.tokenType = 'L' and self.patterns.quantMin >= 1

      ! if case sensitivity changes mid-accumulation, flush first!
      if self.requiredToken._dataEnd > 0 and self.patterns.noCase <> currentNoCase then do flushRun.

      currentNoCase = self.patterns.noCase

      ! Append quantMin times to handle quantified literals
      loop self.patterns.quantMin times
        self.requiredToken.append(self.patterns.value)
      end

      if self.patterns.quantMax <> self.patterns.quantMin then do flushRun.
    else
      ! Non-literal token, or an optional literal - flush accumulated literals if any
      do flushRun
    end
  end

  ! Flush any remaining accumulated literals at the end
  do flushRun

? ! following is for debugging only
? ! remember the tokens are in the lines queue - the value is not used elsewhere
? if self.requiredToken.records()
?   self.requiredToken.join('" and "')
?   self.requiredToken.enclose('"','"')
?   self.stTmp.trace('[VitRegex.analyseRequiredToken] Found ' & self.requiredToken.records() & |
?                    ' required token' & choose(self.requiredToken.records()>1,'s','') & |
?                    ': ' & self.requiredToken.getValue())
? end

flushRun  routine                                       ! the run of literals collected so far becomes one required token
  if self.requiredToken._dataEnd > 0
    if tokenCount < maximum(self.requiredTokenNoCase,1) ! (once the table is full a further run is simply not used)
      self.requiredToken.addLine(st:end, self.requiredToken.getValuePtr())
      tokenCount += 1
      self.requiredTokenNoCase[tokenCount] = currentNoCase
    end
    self.requiredToken._dataEnd = 0                     ! Clear for next accumulation
  end

!===============================================================================
! VitRegex.analyseLiteralPrefix - Extract Literal Prefix for Optimisation
!===============================================================================
! Analyses the compiled pattern to extract a required literal prefix.
! If found, the Match method can use string search to jump to candidates instead
! of trying to match at every position. This can save a lot of time/effort.
!
! HANDLES:
!   - Simple literals: abc -> "abc"
!   - Quantified literals: a{3}bc -> "aaabc", a{2,5}bc -> "aa"
!   - Grouped literals: (ab)+c -> "ab", (ab){3}c -> "abababc"
!   - Mixed: (ab)+cd -> "ab"
!
! LIMITATIONS:
!   - Cannot optimise if first token is optional (a*bc won't use "bc")
!   - Cannot optimise character classes yet ([abc]def)
!   - Cannot optimise alternations ((cat|dog)fish)
!   - Anchored patterns (^abc) don't use prefix search
!===============================================================================
vitRegex.analyseLiteralPrefix Procedure() ! see if we can optimise by searching first for a prefix
!===============================================================================
x           long,auto
z           long,auto
closingPos  long,auto
startPos    long,auto
groupReps   long,auto
tmpPrefix   &StringTheory                 ! probably safer than using self.stTmp
  code

  self.literalPrefix._dataEnd = 0                                                    ! self.literalPrefix.free()
  if records(self.patterns) = 0 then return.

  get(self.patterns, 1)
  ! Check for anchor at start
  if self.patterns.tokenType = 'N' or                                                | ^
     self.patterns.tokenType = 'P' or                                                | \A
     self.patterns.tokenType = 'F'                                                   ! \G
    return                                                                           ! Anchored patterns can't use prefix search optimisation
  end

  self.literalPrefixNoCase = self.patterns.noCase

  !-----------------------------------------------------------------------------
  ! PHASE 1: Process First Token (Group or Literal)
  !-----------------------------------------------------------------------------
  case val(self.patterns.tokenType)
  of 71                                                                              ! 'G'
    if self.patterns.value._DataEnd <> 1 or self.patterns.value.valuePtr[1] <> '('
      return
    end

    !---------------------------------------------------------------------------
    ! First token is a GROUP: (pattern)quantifier
    !---------------------------------------------------------------------------
    closingPos = self.patterns.linkIndex

    if closingPos = 0 or closingPos > records(self.patterns)
      return                                                                         ! Invalid group structure
    end

    ! check in case there is alternations which cannot be optimised
    get(self.patterns, closingPos+1)
    if ~errorcode() and self.patterns.tokenType = 'O' then return.                   ! alternation

    ! Get quantifiers from closing bracket
    get(self.patterns, closingPos)
    if self.patterns.isLazy and self.patterns.quantMax <> self.patterns.quantMin
      return                                                                         ! Don't use prefix optimisation for lazy-quantified groups
    end
    if self.patterns.quantMin < 1
      return                                                                         ! Group is optional - can't use as prefix
    end

    groupReps = self.patterns.quantMin

    ! Extract literals from inside group (tokens between brackets)
    tmpPrefix &= self.getStFromPool()

    loop x = 2 to closingPos - 1
      get(self.patterns, x)

?     self.stTmp.trace('In possible prefix group. x = ' & x & |
?                   ' tokenType = ' & self.patterns.tokenType & |
?                   ' token value = ' & self.patterns.value.getValue())

      ! Group must contain only simple non-quantified literals
      if self.patterns.tokenType <> 'L'                             or               | ! Group contains non-literal (alternation, nested group, etc.)
         self.patterns.quantMin <> 1 or self.patterns.quantMax <> 1 or               | ! Group contains quantified literal - too complex
         self.patterns.noCase <> self.literalPrefixNoCase                            ! Case mode changes inside group
        tmpPrefix &= self.returnStToPool(tmpPrefix)
        return
      end

      tmpPrefix.append(self.patterns.value)
    end

    ! Repeat group content groupReps times
    ! Example: (ab){3} -> append "ab" 3 times = "ababab"
    loop groupReps times
      self.literalPrefix.append(tmpPrefix)
    end

    tmpPrefix &= self.returnStToPool(tmpPrefix)

    ! Check if we can continue past this group
    get(self.patterns, closingPos)
    if self.patterns.quantMax <> self.patterns.quantMin
      ! Can't include tokens after group in prefix, but must check for alternations
      if self.scanForAlternation(closingPos + 1)
        self.literalPrefix._dataEnd = 0
      elsif self.literalPrefixNoCase
        vrLowerSt(self.literalPrefix)
      end
      return
    end
    startPos = closingPos + 1

  of 76                                                                              ! 'L'
    !---------------------------------------------------------------------------
    ! First token is a LITERAL: literal quantifier
    !---------------------------------------------------------------------------
    if self.patterns.quantMin < 1
      return                                                                         ! First literal is optional - can't use as prefix
    end

    if self.patterns.isLazy and self.patterns.quantMax <> self.patterns.quantMin
      return                                                                         ! Don't use prefix optimisation for lazy quantifiers
    end

    ! Add literal repeated quantMin times
    ! Example: a{3} -> add "aaa"
    loop self.patterns.quantMin times
      self.literalPrefix.append(self.patterns.value)
    end

    if self.patterns.quantMax <> self.patterns.quantMin
      if self.scanForAlternation(2)
        self.literalPrefix._dataEnd = 0
      elsif self.literalPrefixNoCase
        vrLowerSt(self.literalPrefix)
      end
      return
    end

    startPos = 2

  else
    ! First token is not a literal or simple group
    return                                                                           ! Can't optimise (character class, assertion, etc.)
  end

  !-----------------------------------------------------------------------------
  ! PHASE 2: Continue with Subsequent Literals
  !-----------------------------------------------------------------------------
  ! Add any additional consecutive required literals after the first token.
  ! Handles both bare literals AND mandatory non-alternating groups containing
  ! only simple literals - e.g. (A) (B) can now yield prefix "A B" not just "A ".
  !-----------------------------------------------------------------------------
  loop x = startPos to records(self.patterns)
    get(self.patterns, x)

    if self.patterns.tokenType = 'O'                                                 ! alternation found
      self.literalPrefix._dataEnd = 0                                                ! Clear and exit immediately
      return
    end

    !---------------------------------------------------------------------------
    ! LITERAL TOKEN
    !---------------------------------------------------------------------------
    if self.patterns.tokenType = 'L'
      if self.patterns.quantMin < 1 then break.                                      ! optional - stop
      if self.patterns.noCase <> self.literalPrefixNoCase then break.                ! case mode change - stop

      ! Add this literal repeated quantMin times
      loop self.patterns.quantMin times
        self.literalPrefix.append(self.patterns.value)
      end

      ! If variable quantification, stop here (prefix is still valid up to this point)
      if self.patterns.quantMax <> self.patterns.quantMin then break.

      cycle                                                                          ! continue to next token

    !---------------------------------------------------------------------------
    ! GROUP TOKEN - mirror Phase 1 group handling
    !---------------------------------------------------------------------------
    elsif self.patterns.tokenType = 'G' and                                          |
          self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '('

      closingPos = self.patterns.linkIndex
      if closingPos = 0 or closingPos > records(self.patterns) then break.

      ! Check for alternation inside group - cannot optimise
      if self.scanForAlternation(x + 1, closingPos - 1) then break.

      ! Get quantifiers from closing bracket
      get(self.patterns, closingPos)
      if self.patterns.quantMin < 1 then break.                                      ! optional group - stop
      if self.patterns.isLazy and self.patterns.quantMax <> self.patterns.quantMin then break.

      groupReps = self.patterns.quantMin

      ! Extract literals from inside group - must all be simple non-quantified literals
      tmpPrefix &= self.getStFromPool()

      loop z = x + 1 to closingPos - 1
        get(self.patterns, z)
        if self.patterns.tokenType <> 'L'                             or             |
           self.patterns.quantMin <> 1 or self.patterns.quantMax <> 1 or             |
           self.patterns.noCase <> self.literalPrefixNoCase
          tmpPrefix &= self.returnStToPool(tmpPrefix)
          break
        end
        tmpPrefix.append(self.patterns.value)
      end

      if tmpPrefix &= null then break.                                               ! group contents were too complex

      ! Append group content groupReps times
      loop groupReps times
        self.literalPrefix.append(tmpPrefix)
      end

      tmpPrefix &= self.returnStToPool(tmpPrefix)

      ! If variable quantification, stop after this group
      get(self.patterns, closingPos)
      if self.patterns.quantMax <> self.patterns.quantMin then break.

      ! Skip x past closing bracket - loop increment will move to closingPos+1
      x = closingPos
      cycle

    !---------------------------------------------------------------------------
    ! Closing bracket ')' - reached if a group was entered without the G( arm
    ! (should not normally happen, but stop cleanly if it does)
    !---------------------------------------------------------------------------
    elsif self.patterns.tokenType = 'G' and                                          |
          self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
      break

    else
      break                                                                          ! Any other token type - stop
    end
  end

  ! Check the rest of the pattern for any top-level alternations
  if self.scanForAlternation(x)
    self.literalPrefix._dataEnd = 0                                                  ! cannot optimise
  elsif self.literalPrefix._dataEnd > 0
    if self.literalPrefixNoCase then vrLowerSt(self.literalPrefix).                  ! we use lower case on both needle and haystack
?   self.stTmp.trace('[VitRegex.analyseLiteralPrefix] Found prefix: "' & |
?                     self.literalPrefix.getValue() & '" (len=' & |
?                     self.literalPrefix._dataEnd & ', NoCase=' & self.literalPrefixNoCase & ')')
  end

!===============================================================================
! VitRegex.analyseLiteralSuffix - Extract Required Literal Suffix
!===============================================================================
! Walks BACKWARDS through the compiled pattern to find a required literal
! string at the end of any match.
!
! NOTE: not used in multiline mode, as $ matches line endings and not just the end of string
!       not used where non-anchored as these are caught by required tokens
!
! ALGORITHM:
!   1. Skip trailing $ and zero-width tokens (^, \b, \B)
!   2. Collect consecutive required literals (quantMin >= 1) from the end
!   3. Walk into mandatory non-alternating groups containing only simple literals
!   4. Stop at anything optional, non-literal, or too complex
!
! EXAMPLES:
!   \d+ERROR$         -> suffix = 'ERROR'      (bare literal, end-anchored)
!   \d+(ERROR)$       -> suffix = 'ERROR'      (mandatory literal-only group)
!   \d+(foo)(bar)$    -> suffix = 'foobar'     (two adjacent literal groups)
!   \d+(foo){3}$      -> suffix = 'foofoofoo'  (quantified literal group)
!   \d+(foo){2,3}$    -> suffix = 'foofoo'     (uses quantMin, stops there)
!   \d+a{3}bc$        -> suffix = 'aaabc'      (quantified bare literal)
!   \d+[A-Z]+$        -> suffix = ''           (char class - can't determine)
!   \d+(\w+)(foo)$    -> suffix = 'foo'        (complex group stops backward walk)
!
!===============================================================================
vitRegex.analyseLiteralSuffix Procedure()
!===============================================================================
x             long,auto
y             long,auto           ! inner loop variable for group contents
z             long,auto           ! token value used for Zero width bitmap ops
openPos       long,auto           ! position of matching opening bracket
groupReps     long,auto           ! mandatory repetitions of current group
canContinue   bool,auto           ! false if variable quantifier: stop after this group
groupNoCase   bool,auto           ! noCase flag established from group content
noCase        bool(false)
tmpSuffix     &StringTheory       ! temp buffer for accumulated group literal content
reps          long,auto           ! the repetitions of a literal or group put into the suffix
maxSuffixLen  equate(4096)        ! the end of the text is compared with the suffix: its last 4096 characters do that as well as more
  code

  self.literalSuffix._dataEnd = 0                    ! free()

  if records(self.patterns) = 0 then return.

  ! get last pattern to make sure it is end anchored
  get(self.patterns, records(self.patterns))
  if self.patterns.tokenType <> 'E' then return.     ! not $ - not end anchored

  ! In multiline mode $ matches line endings not just absolute end, so there is no suffix to check.
  ! (It is the mode of the $ itself that counts.)
  if self.patterns.tokenMultiLine then return.

  ! With an alternation at the top level only the LAST alternative ends with this $:
  ! a|bc$ also matches a text that ends with 'a'. No suffix can be required.
  if self.scanForAlternation(1) then return.

  !-----------------------------------------------------------------------------
  ! Walk BACKWARDS through pattern tokens
  !-----------------------------------------------------------------------------
  loop x = records(self.patterns)-1 to 1 by -1
    get(self.patterns, x)

    z = val(self.patterns.tokenType)

    if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
      cycle                                                        ! ZERO-WIDTH TOKENS: skip over these
    end

    case z
    !---------------------------------------------------------------------------
    ! LITERAL TOKEN: accumulate directly
    !---------------------------------------------------------------------------
    of 76                                                          ! 'L'
      if self.patterns.quantMin = 0 then break.                    ! optional - stop here

      if self.literalSuffix._dataEnd = 0                           ! first content: establish overall noCase
        noCase = self.patterns.noCase
      else
        if noCase <> self.patterns.noCase then break.              ! case mode change - stop
      end

      if self.patterns.value._dataEnd
        if self.patterns.quantMin = 1
          self.literalSuffix.prepend(self.patterns.value.valuePtr[1 : self.patterns.value._dataEnd])
        else
          ! The repeated text is built once and put in front once (one prepend for each repetition took
          ! a time that grew with the square of the count). It is no longer than the suffix can use.
          reps = self.patterns.quantMin
          if reps > maxSuffixLen / self.patterns.value._dataEnd + 1 then reps = maxSuffixLen / self.patterns.value._dataEnd + 1.
          tmpSuffix &= self.getStFromPool()
          tmpSuffix.setValue(self.patterns.value)
          tmpSuffix.setAll(reps * self.patterns.value._dataEnd)
          self.literalSuffix.prepend(tmpSuffix)
          tmpSuffix &= self.returnStToPool(tmpSuffix)
        end
      end
      if self.literalSuffix._dataEnd >= maxSuffixLen
        self.literalSuffix.RemoveFromPosition(1,self.literalSuffix._dataEnd - maxSuffixLen) ! long enough: keep its last part, and look no further left
        break
      end
      ! A literal that may repeat (l+ in hel+o$): the suffix is right up to here, but more of this
      ! literal may stand before it, so what is to its left is not next to it.
      if self.patterns.quantMax <> self.patterns.quantMin then break.
      cycle

    !---------------------------------------------------------------------------
    ! GROUP CLOSING BRACKET: look inside if mandatory and literal-only
    ! Mirrors analyseLiteralPrefix Phase 2 group logic, in reverse
    !---------------------------------------------------------------------------
    of 71                                                          ! 'G'
      if self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'

        ! Quantifiers live on the closing bracket - save them BEFORE
        ! the inner loop moves self.patterns to another record
        if self.patterns.quantMin < 1 then break.                  ! optional group - stop
        groupReps   = self.patterns.quantMin

        if self.patterns.quantMax = self.patterns.quantMin
          canContinue = true
        else
          canContinue = false
        end

        ! linkIndex on ')' points back to the matching '('
        openPos = self.patterns.linkIndex
        if openPos < 1 or openPos >= x then break.                 ! safety - malformed pattern

        ! A lookaround's contents are not text the match ends with ((?<<!;)$ means the opposite)
        get(self.patterns, openPos)
        if self.patterns.tokenType = 'Q' then break.

        ! Cannot extract a reliable suffix from an alternating group
        ! e.g. (foo|bar)$ - last chars could be 'foo' or 'bar'
        if self.scanForAlternation(openPos + 1, x - 1) then break.

        !-----------------------------------------------------------------------
        ! Walk group contents FORWARDS collecting only simple non-quantified literals
        ! (we prepend the whole collected string afterwards to maintain order)
        !-----------------------------------------------------------------------
        tmpSuffix &= self.getStFromPool()

        loop y = openPos + 1 to x - 1
          get(self.patterns, y)

          ! Only accept simple literals with no quantification
          if self.patterns.tokenType <> 'L' or                     |
             self.patterns.quantMin  <> 1   or                     |
             self.patterns.quantMax  <> 1
            tmpSuffix &= self.returnStToPool(tmpSuffix)            ! too complex - signal failure
            break
          end

          ! Track noCase from the first literal inside this group;
          ! subsequent literals inside the same group must match it
          if y = openPos + 1                                       ! first token: establish group noCase
            groupNoCase = self.patterns.noCase
          elsif self.patterns.noCase <> groupNoCase
            tmpSuffix &= self.returnStToPool(tmpSuffix)            ! case mode changes inside group - stop
            break
          end

          tmpSuffix.append(self.patterns.value)
        end

        if tmpSuffix &= null then break.                           ! inner walk failed - stop entire backward scan

        if ~tmpSuffix._dataEnd                                     ! group was empty - nothing to contribute
          tmpSuffix &= self.returnStToPool(tmpSuffix)
          break
        end

        ! Check noCase consistency with whatever suffix content we already have
        if self.literalSuffix._dataEnd = 0
          noCase = groupNoCase                                     ! first content: establish overall noCase from group
        elsif noCase <> groupNoCase
          tmpSuffix &= self.returnStToPool(tmpSuffix)
          break                                                    ! case mode change vs earlier suffix - stop
        end

        ! Put the group content in front groupReps times (e.g. (foo){3} -> "foofoofoo"), built once and
        ! put in front once, and no longer than the suffix can use
        reps = groupReps
        if reps > maxSuffixLen / tmpSuffix._dataEnd + 1 then reps = maxSuffixLen / tmpSuffix._dataEnd + 1.
        if reps > 1 then tmpSuffix.setAll(reps * tmpSuffix._dataEnd).
        self.literalSuffix.prepend(tmpSuffix)

        tmpSuffix &= self.returnStToPool(tmpSuffix)

        if self.literalSuffix._dataEnd >= maxSuffixLen
          self.literalSuffix.RemoveFromPosition(1,self.literalSuffix._dataEnd - maxSuffixLen) ! long enough: keep its last part, and look no further left
          break
        end

        ! Variable quantifier: suffix is still valid but we cannot extend further left.
        ! e.g. (foo)+ - suffix "foo" is correct but we don't know what comes before.
        if ~canContinue then break.

        ! Skip the outer loop past the opening bracket
        ! (loop step of -1 will move to openPos-1 on the next iteration)
        x = openPos
        cycle

      end
      break                                                        ! opening '(' or any other G variant - stop

    else
      break                                                        ! non-literal, non-group token - stop collecting
    end
  end

  self.literalSuffixNoCase = noCase
  if noCase then vrLowerSt(self.literalSuffix).

? self.stTmp.trace('[VitRegex.analyseLiteralSuffix] Suffix: [' & self.literalSuffix.getValue() & ']' & |
?                   ' NoCase: ' & self.literalSuffixNoCase)

!===============================================================================
! VitRegex.isOneWayRepeat - can every repetition of a group match in one way only?
!===============================================================================
! True when the contents of the group from pOpen to pClose hold no alternation, no token whose count may vary,
! no \R and no backreference: then each repetition can match in one way only, and matching the group one
! repetition at a time (the fallback at a limit) gives the same answer as trying every way. When it is false,
! that fallback can miss a match.
! The patterns queue is left on the record it was on.
!===============================================================================
vitRegex.isOneWayRepeat Procedure(long pOpen, long pClose) !, bool
!===============================================================================
x       long,auto
wasOn   long,auto
oneWay  bool(true)
  code
  wasOn = pointer(self.patterns)
  loop x = pOpen + 1 to pClose - 1
    get(self.patterns, x)
    case val(self.patterns.tokenType)
    of 79 orof 85 orof 82 ! 'O' an alternation, 'U' \R (one or two characters), 'R' a backreference
      oneWay = false
      break
    end
    if self.patterns.quantMin <> self.patterns.quantMax then oneWay = false ; break.
  end
  if wasOn then get(self.patterns, wasOn).
  return oneWay

!===============================================================================
vitRegex.scanForAlternation Procedure(long pStartPos, long pEndPos=0) !, bool  returns true/false
!===============================================================================
! Scans from pStartPos to pEndPos looking for top-level alternations.
! Returns true if alternation found, false otherwise.
! Properly skips nested groups and assertions using linkIndex.
! pEndPos=0 (default) means scan to end of patterns.
!===============================================================================
x      long,auto
  code
  if pEndPos < 1
    pEndPos = records(self.patterns)
  elsif pEndPos > records(self.patterns)
    self.lastError.setValue('[VitRegex.scanForAlternation] requested pEndPos of ' & pEndPos & ' is higher than max ' & records(self.patterns))
    self.lastError.trace()
    pEndPos = records(self.patterns)
  end

  loop x = pStartPos to pEndPos
    get(self.patterns, x)
    if self.patterns.tokenType = 'O'    ! O = Alternation
      return true                       ! Found alternation
    elsif (self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(') |
       or self.patterns.tokenType = 'Q' ! Assertions (lookahead/lookbehind) are zero-width - skip to closing bracket
      if self.patterns.linkIndex > x
        x = self.patterns.linkIndex
      end
    end
  end
  return false                          ! No alternation found

!===============================================================================
! VitRegex.analyseMinLength - Calculate Minimum Match Length
!===============================================================================
! Calculates the minimum number of characters required for any possible match.
! This allows findPos to skip positions where not enough characters remain.
!
! ALGORITHM:
!   - Literals: count quantMin characters
!   - Character classes/escapes: count quantMin (each matches 1 char)
!   - Groups: recursively analyse contents, multiply by quantMin
!   - Alternations: take MINIMUM of all branches
!   - Zero-width (^, $, \b, assertions): 0 characters
!   - Optional elements (quantMin=0): 0 characters
!
! EXAMPLE:
!   Pattern: \d{3}-\d{4}
!   Min length: 3 + 1 + 4 = 8 characters
!
!   Pattern: (cat|dog)s
!   Min length: min(3,3) + 1 = 4 characters
!
!   Pattern: a*bc
!   Min length: 0 + 1 + 1 = 2 characters
!===============================================================================
vitRegex.analyseMinLength Procedure()
!===============================================================================
x              long,auto
z              long,auto
minLen         long(0)
altMinLen      long,auto   ! AutoCheck: was long(0) - set before it is read, so that starting value is never used
groupMinLen    long,auto
closingPos     long,auto
altStart       long,auto
altEnd         long,auto
topAltMinLen   long(-1)    ! minimum across top-level branches (-1 = not yet set)
hasTopLevelAlt bool(false) ! set to true when we encounter a top-level alternation
nestedClose    long,auto   ! closing bracket index of a nested group
subMin         long,auto   ! min length returned by analyseSubPatternLengths
subMax         long,auto   ! max length returned by analyseSubPatternLengths
                           ! NOTE: subMax is unused here BUT is required because
                           ! analyseSubPatternLengths takes both parameters by reference
  code
  self.minMatchLength = 0

  if records(self.patterns) = 0 then return.

  !-----------------------------------------------------------------------------
  ! MAIN loop: Process each token at top level
  !-----------------------------------------------------------------------------
  x = 1
  loop while x <= records(self.patterns)
    get(self.patterns, x)

    !---------------------------------------------------------------------------
    ! ZERO-WIDTH TOKENS:
    !---------------------------------------------------------------------------
    z = val(self.patterns.tokenType)

    if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
      x += 1
      cycle                                                           ! ZERO-WIDTH TOKENS: skip over these as don't contribute to minimum length
    end

    if z = 81                                                         ! 'Q' - Assertions (lookahead/lookbehind)
      ! Assertions are zero-width - skip to closing bracket
      if self.patterns.linkIndex > x
        x = self.patterns.linkIndex + 1
      else
        x += 1
      end
      cycle
    end

    !---------------------------------------------------------------------------
    ! GROUPS: Recursively analyse contents
    !---------------------------------------------------------------------------
    if self.patterns.tokenType = 'G'    and                           |
       self.patterns.value._DataEnd = 1 and                           |
       self.patterns.value.valuePtr[1] = '('

      closingPos = self.patterns.linkIndex
      if closingPos > x
        ! Check if group contains alternation
        if self.scanForAlternation(x + 1, closingPos - 1)
          !---------------------------------------------------------------------
          ! ALTERNATION: Find minimum across all branches
          !---------------------------------------------------------------------
          ! Scan each branch and take the minimum length
          !---------------------------------------------------------------------
          altMinLen = -1                                              ! Will be set to first branch length
          altStart = x + 1

          loop
            ! Find next alternation or end of group
            altEnd = altStart
            loop while altEnd < closingPos
              get(self.patterns, altEnd)

              ! Check for alternation at this level
              if self.patterns.tokenType = 'O'
                break                                                 ! Found alternation
              end

              ! Skip nested groups
              if (self.patterns.tokenType = 'G'          and          |
                  self.patterns.value._DataEnd = 1       and          |
                  self.patterns.value.valuePtr[1] = '(') or           |
                 self.patterns.tokenType = 'Q'
                if self.patterns.linkIndex > altEnd
                  altEnd = self.patterns.linkIndex
                end
              end
              altEnd += 1
            end

            ! Calculate length of this branch
            groupMinLen = 0
            loop while altStart < altEnd
              get(self.patterns, altStart)

              ! Count characters for this token
              case val(self.patterns.tokenType)
              of 76                                                   ! 'L' - Literal
                groupMinLen += self.patterns.quantMin * self.patterns.value._DataEnd

              of 65 orof 68 orof 87 orof 83 orof 72 orof 73 orof 88 orof 89 orof 90 orof 67 orof 85
                ! A .   D \d    W \w    S \s    H \h    I \v    X \D   Y \W     Z \S   C class  U \R
                groupMinLen += self.patterns.quantMin                 ! assume 1 char each even though \R could be 2 for crlf

              of 82                                                   ! 'R' - Backreference
                ! Backreferences can be 0 length if group didn't match
                ! Conservative: assume 0 length
                ! (Could be smarter by tracking referenced group)
              of 81                                                   ! 'Q' - a lookaround has no length: step over its contents
                if self.patterns.linkIndex > altStart then altStart = self.patterns.linkIndex.
              of 71                                                   ! 'G' - Nested group
                if self.patterns.value._DataEnd = 1 and               |
                   self.patterns.value.valuePtr[1] = '('
                  nestedClose = self.patterns.linkIndex
                  if nestedClose > altStart
                    ! Delegate to analyseSubPatternLengths for accurate nested min length
                    self.analyseSubPatternLengths(altStart + 1, nestedClose - 1, subMin, subMax)
                    ! Read quantifier from the nested group's closing bracket
                    get(self.patterns, nestedClose)
                    groupMinLen += subMin * self.patterns.quantMin
                    altStart = nestedClose                            ! jump to ')'; loop's altStart += 1 moves past it
                  end
                end
              end
              altStart += 1
            end
            ! Update minimum across branches
            if altMinLen = -1 or groupMinLen < altMinLen
              altMinLen = groupMinLen
            end

            ! Check if we found an alternation
            get(self.patterns, altEnd)
            if altEnd >= closingPos or self.patterns.tokenType <> 'O'
              break                                                   ! No more branches
            end

            ! Move to next branch (after the |)
            altStart = altEnd + 1
          end

          ! Get quantifiers from closing bracket
          get(self.patterns, closingPos)
          minLen += altMinLen * self.patterns.quantMin
        else
          !---------------------------------------------------------------------
          ! NON-ALTERNATING GROUP: Count all required characters
          !---------------------------------------------------------------------
          groupMinLen = 0
          loop altStart = x + 1 to closingPos - 1
            get(self.patterns, altStart)
            case val(self.patterns.tokenType)
            of 76                                                     ! 'L'  ! 'L' - Literal
              groupMinLen += self.patterns.quantMin * self.patterns.value._DataEnd
            of 65 orof 68 orof 87 orof 83 orof 72 orof 73 orof 88 orof 89 orof 90 orof 67 orof 85
              ! A .   D \d    W \w    S \s    H \h    I \v    X \D   Y \W     Z \S   C class  U \R
              groupMinLen += self.patterns.quantMin                   ! assume 1 char each even though \R could be 2 for crlf
            of 82                                                     ! 'R' - Backreference (assume 0)
              ! Conservative: assume 0 length
            of 81                                                     ! 'Q' - a lookaround has no length: step over its contents
              if self.patterns.linkIndex > altStart then altStart = self.patterns.linkIndex.
            of 71                                                     ! 'G' - Nested group
              if self.patterns.value._DataEnd = 1 and                 |
                 self.patterns.value.valuePtr[1] = '('
                nestedClose = self.patterns.linkIndex
                if nestedClose > altStart
                  ! Delegate to analyseSubPatternLengths for accurate nested min length
                  self.analyseSubPatternLengths(altStart + 1, nestedClose - 1, subMin, subMax)
                  ! Read quantifier from the nested group's closing bracket
                  get(self.patterns, nestedClose)
                  groupMinLen += subMin * self.patterns.quantMin
                  altStart = nestedClose                              ! jump to ')'; loop increments to nestedClose+1
                end
              end
            end
          end

          ! Get quantifiers from closing bracket
          get(self.patterns, closingPos)
          minLen += groupMinLen * self.patterns.quantMin
        end

        ! Skip past this group
        x = closingPos + 1
        cycle
      end
    end

    !---------------------------------------------------------------------------
    ! TOP-LEVEL ALTERNATION: track minimum across all branches
    !---------------------------------------------------------------------------
    if self.patterns.tokenType = 'O'
      hasTopLevelAlt = true
      ! minLen now holds the accumulated length of the branch we just finished.
      ! Record it as a candidate minimum.
      if topAltMinLen = -1 or minLen < topAltMinLen
        topAltMinLen = minLen
      end
      minLen = 0                                                      ! reset accumulator for the next branch
      x += 1
      cycle
    end

    !---------------------------------------------------------------------------
    ! SIMPLE TOKENS: Add minimum characters (len * qty)
    !---------------------------------------------------------------------------
    case val(self.patterns.tokenType)
    of 76                                                             ! 'L' - Literal
      ! Multiply by string length
      minLen += self.patterns.quantMin * self.patterns.value._DataEnd


    of 65 orof 68 orof 87 orof 83 orof 72 orof 73 orof 88 orof 89 orof 90 orof 67 orof 85
      ! A .   D \d    W \w    S \s    H \h    I \v    X \D   Y \W     Z \S   C class  U \R
      ! \R minimum is 1 char per repetition (could be 2 for CRLF but min is 1)
      minLen += self.patterns.quantMin

    of 82                                                             ! 'R' - Backreference
      ! Backreferences can be 0 length
      ! Conservative: assume 0 length
    end
    x += 1
  end

  if hasTopLevelAlt
    ! Do the final branch comparison (the last branch never hit an 'O')
    if topAltMinLen = -1 or minLen < topAltMinLen
      topAltMinLen = minLen
    end
    self.minMatchLength = topAltMinLen
  else
    self.minMatchLength = minLen
  end

? if self.minMatchLength > 0
?   self.stTmp.trace('[VitRegex.analyseMinLength] Minimum match length: ' & |
?                     self.minMatchLength & ' characters')
? end

!===============================================================================
! VitRegex.mergeTokenFirstChars - Token First-Character Bitmap Helper
!===============================================================================
! Reads the current self.patterns record and ORs the set of characters that
! can START a match of that token into pTarget (a 32-byte bitmap).
!
! Returns true  if the token was handled.
! Returns false if the token is too complex to optimise (G, R, Q, etc.) -
!               caller must treat this as "cannot optimise" and return.
!
! IMPORTANT - 'L' (literal) case:
!   Literals are pre-lowercased at compile time in noCase mode, so only the
!   uppercase variant is added here for noCase (the lowercase is already set
!   by the literal value itself).
!
! NOTE: uses the module-level *Longs overlays (digitLongs, wordCharLongs etc.)
!       for efficient 8-step long operations on the D/W/S/H/I/X/Y/Z tokens.
!===============================================================================
vitRegex.mergeTokenFirstChars Procedure(*string pTarget) !, bool
!===============================================================================
targetBytes  byte,dim(32),over(pTarget)
targetLongs  long,dim(8),over(pTarget)
charVal      long,auto
y            long,auto
bitmapCopy   string(32),auto
bitmapLongs  long,dim(8),over(bitmapCopy)
bitmapBytes  byte,dim(32),over(bitmapCopy)
  code
  case val(self.patterns.tokenType)

  !---------------------------------------------------------------------------
  ! 'L' - Literal (pre-lowercased at compile time for noCase)
  !---------------------------------------------------------------------------
  of 76
    charVal = val(self.patterns.value.valuePtr[1])
    targetBytes[bshift(charVal,-3)+1] =                                                  |
      bor(targetBytes[bshift(charVal,-3)+1], bshift(1, band(charVal,7)))
    if self.patterns.noCase                                                              ! every character of its case set
      charVal = val(foldLower[val(self.patterns.value.valuePtr[1]) + 1])
      loop y = 0 to 255
        if val(foldLower[y + 1]) = charVal
          targetBytes[bshift(y,-3)+1] = bor(targetBytes[bshift(y,-3)+1], bshift(1, band(y,7)))
        end
      end
    end

  !---------------------------------------------------------------------------
  ! 'C' - Character class (bitmap pre-computed at compile time)
  !---------------------------------------------------------------------------
  of 67
    bitmapCopy = self.patterns.bitmap                                                    ! copy queue field to overlaid local
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], bitmapLongs[y])
    end

  !---------------------------------------------------------------------------
  ! 'D' - \d digits [0-9]
  !---------------------------------------------------------------------------
  of 68
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], digitLongs[y])
    end

  !---------------------------------------------------------------------------
  ! 'W' - \w word chars [a-zA-Z0-9_]
  !---------------------------------------------------------------------------
  of 87
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], wordCharLongs[y])
    end

  !---------------------------------------------------------------------------
  ! 'S' - \s whitespace (space, tab, CR, LF)
  !---------------------------------------------------------------------------
  of 83
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], whitespaceLongs[y])
    end

  !---------------------------------------------------------------------------
  ! 'H' - \h horizontal whitespace (space, tab, NBSP)
  !---------------------------------------------------------------------------
  of 72
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], hWhitespaceLongs[y])
    end

  !---------------------------------------------------------------------------
  ! 'I' - \v vertical whitespace (LF, VT, FF, CR)
  !---------------------------------------------------------------------------
  of 73
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], vWhitespaceLongs[y])
    end

  !---------------------------------------------------------------------------
  ! 'X' - \D non-digit
  !---------------------------------------------------------------------------
  of 88
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], bxor(digitLongs[y], -1))
    end

  !---------------------------------------------------------------------------
  ! 'Y' - \W non-word
  !---------------------------------------------------------------------------
  of 89
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], bxor(wordCharLongs[y], -1))
    end

  !---------------------------------------------------------------------------
  ! 'Z' - \S non-whitespace
  !---------------------------------------------------------------------------
  of 90
    loop y = 1 to 8
      targetLongs[y] = bor(targetLongs[y], bxor(whitespaceLongs[y], -1))
    end

  !---------------------------------------------------------------------------
  ! 'U' - \R generic line break (LF or CR/CRLF)
  !---------------------------------------------------------------------------
  of 85
    charVal = 10                                                                         ! LF
    targetBytes[bshift(charVal,-3)+1] =                                                  |
      bor(targetBytes[bshift(charVal,-3)+1], bshift(1, band(charVal,7)))
    charVal = 13                                                                         ! CR (also starts CRLF)
    targetBytes[bshift(charVal,-3)+1] =                                                  |
      bor(targetBytes[bshift(charVal,-3)+1], bshift(1, band(charVal,7)))

  !---------------------------------------------------------------------------
  ! 'A' - . any character
  !---------------------------------------------------------------------------
  of 65
    clear(bitmapCopy, 1)                                                                 ! the dot's own set: all bits ...
    if ~self.patterns.tokenDotAll
      loop charVal = 10 to 13 by 3                                                       ! ... but LF and CR (a dot does match VT and FF)
        bitmapBytes[bshift(charVal,-3)+1] =                                              |
          band(bitmapBytes[bshift(charVal,-3)+1], bxor(bshift(1, band(charVal,7)), 255))
      end
    end
    loop y = 1 to 8                                                                      ! OR it in: an optional token before the dot may have set LF or CR
      targetLongs[y] = bor(targetLongs[y], bitmapLongs[y])
    end

  else
    return false                                                                         ! G, R, Q, etc. - too complex
  end

  return true

!===============================================================================
! VitRegex.analyseFirstCharSet - Calculate First Character Set
!===============================================================================
! Analyses the pattern to determine which characters can possibly START a match.
! Creates a bitmap of valid first characters for quick position filtering.
!
! We handle both top-level alternations like "cat|dog" and grouped like "(cat|dog)"
!
! ALGORITHM:
!   - Literals: Set bit for that character (+ uppercase variant if noCase)
!   - Character classes: Copy the class bitmap
!   - Groups: Analyse first element (handle alternations by merging)
!   - Escape sequences: Set appropriate character ranges
!   - Anchors (^): Skip (zero-width)
!   - Optional elements: accumulate their first chars into the set *and*
!     continue scanning for the next token (mandatory or optional).  Only give
!     up on the optimisation if (a) we hit something too complex to analyse, or
!     (b) we exhaust all tokens without ever finding a mandatory one (meaning the
!     pattern can match empty string, so any position is a valid start).
!   - Top-level alternation: Merge first chars from ALL branches
!
! Token-type bitmap work is delegated to mergeTokenFirstChars() to avoid
! code duplication across the four distinct structural paths.
!
! EXAMPLES of the optional-prefix enhancement:
!   a?b         -> firstCharSet = {a, b}    (was: no optimisation)
!   \w?\d       -> firstCharSet = {\w, \d}  (was: no optimisation)
!   [a-z]?foo   -> firstCharSet = {a-z, f}  (was: no optimisation)
!   a?b?c       -> firstCharSet = {a, b, c} (was: no optimisation)
!   (?:foo)?bar -> firstCharSet = {f, b}    (was: no optimisation)
!   a?b?c?      -> no optimisation (all optional, pattern matches empty string)
!
!===============================================================================
vitRegex.analyseFirstCharSet Procedure()
!===============================================================================
x               long,auto
y               long,auto
z               long,auto
closingPos      long,auto
tmpBitmap       string(32),auto
tmpLongs        long,dim(8),over(tmpBitmap)
mergedBitmap    string(32),auto
mergedLongs     long,dim(8),over(mergedBitmap)
branchStart     long,auto
tokenPos        long,auto
foundChar       bool,auto
groupIsOptional bool,auto ! tracks whether the current group is optional
  code
  clear(self.firstCharSet,-1)
  clear(tmpBitmap,-1)
  self.hasFirstCharSet = false

  if records(self.patterns) = 0 then return.

  !-----------------------------------------------------------------------------
  ! CHECK FOR TOP-LEVEL ALTERNATION: cat|dog|fish
  !-----------------------------------------------------------------------------
  if self.scanForAlternation(1)
    !---------------------------------------------------------------------------
    ! TOP-LEVEL ALTERNATION: Merge first chars from all branches
    !---------------------------------------------------------------------------
?   self.stTmp.trace('[VitRegex.analyseFirstCharSet] Processing top-level alternation')

    clear(mergedBitmap,-1)
    branchStart = 1

    ! Process each top-level alternation branch
    loop
      !-------------------------------------------------------------------------
      ! Find first MATCHABLE character in this branch.
      ! CHANGED: we no longer give up when the first consuming token is optional.
      ! Instead we OR its first chars into tmpBitmap and keep scanning until we
      ! find a mandatory token (foundChar=true) or exhaust the branch.
      !-------------------------------------------------------------------------
      foundChar = false
      tokenPos  = branchStart
      clear(tmpBitmap,-1)                                                                ! clear accumulator for this branch

      loop while tokenPos <= records(self.patterns)
        get(self.patterns, tokenPos)

        ! Stop if we hit a top-level alternation marker
        if self.patterns.tokenType = 'O'
          break                                                                          ! End of this branch
        end

        z = val(self.patterns.tokenType)
        if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
          tokenPos += 1
          cycle                                                                          ! ZERO-WIDTH TOKENS: skip over these as don't consume characters, so keep looking
        end

        if z = 81                                                                        ! 'Q' - assertion, skip entire body using linkIndex
          if self.patterns.linkIndex > tokenPos
            tokenPos = self.patterns.linkIndex + 1
          else
            tokenPos += 1
          end
          cycle
        end

        !-----------------------------------------------------------------------
        ! CHANGED for vers 1.17: Optional consuming token.
        ! Previously: return immediately (no optimisation).
        ! Now: OR its first chars into tmpBitmap and keep scanning.
        !      foundChar stays false until a MANDATORY token is found.
        ! Note: opening 'G(' always has quantMin=1; optional groups are caught
        !       inside the 'G' handler below via the closing-bracket quantifier.
        !-----------------------------------------------------------------------
        if self.patterns.quantMin = 0
          if ~self.mergeTokenFirstChars(tmpBitmap)
?           self.stTmp.trace('[VitRegex.analyseFirstCharSet] Optional token too complex - aborting')
            return                   ! Cannot determine first chars: bail
          end
          tokenPos += 1
          cycle                      ! foundChar stays false - not yet mandatory
        end
        ! --- if we reach here, quantMin >= 1 (mandatory token) ---

        !-----------------------------------------------------------------------
        ! 'G' - GROUP (opening bracket) as first (or next) mandatory token
        !-----------------------------------------------------------------------
        if val(self.patterns.tokenType) = 71 and                                         |
           self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '('

          closingPos = self.patterns.linkIndex
          if closingPos <= tokenPos then return.                                         ! safety check

          ! check closing-bracket quantifier to see if optional
          get(self.patterns, closingPos)
          if self.patterns.quantMin = 0
            groupIsOptional = true                                                       ! true for (...)? or (...)*  etc.
          else
            groupIsOptional = false
          end

          if self.scanForAlternation(tokenPos + 1, closingPos - 1)
            !-------------------------------------------------------------------
            ! ALTERNATING GROUP: e.g. (cat|\d+) as first/next token of branch
            ! Walk each inner branch, OR its first chars into tmpBitmap.
            !-------------------------------------------------------------------
            x = tokenPos + 1                                                             ! first token inside group
            loop                                                                         ! inner branch loop
              loop                                                                       ! advance past zero-width tokens inside branch
                get(self.patterns, x)

                if x >= closingPos or self.patterns.tokenType = 'O' then return.

                z = val(self.patterns.tokenType)

                if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
                  ! zero-width - skip
                  x += 1
                  cycle
                end

                if z = 81                                                                ! Q - assertion, skip body
                  if self.patterns.linkIndex > x
                    x = self.patterns.linkIndex + 1
                  else
                    x += 1
                  end
                  cycle
                end

                if self.patterns.quantMin = 0 then return.                               ! optional inside inner branch: too complex

                ! OR this inner branch's first chars into tmpBitmap
                if ~self.mergeTokenFirstChars(tmpBitmap)
                  return                                                                 ! too complex
                end

                break                                                                    ! done with this inner branch
              end                                                                        ! end inner zero-width loop

              ! Find next inner alternation
              x = self.getNextAlt(x, closingPos)
              if x = 0 or x >= closingPos then break.
              x += 1                                                                     ! skip past | to next inner branch
            end                                                                          ! end inner branch loop

          else
            !-------------------------------------------------------------------
            ! NON-ALTERNATING GROUP: e.g. (\d+) as first/next token of branch
            ! Walk forward past zero-width tokens to find first consuming token.
            !-------------------------------------------------------------------
            x = tokenPos + 1                                                             ! first token inside group
            loop
              get(self.patterns, x)

              if x >= closingPos or self.patterns.tokenType = 'O' then return.

              z = val(self.patterns.tokenType)

              if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
                ! zero-width - skip
                x += 1
                cycle
              end

              if z = 81                                                                  ! Q - assertion, skip body
                if self.patterns.linkIndex > x
                  x = self.patterns.linkIndex + 1
                else
                  x += 1
                end
                cycle
              end

              if self.patterns.quantMin = 0 then return.                                 ! optional first token inside: too complex

              ! OR this token's first chars into tmpBitmap
              if ~self.mergeTokenFirstChars(tmpBitmap)
                return                                                                   ! too complex
              end

              break                                                                      ! done - found first consuming token
            end                                                                          ! end zero-width skip loop
          end                                                                            ! end if scanForAlternation (alternating vs non-alternating group)

          ! CHANGED v117: if the group itself is optional, advance past it and continue
          !               scanning for the mandatory token; otherwise we are done.
          if groupIsOptional
            tokenPos = closingPos + 1                                                    ! skip optional group, outer loop continues
            cycle                                                                        ! foundChar stays false
          else
            foundChar = true
            break                                                                        ! mandatory group found: done with this branch
          end

        !-----------------------------------------------------------------------
        ! All other mandatory consuming tokens - delegate entirely to helper
        !-----------------------------------------------------------------------
        else
          if ~self.mergeTokenFirstChars(tmpBitmap)
?           self.stTmp.trace('[VitRegex.analyseFirstCharSet] Branch has unsupported token type - aborting')
            return                                                                       ! Can't optimise
          end
          foundChar = true
          break
        end

      end                                                                                ! end find-first-consuming-token loop

      !-------------------------------------------------------------------------
      ! Validate that we found a MANDATORY first character for this branch.
      ! If foundChar is false, the branch has no mandatory token (can match
      ! empty string), so firstCharSet cannot skip any position.
      !-------------------------------------------------------------------------
      if ~foundChar
?       self.stTmp.trace('[VitRegex.analyseFirstCharSet] Could not determine mandatory first char for branch - aborting')
        return                                                                           ! Can't optimise if any branch is ambiguous
      end

      !-------------------------------------------------------------------------
      ! Merge this branch's accumulated tmpBitmap into mergedBitmap
      !-------------------------------------------------------------------------
      loop y = 1 to 8
        mergedLongs[y] = bor(mergedLongs[y], tmpLongs[y])
      end
      clear(tmpBitmap,-1)                                                                ! reset for next branch

      !-------------------------------------------------------------------------
      ! Find next top-level alternation
      !-------------------------------------------------------------------------
      x = self.getNextAlt(branchStart, records(self.patterns))
      if x = 0
        break                                                                            ! No more branches - we're done
      end

      branchStart = x + 1                                                                ! Start of next branch (position after the |)
    end                                                                                  ! end outer branch loop

    ! Set the merged bitmap and we're done
    self.firstCharSet = mergedBitmap
    self.hasFirstCharSet = true

?   self.stTmp.trace('[VitRegex.analyseFirstCharSet] Top-level alternation: first character set calculated')
    return
  end

  !-----------------------------------------------------------------------------
  ! NO TOP-LEVEL ALTERNATION - Process single branch
  !
  ! CHANGED V117: Restructured from a single first-token check into a tokenPos loop
  ! that accumulates optional-token first-chars and stops on the first mandatory
  ! token.  Behaviour for purely optional patterns (e.g. a?b?c?) is unchanged:
  ! we do not set hasFirstCharSet if no mandatory token is ever reached.
  !
  ! The firstCharSet for a pattern like a?b is now {a, b}: previously it was
  ! unset (the old code returned on the optional 'a' before seeing 'b').
  !
  ! Anchor tokens (^, \b, \A, \G) still cause an immediate return because
  ! firstCharSet is irrelevant for anchored patterns (findPos already handles
  ! those with dedicated fast-paths before the exhaustive search loop).
  !-----------------------------------------------------------------------------
  clear(mergedBitmap,-1)
  foundChar = false
  tokenPos  = 1

  loop while tokenPos <= records(self.patterns)
    get(self.patterns, tokenPos)

    !---------------------------------------------------------------------------
    ! ZERO-WIDTH ANCHORS and ASSERTIONS at any point in the scan: can't optimise
    !---------------------------------------------------------------------------
    case val(self.patterns.tokenType)
    of   78 orof 66 orof 86 orof 80 orof 70                                              |        ! 'N' (^) 'B' (\b) 'V' (\B) 'P' (\A) 'F' (\G)
    orof 75 orof 84 orof 74                                                              ! (75='K'), \z (84='T'), and \Z (74='J')
      return                                                                             ! Anchored - firstCharSet not needed
    of   81                                                                              ! 'Q' - Assertions (lookahead/lookbehind)
      return                                                                             ! Zero-width assertions - conservative bail
    end

    !---------------------------------------------------------------------------
    ! 'G' - GROUP (opening bracket)
    ! Note: opening bracket always has quantMin=1; optionality is on the closing bracket.
    !---------------------------------------------------------------------------
    if val(self.patterns.tokenType) = 71                                                 ! 'G'
      if self.patterns.value._DataEnd <> 1 or self.patterns.value.valuePtr[1] <> '(' then return.

      closingPos = self.patterns.linkIndex
      if closingPos <= tokenPos then return.

      ! save optionality flag from closing bracket
      get(self.patterns, closingPos)
      if self.patterns.quantMin = 0
        groupIsOptional = true
      else
        groupIsOptional = false
      end

      ! Check if group contains alternation
      if self.scanForAlternation(tokenPos + 1, closingPos - 1)
        !-----------------------------------------------------------------------
        ! ALTERNATING GROUP: Merge first chars from all inner branches
        !-----------------------------------------------------------------------
        x = tokenPos + 1                                                                 ! Start after opening (
        loop                                                                             ! branch loop - one iteration per alternation branch
          loop                                                                           ! advance past zero-width tokens
            get(self.patterns, x)

            ! Hit alternation marker or closing bracket before finding a consuming
            ! token: this branch has no pinnable first character so abort entirely
            if x >= closingPos or self.patterns.tokenType = 'O' then return.

            z = val(self.patterns.tokenType)

            if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
              ! zero-width - skip
              x += 1
              cycle
            end

            if z = 81                                                                    ! Q - assertion, skip entire body
              if self.patterns.linkIndex > x
                x = self.patterns.linkIndex + 1
              else
                x += 1
              end
              cycle                                                                      ! cycles inner loop
            end

            ! Optional consuming token inside inner branch: too complex
            if self.patterns.quantMin = 0 then return.

            !-------------------------------------------------------------------
            ! OR this branch's first chars into tmpBitmap, then fold into mergedBitmap
            !-------------------------------------------------------------------
            clear(tmpBitmap,-1)
            if ~self.mergeTokenFirstChars(tmpBitmap)
              return                                                                     ! nested group, backreference etc - too complex
            end
            loop y = 1 to 8
              mergedLongs[y] = bor(mergedLongs[y], tmpLongs[y])
            end

            break                                                                        ! first consuming token processed - break inner loop
          end                                                                            ! end inner loop

          ! Successfully processed this branch - find the next alternation
          x = self.getNextAlt(x, closingPos)
          if x = 0 or x >= closingPos then break.
          x += 1                                                                         ! skip past the | to start of next branch
        end                                                                              ! end Branch Loop

      else
        !-----------------------------------------------------------------------
        ! NON-ALTERNATING GROUP: analyse first consuming token inside group.
        ! Walk forward from tokenPos+1 past any zero-width tokens.
        !-----------------------------------------------------------------------
        x = tokenPos + 1                                                                 ! first token inside group (tokenPos is the '(')
        loop while x < closingPos
          get(self.patterns, x)

          z = val(self.patterns.tokenType)

          if band(val(zeroWidthTokenBitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
            x += 1
            cycle                                                                        ! ZERO-WIDTH TOKENS: skip over these
          end

          If z = 81                                                                      ! Q - assertion, skip entire body
            if self.patterns.linkIndex > x
              x = self.patterns.linkIndex + 1
            else
              x += 1
            end
            cycle
          end

          ! Optional first token inside non-alternating group: too complex
          if self.patterns.quantMin = 0 then return.

          ! OR this token's first chars into tmpBitmap then fold into mergedBitmap
          clear(tmpBitmap,-1)
          if ~self.mergeTokenFirstChars(tmpBitmap)
            return                                                                       ! nested group, backreference etc - too complex
          end
          loop y = 1 to 8
            mergedLongs[y] = bor(mergedLongs[y], tmpLongs[y])
          end

          break                                                                          ! only need the first token
        end
        if x >= closingPos                                                               ! nothing inside consumes a character (as in () or (\b)):
          tokenPos = closingPos + 1                                                      ! the group matches empty, so the first character comes after it
          cycle
        end
      end

      ! if this group is optional, advance past it and keep scanning;
      ! if mandatory, we have a complete set and can return.
      if groupIsOptional
        tokenPos = closingPos + 1                                                        ! skip optional group; loop continues
        cycle                                                                            ! foundChar stays false - not yet mandatory
      end

      foundChar = true
      self.firstCharSet = mergedBitmap
      self.hasFirstCharSet = true
?     self.stTmp.trace('[VitRegex.analyseFirstCharSet] First character set calculated (mandatory group)')
      return
    end                                                                                  ! end 'G' group handler

    !---------------------------------------------------------------------------
    ! ALL OTHER TOKENS (L, C, D, W, S, H, I, X, Y, Z, U, A)
    ! Delegate to helper; OR result into mergedBitmap.
    ! Then decide: mandatory ? done; optional ? keep scanning.
    !---------------------------------------------------------------------------
    clear(tmpBitmap,-1)
    if ~self.mergeTokenFirstChars(tmpBitmap)
      return                                                                             ! too complex to analyse
    end
    loop y = 1 to 8
      mergedLongs[y] = bor(mergedLongs[y], tmpLongs[y])
    end

    if self.patterns.quantMin >= 1
      ! Mandatory token: first-char set is complete
      foundChar = true
      self.firstCharSet = mergedBitmap
      self.hasFirstCharSet = true
?     self.stTmp.trace('[VitRegex.analyseFirstCharSet] First character set calculated')
      return
    end

    ! Optional token - keep scanning for the mandatory anchor
    tokenPos += 1
    ! foundChar remains false until a mandatory token is reached

  end                                                                                    ! end tokenPos loop

  ! We reached end of pattern without finding a mandatory token.
  ! The pattern can match empty string, so every position is a valid start:
  ! do *not& set hasFirstCharSet (leave it false so the optimisation is not used).
  return

vitRegex.analyseSubPatternLengths Procedure(long pStart, long pEnd, *long pMin, *long pMax)
curIdx      long,auto
branchMin   long(0)
branchMax   long(0)
finalMin    long(-1) ! Sentinel: -1 means "not yet set by any branch".
                     ! Safe because the early-return on pStart > pEnd guarantees
                     ! the main loop runs at least once, so finalMin is always
                     ! written by the "final pass" block before being assigned to pMin.
                     ! The only path where finalMin stays -1 is the pStart > pEnd
                     ! early-return, which sets pMin = 0 directly and never reaches
                     ! the final pass.
finalMax    long(0)
nodeMin     long,auto
nodeMax     long,auto
subMin      long,auto
subMax      long,auto
closingIdx  long,auto
  code
? self.stTmp.trace('[VitRegex.analyseSubPatternLengths] from ' & pstart & ' to ' & pEnd)
  pMin = 0
  pMax = 0
  if pStart > pEnd then return.
  curIdx = pStart
  loop while curIdx <= pEnd
    get(self.patterns, curIdx)

    ! Handle Alternation
    if self.patterns.tokenType = 'O'
      if finalMin = -1 or branchMin < finalMin
        finalMin = branchMin
      end
      if branchMax = -1 or finalMax = -1
        finalMax = -1
      elsif branchMax > finalMax
        finalMax = branchMax
      end
      branchMin = 0
      branchMax = 0
      curIdx += 1
      cycle
    end

    nodeMin = 0
    nodeMax = 0

    case val(self.patterns.tokenType)
    of 71                                              ! '(' - Open Group
      ! Save closing bracket position BEFORE recursive call changes queue position
      closingIdx = self.patterns.linkIndex             ! Position of matching ')'

      ! Recursively analyse the group's contents (tokens between the brackets)
      self.analyseSubPatternLengths(curIdx + 1, closingIdx - 1, subMin, subMax)

      ! Read quantifiers from the CLOSING bracket
      ! note: quantifiers live on the closing bracket, *not* the opening bracket.
      ! The opening bracket always has default quantMin=1, quantMax=1.
      get(self.patterns, closingIdx)

      ! Apply the group's quantifier to the contents' length
      nodeMin = subMin * self.patterns.quantMin
      if self.patterns.quantMax = -1 or subMax = -1
        nodeMax = -1
      else
        nodeMax = subMax * self.patterns.quantMax
      end
      curIdx = closingIdx                                  ! Jump past to the closing ')'

    of 81                                                  ! 'Q' - Assertion (Lookaround)
      ! Assertions themselves are zero-width
      nodeMin = 0
      nodeMax = 0
      curIdx = self.patterns.linkIndex

    of 76                                                  ! 'L' - Literal
      nodeMin = self.patterns.quantMin * self.patterns.value._dataEnd
      if self.patterns.quantMax = -1
        nodeMax = -1
      else
        nodeMax = self.patterns.quantMax * self.patterns.value._dataEnd
      end

    of 67                                                  ! 'C' - Character Class / Wildcard
      nodeMin = self.patterns.quantMin
      nodeMax = self.patterns.quantMax

    of 65 orof 68 orof 87 orof 83 orof 72 orof 73 orof |  ! A . orof D \d orof W \w orof S \s orof H \h orof I \v
       88 orof 89 orof 90 orof 85                      ! X \D orof Y \W orof Z \S orof U \R
      ! Each of these escape sequences matches exactly 1 character (except \R which can be 1 or 2)
      nodeMin = self.patterns.quantMin
      if self.patterns.quantMax = -1
        nodeMax = -1
      else
        nodeMax = choose(self.patterns.tokenType = 'U', self.patterns.quantMax * 2, self.patterns.quantMax)
      end

    of 82                                              ! 'R' - Backreference
      ! Its length is that of the text the group captured, not known until the match runs: any length
      nodeMin = 0
      nodeMax = -1

    ! Anchors (N=^, E=$, B=\b, V=\B, K=\K, P=\A, T=\z, J=\Z, F=\G) are zero-width - handled by else
    else
      nodeMin = 0
      nodeMax = 0
    end

?   self.stTmp.trace('[VitRegex.analyseSubPatternLengths] Idx: ' & curIdx & ' Type: ' & self.patterns.tokenType & ' NodeMin: ' & nodeMin & ' BranchMin(Before): ' & branchMin)

    ! Accumulate this node into the current branch
    branchMin += nodeMin
    if branchMax = -1 or nodeMax = -1
      branchMax = -1
    else
      branchMax += nodeMax
    end

    curIdx += 1
  end

  ! Final pass for the last (or only) branch.
  ! At this point finalMin is guaranteed to be written (no longer -1) because:
  !   - The early-return above handles pStart > pEnd (sets pMin=0 and returns).
  !   - For all other inputs the loop runs at least once, accumulating into
  !     branchMin/branchMax, and this block then folds them into finalMin/finalMax.
  ! If the pattern contained alternation(s), finalMin was already updated each time
  ! an 'O' token was encountered; this final pass handles the last branch after the
  ! last '|' (or the only branch when there is no alternation at all).
  if finalMin = -1 or branchMin < finalMin
    finalMin = branchMin
  end
  if branchMax = -1 or finalMax = -1
    finalMax = -1
  elsif branchMax > finalMax
    finalMax = branchMax
  end

  pMin = finalMin
  pMax = finalMax
? self.stTmp.trace('[VitRegex.analyseSubPatternLengths] returning with pMin = ' & pmin & ' and pMax= ' & pMax)

!===============================================================================
! VitRegex.findPos (overloads)
!===============================================================================
! These compile the pattern (if needed) and then delegate to findPos(*string)
!===============================================================================
vitRegex.findPos  Procedure(StringTheory pSt, string pRegex, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.findPos] overload 1')
  if ~self.compileRegex(pRegex) then return 0.
  return self.findPos(pSt.getValuePtr(), pStart)

vitRegex.findPos  Procedure(StringTheory pSt, *string pRegex, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.findPos] overload 2')
  if ~self.compileRegex(pRegex) then return 0.
  return self.findPos(pSt.getValuePtr(), pStart)

vitRegex.findPos  Procedure(StringTheory pSt, StringTheory pRegex, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.findPos] overload 3')
  if ~self.compileRegex(pRegex.getValuePtr()) then return 0.
  return self.findPos(pSt.getValuePtr(), pStart)

vitRegex.findPos Procedure(string pText, string pRegex, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.findPos] overload 4')
  if ~self.compileRegex(pRegex) then return 0.
  if self.passedText &= null then self.passedText &= self.getStFromPool().
  self.passedText.setValue(pText) ! make persistent copy as may need for backreferences
  return self.findPos(self.passedText.getValuePtr(), pStart)

vitRegex.findPos  Procedure(StringTheory pSt, long pStart=1) ! uses existing compiled regex
  code
? self.stTmp.trace('[VitRegex.findPos] overload 5')
  return self.findPos(pSt.getValuePtr(), pStart)

vitRegex.findPos Procedure(string pText, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.findPos] overload 6')
  if self.passedText &= null then self.passedText &= self.getStFromPool().
  self.passedText.setValue(pText) ! make persistent copy as may need for backreferences
  return self.findPos(self.passedText.getValuePtr(), pStart)

!===============================================================================
! VitRegex.findPos - Main Match Entry Point
!===============================================================================
! Searches for the pattern in pText starting at position pStart.
! RETURNS the position (1-based) where match was found, or 0 if no match.
!
! OPTIMISATIONS:
! Uses numerous optimisations evaluated/recorded when regex was compiled.
! These can provide a massive speedup on large texts.
!===============================================================================
vitRegex.findPos Procedure(*string pText, long pStart=1)
!===============================================================================
x              long,auto
y              long,auto
z              long,auto
searchPos      long,auto
maxStartPos    long,auto
len            long,auto
result         long(0)       ! initialise to (0) so we do not auto
matchStart     long,auto
sufLen         long,auto     ! suffix length
suffix         &string
lowerText      &StringTheory
  code

? self.stTmp.trace('[VitRegex.findPos] =========== the real one =======================')

  ! Reset all match positions (but keep group structure) - before any return, so that after a search
  ! that finds nothing getGroup never answers from an earlier search
  self.initialiseMatchGroups()

  if pStart < 1
    self.lastError.setValue('[VitRegex.findPos] called with zero start position. You need to explicitly set start position (usually to 1) to avoid calling wrong overload.')
    self.lastError.trace()
    return 0
  end

  if ~self.compilerRetCode then return 0.                                              ! the last compile failed, or nothing is compiled: there is no pattern to search with

? self.stTmp.trace('[VitRegex.findPos] Start: ' & pStart & ' TextLen: ' & size(pText))
? self.stTmp.trace('[VitRegex.findPos] pText = [' & pText & ']')
? self.stTmp.SetValue(pText)
? self.stTmp.traceHex()

  self.kAnchorPos = 0                                                                  ! Reset \K anchor for this search
  self.flowSteps = 0                                                                   ! repetitions closed by Strategy 4 at the place being tried
  self.matchSteps = 0                                                                  ! steps made at the place being tried
  if self.lastError._dataEnd >= 19 and self.lastError.valuePtr[1 : 19] = '[VitRegex.tryMatch]' then self.lastError._dataEnd = 0. ! a limit message of an earlier search
  self.possessiveOpen = 0
  self.capTop = 0                                                                      ! the captures saved by Strategy 2 in this search
  self.lookbehindPatEnd = 0                                                            ! not inside a lookbehind
  self.lookbehindEnd    = 0
  self.gAnchorPos = pStart                                                             ! Set \G anchor: match must start at pStart (updated by matchAll)
  self.recursionExceeded = false                                                       ! Reset excess recursion flag for this search
  self.flowStepsExceeded = false

  ! Validate input
  ! Changed to allow the engine to process empty strings (where address might be 0)
  if address(pText)
    if pStart = 1 or (not self.matchedText &= pText) then self.reqdTok1Pos = 0.        ! reset required tok 1 position
    self.matchedText &= pText                                                          ! Store reference to text (needed for backreferences)
    len = size(pText)
    if (not self.passedText &= null) and address(self.matchedText) <> address(self.passedText.valuePtr)
?     self.stTmp.trace('[VitRegex.findPos] address(self.matchedText) = ' & address(self.matchedText))
?     self.stTmp.trace('[VitRegex.findPos] address(self.passedText.valuePtr) = ' & address(self.passedText.valuePtr))
?     self.stTmp.trace('[VitRegex.findPos] address(self.passedText.valuePtr[1]) = ' & address(self.PassedText.valuePtr[1]))
?     self.passedText.traceHex()
?     self.stTmp.trace('[VitRegex.findPos] returning self.passedText to stPool. ' & |
?                       choose(self.passedText._dataEnd > 100, 'First 100 chars','Value') & |
?                       ' = [' & self.passedText.sub(1,100) & ']  Matched Text = [' & self.matchedText & ']')
      self.passedText &= self.returnStToPool(self.passedText)                          ! temp copy of text from an earlier search is no longer required
?     assert(self.passedText &= null)
    end
  else
    self.matchedText &= null                                                           ! needed to *definitely* set size to zero
    self.reqdTok1Pos = 0                                                               ! reset required tok 1 position
    len = 0
  end

  if pStart > len + 1 then return 0.                                                   ! nothing can match past the place after the last character

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: MINIMUM LENGTH CHECK
  !-----------------------------------------------------------------------------
  ! If text isn't long enough to possibly match, fail immediately
  !-----------------------------------------------------------------------------
  if self.minMatchLength > 0 and pStart + self.minMatchLength - 1 > len
?   self.stTmp.trace('[VitRegex.findPos] Min length check - Text too short - need ' & self.minMatchLength & ' chars, have ' & (len - pStart + 1))
    return 0
  end

  ! If matchAll pre-built a lowerText, use it directly without owning it.
  ! Otherwise lowerText stays null, and those searches use vrFindNoCase on pText itself.
  lowerText       &= self.lowerText                                                    ! alias - may be null

  !-----------------------------------------------------------------------------
  ! FAST PATH: PURE LITERAL PATTERN
  !-----------------------------------------------------------------------------
  ! If pattern is just a simple literal, skip ALL optimisation checks
  ! and TryMatch - just do direct string search
  !-----------------------------------------------------------------------------

  if self.isPureLiteral
?   self.stTmp.trace('[VitRegex.findPos] Using pure literal fast path')

    if self.literalPrefixNoCase
      ! Case-insensitive search
      if lowerText &= null                                                             ! (matchAll lowers the text once for its whole loop)
        x = vrFindNoCase(pText, pStart, self.literalPrefix.getValuePtr())
      else
        x = lowerText.findChars(self.literalPrefix.getValuePtr(), pStart)
      end
    else
      ! Case-sensitive search
      x = self.stTmp.findChars(self.literalPrefix.getValuePtr(), pStart, , pText)
    end

    if x > 0
      ! Found it - record match positions
      get(self.matchGroups, 1)
      self.matchGroups.startPos = x
      self.matchGroups.endPos   = x + self.literalPrefix._dataEnd - 1
      put(self.matchGroups)
?     self.stTmp.trace('[VitRegex.findPos] Pure literal match at ' & x)

      ! Clean up before returning
      return x
    else
?     self.stTmp.trace('[VitRegex.findPos] Pure literal not found')
      ! Clean up before returning
      return 0
    end
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: LITERAL SUFFIX CHECK
  !-----------------------------------------------------------------------------
  ! Verify the text ends with the required literal suffix.
  !
  ! match MUST end at position len, so text must end with the suffix
  ! this is one O(1) comparison, no TryMatch needed if it fails
  !-----------------------------------------------------------------------------
  if self.literalSuffix._dataEnd

    suffix &= self.literalSuffix.getValuePtr()                                         ! make a convenient shorthand ptr
    sufLen = self.literalSuffix._dataEnd

    ! $ matches at the end of the text and also before a line end that ends the text, so the suffix
    ! may end at len, or 1 back when the last character is CR or LF, or 2 back when the text ends CRLF.
    z = 0                                                                              ! how far back the suffix may end
    if len >= 1 and (pText[len] = '<13>' or pText[len] = '<10>')
      z = 1
      if len >= 2 and pText[len-1] = '<13>' and pText[len] = '<10>' then z = 2.
    end
    y = false                                                                          ! true when the suffix is found at one of those places
    loop x = 0 to z
      searchPos = len - x                                                              ! the suffix would end here
      if searchPos < pStart + sufLen - 1 then break.                                   ! too short to hold the suffix from our start position
      if self.literalSuffixNoCase
        ! instant memory compare - note suffix has already been lowered
        if vrFoldCmp(address(pText) + searchPos - sufLen, address(suffix), sufLen) = 0
          y = true
          break
        end
      elsif vrMemCmp(address(pText) + searchPos - sufLen, address(suffix), sufLen) = 0
        y = true
        break
      end
    end
    if ~y
?     self.stTmp.trace('[VitRegex.findPos] Suffix rejected - text does not end with [' & suffix & ']')
      return 0
    end

?   self.stTmp.trace('[VitRegex.findPos] Suffix check passed - text ends with [' & suffix & ']')
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: ANCHOR CHECK (^)
  !-----------------------------------------------------------------------------
  ! If pattern is anchored to start and not multiline, we only check pStart=1
  ! This prevents scanning 1MB of text for a pattern that can only be at char 1.
  !-----------------------------------------------------------------------------
  get(self.patterns, 1)
  if errorcode()
    ! The pattern holds no tokens ((?i) or a{0} alone): it matches the empty text at pStart, as in PCRE
    get(self.matchGroups, 1)
    if errorcode() then return 0.
    self.matchGroups.startPos = pStart
    self.matchGroups.endPos   = pStart - 1
    put(self.matchGroups)
    return pStart
  end

  if self.patterns.tokenType = 'N' and ~self.patterns.tokenMultiLine and ~self.scanForAlternation(1)
    ! Anchored pattern can *only* match at position 1
    ! note: that ^ always matches at position 1 of the text, *not* at the search
    !       start position.  IOW the pStart parameter tells VitRegex where to
    !       begin searching, but it doesn't change where anchors match.
    ! also note that in multiline mode ((?m)), the behaviour changes and ^ can
    ! then match at the start of each line.
    ! so summarising:
    !    In normal    mode: ^ only matches at position 1 (absolute)
    !    In multiline mode: ^ matches at position 1 *and* after any \n
    if pStart <> 1 then return 0.
    self.matchAttemptStart = 1
?   self.stTmp.trace('[VitRegex.findPos] tryMatch call 1 (^ anchor - try match at position 1)')

    ! a match reached while the depth limit stood is not trusted
    if self.TryMatch(pText, 1, 1) and ~self.recursionExceeded
      matchStart = choose(self.kAnchorPos > 0, self.kAnchorPos, 1)
      get(self.matchGroups, 1)
      self.matchGroups.startPos = matchStart
      put(self.matchGroups)
      return matchStart
    end
    self.initialiseMatchGroups()                                                       ! a failed attempt leaves no captures behind
    return 0
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: \A ABSOLUTE START ANCHOR
  !-----------------------------------------------------------------------------
  ! \A always anchors to position 1 regardless of multiline mode.
  ! If pStart <> 1 the match is impossible; no need to scan anything.
  !-----------------------------------------------------------------------------
  if self.patterns.tokenType = 'P' and ~self.scanForAlternation(1)
    if pStart <> 1 then return 0.
    self.matchAttemptStart = 1
?   self.stTmp.trace('[VitRegex.findPos] tryMatch call 2 (\A anchor - try match at position 1)')
    ! a match reached while the depth limit stood is not trusted
    if self.TryMatch(pText, 1, 1) and ~self.recursionExceeded
      matchStart = choose(self.kAnchorPos > 0, self.kAnchorPos, 1)
      get(self.matchGroups, 1)
      self.matchGroups.startPos = matchStart
      put(self.matchGroups)
      return matchStart
    end
    self.initialiseMatchGroups()                                                       ! a failed attempt leaves no captures behind
    return 0
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: \G CONTIGUOUS ANCHOR
  !-----------------------------------------------------------------------------
  ! \G only ever matches at gAnchorPos (= pStart for this call).
  ! No need to scan the rest of the text.
  !-----------------------------------------------------------------------------
  if self.patterns.tokenType = 'F' and ~self.scanForAlternation(1)
    self.matchAttemptStart = self.gAnchorPos
?   self.stTmp.trace('[VitRegex.findPos] tryMatch call 3 (\G anchor - try match at gAnchorPos)')
    ! a match reached while the depth limit stood is not trusted
    if self.TryMatch(pText, self.gAnchorPos, 1) and ~self.recursionExceeded
      matchStart = choose(self.kAnchorPos > 0, self.kAnchorPos, self.gAnchorPos)
      get(self.matchGroups, 1)
      self.matchGroups.startPos = matchStart
      put(self.matchGroups)
      return matchStart
    end
    self.initialiseMatchGroups()                                                       ! a failed attempt leaves no captures behind
    return 0
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: LITERAL PREFIX FAST-FORWARD
  !-----------------------------------------------------------------------------
  ! If pattern starts with required literals, use string search to skip to
  ! candidate match positions. Only tries matching where prefix is found.
  !
  ! Example: Pattern "ERROR:\d+" on 1MB log file with 100 errors
  !   - Without optimisation: 1,000,000 match attempts
  !   - With optimisation: 100 match attempts (1000x faster!)
  !-----------------------------------------------------------------------------
  if self.literalPrefix._dataEnd
?   self.stTmp.trace('[VitRegex.findPos] Using literal prefix optimisation: "' & |
?                     self.literalPrefix.getValue() & '"' & choose(~self.literalPrefixNoCase,'',' (noCase)'))

    searchPos = pStart

    loop
      !-------------------------------------------------------------------------
      ! Find next occurrence of prefix using st.findChars
      !-------------------------------------------------------------------------
      if self.literalPrefixNoCase
        ! use lowercased both strings
        if lowerText &= null
          x = vrFindNoCase(pText, searchPos, self.literalPrefix.getValuePtr())
        else
          x = lowerText.findChars(self.literalPrefix.getValuePtr(), searchPos)
        end
      else
        ! Case sensitive: direct search on pText
        x = self.stTmp.findChars(self.literalPrefix.getValuePtr(), searchPos,, pText)
      end

      ! No more occurrences of prefix found - no match possible
      if x = 0 then break.

?     self.stTmp.trace('[VitRegex.findPos] Found prefix at position ' & x)

      !-------------------------------------------------------------------------
      ! *** Check required tokens appear after this prefix position ***
      ! Must appear after x (the prefix start), so start scanning from
      ! x + prefix length to avoid false matches overlapping the prefix.
      !-------------------------------------------------------------------------
      z = x + self.literalPrefix._dataEnd                                              ! start scanning after the prefix
      if self.requiredToken.records() and self.ReqdTok1Pos < z
?       self.stTmp.trace('[VitRegex.findPos] Checking for ' & self.requiredToken.records() & ' Required tokens after prefix at ' & x)
        loop y = 1 to self.requiredToken.records()
          self.requiredToken.setValueFromLine(y)
          if self.requiredTokenNoCase[y]
?           self.stTmp.trace('[VitRegex.findPos] Checking for required token "' & self.requiredToken.getValue() & |
?                            '" (noCase) after prefix starting from pos ' & z)
            if lowerText &= null
              z = vrFindNoCase(pText, z, self.requiredToken.getValuePtr())
            else
              z = lowerText.findChars(self.requiredToken.getValuePtr(), z)
            end
          else
?           self.stTmp.trace('[VitRegex.findPos] Checking for required token "' & self.requiredToken.getValue() & |
?                            '" (Case sensitive) after prefix starting from pos ' & z)
            z = self.stTmp.findChars(self.requiredToken.getValuePtr(), z, , pText)
          end
          if z = 0
            ! This required token is not present after the prefix - so no point
            ! calling tryMatch here, and no further prefix position can work
            ! either since required tokens must follow in order.
?           self.stTmp.trace('[VitRegex.findPos] Required token ' & y & ' [' & self.requiredToken.getValue() & |
?                                                '] not found after prefix at ' & x & ' - aborting')
            self.ReqdTok1Pos = 0                                                       ! reset pos of 1st required token as not all required tokens found
            return 0
          end
          if y = 1 then self.ReqdTok1Pos = z.                                          ! optimisation: store pos of 1st required token to save subsequent searching
                                                                                       ! for required tokens if they have already been found further down the haystack.
          z += self.requiredToken._dataEnd
        end
      end

      !-------------------------------------------------------------------------
      ! Try full pattern match at this candidate position
      !-------------------------------------------------------------------------
      self.kAnchorPos = 0                                                              ! Reset \K for each attempt
      ! the repetitions are counted at each place, until one place has passed maxFlowSteps
      if self.flowSteps <= self.maxFlowSteps then self.flowSteps = 0.
      self.matchSteps = 0
      self.matchAttemptStart = x
?     self.stTmp.trace('[VitRegex.findPos] tryMatch call 4 (literal prefix candidate position)')
      ! a match reached while the depth limit stood is not trusted
      if self.tryMatch(pText, x, 1) and ~self.recursionExceeded
        matchStart = choose(self.kAnchorPos > 0, self.kAnchorPos, x)
        get(self.matchGroups, 1)
        self.matchGroups.startPos = matchStart
        put(self.matchGroups)

?       self.stTmp.trace('[VitRegex.findPos] Success! Index: ' & matchStart & |
?              choose(self.matchGroups.startPos > self.matchGroups.endPos, ' Zero Width Match', |
?                    ' Match: [' & pText[self.matchGroups.startPos : self.matchGroups.endPos] & ']'))
        result = matchStart
        break
      end

      if self.recursionExceeded then break.                                            ! do not keep searching if exceeded recursion limit

      ! No match at this position - try next occurrence of prefix
      searchPos = x + 1
      if searchPos > len then break.
    end

    if ~result then self.initialiseMatchGroups().                                      ! a failed search leaves no captures behind
    return result
  end

  !-----------------------------------------------------------------------------
  ! OPTIMISATION: REQUIRED TOKEN CHECK
  !-----------------------------------------------------------------------------
  if self.requiredToken.records() and self.ReqdTok1Pos < pStart
?   self.stTmp.trace('[VitRegex.findPos] Optimisation: Checking ' & self.requiredToken.records() & ' required tokens')

    searchPos = pStart

    loop x = 1 to self.requiredToken.records()
      self.requiredToken.setValueFromLine(x)

      if self.requiredTokenNoCase[x]
        ! Case-insensitive search
?       self.stTmp.trace('[VitRegex.findPos] Optimisation: Checking required token (noCase): ' & self.requiredToken.getValue())
        if lowerText &= null
          searchPos = vrFindNoCase(pText, searchPos, self.requiredToken.getValuePtr())
        else
          searchPos = lowerText.findChars(self.requiredToken.getValuePtr(), searchPos)
        end
      else
        ! Case-sensitive search directly on pText
?       self.stTmp.trace('[VitRegex.findPos] Optimisation: Checking required token (case sensitive): ' & self.requiredToken.getValue())
        searchPos = self.stTmp.findChars(self.requiredToken.getValuePtr(), searchPos, , pText)
      end

      if searchPos = 0
        ! Token not found! Abort match.
        self.ReqdTok1Pos = 0                      ! reset pos of 1st required token as not all required tokens found
        return 0
      end
      if x = 1 then self.ReqdTok1Pos = searchPos. ! optimisation: store pos of 1st required token to save subsequent searching
                                                  ! for required tokens if they have already been found further down the haystack.
      ! Prepare for next token: must appear AFTER this one
      searchPos += self.requiredToken._dataEnd
    end
  end

  !-----------------------------------------------------------------------------
  ! FALLBACK: STANDARD EXHAUSTIVE SEARCH
  !-----------------------------------------------------------------------------
  ! Used when literal prefix optimisation is not available:
  !   - Pattern doesn't start with required literals
  !   - First token is optional (a*bc) or non-literal ([abc]def)
  !-----------------------------------------------------------------------------
? self.stTmp.trace('[VitRegex.findPos] Using standard exhaustive search')

  if self.minMatchLength
    maxStartPos = len - self.minMatchLength + 1
  else
    maxStartPos = len + 1            ! allow one extra for zero-length matches
                                     ! (patterns like a* or ^$ can match at position len + 1)
  end

  loop x = pStart to maxStartPos
    !---------------------------------------------------------------------------
    ! Skip positions where first character can't possibly match
    ! OPTIMISATION: FIRST CHARACTER SET CHECK
    !---------------------------------------------------------------------------
    if self.hasFirstCharSet and x <= len
      z = val(pText[x])              ! Cache the character value
      if ~band(val(self.firstCharSet[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
        cycle                        ! This character can't start a match
      end
    end

    self.kAnchorPos = 0              ! Reset \K for each attempt
    ! the repetitions are counted at each place, until one place has passed maxFlowSteps
    if self.flowSteps <= self.maxFlowSteps then self.flowSteps = 0.
    self.matchSteps = 0
    self.matchAttemptStart = x
?   self.stTmp.trace('[VitRegex.findPos] tryMatch call 5 (exhaustive search position)')
    ! a match reached while the depth limit stood is not trusted
    if self.TryMatch(pText, x, 1) and ~self.recursionExceeded
      ! Match found! Record the starting position
      matchStart = choose(self.kAnchorPos > 0, self.kAnchorPos, x)
      get(self.matchGroups, 1)
      self.matchGroups.startPos = matchStart
      put(self.matchGroups)
?     self.stTmp.trace('[VitRegex.findPos] Success! Index: ' & matchStart & |
?                  ' startPos = ' & self.matchGroups.startPos & |
?                  ' endPos = ' & self.matchGroups.endPos & |
?                  ' size(pText) = ' & size(pText) & |
?                  ' len = ' & len)

?     self.stTmp.trace('[VitRegex.findPos] Success! Index: ' & matchStart & |
?            choose(self.matchGroups.startPos > self.matchGroups.endPos, ' Zero Width Match', |
?                  ' Match: [' & pText[self.matchGroups.startPos : self.matchGroups.endPos] & ']' & |
?                  ' matchedText = [' & self.matchedText & ']'))

      return matchStart                    ! Return position where match was found
    end
    if self.recursionExceeded then break.  ! do not keep searching if exceeded recursion limit
  end

  self.initialiseMatchGroups()             ! a failed search leaves no captures behind
  return 0                                 ! No match found

!===============================================================================
! VitRegex.matchPositions (overloads)
!===============================================================================
! These compile the pattern (if needed) and then delegate to MatchPosition(*string)
!===============================================================================
vitRegex.matchPositions  Procedure(StringTheory pSt, string pRegex, *long pStart, *long pEnd)
  code
  if ~self.compileRegex(pRegex)
    pStart = 0
    pEnd = 0
    return ''
  end
  return self.matchPositions(pSt.getValuePtr(), pStart, pEnd)

vitRegex.matchPositions  Procedure(StringTheory pSt, *string pRegex, *long pStart, *long pEnd)
  code
  if ~self.compileRegex(pRegex)
    pStart = 0
    pEnd = 0
    return ''
  end
  return self.matchPositions(pSt.getValuePtr(), pStart, pEnd)

vitRegex.matchPositions  Procedure(StringTheory pSt, StringTheory pRegex, *long pStart, *long pEnd)
  code
  if ~self.compileRegex(pRegex.getValuePtr())
    pStart = 0
    pEnd = 0
    return ''
  end
  return self.matchPositions(pSt.getValuePtr(), pStart, pEnd)

vitRegex.matchPositions  Procedure(StringTheory pSt, *long pStart, *long pEnd)
  code
  return self.matchPositions(pSt.getValuePtr(), pStart, pEnd)

vitRegex.matchPositions Procedure(string pText, *long pStart, *long pEnd)
  code
  if self.passedText &= null then self.passedText &= self.getStFromPool().
  self.passedText.setValue(pText) ! make persistent copy: getGroup reads it after we return
  return self.matchPositions(self.passedText.getValuePtr(), pStart, pEnd)

!===============================================================================
! VitRegex.matchPositions - Get Match with Positions
!===============================================================================
! Searches for the pattern in pText.
! RETURNS the matched text as a string.
! Sets pStart and pEnd to the match positions.
! If no match found, returns '' and sets pStart=0, pEnd=0.
!
! PARAMETERS:
!   pText - Text to search
!   pStart - IN: Starting position to search from (remember to set this!)
!            OUT: Position where match was found (0 if no match)
!   pEnd - OUT: End position of match (inclusive, 0 if no match)
!
! RETURNS: Matched text, or '' if no match found
!
! EXAMPLE:
!    stText.setValue('Log entry: ERROR:123 occurred at line 456.')
!
!    startPos = 1  ! Search from position 1
!    matched = regex.matchPositions(stText, 'ERROR:\d+', startPos, endPos)
!
!    ! Result:
!    ! matched = 'ERROR:123'
!    ! startPos = 12
!    ! endPos = 20
!
!    ! next we want to search for the line number of the error
!
!    startPos = endPos + 1   ! we set startPos after earlier endPos
!    matched = regex.matchPositions(stText, '\d+', startPos, endPos)
!
!    ! Result:
!    ! matched = '456'
!    ! startPos = 39
!    ! endPos = 41

!===============================================================================
vitRegex.matchPositions Procedure(*string pText, *long pStart, *long pEnd)
!===============================================================================
  code

  ! Save the starting search position (default to 1 if not set)
  if pStart < 1 then pStart = 1.

  ! Use existing findPos method to find the pattern
  ! (a match of no length can be found one place past the last character, and in an empty text at 1)
  if ~self.findPos(pText, pStart)
    ! No match found
    pStart = 0
    pEnd = 0
    return ''
  end

  ! Match found - get the positions from matchGroups[1] (Group 0)
  get(self.matchGroups, 1)
  if errorcode()
    ! Should never happen, but handle gracefully
    pStart = 0
    pEnd = 0
    return ''
  end

  ! Set output parameters
  pStart = self.matchGroups.startPos
  pEnd = self.matchGroups.endPos

  ! Return the matched text
  if pStart > 0 and pEnd >= pStart and pEnd <= size(pText)
    return pText[pStart : pEnd]
  else
    return ''
  end

!===============================================================================
! VitRegex.match  (overloads)
!===============================================================================
! These compile the pattern (if needed) and then delegate to Match(*string)
!===============================================================================
vitRegex.match   Procedure(StringTheory pSt, string pRegex, long pStart) !,string
  code
  if ~self.compileRegex(pRegex) then return ''.
  return self.match(pSt.getValuePtr(), pStart)

vitRegex.match   Procedure(StringTheory pSt, *string pRegex, long pStart) !,string
  code
  if ~self.compileRegex(pRegex) then return ''.
  return self.match(pSt.getValuePtr(), pStart)

vitRegex.match   Procedure(StringTheory pSt, StringTheory pRegex, long pStart)
  code
  if ~self.compileRegex(pRegex.getValuePtr()) then return ''.
  return self.match(pSt.getValuePtr(), pStart)

vitRegex.match   Procedure(StringTheory pSt, long pStart=1) ! use precompiled regex
  code
  return self.match(pSt.getValuePtr(), pStart)

vitRegex.match   Procedure(string pText, string pRegex, long pStart=1) !,string
  code
  if ~self.compileRegex(pRegex) then return ''.
  if self.passedText &= null then self.passedText &= self.getStFromPool().
  self.passedText.setValue(pText) ! make persistent copy: getGroup reads it after we return
  return self.match(self.passedText.getValuePtr(), pStart)

vitRegex.match   Procedure(string pText, long pStart=1) ! use precompiled regex
  code
  if self.passedText &= null then self.passedText &= self.getStFromPool().
  self.passedText.setValue(pText) ! make persistent copy: getGroup reads it after we return
  return self.match(self.passedText.getValuePtr(), pStart)

!===============================================================================
! VitRegex.match  - Get Matched text - Searches for the pattern in pText.
!===============================================================================
!
! PARAMETERS:
!   pText - Text to search
!   pStart - Starting position to search from
!
! RETURNS: Matched text, or '' if no match found
!
! EXAMPLE:
!    stText.setValue('Log entry: ERROR:123 occurred at line 456.')
!    startPos = 1
!    matched = regex.match (stText, 'ERROR:\d+', startPos) ! Returns: 'ERROR:123'
!===============================================================================
vitRegex.match  Procedure(*string pText, long pStart=1)
!===============================================================================
  code

  if pStart < 1
    self.lastError.setValue('[VitRegex.match] called with zero start position. You may need to explicitly set start position (usually to 1) to avoid calling wrong overload.')
    self.lastError.trace()
    self.matchedText &= null                                  ! the caller may just have replaced the text this pointed into,
    self.initialiseMatchGroups()                              ! so the groups of the earlier match are gone too
    return ''
  end

  ! Use existing findPos method to find the pattern
  if ~self.findPos(pText, pStart) then return ''.             ! No match found

  ! Match found - get the positions from matchGroups[1] (Group 0)
  get(self.matchGroups, 1)
  if errorcode() then return ''.                              ! Should never happen, but handle gracefully

  ! Return the matched text
  if self.matchGroups.startPos > 0                        and |
     self.matchGroups.endPos >= self.matchGroups.startPos and |
     self.matchGroups.endPos <= size(pText)
    return pText[self.matchGroups.startPos : self.matchGroups.endPos]
  else
    return ''
  end

!===============================================================================
! VitRegex.matchAll (overloads)
!===============================================================================
! MatchAll results are stored in pText's lines queue hence you MUST pass
! text as a StringTheory object.
! Returns the number of matches.
! There are two variations - MatchAll and MatchAllRegex
! MatchAll uses the existing compiled regex whereas MatchAllRegex passes
! the regex as the second parameter which will be compiled (if necessary).
! Note the optional group parameter can be a number or a name. If this is not
! specified then it defaults to the whole match (group 0).
! Ultimately all these overloads call the "real" matchAll with:
!       (pText, pStart, pPositions, pGroup)
!
!===============================================================================
vitRegex.matchAll              Procedure(StringTheory pText) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 1')
  return self.matchAll(pText, 1,false,'')

vitRegex.matchAll              Procedure(StringTheory pText, long pStart) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 2')
  return self.matchAll(pText, pStart,false,'')

vitRegex.matchAll              Procedure(StringTheory pText, long pStart=1, bool pPositions) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 3')
  return self.matchAll(pText, pStart,pPositions,'')

! matchAll versions specifying the regex - these will compile the regex (if necessary) first
vitRegex.matchAllRegex         Procedure(StringTheory pText, StringTheory pRegex) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 4')
  if ~self.compileRegex(pRegex.getValuePtr())
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText, 1,false,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, StringTheory pRegex, long pStart) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 5')
  if ~self.compileRegex(pRegex.getValuePtr())
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText, pStart,false,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, StringTheory pRegex, long pStart=1, bool pPositions) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 6')
  if ~self.compileRegex(pRegex.getValuePtr())
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText, pStart,pPositions,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, StringTheory pRegex, long pStart=1, bool pPositions=false, string pGroup) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 7')
  if ~self.compileRegex(pRegex.getValuePtr())
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText, pStart,pPositions,pGroup)

vitRegex.matchAllRegex         Procedure(StringTheory pText, string pRegex) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 8')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,1,false,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, string pRegex, long pStart) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 9')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,pStart,false,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, string pRegex, long pStart=1, bool pPositions) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 10')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,pStart,pPositions,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, string pRegex, long pStart=1, bool pPositions=false, string pGroup) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 11')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,pStart,pPositions,pGroup)

vitRegex.matchAllRegex         Procedure(StringTheory pText, *string pRegex) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 12')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,1,false,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, *string pRegex, long pStart) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 13')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,pStart,false,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, *string pRegex, long pStart=1, bool pPositions) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 14')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,pStart,pPositions,'')

vitRegex.matchAllRegex         Procedure(StringTheory pText, *string pRegex, long pStart=1, bool pPositions=false, string pGroup) !,long,proc
  code
? self.stTmp.trace('[VitRegex.matchAll] overload 15')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.matchAll(pText,pStart,pPositions,pGroup)

!===============================================================================
! VitRegex.matchAll - Find All Matches
!===============================================================================
! Finds ALL non-overlapping matches of the pattern in pText.
! Results are stored in pText's lines queue.
!
! PARAMETERS:
!   pText - Text to search (results stored here in lines queue)
!   pStart - Starting position
!   pPositions - false = store matched text, true = store position pairs
!   pGroupNumber - 0 = full matches, N = only group N captures
!
! RETURNS:
!   Number of matches found (or number of position pairs if pPositions=true)
!
! QUEUE INDEXING NOTE:
!   pGroupNumber is 0-based (0=full match, 1=first group)
!   But internally we add 1 for matchGroups queue access
!   Because matchGroups[1] = Group 0, matchGroups[2] = Group 1, etc.
!===============================================================================
vitRegex.matchAll  Procedure(StringTheory pText, long pStart=1, bool pPositions=false, string pGroup) !,long,proc
!===============================================================================
x                long,auto
advanceTo        long,auto
groupNumber      long,auto
txt              &string     ! convenient pointer to pText value
lowerTextBuilt   bool,auto   ! true if we built self.lowerText for the loop
kEmpty           long        ! the place of an empty match taken after a \K step back
depthHit         bool(false) ! a search of this call reached the depth limit
flowHit          bool(false) ! a search of this call passed maxFlowSteps
y                long,auto
namedGroup       bool(false) ! pGroup is a name, which several groups may share
  code
  ! Clear any previous results
  pText.freeLines()
? self.stTmp.trace('[VitRegex.matchAll] ---- the real one -----')
? self.stTmp.trace('[VitRegex.matchAll] Regex: ' & self.compiledPattern.getValue())
? self.stTmp.trace('[VitRegex.matchAll] Text: ' & pText.getValue())
? self.stTmp.trace('[VitRegex.matchAll] Start: ' & pStart)
? self.stTmp.trace('[VitRegex.matchAll] Positions: ' & choose(~pPositions,'false','true'))

  if pGroup = '0'
    groupNumber = 1                                                            ! groupNumber passed in is 0-based, but matchGroups is 1-based
  elsif pGroup
    groupNumber = pGroup
    if groupNumber = 0
      groupNumber = self.getGroupIndex(pGroup)
      namedGroup = true
    end
    if groupNumber < 1 or groupNumber > self.groupCounter
      return 0                                                                 ! dud grop name or number
    end
!   groupNumber passed in is 0-based, but matchGroups is 1-based
    groupNumber += 1                                                           ! Convert group number to queue (matchGroups) index
  else
    groupNumber = 1                                                            ! group 0 = full match
  end

? self.stTmp.trace('[VitRegex.matchAll] Requested Group: ' & groupNumber-1) ! show the actual requested 0-based group not the queue index

  if pStart < 1
    self.lastError.setValue('[VitRegex.matchAll] called with zero start position. You may need to explicitly set start position (usually to 1) to avoid calling wrong overload.')
    self.lastError.trace()
    return 0
  end

  txt &= pText.getValuePtr()                                                   ! pointer to pText value

  ! Pre-build lowercased text for noCase optimisations so findPos can reuse
  ! it across all iterations without rebuilding it each call.
? assert(self.lowerText &= null)   ! if it is not null then there is a bug where lowerText has not been disposed
  if self.lowerTextNeeded
    self.lowerText &= self.getStFromPool()
?   self.stTmp.trace('[VitRegex.matchAll] setting lower text 4')
    self.lowerText.setValue(pText)
    vrLowerSt(self.lowerText)
    lowerTextBuilt = true
  else
    lowerTextBuilt = false
  end

  !-----------------------------------------------------------------------------
  ! FIND ALL NON-OVERLAPPING MATCHES
  !-----------------------------------------------------------------------------
  loop x = pStart to pText._DataEnd + 1                                     ! note: need + 1 due to zero width matches eg word boundary \b can match at +1
?   self.stTmp.trace('[VitRegex.matchAll] about to findPos at pos ' & x &   |
?                    choose(x <= pText._DataEnd, ' txt char = ' & pText.valuePtr[x], ' (end+1)'))

    x = self.findPos(txt, x)
    if self.recursionExceeded then depthHit = true.
    if self.flowStepsExceeded then flowHit = true.
    if ~x then break.                                                       ! No more matches found

    ! Match found at position x
    get(self.matchGroups, 1)                                                ! Get Group 0 (full match)
    if errorcode()
      self.lastError.setValue('[VitRegex.matchAll] no match groups found. Error: ' & errorcode())
      self.lastError.trace()
      break
    end

    advanceTo = self.matchGroups.endPos
    ! the same empty match again, after a \K step back: not taken twice, on from the next place
    if advanceTo < x and x = kEmpty then cycle.
?   self.stTmp.trace('[VitRegex.matchAll] x = ' & x & ' advanceTo = ' & advanceTo & |
?                    choose(advanceTo < x, ' Zero Width Match', ' matched string = [' & pText.valuePtr[x : advanceTo] & ']'))

    ! Extract the requested group (or full match)
    if groupNumber > 1
      ! User wants a specific group, not the full match
      get(self.matchGroups, groupNumber)
      if ~errorcode() and namedGroup and self.matchGroups.startPos = 0
        ! A name several groups share, and the first of them took no part: use a later one that did
        loop y = groupNumber to records(self.groupNames)                                ! (group y is at place y + 1 in matchGroups)
          if self.groupNames.getLine(y) <> pGroup then cycle.
          get(self.matchGroups, y + 1)
          if ~errorcode() and self.matchGroups.startPos > 0 then break.
        end
        if y > records(self.groupNames) then get(self.matchGroups, groupNumber).        ! none took part: the first, as before
      end
      if errorcode()
?       self.stTmp.trace('[VitRegex.matchAll] matchgroup for group ' & groupNumber-1 & ' not found') ! note: show 0-based not 1-based queue index
      else
        if pPositions
          pText.addLine(self.matchGroups.startPos)
          pText.addLine(self.matchGroups.endPos)
        else
          ! Store matched text
          if self.matchGroups.startPos = 0 and self.matchGroups.endPos = 0
            ! Group was optional and did not participate in the match
            pText.addLine('')
          elsif self.matchGroups.endPos < self.matchGroups.startPos
            ! Zero-width match - add empty string
            pText.addLine('')
          elsif self.matchGroups.startPos > 0 and self.matchGroups.endPos <= pText._dataEnd
            pText.addLine(st:end, pText.valuePtr[self.matchGroups.startPos : self.matchGroups.endPos])
          else
            ! Invalid range - shouldn't happen
            self.lastError.setValue('[VitRegex.matchAll] invalid character range for group from ' & |
                 self.matchGroups.startPos & ' to ' & self.matchGroups.endPos)
            self.lastError.trace()
            pText.addLine('')                                                           ! Add empty string as safe fallback
          end
        end
      end

      ! Check for zero-width before advancing
      if advanceTo >= x
        x = advanceTo
      else
        ! Zero-width match - advance by 1 to avoid infinite loop
        ! ...unless text was matched BEFORE a \K (foo\K): the next search starts right here, at the \K
        if self.kAnchorPos > 0 and self.matchAttemptStart < x then kEmpty = x ; x -= 1.
?       self.stTmp.trace('[VitRegex.matchAll] Zero-width match at ' & x & ' (groupNumber path)')
      end

    elsif advanceTo >= x
      ! Store full match (Group 0)
      if pPositions
        pText.addLine(x)
        pText.addLine(advanceTo)
      else
        pText.addLine(st:end, pText.valuePtr[x : advanceTo])
      end
      x = advanceTo
    else
      ! Zero-width match - we automatically advance by 1 to avoid infinite loop
?     self.stTmp.trace('[VitRegex.matchAll] Zero-width match at ' & x)
      ! Store the zero-width match position
      if pPositions
        pText.addLine(x)
        pText.addLine(x - 1)                                                            ! Zero-width: end < start indicates zero-width (so start - 1)
      else
        pText.addLine('')                                                               ! Zero-width: empty string
      end
      ! ...unless text was matched BEFORE a \K (foo\K): the next search starts right here, at the \K
      if self.kAnchorPos > 0 and self.matchAttemptStart < x then kEmpty = x ; x -= 1.
    end
  end                                                                                   !loop

  ! what every search of this call met, not only the last
  self.recursionExceeded = depthHit
  self.flowStepsExceeded = flowHit

  ! Return lowerText to pool if we built it
  if lowerTextBuilt
    self.lowerText &= self.returnStToPool(self.lowerText)
  end

  ! Return count
  if pPositions
    return pText.records() / 2                                                          ! Each match = 2 records (start, end)
  else
    return pText.records()
  end

!===============================================================================
! VitRegex.split (overloads)
!===============================================================================
vitRegex.split Procedure(StringTheory pText, string pRegex, long pStart)
  code
? self.stTmp.trace('[VitRegex.split] overload 1')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.split(pText, pStart)

vitRegex.split Procedure(StringTheory pText, *string pRegex, long pStart)
  code
? self.stTmp.trace('[VitRegex.split] overload 2')
  if ~self.compileRegex(pRegex)
    pText.freeLines()
    return 0
  end
  return self.split(pText, pStart)

vitRegex.split Procedure(StringTheory pText, StringTheory pRegex, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.split] overload 3')
  if ~self.compileRegex(pRegex.getValuePtr())
    pText.freeLines()
    return 0
  end
  return self.split(pText, pStart)

!===============================================================================
! VitRegex.split - Split Text on Pattern Matches
!===============================================================================
! Splits pText on regex pattern matches, returning text BETWEEN matches.
! Results are stored in pText's lines queue.
!
! PARAMETERS:
!   pText - Text to split (results stored here in lines queue)
!   pStart - Starting position (default 1)
!
! RETURNS:
!   Number of parts found (number of lines in queue)
!
! EXPECTED BEHAVIOUR:
!   - Empty strings are included if matches are adjacent or at boundaries
!   - If no match found, returns entire text as single line
!   - Match at start: first line is empty string
!   - Match at end: last line is empty string
!   - Zero-width matches: splits correctly with character after match going into next part
!
! EXAMPLES:
!   "a,b,c" split on ","    -> ["a", "b", "c"]
!   ",b,c" split on ","     -> ["", "b", "c"]
!   "a,b," split on ","     -> ["a", "b", ""]
!   "a,,c" split on ","     -> ["a", "", "c"]
!   "abc" split on ","      -> ["abc"]
!   "abc" split on "(?=.)" -> ["", "a", "b", "c"]  (zero-width lookahead)
!===============================================================================
vitRegex.split Procedure(StringTheory pText, long pStart=1)
!===============================================================================
x               long,auto
currentPos      long,auto
matchStart      long,auto
matchEnd        long,auto
txt             &string         ! convenient pointer to pText value
lit             &string         ! convenient pointer to pure literal we split on
lowerTextBuilt  bool,auto
kEmpty          long            ! the place of an empty match taken after a \K step back
depthHit        bool(false)     ! a search of this call reached the depth limit
flowHit         bool(false)     ! a search of this call passed maxFlowSteps
  code
? self.stTmp.trace('[VitRegex.split] the real one - pStart = ' & pstart)
  pText.freeLines()                                   ! Clear any previous results etc
  if ~self.compilerRetCode then return 0.             ! the last compile failed: no pattern to split on (as matchAll and replace)

  if pStart < 1
    self.lastError.setValue('[VitRegex.split] called with zero start position. You may need to explicitly set start position (usually to 1) to avoid calling wrong overload.')
    self.lastError.trace()
    return 0
  end

  if pText._dataEnd < pStart                          ! for start position beyond end of text (including blank data), we give one empty line
    pText.addLine('')
    return 1
  end

  txt &= pText.getValuePtr()

? self.stTmp.trace('[VitRegex.split] Text: [' & txt & ']')
? pText.traceHex()
? self.stTmp.trace('[VitRegex.split] Pattern: [' & self.compiledPattern.getValue() & ']')

  if self.isPureLiteral and ~self.literalPrefixNoCase
?   self.stTmp.trace('[VitRegex.split] using pure literal fast path from pStart=' & pStart)
    lit &= self.literalPrefix.getValuePtr()           ! pointer to pure literal
    if pStart = 1
      ! At position 1 we can use the faster built-in st.split directly
?     self.stTmp.trace('[VitRegex.split] calling st.split(''' & lit & ''')')
      pText.split(lit)
?     self.stTmp.trace('[VitRegex.split] st.split() gave ' & pText.records() & ' lines')
      return pText.records()
    end

    ! pStart > 1: st.split does not support a start position so use a manual
    ! findChars loop instead.  Logic mirrors the general split loop below but
    ! avoids the overhead of findPos / tryMatch for every candidate position.
    currentPos = pStart
    loop
      x = pText.findChars(lit, currentPos)
      if ~x then break.                  ! No more occurrences

      ! Add text before this match
      if x > currentPos
        pText.addLine(st:end, pText.valuePtr[currentPos : x - 1])
      else
        pText.addLine('')                ! Match at current position
      end

      currentPos = x + self.literalPrefix._dataEnd
    end

    ! Add remaining text after last match
    if currentPos <= pText._DataEnd
      pText.addLine(st:end, pText.valuePtr[currentPos : pText._DataEnd])
    elsif pText.records() > 0
      pText.addLine('')                  ! Last match was at very end
    else
      ! No matches found - return text from pStart as single line
      pText.addLine(st:end, pText.valuePtr[pStart : pText._DataEnd])
    end

?   self.stTmp.trace('[VitRegex.split] pure literal fast path gave ' & pText.records() & ' lines')
    return pText.records()
  end

  currentPos = pStart
? assert(self.lowerText &= null)   ! if it is not null then there is a bug where lowerText has not been disposed
  if self.lowerTextNeeded
    self.lowerText &= self.getStFromPool()
?   self.stTmp.trace('[VitRegex.split] setting lower text 5')
    self.lowerText.setValue(pText)
    vrLowerSt(self.lowerText)
    lowerTextBuilt = true
?   self.stTmp.trace('[VitRegex.split] lowerText has been built')
  else
    lowerTextBuilt = false
  end

  if self.isPureLiteral and lowerTextBuilt   ! can we search in lowered text?
?   self.stTmp.trace('[VitRegex.split] using noCase pure literal fast path from pStart=' & pStart)
    lit &= self.literalPrefix.getValuePtr()  ! pointer to pure literal - will already be lowered
    currentPos = pStart
    loop
      x = self.lowerText.findChars(lit, currentPos)
      if ~x then break.                      ! No more occurrences

      ! Add text before this match
      if x > currentPos
        pText.addLine(st:end, pText.valuePtr[currentPos : x - 1])
      else
        pText.addLine('')                    ! Match at current position
      end

      currentPos = x + self.literalPrefix._dataEnd
    end

    ! Add remaining text after last match
    if currentPos <= pText._DataEnd
      pText.addLine(st:end, pText.valuePtr[currentPos : pText._DataEnd])
    elsif pText.records() > 0
      pText.addLine('')                      ! Last match was at very end
    else
      ! No matches found - return text from pStart as single line
      pText.addLine(st:end, pText.valuePtr[pStart : pText._DataEnd])
    end

    if lowerTextBuilt
      self.lowerText &= self.returnStToPool(self.lowerText)
    end

?   self.stTmp.trace('[VitRegex.split] noCase pure literal fast path gave ' & pText.records() & ' lines')
    return pText.records()
  end

  !-----------------------------------------------------------------------------
  ! FIND ALL MATCHES AND EXTRACT TEXT BETWEEN THEM
  !-----------------------------------------------------------------------------
? self.stTmp.trace('[VitRegex.split] going in to findPos loop from ' & currentPos & ' to ' & pText._DataEnd + 1)

  loop x = currentPos to pText._DataEnd + 1
?   self.stTmp.trace('[VitRegex.split] about to findPos at pos ' & x & choose(x <= pText._DataEnd, ' txt char = ' & pText.valuePtr[x], ' (end+1)'))

    x = self.findPos(txt, x)
    if self.recursionExceeded then depthHit = true.
    if self.flowStepsExceeded then flowHit = true.
    if ~x then break.         ! No more matches found

    ! Match found at position x
    get(self.matchGroups, 1)  ! Get Group 0 (full match)
    if errorcode()
      self.lastError.setValue('[VitRegex.split] no match groups found. Error: ' & errorcode())
      self.lastError.trace()
      break
    end

    matchStart = x
    matchEnd = self.matchGroups.endPos
    ! the same empty match again, after a \K step back: not taken twice, on from the next place
    if matchEnd < matchStart and matchStart = kEmpty then cycle.

?   self.stTmp.trace('[VitRegex.split] Match at ' & matchStart & ' to ' & matchEnd & |
?                     choose(matchEnd < matchStart, ' Zero Width Match', ' matched: [' & pText.valuePtr[matchStart : matchEnd] & ']'))

    !-------------------------------------------------------------------------
    ! ADD TEXT BEFORE THIS MATCH
    !-------------------------------------------------------------------------
    if matchStart > currentPos
      ! There's text between current position and match start
      pText.addLine(st:end, pText.valuePtr[currentPos : matchStart - 1])
    elsif matchStart = currentPos
      ! Match at current position - add empty string
      pText.addLine('')
    end

    !-------------------------------------------------------------------------
    ! ADVANCE POSITION
    !-------------------------------------------------------------------------
    if matchEnd < matchStart
      ! Zero-width match - character at match position goes into next part
?     self.stTmp.trace('[VitRegex.split] Zero-width match detected at ' & matchStart)
      x = matchStart          ! Loop will increment to matchStart+1
      ! ...unless text was matched BEFORE a \K (o\K): the next search starts right here, at the \K
      if self.kAnchorPos > 0 and self.matchAttemptStart < matchStart then x = matchStart - 1 ; kEmpty = matchStart.
      currentPos = matchStart ! Character at this position goes into next part
    else
      ! Normal match - continue after match end
      x = matchEnd
      currentPos = matchEnd + 1
    end
  end

  ! what every search of this call met, not only the last
  self.recursionExceeded = depthHit
  self.flowStepsExceeded = flowHit

  !-----------------------------------------------------------------------------
  ! ADD REMAINING TEXT AFTER LAST MATCH
  !-----------------------------------------------------------------------------
  if currentPos <= pText._DataEnd
    ! There's text after the last match
    pText.addLine(st:end, pText.valuePtr[currentPos : pText._DataEnd])
  elsif currentPos = pText._DataEnd + 1 and pText.records() > 0
    ! Last match was at the very end - add empty string
    pText.addLine('')
  else
    ! No matches found
    if pStart <= pText._DataEnd
      ! Return entire text as single line
      pText.addLine(st:end, pText.valuePtr[pStart : pText._DataEnd])
    else
      ! Empty string - return single empty line
      pText.addLine('')
    end
  end

  if lowerTextBuilt
    self.lowerText &= self.returnStToPool(self.lowerText)
  end

  return pText.records()

!===============================================================================
! VitRegex.replace (overloads)
!===============================================================================
vitRegex.replace Procedure(StringTheory pText, string pRegex, string pReplacement, long pStart)
  code
? self.stTmp.trace('[VitRegex.replace] overload 1')
  if ~self.compileRegex(pRegex) then return 0.
  return self.replace(pText, pReplacement, pStart)

vitRegex.replace Procedure(StringTheory pText, *string pRegex, string pReplacement, long pStart)
  code
? self.stTmp.trace('[VitRegex.replace] overload 2')
  if ~self.compileRegex(pRegex) then return 0.
  return self.replace(pText, pReplacement, pStart)

vitRegex.replace Procedure(StringTheory pText, StringTheory pRegex, string pReplacement, long pStart=1)
  code
? self.stTmp.trace('[VitRegex.replace] overload 3')
  if ~self.compileRegex(pRegex.getValuePtr()) then return 0.
  return self.replace(pText, pReplacement, pStart)

!===============================================================================
! VitRegex.replace - Replace All Matches
!===============================================================================
! Replaces all occurrences of the pattern with the replacement string.
! Replacement string can contain:
!   $0 or $& = full match
!   $1-$n = captured groups (can be large number eg $123 or whatever)
!   ${name} = named groups
!   $$ = literal $ character
!
! OPTIMISATION:
!   This method pre-compiles the replacement template into a binary format
!   stored in stTemplate. This prevents re-parsing the '$' tokens for every
!   single match found, which significantly speeds up large replacement jobs.
!
! RETURNS the number of replacements made.
!===============================================================================
vitRegex.replace Procedure(StringTheory pText, string pReplacement, long pStart=1) !, long, proc  ! uses precompiled regex
!===============================================================================
x               long,auto
matchPos        long,auto
count           long(0)                                                            ! not auto!
i               long,auto
j               long,auto
grpIdx          long,auto
nameEnd         long,auto
litStart        long,auto
isTag           bool,auto
tagType         long,auto                                                          ! 1=Group($0..9+), 2=Named(${{)
len             long,auto
sVal            string(4),over(len)
firstMatch      bool,auto
kEmpty          long                                                               ! the place of an empty match taken after a \K step back
lowerTextBuilt  bool,auto
stOut           &StringTheory
stTemplate      &StringTheory
c               string(1),auto
b               byte,over(c)
depthHit        bool(false)                                                        ! a search of this call reached the depth limit
flowHit         bool(false)                                                        ! a search of this call passed maxFlowSteps
  code
? self.stTmp.trace('[VitRegex.replace] regex=[' & self.compiledPattern.getValue() & '] replacement = [' & pReplacement & ']')
? self.stTmp.trace('[VitRegex.replace] about to call findPos to check at least one match')
? assert(self.lowerText &= null)   ! if it is not null then there is a bug where lowerText has not been disposed
  if self.lowerTextNeeded
    self.lowerText &= self.getStFromPool()
?   self.stTmp.trace('[VitRegex.replace] setting lower text 6')
    self.lowerText.setValue(pText)
    vrLowerSt(self.lowerText)
    lowerTextBuilt = true
  else
    lowerTextBuilt = false
  end

  matchPos = self.findPos(pText, pStart)
  if self.recursionExceeded then depthHit = true.
  if self.flowStepsExceeded then flowHit = true.
  if ~matchPos
    if lowerTextBuilt then self.lowerText &= self.returnStToPool(self.lowerText).
    return 0                                                               ! bail early if no match at all
  end

? self.stTmp.trace('[VitRegex.replace] back from findPos and confirmed at least one match')

  !-----------------------------------------------------------------------------
  ! PRE-COMPILE REPLACEMENT TEMPLATE
  !-----------------------------------------------------------------------------
  ! Format: Type (1 byte) + Length/Index + Data
  ! Types:
  !   'L' : Literal string -> L + 4-byte Length + Content
  !   'G' : Group Index    -> G + 4-byte Index
  !   'N' : Named Group    -> N + 4-byte Length + NameContent
  !-----------------------------------------------------------------------------
  stTemplate &= self.getStFromPool()
  stOut      &= self.getStFromPool()

  litStart = 1

  i = 1
  loop while i <= size(pReplacement)
    c = pReplacement[i]
    isTag = false
    tagType = 0

    if c = '$' and i < size(pReplacement)
      !-------------------------------------------------------------------------
      ! CHECK FOR $$ (LITERAL DOLLAR SIGN)
      !-------------------------------------------------------------------------
      if pReplacement[i+1] = '$'
        ! $$ = literal $
        ! Flush any pending literal block first
        if i > litStart
          len = i - litStart
          stTemplate.append('L' & sval & pReplacement[litStart : i-1])
        end

        ! Append literal $ as a literal block
        len = 1
        stTemplate.append('L' & sval & '$')
        i += 2                                                             ! Skip both $ characters
        litStart = i
        cycle
      end

      !-------------------------------------------------------------------------
      ! Check what kind of tag it is
      !-------------------------------------------------------------------------
      case val(pReplacement[i+1])
      of 38                                                                ! '&'
        isTag = true
        tagType = 1
        grpIdx = 0
        j = i + 2

      of 48 to 57                                                          ! '0' to '9'
        isTag = true
        tagType = 1
        grpIdx = 0
        j = i + 1
        loop while j <= size(pReplacement)
          if val(pReplacement[j]) >= 48 and val(pReplacement[j]) <= 57
            if grpIdx < 100000000                                          ! stop growing before a LONG can wrap: no group has so high a number
              grpIdx = grpIdx * 10 + (val(pReplacement[j]) - 48)
            end
            j += 1
          else
            break
          end
        end

      of 123                                                               ! '{{' in ${{name}
        ! Check for ${{name} - Find closing }
        nameEnd = i + 1                                                    ! point to {{
        loop
          nameEnd = self.stTmp.findByte(125, nameEnd+1,,pReplacement)      ! find '}'
          if ~nameEnd then break.                                          ! No closing } found
          if nameEnd = i + 2 then break.                                   ! ${{} has no name - not a tag, it stays as text
          if pReplacement[nameEnd-1] = '\' then cycle.                     ! Escaped } - keep looking
          nameEnd -= 1
          isTag = true
          tagType = 2
          break
        end                                                                !loop
      end                                                                  ! case
    end

    if isTag
      ! Flush any pending literal block before this tag
      if i > litStart
        len = i - litStart
        stTemplate.append('L' & sval & pReplacement[litStart : i-1])
      end

      ! Append the Tag itself
      if tagType = 1
        ! Group Index ($0-$9+ or $&) encoded as 4-byte long via sVal overlay
        len = grpIdx
        stTemplate.append('G' & sval)
        i = j
      else
        ! Named Group ${{name}  where name = pReplacement[i+2 : nameEnd]
        len = nameEnd - (i+2) + 1
        stTemplate.append('N' & sval & pReplacement[i+2 : nameEnd])
        i = nameEnd + 2
      end

      ! Reset literal start to position after tag
      litStart = i
    else
      ! Not a tag, continue scanning to build larger literal block
      i += 1
    end                                                                    !if
  end                                                                      !loop

  ! Flush any remaining literal block at the end
  if i > litStart
    len = i - litStart
    stTemplate.append('L' & sval & pReplacement[litStart : i-1])
  end

  !-----------------------------------------------------------------------------
  ! EXECUTE REPLACEMENT
  !-----------------------------------------------------------------------------
  if pStart > 1 then stOut.append(pText.valuePtr[1 : pStart - 1]).         ! the text before pStart is kept as it is
  x = pStart
  firstMatch = true                                                        ! note: first match already found above
  loop while x <= pText._dataend + 1
    if firstMatch
      firstMatch = false                                                   ! use pre-found first match - matchPos and matchGroups already set
    else
?     self.stTmp.trace('[VitRegex.replace] about to find next match using findPos from ' & x)
      ! Find next match
      matchPos = self.findPos(pText, x)
      if self.recursionExceeded then depthHit = true.
      if self.flowStepsExceeded then flowHit = true.
      if ~matchPos then break.                                             ! No more matches
    end

    ! the same empty match again, after a \K step back: not taken twice, on from the next place
    if matchPos = kEmpty
      get(self.matchGroups, 1)
      if self.matchGroups.endPos < matchPos
        if matchPos <= pText._dataend then stOut.append(pText.valuePtr[matchPos]).
        x = matchPos + 1
        cycle
      end
    end

    count += 1

    ! Copy text before the match
    if matchPos > x
      stOut.append(pText.valuePtr[x : matchPos - 1])
    end

    ! Process compiled template
    i = 1
    loop while i <= stTemplate._dataEnd
      c = stTemplate.valuePtr[i]
      i += 1
      case b                                                               ! val(c)
      of 76                                                                ! 'L' ! Literal
        ! Read 4-byte length (long value)
        sval = stTemplate.valuePtr[i : i+3]                                ! get len
        i += 4
        ! Read content - remember sval is 4 char string OVER len (long)
        stOut.append(stTemplate.valuePtr[i : i+len-1])
        i += len

      of 71                                                                ! 'G' ! Group Index
        ! Read 4-byte length to get group index
        sval = stTemplate.valuePtr[i : i+3]
        grpIdx = len + 1                                                   ! Convert 0-based group to 1-based queue index
        i += 4

?       self.stTmp.trace('[VitRegex.replace] G tag: grpIdx=' & grpIdx & |
?                        ' matchGroups.startPos=' & self.matchGroups.startPos & |
?                        ' matchGroups.endPos=' & self.matchGroups.endPos & |
?                        ' address(self.matchedText)=' & address(self.matchedText) & |
?                        ' matchedText value=[' & sub(self.matchedText,1,20) & ']')

        if grpIdx <= records(self.matchGroups)
          get(self.matchGroups, grpIdx)
          if self.matchGroups.startPos > 0                        and      |
             self.matchGroups.endPos <= size(self.matchedText)    and      |
             self.matchGroups.endPos >= self.matchGroups.startPos          !  zero-width matches (end < start)
?           self.stTmp.trace('grpIdx = ' & grpIdx & ' startPos = ' & self.matchGroups.startPos & ' endPos = ' & self.matchGroups.endPos)
?           self.stTmp.trace('about to append [' & self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos] & ']')
?           self.stTmp.trace('address(self.matchedText) = ' & self.matchedText)
            stOut.append(self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos])
          end
        end

      of 78                                                                ! 'N' ! Named Group
        ! Read 4-byte length
        sval = stTemplate.valuePtr[i : i+3]
        i += 4
        ! Read name and lookup
        stOut.append(self.getNamedGroup(stTemplate.valuePtr[i : i+Len-1]))
        i += len
      end                                                                  !case
    end                                                                    !loop

    ! Get match end position
    get(self.matchGroups, 1)

    ! Handle zero-width matches
    if self.matchGroups.endPos < matchPos
      if self.kAnchorPos > 0 and self.matchAttemptStart < matchPos
        ! Text was matched BEFORE a \K (foo\K): go on from the \K, there is no character to step over
        x = matchPos
        kEmpty = matchPos
      else
        ! Zero-width match - include the character at matchPos
        if matchPos <= pText._dataend
          stOut.append(pText.valuePtr[matchPos])
        end
        x = matchPos + 1
      end
    else
      ! Normal match - continue after match end
      x = self.matchGroups.endPos + 1
    end
  end                                                                      !loop

  ! what every search of this call met, not only the last
  self.recursionExceeded = depthHit
  self.flowStepsExceeded = flowHit

  stTemplate &= self.returnStToPool(stTemplate)

  ! Append any remaining text
  if x and x <= pText._dataend
?   self.stTmp.trace('[VitRegex.replace] appending remaining text from ' & x & ' to ' & pText._dataend)
    stOut.append(pText.valuePtr[x : pText._dataend])
  end

  ! Replace original text with result
  self.matchedText &= null                                                 ! the text the groups point into is about to be replaced
  self.initialiseMatchGroups()
  pText._stealValue(stOut)
  stOut &= self.returnStToPool(stOut)

  if lowerTextBuilt
    self.lowerText &= self.returnStToPool(self.lowerText)
  end

? self.stTmp.trace('[VitRegex.replace] returning after ' & count & ' replacements')
  return count

!===============================================================================
! VitRegex.tryMatch - Core Recursive Matching Engine
!===============================================================================
! This is the heart of the regex engine. Uses recursive backtracking to
! try all possible match paths until it finds a match or exhausts all options.
!
! ALGORITHM OVERVIEW:
! 1. Check if we've reached the end of pattern (success!)
! 2. Get current pattern token
! 3. Handle special token types:
!    - 'Q' = Zero-width assertions (lookahead/lookbehind)
!    - 'G' = Groups (opening/closing parentheses)
!    - 'R' = Backreferences
!    - 'O' = Alternation
! 4. Handle quantifiers (greedy, lazy, possessive)
! 5. Handle simple matches (literals, character classes, anchors)
! 6. On failure, try alternation if available
!
! PARAMETERS:
!   pText      - The text being matched
!   textPos    - Current position in text (1-based)
!   patternPos - Current position in pattern tokens (1-based)
!   patternEnd - Last pattern position to consider (0 = use all)
!
! RETURNS:
!   true if match succeeds from this position
!   false if no match possible
!
! NOTE: This function is RECURSIVE. Each call may spawn multiple
! recursive calls for quantifiers, alternation, and nested groups.
!
!===============================================================================
vitRegex.tryMatch  Procedure(*string pText, long textPos, long patternPos=1, long patternEnd=0, long depth=0, long startMatchIdx=0, long textEnd=0) !, bool
!===============================================================================
len                long,auto
matchCount         long      ! not auto
scanPos            long,auto
nextAlt            long,auto
bracketPos         long,auto
thisGroupID        long,auto
refIdx             long,auto
refLen             long,auto
lookbackPos        long,auto
qMin               long,auto
qMax               long,auto
oldStart           long,auto
oldEnd             long,auto
foundStackEntry    long,auto
! Strategy 2: the first and the last capturing group inside the group,
!   the place in capArray below its saved captures, and how many longs
!   one set of them takes (the opening-bracket arm uses none of the
!   four locals they lie over)
capFirst           long,over(refIdx)
capLast            long,over(refLen)
capBase            long,over(lookbackPos)
capW               long,over(foundStackEntry)
nextPos            long,auto
checkPos           long,auto
x                  long,auto
z                  long,auto
oldKAnchorPos      long,auto
assertionType      string(3),auto
c                  string(1),auto
b                  byte,over(c)
cChar              string(1),auto
bChar              byte,over(cChar)
!----------------
flags              byte(0)   ! packed booleans - see tM_* equates in inc file
! flags byte replaces the following six bools so 24 bytes reduced to 1
!matched            bool,auto
!qIsLazy            bool,auto
!qIsAtomic          bool,auto
!retVal             bool,auto
!assertionOk        bool,auto
!isAtomicGroup      bool,auto
!----------------
  code
? self.stTmp.trace('[Vitregex.tryMatch] entering with TextPos: ' & textPos & ' PatternPos: ' & patternPos & |
?                  ' patternEnd = ' & patternEnd & ' depth = ' & depth & ' startMatchIdx = ' & startMatchIdx)

  ! Guard against deep recursion - could be either innocent or malicious
  ! Note: user (programmer) can alter max depth allowed if desired
  if depth > self.maxRecursionDepth
    self.recursionExceeded = true
    self.lastError.setValue('[VitRegex.tryMatch] Pattern too complex - recursion limit exceeded')
    self.lastError.trace()
    return false
  end

  ! Guard against a search that takes too long at one place: the depth limit bounds how deep it goes, not how
  ! much work it does, and a pattern such as (?:a|a){30}b can try a thousand million ways
  self.matchSteps += 1
  if self.matchSteps > self.maxMatchSteps
    self.recursionExceeded = true                                                       ! findPos gives no match and stops searching
    self.lastError.setValue('[VitRegex.tryMatch] maxMatchSteps passed at one place: the search was stopped, and a match may have been missed')
    return false
  end

  len = size(pText)
  if textEnd > 0 and textEnd < len then len = textEnd.                                  ! constrain for lookbehind sub-match
  if self.lookbehindPatEnd and self.lookbehindEnd < len then len = self.lookbehindEnd.  ! inside a lookbehind the text stops where the lookbehind stands
  if patternEnd = 0 then patternEnd = records(self.patterns).

  !-----------------------------------------------------------------------------
  ! BASE case: Pattern completely matched
  !-----------------------------------------------------------------------------
  if patternPos > patternEnd
    ! The contents of a lookbehind must end exactly where the lookbehind stands
    if self.lookbehindPatEnd and patternEnd = self.lookbehindPatEnd and textPos - 1 <> self.lookbehindEnd then return false.
?   self.stTmp.trace('[VitRegex.tryMatch] BASE case SUCCESS at textPos=' & textPos)
    ! Success! Record the end position of the full match
    get(self.matchGroups, 1)                                                            ! Group 0
    if errorcode()
      clear(self.matchGroups)
      self.matchGroups.endPos = textPos - 1
      add(self.matchGroups)
    else
      self.matchGroups.endPos = textPos - 1
      put(self.matchGroups)
    end
?   self.stTmp.trace('[VitRegex.tryMatch] Group 0 endPos set to ' & (textPos-1))
    return true
  end

  ! Get current pattern token
  get(self.patterns, patternPos)
  c = self.patterns.tokenType

  !-----------------------------------------------------------------------------
  ! HANDLE SPECIAL TOKEN TYPES
  !-----------------------------------------------------------------------------
  ! (a backreference with a quantifier is matched by the quantifier section below, not by the R arm)
  case choose(b = 82 and (self.patterns.quantMin <> 1 or self.patterns.quantMax <> 1 or self.patterns.isLazy or self.patterns.isAtomic), 0, b)
  !-----------------------------------------------------------------------------
  ! 'Q' - ZERO-WIDTH ASSERTIONS (Lookahead ?= / Lookbehind ?<=)
  !-----------------------------------------------------------------------------
  ! These don't consume characters - they just check if a pattern matches
  ! (or doesn't match) at the current position or behind it.
  !
  ! Types:
  !    '=' = Positive lookahead (?=...)
  !    '!' = Negative lookahead (?!...)
  !    '<=' = Positive lookbehind (?<=...)
  !    '<!' = Negative lookbehind (?<!...)      note: remember to "double up" < in strings to '<<'
  !-----------------------------------------------------------------------------
  of 81                                                                                 ! 'Q'
?   self.stTmp.trace('[VitRegex.tryMatch] Zero-Width Assertions ''Q''')

    assertionType = choose(self.patterns.value._dataEnd=0,'',self.patterns.value.valuePtr[1 : self.patterns.value._dataEnd])
    bracketPos    = self.patterns.linkIndex
    oldKAnchorPos = self.kAnchorPos                                                     ! a \K inside an assertion does not move the reported start
    oldStart      = self.lookbehindPatEnd                                               ! the lookbehind we may already be inside (oldStart, oldEnd: free here)
    oldEnd        = self.lookbehindEnd
    flags = band(flags, bxor(tM_assertionOk, 0FFh))                                     ! assertionOk = false
    ! The captures of the capturing groups inside the assertion are saved first: a negative assertion keeps
    ! none, and a positive one keeps them only while what follows it matches. checkPos keeps their place,
    ! as capBase lies over lookbackPos, which the lookbehind below uses.
    do capFind
    if capFirst
      capBase = self.capTop
      do capSave
      checkPos = capBase
    end
    get(self.patterns, patternPos)                                                      ! the assertion's token again (the lookbehind reads its lengths)

?   self.stTmp.trace('[VitRegex.tryMatch] Assertion Type: [' & assertionType & ']')

    !---------------------------------------------------------------------------
    ! LOOKAHEAD: (?=...) and (?!...)
    !---------------------------------------------------------------------------
    case assertionType
    of '='
      self.lookbehindPatEnd = 0                                                         ! a lookahead looks forward freely, even inside a lookbehind
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 1 (positive lookahead (?=) - test assertion body)')
      if self.tryMatch(pText, textPos, patternPos+1, bracketPos-1, depth+1, startMatchIdx + matchCount) then flags = bor(flags, tM_assertionOk).
    of '!'
      self.lookbehindPatEnd = 0                                                         ! (as above)
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 2 (negative lookahead (?!) - test assertion body)')
      scanPos = self.limitFallbacks                                                     ! (scanPos is free here: only Strategy 2 uses it)
      if ~self.tryMatch(pText, textPos, patternPos+1, bracketPos-1, depth+1, startMatchIdx + matchCount)
        if self.limitFallbacks = scanPos
          flags = bor(flags, tM_assertionOk)
        else
          do untrustedNo                                                                ! the contents met a limit: their "no" may be wrong
        end
      end

    !---------------------------------------------------------------------------
    ! LOOKBEHIND: (?<=...) and (?<!...)
    !---------------------------------------------------------------------------
    of '<=' orof '<!'
      x = self.patterns.minLen
      z = choose(self.patterns.maxLen = -1, textPos - 1, self.patterns.maxLen)

?     self.stTmp.trace('[VitRegex.tryMatch] Lookbehind range: ' & x & ' to ' & z & ' from textPos: ' & textPos)

      ! The contents must END exactly at textPos - 1. That limit is kept in the object, so that EVERY
      ! token of the contents sees a text that stops there (a greedy token cannot run past it) and so
      ! that the end of the contents is only accepted at the limit (see the BASE case): a way of
      ! matching that ends short is given up and the next way is tried.
      self.lookbehindPatEnd = bracketPos - 1
      self.lookbehindEnd    = textPos - 1

      scanPos = self.limitFallbacks                                                     ! (as for (?! above)
      loop lookbackPos = textPos - x to textPos - z by -1
        if lookbackPos < 1
?         self.stTmp.trace('[VitRegex.tryMatch] Break loop: lookbackPos < 1')
          break
        end

?       self.stTmp.trace('[VitRegex.tryMatch] Testing Lookbehind at TextPos: ' & lookbackPos)
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 3 (lookbehind - test candidate start position)')
        if self.tryMatch(pText, lookbackPos, patternPos+1, bracketPos-1, depth+1, startMatchIdx + matchCount)
          ! Fetch the latest match group (Group 0 is the full match)
          get(self.matchGroups, 1)

          ! CRITICAL CHECK: The match must end EXACTLY at the current position (textPos - 1)
          ! If it ends earlier or later, it's not a valid lookbehind for *this* position.
          if self.matchGroups.endPos = textPos - 1
            flags = bor(flags, tM_assertionOk)                                          ! assertionOk = true
?           self.stTmp.trace('[VitRegex.tryMatch] Lookbehind SUCCESS at endPos: ' & self.matchGroups.endPos)
            break
          else
?           self.stTmp.trace('[VitRegex.tryMatch] Match found but wrong endPos: ' & self.matchGroups.endPos & ' Wanted: ' & (textPos - 1))
          end
        end
      end

      if assertionType = '<!'
        if ~band(flags, tM_assertionOk) and self.limitFallbacks <> scanPos
          do untrustedNo                                                                ! (as for (?! above)
        else
          flags = bxor(flags, tM_assertionOk)                                           ! toggle assertionOk (invert for negative lookbehind)
        end
?       self.stTmp.trace('[VitRegex.tryMatch] Negative Lookbehind Result Inverted to: ' & band(flags, tM_assertionOk))
      end
    else
?     self.stTmp.trace('[VitRegex.tryMatch] Unknown Assertion Type: ' & assertionType)
    end

    self.kAnchorPos       = oldKAnchorPos
    self.lookbehindPatEnd = oldStart
    self.lookbehindEnd    = oldEnd
    if capFirst and (assertionType[1] = '!' or assertionType[2] = '!')                  ! a negative assertion keeps no capture
      capBase = checkPos
      z = 0
      do capPut
    end

    !---------------------------------------------------------------------------
    ! PROGRESSION
    !---------------------------------------------------------------------------
    if band(flags, tM_assertionOk)                                                      ! if assertionOk
?     self.stTmp.trace('[VitRegex.tryMatch] Assertion PASSED. Continuing to patternPos: ' & (bracketPos + 1))
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 4 (assertion passed - continue after closing bracket)')
      if self.tryMatch(pText, textPos, bracketPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    end
    if capFirst                                                                         ! the captures inside as they were before the assertion
      capBase = checkPos
      z = 0
      do capPut
      self.capTop = checkPos
    end
    ! The assertion was not satisfied, or what follows it failed: the next alternative
    ! (there is one only if the assertion is the first token of this alternative)
    do tryNextAlt

  !-----------------------------------------------------------------------------
  ! 'G' - GROUP HANDLING (Opening or Closing Parenthesis)
  !-----------------------------------------------------------------------------
  ! Groups can have quantifiers: (pattern){n,m}
  ! quantifiers are stored on the CLOSING bracket token
  !-----------------------------------------------------------------------------
  of 71                                                                                 ! 'G'
    if self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '('
      !-------------------------------------------------------------------------
      ! OPENING BRACKET: (
      !-------------------------------------------------------------------------
?     self.stTmp.trace('[Vitregex.tryMatch] Opening bracket - GroupID: ' & self.patterns.groupID & |
?                        ' isAtomic: ' & self.patterns.isAtomic)
      thisGroupID = self.patterns.groupID
      flags = band(flags, bxor(tM_isAtomicGroup, 0FFh))                                 ! clear isAtomicGroup
      if self.patterns.isAtomic then flags = bor(flags, tM_isAtomicGroup).

      ! Use pre-calculated link index
      bracketPos  = self.patterns.linkIndex

      ! Get quantifiers from the CLOSING bracket
      get(self.patterns, bracketPos)
?     self.stTmp.trace('[Vitregex.tryMatch] Closing bracket quantifiers - Min: ' & self.patterns.quantMin & |
?                        ' Max: ' & self.patterns.quantMax & ' isAtomic: ' & self.patterns.isAtomic)
      qMin = self.patterns.quantMin
      qMax = self.patterns.quantMax
      flags = band(flags, bxor(bor(tM_qIsAtomic, tM_qIsLazy), 0FFh))                    ! clear qIsAtomic and qIsLazy
      if self.patterns.isAtomic then flags = bor(flags, tM_qIsAtomic).
      if self.patterns.isLazy   then flags = bor(flags, tM_qIsLazy).

      !-------------------------------------------------------------------------
      ! A POSSESSIVE COUNTED GROUP X{n,m}+ (n > 1) is (?>X{n,m}): the repetitions may backtrack into each other
      ! until the count is met, and only the finished match is kept. Strategy 2 below matches each repetition by
      ! itself, which is right for (?>X){n,m} but misses (?:a|ab){2}+c on abac. So the group is matched here as the
      ! greedy X{n,m}, up to its own closing bracket, the first way found is kept, and the rest of the pattern
      ! follows with no way back into the group. (With n = 0 or 1 the two give the same result.)
      !-------------------------------------------------------------------------
      if band(flags, tM_qIsAtomic) and ~band(flags, tM_isAtomicGroup) and qMin > 1
        if self.possessiveOpen = patternPos
          flags = band(flags, bxor(tM_qIsAtomic, 0FFh))                                 ! (called from below: match it as the greedy group)
        else
          oldStart = 0
          oldEnd   = 0
          if thisGroupID > 0 and thisGroupID < records(self.matchGroups)
            get(self.matchGroups, thisGroupID + 1)
            oldStart = self.matchGroups.startPos
            oldEnd   = self.matchGroups.endPos
          end
          matchCount = 0
          do capFind
          capBase = self.capTop
          do capSave                                                                    ! the captures inside and the \K start, as they are now
          scanPos = self.possessiveOpen                                                 ! (scanPos and nextPos are free here)
          self.possessiveOpen = patternPos
          nextPos = 0
          if self.tryMatch(pText, textPos, patternPos, bracketPos, depth+1, startMatchIdx)
            get(self.matchGroups, 1)                                                    ! where the group ended
            nextPos = self.matchGroups.endPos + 1
          end
          self.possessiveOpen = scanPos
          if nextPos and ~self.recursionExceeded
            if self.tryMatch(pText, nextPos, bracketPos+1, patternEnd, depth+1, startMatchIdx) then return true.
          end
          z = 0
          do capPut                                                                     ! nothing is left behind by the attempt that failed
          self.capTop = capBase
          do restoreCapture
          do tryNextAlt
        end
      end

      !-------------------------------------------------------------------------
      ! STRATEGY 1: Flow-Through Recursion (Simple and Optional Groups)
      !-------------------------------------------------------------------------
      ! Used for:
      !   qMin=1, qMax=1  - required group, no quantifier
      !   qMin=0, qMax=1  - optional group (?), greedy
      !
      ! not used for lazy optional (??), atomic, or multi-repetition groups.
      !
      ! Strategy 2 (iterative) pre-computes group endpoints in isolation,
      ! which prevents inner quantifiers (e.g. \s* inside (?:,\s*)?) from
      ! backtracking when the outer context demands it.  Strategy 1 passes
      ! patternEnd through the group so inner and outer backtracking are
      ! handled together in a single recursive call.
      !-------------------------------------------------------------------------
      if qMin <= 1 and qMax = 1 and ~band(flags, tM_atomicOrLazy)   ! ~qIsAtomic and ~isAtomicGroup and ~qIsLazy
        ! Push group state onto stack
        clear(self.groupStack)
        self.groupStack.groupID = thisGroupID
        self.groupStack.startTextPos = textPos
        self.groupStack.startPatternPos = patternPos
        add(self.groupStack)

        ! Jump into group content (skip opening bracket)
        flags = band(flags, bxor(tM_retVal, 0FFh))                  ! retVal = false
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 6 (strategy 1 - enter group content (flow-through))')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then flags = bor(flags, tM_retVal).

        ! Pop stack (cleanup) ONLY if closing bracket didn't already pop it
        get(self.groupStack, records(self.groupStack))
        if ~errorcode() and self.groupStack.groupID = thisGroupID and self.groupStack.startPatternPos = patternPos
            delete(self.groupStack)
        end

        if band(flags, tM_retVal) then return true.                 ! if retVal

        if qMin = 0
          ! Optional group: group matched but rest of pattern failed.
          ! Now try skipping the group entirely (zero repetitions). The group keeps what it
          ! held before: a repetition of a group around this one may have set it, and that
          ! repetition still stands - (?:(a)?b)+ on 'abb' gives group 1 'a', as in PCRE2.
          oldStart = 0
          oldEnd   = 0
          if thisGroupID > 0 and thisGroupID < records(self.matchGroups)
            get(self.matchGroups, thisGroupID + 1)
            oldStart = self.matchGroups.startPos
            oldEnd   = self.matchGroups.endPos
          end
?         self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 7 (strategy 1 optional group - try skipping group entirely)')
          do skipGroup
          do restoreCapture
          ! Both attempts failed - check outer alternation before giving up
          do tryNextAlt
        end

        ! For qMin=qMax=1: check alternation and return immediately.
        ! Do *NOT* fall through to Strategy 2 - its greedy phase redundantly
        ! retries the group content, causing O(2^N) calls with N nested groups.
        !
        ! TWO-STEP ALTERNATION SEARCH:
        !
        ! Step 1 - Pre-calculated sibling (no guard needed).
        !   The token immediately before patternPos was processed by linkPatterns
        !   Pass 3, which stored the next '|' at the SAME level in nextAltIndex.
        !   e.g. group 5 (..) at token 12 inside group 4 ((..)|(.)):
        !        token 11 nextAltIndex=16 (the '|' between (..) and (.))
        !        textPos may be 2 here while matchAttemptStart=1, so the old
        !        guard (textPos = matchAttemptStart) would incorrectly block this.
        !
        ! Step 2 - Linear-scan fallback (guarded).
        !   If no pre-calculated sibling, getNextAlt linear scan may escape the
        !   current group scope and find an outer '|'.  Only allow it when we
        !   are still at the original attempt start position.
        !   e.g. ^a(bc+|b[eh])g|.h$ : token before group is literal 'a' with
        !        nextAltIndex=0; linear scan finds the outer '|' at a higher level.
        do tryNextAlt

      elsif qMin > 1 and qMax = qMin and ~band(flags, tM_atomicOrLazy)                  ! ~qIsAtomic and ~isAtomicGroup and ~qIsLazy
        !-----------------------------------------------------------------------
        ! STRATEGY 3: Flow-Through Recursion for {n} (n>1)
        !-----------------------------------------------------------------------
        ! Used for an exact count {n}, n > 1 ({n,} and {n,m} are Strategy 4)
        !
        ! Strategy 2 matches each iteration in isolation, preventing inner
        ! alternations from backtracking across iteration boundaries.
        ! e.g. ((..)|(.)){2} on 'aa': Strategy 2 greedily picks (..) for
        ! iteration 1, consuming both chars, leaving nothing for iteration 2.
        ! e.g. X(.?){8,}Y on X1234567Y: Strategy 2 greedily consumes Y inside
        !      the group, leaving nothing for the literal Y continuation.
        ! Strategy 3 uses flow-through recursion (like Strategy 1) with a
        ! remainingIters counter in the groupStack so the closing bracket
        ! loops back for the required iterations, then tries the continuation.
        ! Every repetition costs recursion depth: if the depth limit is reached,
        ! the group is matched iteratively instead (Strategy 2), as Strategy 4 does.
        !-----------------------------------------------------------------------
        clear(self.groupStack)
        self.groupStack.groupID          = thisGroupID
        self.groupStack.startTextPos     = textPos
        self.groupStack.startPatternPos  = patternPos
        self.groupStack.remainingIters   = qMin
        add(self.groupStack)

        ! Jump into first iteration content
        flags = band(flags, bxor(tM_retVal, 0FFh))                                      ! retVal = false
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 11 (strategy 3 - enter first required iteration (flow-through))')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then flags = bor(flags, tM_retVal).

        ! Pop stack (cleanup) ONLY if closing bracket didn't already pop it
        get(self.groupStack, records(self.groupStack))
        if ~errorcode() and self.groupStack.groupID = thisGroupID and self.groupStack.startPatternPos = patternPos
            delete(self.groupStack)
        end

        if band(flags, tM_retVal) then return true.                                     ! if retVal
        if ~self.recursionExceeded
          ! The next alternative (there is one only if this group is the first token of its alternative)
          do tryNextAlt
        end
        ! The depth limit was reached: forget that, and match the group iteratively instead. When every repetition can
        ! match in one way only that gives the same answer; otherwise a match may be missed (see untrustedNo)
        self.recursionExceeded = false
        if self.matchSteps > self.maxMatchSteps
          ! (maxMatchSteps was passed: the search is stopping, and lastError says so)
        else
          if ~self.isOneWayRepeat(patternPos, bracketPos)
            self.limitFallbacks += 1                                                    ! (a negative lookaround checks this: see untrustedNo)
          end
          if self.flowStepsExceeded
            self.lastError.setValue('[VitRegex.tryMatch] maxFlowSteps passed at one place: from there repeated groups are matched one repetition at a time, and a match may have been missed')
          elsif self.isOneWayRepeat(patternPos, bracketPos)
            self.lastError._dataEnd = 0                                                 ! the same answer: the depth message goes
          else
            self.lastError.setValue('[VitRegex.tryMatch] maxRecursionDepth reached in a repeated group: it was matched one repetition at a time, so a match may have been missed or a later one found instead')
          end
        end
      end

      !-------------------------------------------------------------------------
      ! STRATEGY 2: Iterative Match for Quantified/Atomic Groups
      !-------------------------------------------------------------------------
      ! For groups with QUANTIFIERS (a+), (a*), (a{2,5}), etc.
      ! This implements greedy matching with backtracking
      !
      ! ALGORITHM:
      ! 1. GREEDY PHASE: Match the group as many times as possible
      ! 2. BACKTRACKING PHASE: Try each match count from max down to min
      ! 3. For each count, update group capture and try rest of pattern
      ! 4. If possessive, don't backtrack (stop after first try)
      !-------------------------------------------------------------------------
      matchCount = 0

      ! Remember this group's capture: when every attempt below fails it is put back, so that a
      ! repetition that was given up leaves nothing behind in the group
      oldStart = 0
      oldEnd   = 0
      if thisGroupID > 0 and thisGroupID < records(self.matchGroups)
        get(self.matchGroups, thisGroupID + 1)
        oldStart = self.matchGroups.startPos
        oldEnd   = self.matchGroups.endPos
      end

      !-------------------------------------------------------------------------
      ! STRATEGY 4: Flow-Through Recursion for a repeated group
      !-------------------------------------------------------------------------
      ! Used for (..)* (..)+ (..){0,n} (..){1,n} (..){n,} (..){n,m} and every lazy group, when neither the
      ! group nor its quantifier is atomic / possessive.
      !
      ! The iterative match below takes the FIRST way each repetition can match and never looks at
      ! that repetition again: (a|ab)*c could not match 'abc' (the first repetition takes 'a', the
      ! 'ab' way is never tried). Here the group is entered as Strategy 1 and 3 enter it: each
      ! repetition runs on into the closing bracket, and the closing bracket decides between another
      ! repetition and the rest of the pattern. When the rest fails, the failure travels back INTO
      ! the repetition, which then tries its other ways.
      !
      ! Every repetition costs recursion depth. If the depth limit is reached, the iterative match is
      ! used instead (as in version 1.18), so a long run of repetitions still matches.
      !
      ! Trying every way can also take very long: (a+)+$ on thirty a's and an x has a thousand million
      ! ways to fail. So the repetitions closed at one place of the text are counted (flowSteps), and
      ! past maxFlowSteps this strategy stands aside in the same way, for the rest of that search.
      !-------------------------------------------------------------------------
      ! (an exact {n} that reached the depth limit in Strategy 3 goes straight to the iterative match)
      if ~band(flags, bor(tM_qIsAtomic, tM_isAtomicGroup)) and ~self.recursionExceeded and self.flowSteps <= self.maxFlowSteps and |
         ~(qMin > 1 and qMax = qMin and ~band(flags, tM_atomicOrLazy))

        ! Lazy and allowed to be absent: the rest of the pattern is tried first, without the group
        if band(flags, tM_qIsLazy) and qMin = 0
          do skipGroup
          do restoreCapture
        end

        if ~self.recursionExceeded
          ! The first repetition
          clear(self.groupStack)
          self.groupStack.groupID         = thisGroupID
          self.groupStack.startTextPos    = textPos
          self.groupStack.startPatternPos = patternPos
          self.groupStack.iterDone        = 0
          self.groupStack.flowThrough     = true
          add(self.groupStack)

          if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.

          ! Pop the entry if the closing bracket did not
          get(self.groupStack, records(self.groupStack))
          if ~errorcode() and self.groupStack.flowThrough and self.groupStack.startPatternPos = patternPos
            delete(self.groupStack)
          end

          ! Greedy and allowed to be absent: last of all, the rest of the pattern without the group
          if ~band(flags, tM_qIsLazy) and qMin = 0 and ~self.recursionExceeded
            do skipGroup
          end
          do restoreCapture
        end

        if ~self.recursionExceeded
          ! Every way was tried
          do tryNextAlt
        end

        ! The depth limit was reached: forget that, and match the group iteratively instead. When every repetition can
        ! match in one way only that gives the same answer; otherwise a match may be missed (see untrustedNo)
        self.recursionExceeded = false
        if self.matchSteps > self.maxMatchSteps
          ! (maxMatchSteps was passed: the search is stopping, and lastError says so)
        else
          if ~self.isOneWayRepeat(patternPos, bracketPos)
            self.limitFallbacks += 1                                                    ! (a negative lookaround checks this: see untrustedNo)
          end
          if self.flowStepsExceeded
            self.lastError.setValue('[VitRegex.tryMatch] maxFlowSteps passed at one place: from there repeated groups are matched one repetition at a time, and a match may have been missed')
          elsif self.isOneWayRepeat(patternPos, bracketPos)
            self.lastError._dataEnd = 0                                                 ! the same answer: the depth message goes
          else
            self.lastError.setValue('[VitRegex.tryMatch] maxRecursionDepth reached in a repeated group: it was matched one repetition at a time, so a match may have been missed or a later one found instead')
          end
        end
      end

      !-------------------------------------------------------------------------
      ! PHASE 1: GREEDY CONSUMPTION
      !-------------------------------------------------------------------------
      ! Match the group as many times as possible (up to qMax)
      !-------------------------------------------------------------------------
      ! The captures of the capturing groups inside the group, and where a \K has put the start of the match,
      ! are saved before the first repetition and after each, so that a repetition given up, or an attempt
      ! that fails, gives back what it captured and leaves the start where it was
      do capFind
      capBase = self.capTop
      do greedyPhase

      !-------------------------------------------------------------------------
      ! PHASE 2: BACKTRACKING
      !-------------------------------------------------------------------------
      ! Try each match count from maximum down to minimum
      ! This implements greedy matching (prefer more matches)
      !-------------------------------------------------------------------------
      if band(flags, tM_qIsLazy)                                                        ! if qIsLazy
         loop z = qMin to matchCount                                                    ! Lazy: try fewest first, work up
           do capPut                                                                    ! the state as after z repetitions
           ! Determine text position for this match count
           if z = 0
             checkPos = textPos                                                         ! No matches - stay at start
           else
             checkPos = self.posArray.get(startMatchIdx + z)
           end

           !-----------------------------------------------------------------------
           ! UPDATE GROUP CAPTURE
           !-----------------------------------------------------------------------
           ! Record what this group captured with this match count
           ! Note: We must set the groupId explicitly to prevent corruption
           !-----------------------------------------------------------------------
           if thisGroupID > 0
            if thisGroupID < records(self.matchGroups)
              get(self.matchGroups, thisGroupID + 1)                                    ! Remember: Group N at position N+1
              if ~errorcode()
                if z > 0
                  ! Group matched - set start and end positions
                  if z = 1
                     self.matchGroups.startPos = textPos
                  else
                     self.matchGroups.startPos = self.posArray.get(startMatchIdx + z - 1)
                  end
                  self.matchGroups.endPos = self.posArray.get(startMatchIdx + z) - 1
                else
                  ! The group took no part in this repetition: it keeps what it captured before
                  self.matchGroups.startPos = oldStart
                  self.matchGroups.endPos = oldEnd
                end
                put(self.matchGroups)
              end
            end
          end

          ! Try to match rest of pattern after this group
?         self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 13 (strategy 2 lazy backtrack - try rest of pattern with z matches)')
          if self.tryMatch(pText, checkPos, bracketPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.

          ! Possessive QUANTIFIER - no backtracking allowed
          if band(flags, tM_qIsAtomic) then break.                                      ! if qIsAtomic
        end
      else
        ! not lazy (greedy)
?       self.stTmp.trace('not lazy (greedy) matchcount = ' & matchCount & ' qMin = ' & qmin)
        loop z = matchCount to qMin by -1                                               ! Greedy: try most first, work down
          do capPut                                                                     ! the state as after z repetitions
          if z = 0
            checkPos = textPos
          else
            checkPos = self.posArray.get(startMatchIdx + z)
          end
          if thisGroupID > 0
            if thisGroupID < records(self.matchGroups)
              get(self.matchGroups, thisGroupID + 1)
              if ~errorcode()
                if z > 0
                  if z = 1
                    self.matchGroups.startPos = textPos
                  else
                    self.matchGroups.startPos = self.posArray.get(startMatchIdx + z - 1)
                  end
                  self.matchGroups.endPos = self.posArray.get(startMatchIdx + z) - 1
                else
                  self.matchGroups.startPos = oldStart                                  ! took no part: keeps what it captured before
                  self.matchGroups.endPos = oldEnd
                end
                put(self.matchGroups)
              end
            end
          end
?         self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 14 (strategy 2 greedy backtrack - try rest of pattern with z matches)')
          if self.tryMatch(pText, checkPos, bracketPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
          if band(flags, tM_qIsAtomic) then break.                                      ! if qIsAtomic
        end
      end

      ! All attempts failed - try alternation
      ! Two situations warrant trying a sibling alternation:
      !
      ! 1. matchCount < qMin: group never met its minimum repetitions.
      !    e.g. ((z)+|a)* on 'zabcde' - inner (z)+ fails at textPos=2, must try '|a'.
      !    textPos != matchAttemptStart in these nested calls so the old guard
      !    (textPos = matchAttemptStart) blocked this case incorrectly.
      !
      ! 2. textPos = matchAttemptStart: group met minimum but the overall match from
      !    this starting position failed. Try the top-level sibling branch.
      !    e.g. (?>a+?)b|aaaaab on 'aaaaab' - atomic group matches 1 'a', 'b' fails,
      !    matchCount=1 >= qMin=1 but we still need to try '|aaaaab' at pos=1.
      z = 0
      do capPut                                                                         ! the groups inside and the \K start as they were before the group
      self.capTop = capBase
      do restoreCapture                                                                 ! nothing is left behind by the attempts that failed
      do tryNextAlt

    elsif self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = ')'
      !-------------------------------------------------------------------------
      ! CLOSING BRACKET: )
      !-------------------------------------------------------------------------
      ! This is reached when using Strategy 1 (flow-through recursion)
      ! We need to record the group capture and continue
      !-------------------------------------------------------------------------
?     self.stTmp.trace('[Vitregex.tryMatch] CLOSING BRACKET at pattern ' & patternPos & |
?                        ' textPos=' & textPos & ' stackRecords=' & records(self.groupStack))

      if records(self.groupStack) > 0
        get(self.groupStack, records(self.groupStack))
        thisGroupID = self.groupStack.groupID

        ! Store stack values for potential restore on backtrack
        z = self.groupStack.startTextPos
        foundStackEntry = self.groupStack.startPatternPos

        if self.groupStack.flowThrough
          !---------------------------------------------------------------------
          ! STRATEGY 4: one more repetition of a repeated group is complete
          !---------------------------------------------------------------------
          ! z = where this repetition began, foundStackEntry = the opening bracket.
          ! Greedy: another repetition is tried first, then the rest of the pattern.
          ! Lazy:   the rest of the pattern first, then another repetition.
          ! If both fail, everything is put back as it was and the answer is "no": the repetition
          ! that led here then tries another way of matching.
          !---------------------------------------------------------------------
          if self.recursionExceeded then return false.                                  ! on the way back from the depth limit (nothing was changed here yet)
          self.flowSteps += 1
          if self.flowSteps > self.maxFlowSteps                                         ! too many ways tried at this place: stand aside,
            self.recursionExceeded = true                                               ! exactly as when the depth limit is reached
            self.flowStepsExceeded = true
            return false
          end

          checkPos = self.groupStack.iterDone + 1                                       ! repetitions complete, this one included
          get(self.patterns, patternPos)                                                ! the quantifier is on this closing bracket
          qMin = self.patterns.quantMin
          qMax = self.patterns.quantMax
          scanPos = choose(~self.patterns.isLazy, 1, 2)                                 ! tried first: 1 = another repetition, 2 = the rest of the pattern

          oldStart = 0
          oldEnd   = 0
          if thisGroupID > 0 and thisGroupID < records(self.matchGroups)
            get(self.matchGroups, thisGroupID + 1)
            oldStart = self.matchGroups.startPos                                        ! saved for the way back
            oldEnd   = self.matchGroups.endPos
            self.matchGroups.startPos = z                                               ! the group holds its latest repetition
            self.matchGroups.endPos   = textPos - 1
            self.matchGroups.groupId  = thisGroupID
            put(self.matchGroups)
          end

          delete(self.groupStack)                                                       ! pop: this repetition is closed

          loop x = 1 to 2
            if scanPos = 1
              ! Another repetition - unless the maximum is reached, or this repetition matched nothing
              ! and the minimum is met (more repetitions of nothing would change nothing)
              if (qMax = -1 or checkPos < qMax) and ~(textPos = z and checkPos >= qMin)
                clear(self.groupStack)
                self.groupStack.groupID         = thisGroupID
                self.groupStack.startTextPos    = textPos
                self.groupStack.startPatternPos = foundStackEntry
                self.groupStack.iterDone        = checkPos
                self.groupStack.flowThrough     = true
                add(self.groupStack)

                if self.tryMatch(pText, textPos, foundStackEntry+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.

                get(self.groupStack, records(self.groupStack))
                if ~errorcode() and self.groupStack.flowThrough and self.groupStack.startPatternPos = foundStackEntry and self.groupStack.iterDone = checkPos
                  delete(self.groupStack)
                end
              end
            elsif checkPos >= qMin
              ! The rest of the pattern
              if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
            end
            if self.recursionExceeded then break.
            scanPos = 3 - scanPos
          end

          ! Both failed: put the capture and the stack entry back as they were
          do restoreCapture
          clear(self.groupStack)
          self.groupStack.groupID         = thisGroupID
          self.groupStack.startTextPos    = z
          self.groupStack.startPatternPos = foundStackEntry
          self.groupStack.iterDone        = checkPos - 1
          self.groupStack.flowThrough     = true
          add(self.groupStack)
          return false
        end

        !-----------------------------------------------------------------------
        ! SAVE AND UPDATE GROUP CAPTURE
        !-----------------------------------------------------------------------
        if thisGroupID > 0
           if thisGroupID < records(self.matchGroups)
             get(self.matchGroups, thisGroupID + 1)
             ! Save old values for backtracking
             oldStart = self.matchGroups.startPos
             oldEnd   = self.matchGroups.endPos

             ! Record new capture
             self.matchGroups.startPos = z
             self.matchGroups.endPos   = textPos - 1
             self.matchGroups.groupId = thisGroupID
             put(self.matchGroups)
           end
        end

        ! Pop the stack (group successfully matched)
        delete(self.groupStack)
        refLen = self.groupStack.remainingIters                                         ! (refLen is not used by a closing bracket: it keeps this entry's count to put back below)

        !-----------------------------------------------------------------------
        ! Strategy 3: Exact repetition {n} - loop back for next iteration
        !-----------------------------------------------------------------------
        ! If remainingIters > 1, this was not the last iteration.  Push a new
        ! stack entry with remainingIters decremented and recurse into the
        ! group content again (foundStackEntry = opening bracket patternPos).
        ! On failure the backtrack below restores state and returns false,
        ! which causes the caller (previous closing bracket or opening bracket)
        ! to try an inner alternation - exactly as Strategy 1 does for {1}.
        !-----------------------------------------------------------------------
        if self.groupStack.remainingIters > 1
          ! checkPos = itersLeft (reuse local; z already holds startTextPos from above)
          checkPos = self.groupStack.remainingIters
          clear(self.groupStack)
          self.groupStack.groupID         = thisGroupID
          self.groupStack.startTextPos    = textPos
          self.groupStack.startPatternPos = foundStackEntry
          self.groupStack.remainingIters  = checkPos - 1
          add(self.groupStack)

          flags = band(flags, bxor(tM_retVal, 0FFh))                                    ! retVal = false
?         self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 16 (strategy 3 closing bracket - recurse for next required iteration)')
          if self.tryMatch(pText, textPos, foundStackEntry+1, patternEnd, depth+1, startMatchIdx + matchCount) then flags = bor(flags, tM_retVal).

          ! Pop stack after the iteration attempt
          get(self.groupStack, records(self.groupStack))
          if ~errorcode() and self.groupStack.groupID = thisGroupID and self.groupStack.startPatternPos = foundStackEntry
            delete(self.groupStack)
          end

          if band(flags, tM_retVal) then return true.                                   ! if retVal

          ! Next iteration failed - restore capture and return false so the
          ! caller (previous closing bracket) can try inner alternation.
          if thisGroupID > 0
            if thisGroupID < records(self.matchGroups)
              get(self.matchGroups, thisGroupID + 1)
              if ~errorcode()
                self.matchGroups.startPos = oldStart
                self.matchGroups.endPos   = oldEnd
                put(self.matchGroups)
              end
            end
          end
          ! Restore stack entry (z = startTextPos, foundStackEntry = openBracket pos)
          clear(self.groupStack)
          self.groupStack.groupID         = thisGroupID
          self.groupStack.startTextPos    = z
          self.groupStack.startPatternPos = foundStackEntry
          self.groupStack.remainingIters  = checkPos                                    ! original remaining count
          add(self.groupStack)
          return false
        end

        ! Last required iteration complete. Reload self.patterns at the closing bracket - recursive calls
        ! have changed it.
        get(self.patterns, patternPos)

        ! Exact repetition {n}: try continuation directly
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 19 (strategy 3 exact {{n} - try continuation after all required iterations)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount)
          return true                                                                   ! Success!
        end

        !-----------------------------------------------------------------------
        ! BACKTRACKING: Restore state after failure
        !-----------------------------------------------------------------------
        ! Restore stack entry - from a clean buffer: the continuation tried above has used the shared buffer
        clear(self.groupStack)
        self.groupStack.groupID = thisGroupID
        self.groupStack.startTextPos = z
        self.groupStack.startPatternPos = foundStackEntry
        self.groupStack.remainingIters = refLen
        add(self.groupStack)

        ! Restore match group entry
        if thisGroupID > 0
          if thisGroupID < records(self.matchGroups)
            get(self.matchGroups, thisGroupID + 1)
            self.matchGroups.startPos = oldStart
            self.matchGroups.endPos   = oldEnd
            put(self.matchGroups)
          end
        end

        return false                                                                    ! Failed
      end

      ! Stack mismatch or empty - just continue
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 20 (closing bracket stack mismatch/empty - continue past bracket)')
      return self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount)
    end

  !-----------------------------------------------------------------------------
  ! 'R' - BACKREFERENCES (\1 through \9)
  !-----------------------------------------------------------------------------
  ! Matches the same text that was captured by a previous group
  ! Example: (abc)\1 matches "abcabc"
  !
  ! QUEUE INDEXING:
  !    \1 references Group 1, which is at matchGroups[2]
  !    \2 references Group 2, which is at matchGroups[3]
  !    etc.
  !-----------------------------------------------------------------------------
  of 82                                                                                 ! 'R'
?   self.stTmp.trace('[VitRegex.tryMatch] 2. Handle Backreferences \1 ... \9 or \10 or \11 etc')

    ! Convert group number to queue index
    ! Group N is stored at matchGroups[N+1]
    refIdx = self.patterns.value.getValue() + 1

    if refIdx <= records(self.matchGroups)
      get(self.matchGroups, refIdx)

      ! Check if the referenced group actually matched. A capture is checked against the whole text, not len:
      ! inside a lookbehind len stops where the lookbehind stands, and a lookahead before it may have captured
      ! text past that place, as in a(?=(b))(?<=\1)b.
      if errorcode() or self.matchGroups.startPos < 1                                   |
                     or self.matchGroups.endPos > size(pText)                           |
                     or self.matchGroups.endPos < self.matchGroups.startPos
        refLen = 0                                                                      ! Group didn't match - backreference matches empty string
      else
        reflen = self.matchGroups.endPos - self.matchGroups.startPos + 1
      end

      if refLen = 0
        ! Empty backreference - just continue
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 21 (backreference matched empty string - continue)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      else
        ! Compare current text with the captured group text
?       self.stTmp.trace('[VitRegex.tryMatch] backrefs: matchtext size = ' & size(self.matchedText) & |
?         ' startPos = ' & self.matchGroups.startPos & ' endPos = ' & self.matchGroups.endPos & |
?         ' value = ' & sub(self.matchedText,self.matchGroups.startPos, refLen))
?       self.stTmp.trace('[VitRegex.tryMatch] backrefs: text size = ' & len & ' textPos = ' & textPos & ' startPos = ' & self.matchGroups.startPos)
        ! Must match exactly what the group captured
        if textPos + refLen - 1 <= len
          flags = band(flags, bxor(tM_matched, 0FFh))                                   ! matched = false

          if self.patterns.noCase
            ! Case-insensitive memory compare
            if vrFoldCmp(address(pText) + textPos - 1,                                  |
                         address(self.matchedText) + self.matchGroups.startPos - 1,     |
                         refLen) = 0
              flags = bor(flags, tM_matched)                                            ! matched = true
            end
          else
            ! Case-sensitive memory compare
            if vrMemCmp(address(pText) + textPos - 1,                                   |
                        address(self.matchedText) + self.matchGroups.startPos - 1,      |
                        refLen) = 0
              flags = bor(flags, tM_matched)                                            ! matched = true
            end
          end
          ! If matched, try to continue with rest of pattern
          if band(flags, tM_matched)                                                    ! if matched
?           self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 22 (backreference matched text - continue after matched ref)')
            if self.tryMatch(pText, textPos+refLen, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
          end
        end
      end
    end

    ! Backreference failed - try alternation
    do tryNextAlt

  !-----------------------------------------------------------------------------
  ! 'O' - ALTERNATION (|)
  !-----------------------------------------------------------------------------
  ! Matches left side OR right side
  ! Example: cat|dog matches either "cat" or "dog"
  !
  ! When we encounter |, we've already tried the left side (and it failed)
  ! So we skip to the end of this alternation level and continue
  ! Note: Use pre-calculated linkIndex to jump to end
  !-----------------------------------------------------------------------------
  of 79                                                                                 ! 'O'
    ! Use pre-calculated link to end of alternation level
    bracketPos = self.patterns.linkIndex
?   self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 24 (alternation | - jump to end of level and continue)')
    if self.tryMatch(pText, textPos, bracketPos, patternEnd, depth+1, startMatchIdx + matchCount) then return true.

    ! An EMPTY alternative - this | comes straight after an opening bracket, a lookaround opener or another | -
    ! has no token of its own to go on to the next alternative when the rest of the pattern fails: go on here
    if patternPos > 1
      get(self.patterns, patternPos - 1)
      if self.patterns.tokenType <> 'O' and self.patterns.tokenType <> 'Q' and          |
         ~(self.patterns.tokenType = 'G' and self.patterns.value._DataEnd = 1 and self.patterns.value.valuePtr[1] = '(')
        return false
      end
    end
?   self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 24b (empty alternative failed - try the next alternative)')
    return self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount)
  end

  !-----------------------------------------------------------------------------
  ! COMPLEX QUANTIFIERS (Greedy, Lazy, Possessive)
  !-----------------------------------------------------------------------------
  ! If this token has non-standard QUANTIFIERS, handle them specially
  !
  ! GREEDY QUANTIFIERS (default):
  !    * = 0 or more (match as many as possible, backtrack if needed)
  !    + = 1 or more
  !    ? = 0 or 1
  !    {n,m} = between n and m
  !
  ! LAZY QUANTIFIERS:
  !    *? = match as few as possible
  !    +? = match as few as possible
  !    ?? = prefer 0 over 1
  !    {n,m}? = prefer n over m
  !
  ! POSSESSIVE QUANTIFIERS (no backtracking):
  !    *+ = match as many as possible, don't give back
  !    ++ = match as many as possible, don't give back
  !    ?+ = match if possible, don't give back
  !    {n,m}+ = match as many as possible, don't give back
  !-----------------------------------------------------------------------------
  if self.patterns.quantMin <> 1 or self.patterns.quantMax <> 1 or self.patterns.isLazy or self.patterns.isAtomic
    qMin = self.patterns.quantMin
    qMax = self.patterns.quantMax
    flags = band(flags, bxor(bor(tM_qIsAtomic, tM_qIsLazy), 0FFh))                      ! clear qIsAtomic and qIsLazy
    if self.patterns.isAtomic then flags = bor(flags, tM_qIsAtomic).
    if self.patterns.isLazy   then flags = bor(flags, tM_qIsLazy).

    ! A backreference to an empty capture, or to a group that took no part, matches empty any number of times
    ! (also at the end of the text, where the loops below stop before they look at it)
    if b = 82
      refIdx = self.patterns.value.getValue() + 1
      if refIdx > records(self.matchGroups) then do tryNextAlt.                         ! no such group: never matches, even with ? or *
      if refIdx <= records(self.matchGroups)
        get(self.matchGroups, refIdx)
        if errorcode() or self.matchGroups.startPos < 1 or self.matchGroups.endPos < self.matchGroups.startPos
?         self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 24c (quantified backreference to an empty capture - continue)')
          if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
          do tryNextAlt
        end
      end
    end

    !---------------------------------------------------------------------------
    ! Pre-compute the continuation boundary and nextAlt.
    ! If the next | at this level has linkIndex > patternEnd it is a top-level
    ! alternation boundary - the continuation must not cross it into the right
    ! branch.  e.g. .*a|b: backtracking .* must not try |b as continuation.
    ! If linkIndex <= patternEnd the | is intra-group (e.g. (a+|b)c) and must
    ! *not* be restricted - crossing it leads to ) which closes the group correctly.
    !---------------------------------------------------------------------------
    ! (The continuation is no longer cut short at the | : a token inside an alternative cannot go on
    !  to the next alternative by itself any more - see getNextAlt - so nothing has to be hidden from it.)

    !---------------------------------------------------------------------------
    ! LAZY MATCHING: Match as few as possible
    !---------------------------------------------------------------------------
    if band(flags, tM_qIsLazy)                                                          ! if qIsLazy
      matchCount = 0
      scanPos = textPos                                                                 ! Separate scanning position (like greedy does)

?     self.stTmp.trace('[VitRegex.LAZY] Starting lazy loop: textPos=' & textPos & ' qMin=' & qMin & ' qMax=' & qMax)

      loop
        ! Try to match rest of pattern with current match count
        if matchCount >= qMin
          ! Calculate where the rest pattern should start (like greedy does)
          case val(c)
          of 76                                                                         ! 'L'
            z = self.patterns.value._dataEnd
            if z < 1 then z = 1.
            checkPos = textPos + (matchCount * z)
          of 82                                                                         ! 'R'
            ! Backreference case
            refIdx = self.patterns.value.getValue() + 1
            get(self.matchGroups, refIdx)
            if errorcode() or self.matchGroups.startPos < 1
              refLen = 0
            else
              refLen = self.matchGroups.endPos - self.matchGroups.startPos + 1
            end
            if refLen < 0 then refLen = 0.
            checkPos = textPos + (matchCount * refLen)
          of 85                                                                         ! 'U'
            ! \R is variable length (1 or 2 chars).
            ! scanPos has been advanced by the actual byte size of every consumed
            ! \R match (step 2 does scanPos += z each time), so it already equals
            ! textPos + sum(sizes of first matchCount matches).  No re-walk needed.
            checkPos = scanPos
          else
            checkPos = textPos + matchCount
          end

?         self.stTmp.trace('[VitRegex.LAZY] matchCount=' & matchCount & ' checkPos=' & checkPos & ' trying rest')
?         self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 25 (lazy quantifier - try rest of pattern with current match count)')
          if self.tryMatch(pText, checkPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount)
?           self.stTmp.trace('[VitRegex.LAZY] SUCCESS!')
            return true                                                                 ! Success with minimal matches
          end
?         self.stTmp.trace('[VitRegex.LAZY] rest did not match so trying more')
          get(self.patterns, patternPos)                                                ! restore queue buffer
        end

        ! Can't match rest - try matching one more of this token
?       self.stTmp.trace('[VitRegex.LAZY] Before break check: qMax=' & qMax & ' matchCount=' & matchCount & ' scanPos=' & scanPos & ' len=' & len)
        if (qMax <> -1 and matchCount >= qMax) or scanPos > len then break.
?       self.stTmp.trace('[VitRegex.LAZY] Passed break check, trying to match one more char')

        ! Inline CheckChar (optimisations for common cases)
        cChar = pText[scanPos]                                                          ! this has bChar over it

        !note:  decided to inline most common cases to save call to checkChar
        case b                                                                          ! val(c)      note: not bchar/val(cChar) !!
        of 76                                                                           ! 'L' !literal
          ! Optimised string Check
          if self.patterns.value._dataEnd = 1                                           ! single char
            if self.patterns.noCase                                                     !  Text is lowered by the case table, Pattern is ALREADY lower from Compile
              if val(foldLower[bChar + 1]) <> val(self.patterns.value.valuePtr[1]) then break.
            else
              if cChar <> self.patterns.value.valuePtr[1]
?               self.stTmp.trace('[VitRegex.LAZY] Char mismatch: cChar=' & cChar & ' pattern=' & self.patterns.value.valuePtr[1])
                break
              end
            end
          else
            ! multichar literal
            z = scanPos + self.patterns.value._dataEnd - 1                              ! endPos
            if z > len then break.
            if self.patterns.noCase
              if vrFoldCmp(address(self.patterns.value.valuePtr), address(pText)+scanPos-1,self.patterns.value._dataEnd)
               ! note memicmp returns 0 for match so non-zero means buffers differ
                break
              end
            elsif vrMemCmp(address(self.patterns.value.valuePtr), address(pText)+scanPos-1,self.patterns.value._dataEnd)
              ! note memcmp returns 0 for match so non-zero means buffers differ
              break
            end
          end
          scanPos += self.patterns.value._dataEnd
          matchCount += 1
?         self.stTmp.trace('[VitRegex.LAZY] Matched char, new: scanPos=' & scanPos & ' matchCount=' & matchCount)

        of 65                                                                           ! 'A' - ANY CHARACTER (.)
          if ~self.patterns.tokenDotAll                                                 ! not dotAll so matches everything except newLines (dotAll matches everything)
            case bChar
            of 13 orof 10
              break
            end
          end
          scanPos += 1
          matchCount += 1

        of 85                                                                           ! 'U' - \R (Generic line break)
          z = self.checkLineBreak(pText, scanPos, len)
          if z > 0
            scanPos += z
            matchCount += 1
?           self.stTmp.trace('[VitRegex.LAZY] Matched linebreak (' & z & ' chars), new: scanPos=' & scanPos & ' matchCount=' & matchCount)
          else
            break
          end

        of 68                                                                           ! 'D' \d = [0-9] digits
          case bChar
          of 48 to 57
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 87                                                                           ! 'W' \w = [a-zA-Z0-9_]
          case bChar
          of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 83                                                                           ! 'S' \s = space, tab, CR, LF
          case bChar
          of 32 orof 9 orof 13 orof 10
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 72                                                                           ! 'H' \h  Horizontal Whitespace ie. space, tab, or non-breaking space
          case bChar
          of 32 orof 9 orof 160
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 73                                                                           ! 'I' \v = LF, VT, FF, CR
          case bChar
          of 10 to 13
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 88                                                                           ! 'X' \D = not digit
          case bChar
          of 48 to 57
            break
          else
            scanPos += 1
            matchCount += 1
          end

        of 89                                                                           ! 'Y' \W = not word char
          case bChar
          of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95
            break
          else
            scanPos += 1
            matchCount += 1
          end

        of 90                                                                           ! 'Z' \S = not whitespace
          case bChar
          of 32 orof 9 orof 13 orof 10                                                  ! space,tab,CR,LF
            break
          else
            scanPos += 1
            matchCount += 1
          end

        of 67                                                                           ! 'C' - CHARACTER CLASS ([...]) using bitmap lookup constructed at regex compile time
          z = bChar
          if band(val(self.patterns.bitMap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 82                                                                           ! 'R' - Backreference (LAZY version)
          refIdx = self.patterns.value.getValue() + 1
          if refIdx > records(self.matchGroups)
            break
          end

          get(self.matchGroups, refIdx)

          if errorcode() or self.matchGroups.startPos < 1
            refLen = 0
          else
            refLen = self.matchGroups.endPos - self.matchGroups.startPos + 1
          end

          if refLen < 1
            ! An empty capture matches empty every time: count the least number needed and stop
            if matchCount < qMin then matchCount = qMin ; cycle.
            break
          end

          if scanPos + refLen - 1 > len then break.

          if self.patterns.noCase
            if vrFoldCmp(address(self.matchedText)+self.matchGroups.startPos-1, address(pText)+scanPos-1,refLen)
             ! note memicmp returns 0 for match so non-zero means buffers differ
              break
            end
          elsif vrMemCmp(address(self.matchedText)+self.matchGroups.startPos-1, address(pText)+scanPos-1,refLen)
            ! note memcmp returns 0 for match so non-zero means buffers differ
            break
          end

          scanPos += refLen
          matchCount += 1

        else                                                                            ! Fall back to using checkChar
          if self.checkChar(pText[scanPos], c, self.patterns.value, self.patterns.noCase, self.patterns.tokenDotAll)
            scanPos += 1
            matchCount += 1
?           self.stTmp.trace('[VitRegex.LAZY] CheckChar matched, new: scanPos=' & scanPos & ' matchCount=' & matchCount)
          else
?           self.stTmp.trace('[VitRegex.LAZY] CheckChar failed, breaking')
            break
          end
        end                                                                             ! end case

?       self.stTmp.trace('[VitRegex.LAZY] Bottom of loop, looping back...')
      end                                                                               ! end loop

?     self.stTmp.trace('[VitRegex.LAZY] Exited loop with matchCount=' & matchCount)

    !---------------------------------------------------------------------------
    ! GREEDY MATCHING: Match as many as possible, then backtrack
    !---------------------------------------------------------------------------
    else
      matchCount = 0
      scanPos = textPos                                                                 ! NB. textPos is the starting anchor point for the current attempt,
                                                                                        !     while scanPos is a moving cursor used here during "Greedy" matching loops.
                                                                                        !     If a greedy match fails later in the pattern and we need to backtrack, we
                                                                                        !     must know exactly where we started, so it is important that textPos
                                                                                        !     remains constant during the loop.

      ! Consume as many matches as possible
      loop
        if qMax <> -1 and matchCount >= qMax then break.
        if scanPos > len then break.

        ! OPTIMISATION: Inline CheckChar (greedy version)
        cChar = pText[scanPos]                                                          ! bChar overlay

        case b                                                                          ! tokenType, not character value
        of 76                                                                           ! 'L' - Literal
          if self.patterns.value._dataEnd = 1
            if self.patterns.noCase
              if val(foldLower[bChar + 1]) <> val(self.patterns.value.valuePtr[1]) then break.
            else
              if cChar <> self.patterns.value.valuePtr[1] then break.
            end
          else
            ! multichar literal
            z = scanPos + self.patterns.value._dataEnd - 1                              ! endPos
            if z > len then break.
            if self.patterns.noCase
              if vrFoldCmp(address(self.patterns.value.valuePtr), address(pText)+scanPos-1,self.patterns.value._dataEnd)
               ! note memicmp returns 0 for match so non-zero means buffers differ
                break
              end
            elsif vrMemCmp(address(self.patterns.value.valuePtr), address(pText)+scanPos-1,self.patterns.value._dataEnd)
              ! note memcmp returns 0 for match so non-zero means buffers differ
              break
            end
          end
          scanPos += self.patterns.value._dataEnd
          matchCount += 1

        of 65                                                                           ! 'A' - Any character
          if ~self.patterns.tokenDotAll
            case bChar
            of 13 orof 10
              break
            end
          end
          scanPos += 1
          matchCount += 1

        of 68                                                                           ! 'D' - \d
          case bChar
          of 48 to 57
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 85                                                                           ! 'U' - \R (Generic line break)
          z = self.checkLineBreak(pText, scanPos, len)
          if z > 0
            scanPos += z
            matchCount += 1
            self.posArray.set(startMatchIdx + matchCount, scanPos)                      ! store cumulative position after this match
          else
            break
          end

        of 87                                                                           ! 'W' - \w
          case bChar
          of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 83                                                                           ! 'S' - \s
          case bChar
          of 32 orof 9 orof 13 orof 10
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 72                                                                           ! 'H' - \h
          case bChar
          of 32 orof 9 orof 160
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 73                                                                           ! 'I' - \v
          case bChar
          of 10 to 13
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 88                                                                           ! 'X' - \D (non-digit)
          case bChar
          of 48 to 57
            break
          else
            scanPos += 1
            matchCount += 1
          end

        of 89                                                                           ! 'Y' - \W (non-word)
          case bChar
          of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95
            break
          else
            scanPos += 1
            matchCount += 1
          end

        of 90                                                                           ! 'Z' - \S (non-whitespace)
          case bChar
          of 32 orof 9 orof 13 orof 10
            break
          else
            scanPos += 1
            matchCount += 1
          end

        of 67                                                                           ! 'C' - Character class
          z = bChar
          if band(val(self.patterns.bitmap[bshift(z, -3) + 1]), bshift(1, band(z, 7)))
            scanPos += 1
            matchCount += 1
          else
            break
          end

        of 82                                                                           ! 'R' - Backreference
          refIdx = self.patterns.value.getValue() + 1
          if refIdx > records(self.matchGroups)
            break                                                                       ! Invalid reference
          end

          get(self.matchGroups, refIdx)

          ! Calculate captured group length
          if errorcode() or self.matchGroups.startPos < 1
            refLen = 0
          else
            refLen = self.matchGroups.endPos - self.matchGroups.startPos + 1
          end

          ! Handle empty backreference
          if refLen < 1
            ! An empty capture matches empty every time: count it once (or the least number needed), then stop -
            ! otherwise we would loop for ever without advancing position
            matchCount = choose(qMin > 1, qMin, 1)
            break
          end

          ! Check if enough text remains
          if scanPos + refLen - 1 > len then break.

          ! Compare captured text with current position using memcmp
          if self.patterns.noCase
            if vrFoldCmp(address(self.matchedText) + self.matchGroups.startPos - 1,     |
                         address(pText) + scanPos - 1,                                  |
                         refLen)
              ! note memicmp returns 0 for match so non-zero means buffers differ
              break
            end
          else
            if vrMemCmp(address(self.matchedText) + self.matchGroups.startPos - 1,      |
                        address(pText) + scanPos - 1,                                   |
                        refLen)
              ! note memcmp returns 0 for match so non-zero means buffers differ
              break
            end
          end

          scanPos += refLen
          matchCount += 1

        else                                                                            ! Fallback for other token types
          if self.checkChar(pText[scanPos], c, self.patterns.value, self.patterns.noCase, self.patterns.tokenDotAll)
            scanPos += 1
            matchCount += 1
          else
            break
          end
        end
      end

?     self.stTmp.trace('[VitRegex.tryMatch] backtracking with matchCount = ' & matchCount)
      ! Try each match count from max down to min (backtracking)
      loop while matchCount >= qMin
        get(self.patterns, patternPos)                                                  !  restore after previous tryMatch

        ! Calculate correct check position based on Token Type and Count
        case val(c)
        of 76                                                                           ! 'L'
          z = self.patterns.value._dataEnd
          if z < 1 then z = 1.
          checkPos = textPos + (matchCount * z)
        of 82                                                                           ! 'R'
          ! note: Backreferences consume refLen characters per match, not 1 character!
          refIdx = self.patterns.value.getValue() + 1
          get(self.matchGroups, refIdx)
          if errorcode() or self.matchGroups.startPos < 1
            refLen = 0
          else
            refLen = self.matchGroups.endPos - self.matchGroups.startPos + 1
          end
          if refLen < 0 then refLen = 0.
          checkPos = textPos + (matchCount * refLen)
        of 85                                                                           ! 'U'
          ! \R is variable length (1 or 2 chars)
          ! Use stored positions from greedy phase - O(1) lookup instead of O(n) re-walk
          if matchCount = 0
            checkPos = textPos
          else
            checkPos = self.posArray.get(startMatchIdx + matchCount)
          end
        else
          checkPos = textPos + matchCount
        end

        ! Recursive Call
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 26 (greedy quantifier backtrack - try rest of pattern with current match count)')
        if self.tryMatch(pText, checkPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.

        if band(flags, tM_qIsAtomic) then break.                                        ! if qIsAtomic
        matchCount -= 1
      end
    end

    ! Quantified match failed - try alternation
    if matchCount < 0 then matchCount = 0.                                              ! the back-off loop above ends at qMin - 1, which is -1 for * and ?
    do tryNextAlt
  end

  !-----------------------------------------------------------------------------
  ! SIMPLE MATCHES & ANCHORS
  !-----------------------------------------------------------------------------
  ! Handle tokens that match exactly once (quantMin=1, quantMax=1)
  !-----------------------------------------------------------------------------
  case b                                                                                ! val(c)
  !-----------------------------------------------------------------------------
  ! 'N' - START OF LINE ANCHOR (^)
  !-----------------------------------------------------------------------------
  of 78                                                                                 ! 'N' (Start of string/line ^)
    if self.patterns.tokenMultiLine
      do realTextLen                                                                    ! (inside a lookbehind len stops where the lookbehind stands)
      ! In multiline mode, ^ matches after any line end, but not between <13> and <10>, and not after a line end
      ! that ends the text (as in PCRE and Perl)
      if textPos = 1                                               or                   |
         (textPos > 1 and textPos <= len                           and                  |
          (pText[textPos-1] = '<13>' or pText[textPos-1] = '<10>') and                  |
           (pText[textPos-1] <> '<13>' or pText[textPos] <> '<10>'))
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 28 (^ multiline - position after newline, continue)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    else
      ! Normal mode: ^ only matches at string start
      if textPos = 1
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 29 (^ normal mode - position 1, continue)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    end

  !-----------------------------------------------------------------------------
  ! 'E' - END OF LINE ANCHOR ($)
  !-----------------------------------------------------------------------------
  of 69                                                                                 ! 'E' (End of string/line $)
    do realTextLen                                                                      ! (inside a lookbehind len stops where the lookbehind stands)
    if self.patterns.tokenMultiLine
      ! $ matches before any newline, but not between <13> and <10>
      if textPos > len                                         or                       |
         ((pText[textPos] = '<13>' or pText[textPos] = '<10>') and                      |
          (textPos = 1 or pText[textPos-1] <> '<13>' or pText[textPos] <> '<10>'))
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 30 ($ multiline - position before newline, continue)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    else
      ! Normal mode: $ matches at the end of the text, and also just before a line end that ends
      ! the text (LF, CR or CRLF) - the same places as \Z
      ! (the test is in a method of its own: every local of tryMatch costs stack at every level of recursion)
      if self.isEndOrFinalBreak(pText, textPos, len)
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 31 ($ normal mode - position past string end, continue)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    end

  !-----------------------------------------------------------------------------
  ! 'B' - WORD BOUNDARY (\b)
  !-----------------------------------------------------------------------------
  ! Matches the position between a word character and a non-word character
  !-----------------------------------------------------------------------------
  of 66                                                                                 ! 'B'
    do realTextLen                                                                      ! (inside a lookbehind len stops where the lookbehind stands)
    if textPos = 1
      ! At string start - boundary if first char is word char
      if len >= 1 and self.isWordChar(pText[1])
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 32 (\b at string start - first char is word char)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    elsif textPos > len
      ! At string end - boundary if last char is word char
      ! len is guaranteed >= 1 here because textPos > len and textPos > 1
      if self.isWordChar(pText[len])
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 33 (\b at string end - last char is word char)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    else
      ! In middle - boundary if word char status changes
      if self.isWordChar(pText[textPos]) <> self.isWordChar(pText[textPos-1])
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 34 (\b in middle - word char status changes)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    end

  !-----------------------------------------------------------------------------
  ! 'V' - NON-WORD BOUNDARY (\B)
  !-----------------------------------------------------------------------------
  ! Matches positions where word boundary does not exist
  !-----------------------------------------------------------------------------
  of 86                                                                                 ! 'V'
    do realTextLen                                                                      ! (inside a lookbehind len stops where the lookbehind stands)
    if textPos = 1
      if len < 1
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 35 (\B at string start - empty string)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      elsif not self.isWordChar(pText[1])
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 36 (\B at string start - first char is non-word)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    elsif textPos > len
      if not self.isWordChar(pText[len])
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 37 (\B at string end - last char is non-word)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    else
      if self.isWordChar(pText[textPos]) = self.isWordChar(pText[textPos-1])
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 38 (\B in middle - word char status same both sides)')
        if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    end

  !-----------------------------------------------------------------------------
  ! 'K' - RESET MATCH START (\K)
  !-----------------------------------------------------------------------------
  ! Zero-width. Records current position as the new reported match start.
  ! Text matched before \K is used for matching but excluded from the result.
  ! Example: 'foo\Kbar' on 'foobar' returns 'bar' starting at position 4
  !
  ! IMPORTANT: We save and restore kAnchorPos on failure so that if this
  ! branch backtracks, a sibling branch that succeeds WITHOUT \K does not
  ! inherit a stale anchor position from the failed branch.
  ! Example: 'foo\Kbaz|foobar' on 'foobar' - the \K branch fails, the
  ! foobar branch succeeds; without restore, kAnchorPos would wrongly be 4.
  !-----------------------------------------------------------------------------
  of 75                                                                                 ! 'K'
    oldKAnchorPos   = self.kAnchorPos                                                   ! save in case this branch backtracks
    self.kAnchorPos = textPos
?   self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 39 (\K reset match start - continue with new reported start)')
    if self.TryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    self.kAnchorPos = oldKAnchorPos                                                     ! restore on backtrack - do not leave stale anchor

  !-----------------------------------------------------------------------------
  ! 'P' - ABSOLUTE START ANCHOR (\A)
  !-----------------------------------------------------------------------------
  ! Hard-wired to position 1. Ignores (?m) multiline mode entirely.
  ! If textPos is not 1 this anchor never matches - period.
  ! If findPos was called with pStart > 1 it already returned 0 from the
  ! fast-path above, so textPos will only be 1 here.
  !-----------------------------------------------------------------------------
  of 80                                                                                 ! 'P'
    if textPos = 1
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 40 (\A absolute start anchor satisfied - continue)')
      if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    end

  !-----------------------------------------------------------------------------
  ! 'T' - ABSOLUTE end ANCHOR (\z)
  !-----------------------------------------------------------------------------
  ! Matches ONLY at the absolute end of the string (textPos > len).
  ! No exceptions: a trailing newline does not satisfy \z.
  ! Ignores (?m) multiline mode.
  !-----------------------------------------------------------------------------
  of 84                                                                                 ! 'T'
    do realTextLen                                                                      ! (inside a lookbehind len stops where the lookbehind stands)
    if textPos > len
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 41 (\z absolute end anchor satisfied - continue)')
      if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    end

  !-----------------------------------------------------------------------------
  ! 'J' - end OR BEFORE FINAL NEWLINE (\Z)
  !-----------------------------------------------------------------------------
  ! Like \z but forgives a single trailing newline (LF or CRLF) at the very
  ! end of the string.  Only that one terminal sequence is forgiven; any
  ! internal newline does not satisfy \Z.
  !
  ! The same places as $ without (?m): see isEndOrFinalBreak.
  !-----------------------------------------------------------------------------
  of 74                                                                                 ! 'J'
    do realTextLen                                                                      ! (inside a lookbehind len stops where the lookbehind stands)
    if self.isEndOrFinalBreak(pText, textPos, len)
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 42 (\Z end-or-before-final-newline anchor satisfied - continue)')
      if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    end

  !-----------------------------------------------------------------------------
  ! 'F' - CONTIGUOUS / PREVIOUS MATCH end ANCHOR (\G)
  !-----------------------------------------------------------------------------
  ! Anchors to gAnchorPos - the position where the current findPos search
  ! started (which equals the end of the previous match in a matchAll loop).
  ! If textPos does not equal gAnchorPos the match fails immediately,
  ! preventing the engine from skipping over non-matching text.
  !-----------------------------------------------------------------------------
  of 70                                                                                 ! 'F'
    if textPos = self.gAnchorPos
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 43 (\G contiguous anchor at gAnchorPos satisfied - continue)')
      if self.tryMatch(pText, textPos, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    end

  !-----------------------------------------------------------------------------
  ! 'U' - GENERIC LINE break (\R)
  !-----------------------------------------------------------------------------
  ! Matches any line break sequence: \r\n (2 chars), \n (1 char), \r (1 char)
  !-----------------------------------------------------------------------------
  of 85                                                                                 ! 'U'
    z = self.checkLineBreak(pText, textPos, len)
    if z > 0
?     self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 44 (\R line break matched - continue after line break)')
      if self.tryMatch(pText, textPos + z, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
    end

  of 76                                                                                 ! 'L' literal
    if textPos > 0
      z = self.patterns.value._dataEnd
      if z < 1                                                                          ! should never happen - just being safe
        self.lastError.setValue('[VitRegex.tryMatch] Unexpected empty pattern value')
        self.lastError.trace()
?       stop(self.lastError.getValue())  ! yell out because this should never happen
        return false
      end

      if textPos + z - 1 <= len
        if self.patterns.noCase
          if vrFoldCmp(address(self.patterns.value.valuePtr), address(pText)+textPos-1, z) = 0
?           self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 45 (literal matched noCase - continue after literal)')
            if self.tryMatch(pText, textPos + z, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
          end
        else
          if vrMemCmp(address(self.patterns.value.valuePtr), address(pText)+textPos-1, z) = 0
?           self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 46 (literal matched case-sensitive - continue after literal)')
            if self.tryMatch(pText, textPos + z, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
          end
        end
      end
    end
  else
    ! fallback to checkChar character matching for character classes, escape sequences, etc.
    if textPos > 0 and textPos <= len
      if self.checkChar(pText[textPos], c, self.patterns.value, self.patterns.noCase, self.patterns.tokenDotAll)
?       self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 47 (checkChar matched fallback - continue after single char)')
        if self.tryMatch(pText, textPos + 1, patternPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.
      end
    end
  end

  ! All match attempts failed - try alternation if available
  do tryNextAlt

!-------------------------------------------------------------------------------
! Routines of tryMatch (they use its local data)
!-------------------------------------------------------------------------------
realTextLen  routine                                  ! the anchors look at the real end of the text: inside a lookbehind len is cut back
  if self.lookbehindPatEnd                            ! to where the lookbehind stands (for the tokens that consume), but \b $ \z \Z
    len = size(pText)                                 ! must see the character that really follows
    if textEnd > 0 and textEnd < len then len = textEnd.
  end

tryNextAlt  routine                                   ! the end of every failure: go on to the next alternative, if this token may
  nextAlt = self.getBranchAlt(patternPos, patternEnd) ! (0 unless this token is the first of its alternative)
? self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 48 (token failed - try alternation) nextAlt = ' & nextAlt)
  if nextAlt then return self.tryMatch(pText, textPos, nextAlt + 1, patternEnd, depth+1, startMatchIdx + matchCount).
  return false

untrustedNo  routine                                  ! the contents of a negative lookaround met the depth or flow limit and gave "no":
  self.recursionExceeded = true                       ! that "no" may be wrong, so the search gives no match, as at the depth limit
  self.lastError.setValue('[VitRegex.tryMatch] The contents of a negative lookahead or lookbehind reached maxRecursionDepth or maxFlowSteps, so their "no match" cannot be trusted: the search gives no match')
  self.lastError.trace()

greedyPhase  routine                                  ! Strategy 2, phase 1: the group as many times as possible, each repetition by itself
  scanPos = textPos
  matchCount = 0
  do capSave                                          ! the state before the first repetition
  loop
    ! Check if we've hit the maximum
    if qMax <> -1 and matchCount >= qMax then break.

    ! Try to match the group content in isolation
?   self.stTmp.trace('[VitRegex.tryMatch] recursive tryMatch call 12 (strategy 2 greedy phase - match group content in isolation)')
    if self.tryMatch(pText, scanPos, patternPos+1, bracketPos-1, depth+1, startMatchIdx + matchCount)
      get(self.matchGroups, 1)                        ! Get where this group match ended
      nextPos = self.matchGroups.endPos + 1
      ! Store this match position
      matchCount += 1
      self.posArray.set(startMatchIdx + matchCount, nextPos)
      ! The group's own capture is this repetition, so that a backreference to it in the next one sees it
      ! (phase 2 and restoreCapture set it again afterwards)
      if thisGroupID > 0 and thisGroupID < records(self.matchGroups)
        get(self.matchGroups, thisGroupID + 1)
        self.matchGroups.startPos = scanPos
        self.matchGroups.endPos   = nextPos - 1
        put(self.matchGroups)
      end
      do capSave                                      ! and after each

      ! Zero-width infinite loop guard - prevent infinite looping when a group
      ! matches zero characters (e.g. (a*)+ on 'x' where a* always matches empty).
      !
      ! We break only once matchCount >= qMin, because:
      !   - We need at least qMin iterations to satisfy the quantifier minimum.
      !   - Additional zero-width matches beyond qMin all land at the same position
      !     and produce no new backtrack candidate, so they are pointless.
      ! Examples:
      !   (a*)+   on 'x': qMin=1, breaks after 1st zero-width (matchCount=1 >= 1)
      !   (a*){2} on 'x': qMin=2, allows 1st (matchCount=1 < 2), breaks on 2nd
      !   (a*)*   on 'x': qMin=0, breaks after 1st zero-width (matchCount=1 >= 0)
      if nextPos = scanPos and matchCount >= qMin then break.

      scanPos = nextPos
    else
      break                                           ! Can't match any more
    end
  end

restoreCapture  routine                               ! the group's capture as it was when this call began with the group
  if thisGroupID > 0 and thisGroupID < records(self.matchGroups)
    get(self.matchGroups, thisGroupID + 1)
    self.matchGroups.startPos = oldStart
    self.matchGroups.endPos   = oldEnd
    put(self.matchGroups)
  end

skipGroup  routine ! the rest of the pattern, with the group left out
  if self.tryMatch(pText, textPos, bracketPos+1, patternEnd, depth+1, startMatchIdx + matchCount) then return true.

capFind  routine                                      ! the capturing groups inside the group or assertion (numbered one after another),
  capFirst = 0                                        ! and capW, the longs one saved set takes: where \K put the start, two a group
  loop x = patternPos + 1 to bracketPos - 1
    get(self.patterns, x)
    if self.patterns.groupID then capFirst = self.patterns.groupID ; break.
  end
  capW = 1
  if capFirst
    loop x = bracketPos - 1 to patternPos + 1 by -1
      get(self.patterns, x)
      if self.patterns.groupID then capLast = self.patterns.groupID ; break.
    end
    capW += (capLast - capFirst + 1) * 2
  end

capSave  routine                                      ! where \K put the start and the captures of the groups inside, as they stand after matchCount repetitions
  self.capArray.set(capBase + matchCount * capW + 1, self.kAnchorPos)
  if capFirst
    loop x = capFirst to capLast
      if x >= records(self.matchGroups) then break.
      get(self.matchGroups, x + 1)
      self.capArray.set(capBase + matchCount * capW + (x - capFirst) * 2 + 2, self.matchGroups.startPos)
      self.capArray.set(capBase + matchCount * capW + (x - capFirst) * 2 + 3, self.matchGroups.endPos)
    end
  end
  self.capTop = capBase + (matchCount + 1) * capW     ! a call made from here saves above them

capPut  routine                                       ! the same put back as they stood after z repetitions
  self.kAnchorPos = self.capArray.get(capBase + z * capW + 1)
  if capFirst
    loop x = capFirst to capLast
      if x >= records(self.matchGroups) then break.
      get(self.matchGroups, x + 1)
      self.matchGroups.startPos = self.capArray.get(capBase + z * capW + (x - capFirst) * 2 + 2)
      self.matchGroups.endPos   = self.capArray.get(capBase + z * capW + (x - capFirst) * 2 + 3)
      put(self.matchGroups)
    end
  end

!===============================================================================
! VitRegex.isEndOrFinalBreak - is this the end of the text, or just before a line end that ends it?
!===============================================================================
! The places where $ (without (?m)) and \Z match:
!   1. past the last character
!   2. on a CR or LF that is the last character (but not on the LF of a CRLF)
!   3. on the CR of a CRLF that ends the text
!===============================================================================
vitRegex.isEndOrFinalBreak Procedure(*string pText, long pPos, long pLen) !,bool
!===============================================================================
  code
  if pPos > pLen then return true.
  if pPos = pLen and pText[pLen] = '<13>' then return true.
  if pPos = pLen and pText[pLen] = '<10>' and ~(pLen > 1 and pText[pLen-1] = '<13>') then return true. ! (not between the CR and LF of a CRLF)
  if pPos = pLen - 1 and pLen > 1 and pText[pLen-1] = '<13>' and pText[pLen] = '<10>' then return true.
  return false

!===============================================================================
! VitRegex.checkChar - Test if Character Matches Token
!===============================================================================
! Tests whether a character matches a specific token type.
! Handles case sensitivity, character classes, and escape sequences.
!
! TOKEN TYPES HANDLED:
!   'L' = Literal character
!   'A' = Any character (.) - respects dotAll mode
!   'D' = Digit (\d)
!   'W' = Word character (\w)
!   'S' = Whitespace (\s)
!   'H' = Horizontal whitespace (\h)
!   'I' = Vertical whitespace (\v)
!   'X' = Non-digit (\D)
!   'Y' = Non-word (\W)
!   'Z' = Non-whitespace (\S)
!   'C' = Character class ([...])
!
!===============================================================================
vitRegex.checkChar Procedure(string pChar, string pTokenType, *StringTheory pTokenValue, bool pNoCase, bool pDotAll) !,BOOL
!===============================================================================
x           long,auto
bChar       &byte
bTok        &byte
  code
  ! Validate input
  if size(pChar) <> 1 or size(pTokenType) <> 1 or ~pTokenType or ~pTokenValue._dataEnd then return false.
  bChar &= (address(pChar))
  bTok &= (address(pTokenValue.valuePtr))
  case val(pTokenType)
  !-----------------------------------------------------------------------------
  ! 'L' - LITERAL CHARACTER
  !-----------------------------------------------------------------------------
  of 76                                               ! 'L'
    if pNoCase
      return choose(val(foldLower[bChar + 1]) = bTok) ! note: bTok is already lower case
    else
      return choose(bChar = bTok)
    end

  !-----------------------------------------------------------------------------
  ! 'A' - ANY CHARACTER (.)
  !-----------------------------------------------------------------------------
  ! In normal mode: matches anything except newlines
  ! In dotAll mode (?s): matches everything including newlines
  !-----------------------------------------------------------------------------
  of 65                                               ! 'A'
    if pDotAll
      return true                                     ! Matches everything
    else
      case bChar
        of 13 orof 10                                 ! CR or LF
        return false
      else
        return true
      end
    end

  !-----------------------------------------------------------------------------
  ! ESCAPE SEQUENCES
  !-----------------------------------------------------------------------------
  of 68                                               ! 'D' \d = [0-9] digits
    case bChar
    of 48 to 57
      return true
    else
      return false
    end

  of 87                                               ! 'W' \w = [a-zA-Z0-9_]
    case bChar
    of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95
      return true
    else
      return false
    end

  of 83                                               ! 'S' \s = space, tab, CR, LF
    case bChar
    of 32 orof 9 orof 13 orof 10
       return true
    else
       return false
    end

  of 72                                               ! 'H' \h = space, tab, NBSP
                                                      ! inlined test for Horizontal Whitespace ie. space, tab, or non-breaking space
    case bChar
    of 32 orof 9 orof 160
       return true
    else
       return false
    end

  of 73                                               ! 'I' \v = LF, VT, FF, CR
    case bChar
    of 10 to 13
       return true
    else
       return false
    end

  of 88                                               ! 'X' \D = not digit
    case bChar
    of 48 to 57
      return false
    else
      return true
    end

  of 89                                               ! 'Y' \W = not word char
    case bChar
    of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95
       return false
    else
       return true
    end

  of 90                                               ! 'Z' \S = not whitespace
    case bChar
    of 32 orof 9 orof 13 orof 10                      ! space,tab,CR,LF
       return false
    else
       return true
    end

  !-----------------------------------------------------------------------------
  ! 'C' - CHARACTER CLASS ([...])
  !-----------------------------------------------------------------------------
  ! Syntax:
  !   [abc] = matches a, b, or c
  !   [^abc] = matches anything except a, b, or c (negated)
  !   [a-z] = matches any character from a to z (range)
  !   [a-zA-Z0-9] = multiple ranges
  !-----------------------------------------------------------------------------
  of 67                                               ! 'C'
    ! O(1) Bitmap Lookup
    ! We ignore pTokenValue here because the work was done at compile time.
    ! We also ignore pNoCase here because we included the case variations into the bitmap directly.

    x = bChar

    ! Check the specific bit
    ! Byte Index = (x / 8) + 1  -> bshift(x, -3) + 1
    ! Bit Mask   = 1 << (x % 8) -> bshift(1, BAND(x, 7))

    if band(val(self.patterns.bitmap[bshift(x, -3) + 1]), bshift(1, band(x, 7)))
      return true
    else
      return false
    end
  end

  return false

!===============================================================================
! CHARACTER CLASSIFICATION METHODS
!===============================================================================
! These implement the various character class tests
!===============================================================================

!===============================================================================
! VitRegex.isWordChar - Test for Word Character
!===============================================================================
! RETURNS true if character is a-z, A-Z, 0-9, or _
! Used by \w escape sequence and \b word boundary
!===============================================================================
vitRegex.isWordChar Procedure(string pChar)
b &byte
!wordCharBitmap string('<0,0,0,0,0,0,255,3,254,255,255,135,254,255,255,7,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0>'),static
! the above 32 byte (256 bit) bitmap gives one bit per character 0-255
! breakdown:
!  <0,0,0,0,0,0>        ! Bytes 1-6:    ASCII 0-47    (no word chars)
!  <255,3>              ! Bytes 7-8:    ASCII 48-63   ('0'-'7' then '8'-'9')
!  <254,255,255,135>    ! Bytes 9-12:   ASCII 64-95   ('A'-'Z' and '_')
!  <254,255,255,7>      ! Bytes 13-16:  ASCII 96-127  ('a'-'z')
!  <0,...etc (all 0)    ! Bytes 17-24:  ASCII 128-255 (no word chars)
  code
  if size(pChar) < 1 then return false.
  b &= (address(pChar))
  ! optimised code using bitmap
  return choose(band(val(wordCharBitmap[bshift(b, -3) + 1]), bshift(1, band(b, 7))))

!===============================================================================
! VitRegex.isVerticalWhitespace - Test for Vertical Whitespace
!===============================================================================
! RETURNS true if character is LF, VT, FF, or CR
! Used by \v escape sequence and dotAll mode
!===============================================================================
vitRegex.isVerticalWhitespace Procedure(string pChar)
b &byte
  code
  if size(pChar) < 1 then return false.
  b &= (address(pChar))
  case b
  of 10 to 13   ! LF, VT, FF, CR
    return true
  end
  return false

!===============================================================================
! VitRegex.checkLineBreak - Check for Generic Line Break (\R)
!===============================================================================
! Checks if current position matches a line break sequence.
!
! Matches (in order of preference):
!   \r\n (CRLF - Windows) -> 2 characters
!   \n (LF - Unix) -> 1 character
!   \r (CR - old Mac) -> 1 character
!
! RETURNS:
!   2 if matched \r\n (CRLF)
!   1 if matched \n (LF) or \r (CR)
!   0 if no line break at this position
!===============================================================================
vitRegex.checkLineBreak Procedure(*string pText, long pPos, long pLen) !,long
!===============================================================================
  code
  if pPos > pLen then return 0.

  case val(pText[pPos])
  of 13                                                                ! \r (CR)
    if pPos < pLen and pText[pPos+1] = '<10>'                          ! \r\n
      return 2
    else
      return 1
    end
  of 10                                                                ! \n (LF)
    return 1
  end

  return 0                                                             ! No line break

!===============================================================================
! GROUP ACCESS METHODS
!===============================================================================

!===============================================================================
! VitRegex.getGroupIndex (overload)
!===============================================================================
vitRegex.getGroupIndex Procedure(string pName)
!===============================================================================
  code
  return self.getGroupIndex(pName)

!===============================================================================
! VitRegex.getGroupIndex - Look Up Group Number by Name
!===============================================================================
! Searches groupNames for the specified name and RETURNS the group number.
!
! INDEXING:
!   groupNames[1] = name for Group 1
!   groupNames[2] = name for Group 2
!   etc.
!
! RETURNS: Group number (1-based), or 0 if not found
!===============================================================================
vitRegex.getGroupIndex Procedure(*string pName)
!===============================================================================
x long,auto
  code
? self.stTmp.trace('[VitRegex.getGroupIndex] Looking for Name: [' & pName & ']')

  ! Scan the groupNames to find which ID belongs to this name
  loop x = 1 to records(self.groupNames)
    if self.groupNames.getLine(x) = pName
?     self.stTmp.trace('[VitRegex.getGroupIndex] Match found at ' & x)
      return x    ! Return the group number (which equals the line number)
    end
  end

? self.stTmp.trace('[VitRegex.getGroupIndex] No match found. Returning 0.')
  return 0        ! Not found

!===============================================================================
! VitRegex.getGroup - Get Captured Text by Group Number
!===============================================================================
! RETURNS the text captured by the specified group.
!
! INDEXING:
!   pIndex = 0 -> Get from matchGroups[1] (Group 0 = full match)
!   pIndex = 1 -> Get from matchGroups[2] (Group 1)
!   pIndex = N -> Get from matchGroups[N+1] (Group N)
!
! RETURNS: Captured text, or '' if group didn't match or is invalid
!===============================================================================
vitRegex.getGroup Procedure(long pIndex)
  code
  ! Note: group index is 0-based so we add 1 to get correct queue position
  ! The first entry (index 0 and queue entry 1) is the COMPLETE match
  pIndex += 1

  ! Validate index
  if pIndex < 1 or pIndex > records(self.matchGroups) then return ''.

  get(self.matchGroups, pIndex)

  ! Check if group actually matched
  if errorcode() or self.matchGroups.startPos < 1                       |
                 or self.matchGroups.endPos < self.matchGroups.startPos |
                 or self.matchGroups.endPos > size(self.matchedText)
    return ''                                                           ! Group didn't match or is invalid
  else
    return self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos]
  end

!===============================================================================
! VitRegex.getNamedGroup (overloads)
!===============================================================================
vitRegex.getNamedGroup  Procedure(string pName)
  code
  return self.getNamedGroup(pName)

vitRegex.getNamedGroup  Procedure(StringTheory pName)
  code
  return self.getNamedGroup(pName.getValuePtr())

!===============================================================================
! VitRegex.getNamedGroup - Get Captured Text by Group Name
!===============================================================================
! RETURNS the text captured by a named group.
!
! NOTE: In alternation, multiple groups with the same name can exist.
! This RETURNS the FIRST non-empty match found.
!
! RETURNS: Captured text, or '' if group didn't match or doesn't exist
!===============================================================================
vitRegex.getNamedGroup Procedure(*string pName)
!===============================================================================
x     long,auto
y     long,auto
  code
? self.stTmp.trace('[VitRegex.getNamedGroup] Looking for Name: [' & pName & ']')
  if ~pName then return ''.                                                        ! no name (the unnamed groups have blank lines in groupNames)

  ! Loop all groupNames looking for every group that shares this name
  loop x = 1 to records(self.groupNames)
    if self.groupNames.getLine(x) <> pName then cycle.

    ! Found a group with this name - check if it participated in the match
    loop y = 1 to records(self.matchGroups)
      get(self.matchGroups, y)
      if self.matchGroups.groupId <> x then cycle.
      if self.matchGroups.startPos < 1 then cycle.                                 ! Didn't participate
      if self.matchGroups.endPos < self.matchGroups.startPos then return ''.       ! Zero-width (valid empty string)
?     self.stTmp.trace('[VitRegex.getNamedGroup] SUCCESS - Found capture in groupId ' & x & ' pos ' & self.matchGroups.startPos & '-' & self.matchGroups.endPos)
      return self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos] ! Return the captured text
    end
  end

  ! some regex engines allow ${1} for group 1: a name of digits only is a group number, and ${0} the whole match,
  ! as $0 is. No more than 9 digits, so that the number fits a LONG (a longer one is no group).
  y = len(clip(pName))
  if y <= 9
    loop x = 1 to y
      if val(pName[x]) < 48 or val(pName[x]) > 57 then break.                      ! not a digit (1.5, +1 and the like are no group number)
    end
    if x > y
      x = pName
?   self.stTmp.trace('[VitRegex.getNamedGroup] No matching group found for name [' & pName & '] so trying as group number')
      return self.getGroup(x)                                                      ! treat "name" as group number
    end
  end
? self.stTmp.trace('[VitRegex.getNamedGroup] No matching group found for name [' & pName & ']')
  return ''

!===============================================================================
! VitRegex.debugInfo - Generate Debug Output
!===============================================================================
! Creates a detailed dump of the compiled pattern and match groups.
! Useful for debugging pattern compilation and match results.
!
! Parameters:
!   pSt - StringTheory to store the debug output
!   pTrace - If true, send output to trace log
!   pLog - If true, save output to file
!   pFileName - Optional filename (default: 'RegexDebug <<timestamp>>.txt')
!===============================================================================
vitRegex.debugInfo Procedure(StringTheory pSt, bool pTrace=true, bool pLog=true, <string pFileName>)
!===============================================================================
x       long,auto
qMax    string(10),auto
  code
  pSt.setValue('Compiled Regex: ' & self.compiledPattern.getValue() & '<13,10,13,10>')

  pSt.append('Idx     Type    GrpID    Value             Name              Quant         Lazy  Atomic<13,10>')
  pSt.append(all('-', 87) & '<13,10>')

  ! Dump all pattern tokens
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)

    ! Format quantMax (-1 = infinite)
    if self.patterns.quantMax = -1
      qMax = 'inf'
    else
      qMax = self.patterns.quantMax
    end

    pSt.append(self.pad(x, 5) & ' | '                       &                      |
               self.pad(self.patterns.tokenType, 5) & ' | ' &                      |
               self.pad(self.patterns.groupID, 6) & ' | '   &                      |
               self.pad(self.patterns.value, 15) & ' | ')

    ! Show group name if this is a group
    if ~self.patterns.groupID
      pSt.append(all(' ',15))
    else
      ! Use groupID directly to look up name (groupNames[N] = name for Group N)
      pSt.append(self.pad(self.groupNames.getLine(self.patterns.groupID), 15))
    end

    pSt.append(' | ' & self.pad(self.patterns.quantMin & ',' & qMax, 12) & ' | ' & |
               choose(~self.patterns.isLazy,  'No ','Yes') & ' | '               & |
               choose(self.patterns.isAtomic, 'Yes', 'No') & '<13,10>')
  end

  ! Dump match groups info
  pSt.append('<13,10>---------------------<13,10>'                                                      & |
      self.groupCounter & ' Matched groups so expect ' & self.groupCounter+1 & ' queue entries.<13,10>' & |
      'Actual queue entries = ' & records(self.matchGroups)                                             & |
             '<13,10>---------------------<13,10>')

  ! Show all group names
  loop x = 1 to self.groupNames.records()
    pSt.append('name for groupId ' & x & ' ' & self.groupNames.getLine(x) & '<13,10>')
  end
  self.groupNames.join('|')
  pSt.append('combined names: ' & self.groupNames.getValue() & '<13,10,13,10>')
  self.groupNames._DataEnd = 0                                                     ! note we only use the lines queue for group names not the value so we clear the value
                                                                                   ! here to avoid any possible concern or confusion by a Claude/Gemini code review.

  ! Show all match group values
  ! Remember: matchGroups[1] = Group 0, matchGroups[2] = Group 1, etc.
  loop x = 1 to self.groupCounter + 1
    get(self.matchGroups,x)
    if errorcode()
      pSt.append('Error! match group ' & x-1 & ' not found<13,10>')
      cycle
    end

    ! Show group name
    if self.matchGroups.groupID = 0
      if x = 1
        pSt.append('group 0 is the full match string and has no name')
      else
        pSt.append('group ' & x-1 & ' has no name')
      end
    else
      pSt.append('group ' & x-1 & ' name = ' & self.groupNames.getLine(self.matchGroups.groupID))
    end

    ! Show captured value
    pSt.append(' from pos ' & self.matchGroups.startPos & ' to ' & self.matchGroups.endPos & ' value = [' & |
          choose(self.matchGroups.startPos > 0 and self.matchGroups.endPos >= self.matchGroups.startPos,    |
          sub(self.matchedText, self.matchGroups.startPos, self.matchGroups.endPos - self.matchGroups.startPos + 1),'') & ']<13,10>')
  end

  ! Output to trace if requested
  if pTrace
    self.stTmp.setValue(pSt)
    self.stTmp.split('<13,10>')
    loop x = 1 to self.stTmp.records()
      get(self.stTmp.lines,x)
      self.lastError.trace(self.stTmp.lines.line)                                  ! note: do *not* use stTmp.trace as it will be removed from non-tracing version
    end
  end

  ! Save to file if requested
  if pLog
    if omitted(pFileName) or ~pFileName
      pSt.saveFile('.\RegexDebug ' & self.timeStamp() & '.txt')
    else
      pSt.saveFile('.\' & clip(left(pFileName)) & self.timeStamp() & '.txt')
    end
  end

!===============================================================================
! UTILITY METHODS
!===============================================================================

!===============================================================================
! VitRegex.pad (+overloads)
!===============================================================================
! Pads text to a specified length with spaces
! does not truncate clipped text if longer
!===============================================================================
vitRegex.pad Procedure(StringTheory pSt, long pLen)
  code
  return self.pad(pSt.getValuePtr(),pLen)

vitRegex.pad Procedure(string pText, long pLen)
  code
  return self.pad(pText,pLen)

vitRegex.pad Procedure(*string pText, long pLen)
clipLen long,auto
  code
  if ~address(pText) or ~pText then return all(' ',pLen).
  clipLen = len(clip(pText))
  if clipLen >= pLen then return pText[1 : clipLen].
  return pText[1 : clipLen] & all(' ', pLen - clipLen)

!===============================================================================
! VitRegex.timeStamp - Generate Timestamp string
!===============================================================================
! RETURNS formatted timestamp for debug file naming
!===============================================================================
vitRegex.timeStamp Procedure()
lClock long,auto
  code
  lClock = clock()
  return ' on ' & format(today(),@d12) & ' at ' & format(lClock,@T05) & format(lClock%100,@N02)

!===============================================================================
! OBJECT POOL METHODS
!===============================================================================
! These manage the StringTheory object pool for memory efficiency
!===============================================================================

!===============================================================================
! VitRegex.getStFromPool - Get StringTheory from Pool
!===============================================================================
! RETURNS a StringTheory object from the pool, or creates a new one if empty.
! This avoids constant allocation/deallocation during compilation.
!===============================================================================
vitRegex.getStFromPool Procedure()
st  &StringTheory
  code
  if records(self.stPool) < 1
    ! Pool empty - allocate new object
    st &= new StringTheory
  else
    ! Reuse object from pool
    get(self.stPool, records(self.stPool))
    st &= self.stPool.st
    delete(self.stPool)
  end
  return st

!===============================================================================
! VitRegex.returnStToPool - Return StringTheory to Pool
!===============================================================================
! RETURNS a StringTheory object to the pool for reuse.
! The object is not disposed - it's kept for future use.
!===============================================================================
vitRegex.returnStToPool  Procedure(StringTheory pSt)
  code
  if not pSt &= null
    pSt._dataEnd = 0 ! effectively st.free()
    pSt.freeLines()
    self.stPool.st &= pSt
    add(self.stPool)
  end
  return null

!===============================================================================
!===============================================================================
! VitDynaLong array methods
!===============================================================================
!===============================================================================
! VitDynaLong.construct - Constructor
!===============================================================================
!===============================================================================
vitDynaLong.construct Procedure()
!===============================================================================
  code
! nothing to do here... will only be initialised on first use

!===============================================================================
! VitDynaLong.destruct - Destructor
!===============================================================================
! Cleans up all allocated memory.
!===============================================================================
vitDynaLong.destruct Procedure()
!===============================================================================
  code
  dispose(self.intArraySt)

!===============================================================================
! VitDynaLong.set - sets long at given index position
!                 - expands array if necessary
!===============================================================================
vitDynaLong.set Procedure(long pIdx,long pValue)
!===============================================================================
oldLen   long,auto
newLongs long,auto
  code
  if pIdx < 1 then return.
  if self.intArraySt &= null
    self.intArraySt &= new(StringTheory)                                                 ! allocate ST object first time
    self.intArraySt.setLength(choose(pIdx < 65, 256, bShift(pIdx,2)),true)               ! initially set up for minimum 64 longs
    vrMemSet(address(self.intArraySt.valueptr),0,self.intArraySt._dataEnd)               ! clear to low values
  end
  if pIdx > bShift(self.intArraySt._dataEnd,-2)                                          ! divide len by 4 to give max number of longs
    ! expand the array in one go: room for pIdx longs and at least twice as many as now (so that a list filled one
    ! place at a time is copied only a few times), rounded up to the next 1k (256 longs)
    oldLen = self.intArraySt._dataEnd
    newLongs = bshift(oldLen, -1)                                                        ! twice the longs it holds now (bytes / 4 * 2)
    if newLongs < pIdx then newLongs = pIdx.
    self.intArraySt.setLength(bshift(bshift(newLongs + 255,-8),10),true)                 ! blocks of 256 longs needed, times 1024 bytes
    vrMemSet(address(self.intArraySt.valueptr)+oldLen,0,self.intArraySt._dataEnd-oldLen) ! clear to low values
?   self.intArraySt.trace('[VitDynaLong.set] expanded array from ' & oldLen &  |
?                                           ' to ' & self.intArraySt._dataEnd & ' bytes')
  end
  poke(address(self.intArraySt.valuePtr)+bshift(pIdx-1,2), pValue)

!===============================================================================
! VitDynaLong.get - gets long at given index position
!===============================================================================
vitDynaLong.get Procedure(long pIdx)                                                     !,long
!===============================================================================
ret  long                                                                                ! not auto
  code
  if (not self.intArraySt &= null) and pIdx > 0 and pIdx <= bshift(self.intArraySt._dataEnd,-2) ! valid position requested?
    peek(address(self.intArraySt.valuePtr)+bshift(pIdx-1,2), ret)
?   self.intArraySt.trace('[VitDynaLong.get] requested index ' & pIdx & ' which had a value of ' & ret)
? else
?   self.intArraySt.trace('[VitDynaLong.get] requested INVALID index ' & pIdx)
  end
  return ret
!===============================================================================