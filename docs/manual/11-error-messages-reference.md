# 11. Error Messages Reference

The following errors may be reported in lastError.getValue() after an
operation. A non-empty lastError does not always mean failure: after a search, a
message about maxFlowSteps or about maxRecursionDepth in a repeated group says
only that a match may have been missed. A message about a search, such as this
one or the one about a start position of zero, is cleared when the next search
starts. A message about the pattern stays until another pattern is compiled.
matchAll, split and replace make many searches: a message from any of them stays
to the end.

In the list, N and M stand for a number, X for a part of your pattern, and
\<pattern\> for the pattern itself.

```
COMPILATION ERRORS
These are set by compileRegex() which also returns false. After a failed
compile the regex object must not be used for matching. If you do search with
it, nothing is found and the message of the failed compile stays in lastError.

A pattern with \Q...\E or \cX is first written in another way. A position in the
message then counts in that new form, and the message ends with
' - which was written as: ' and the pattern as you gave it.

  '[VitRegex.compileRegex] Empty Regex sent to compile'
    compileRegex() was called with an empty or zero-length string.

  '[VitRegex.compileRegex] the StringTheory given as the pattern is NULL: the reference has no object (was NEW forgotten?)'
    The pattern was given as a reference to a StringTheory that has no object:
    NEW was forgotten, for example. No pattern is compiled after it.

  '[VitRegex.compileRegex] Named backreference not found: <name>'
    A \k<name> backreference names no group of the pattern. (It may name a
    group that opens later in the pattern, as in PCRE2 and .NET.)

  '[VitRegex.compileRegex] Invalid modifier syntax at position N in: <pattern>'
    An unrecognised character was found inside a modifier group.
    Examples: (?iz) or (?-iz) where z is not a valid modifier.
    Valid modifier characters are i m s x, one - , and then ) or : .

  '[VitRegex.compileRegex] (?xx) at position N is not supported (write one x, and no blanks inside [...]) in: <pattern>'
    In Perl and PCRE2 a second x also skips blanks inside [...]. VitRegex
    never skips those: write (?x), and leave out the blanks in the class.

  '[VitRegex.compileRegex] Unterminated modifier group in: <pattern>'
    A (?i) or (?-i) modifier group was opened but the pattern ended
    before the closing ) was found.

  '[VitRegex.compileRegex] Named group missing closing > in: <pattern>'
    A (?<name>...) named capturing group has no matching > to close
    the group name.

  '[VitRegex.compileRegex] Empty named group (no name between < and >) at position N in: <pattern>'
    A (?<>) construct was found with nothing between the angle brackets.
    Named groups must have a non-empty name.

  '[VitRegex.compileRegex] A group name may hold only letters, digits and _, at position N in: <pattern>'
    A (?<name>...) group or a \k<name> backreference has a name with
    another character in it, such as a space or a dot. N is the place
    of the ( or the \.

  '[VitRegex.compileRegex] Incomplete (? construct at end of pattern in: <pattern>'
    The pattern ended immediately after (? .

  '[VitRegex.compileRegex] Incomplete (?< construct at end of pattern in: <pattern>'
    The pattern ended immediately after (?< with insufficient characters
    for either a name or a lookbehind operator (?<= or (?<!).

  '[VitRegex.compileRegex] Unmatched closing parenthesis at position N in: <pattern>'
    A ) was found with no corresponding opening (.

  '[VitRegex.compileRegex] More than 1000 brackets inside each other, at position N in: <pattern>'
    The pattern opens more than 1000 brackets before it closes them.

  '[VitRegex.compileRegex] N unmatched opening parenthesis "(" in: <pattern>'
    The pattern ended with one or more ( groups that were never closed.

  '[VitRegex.compileRegex] Quantifier "X" at position N has no preceding token in: <pattern>'
    A quantifier * + or ? appears at the start of the pattern,
    with no token to quantify.

  '[VitRegex.compileRegex] Quantifier "X" at position N has nothing to repeat in: <pattern>'
    A quantifier follows something that cannot repeat: another quantifier
    (a** or a{0}{2}), an opening bracket or a | , a position (^ $ \b \B \A \z \Z \G \K),
    a lookahead or lookbehind, or a mode change such as (?i).
    Note: a literal { at the start of a pattern is intentionally treated
    as a literal character rather than triggering this error.

  '[VitRegex.compileRegex] Invalid quantifier: min (N) > max (M) at position N in: <pattern>'
    A counted quantifier {n,m} has n greater than m, e.g. {5,3}.

  '[VitRegex.compileRegex] Minimum quantifier is too large (must be under a million): (nnnnnn) at position N in: <pattern>'
  '[VitRegex.compileRegex] Maximum quantifier is too large (must be under a million): (nnnnnn) at position N in: <pattern>'
    A quantifier was too large. I have made the limit less than a million so 999999.
    If you *really* need it higher let me know and I can adjust it - potentially up
    to 2,147,483,647, the limit of a long.

  '[VitRegex.compileRegex] Unterminated character class "[" at position N in: <pattern>'
    A [ was opened but no matching ] was found before end of pattern.

  '[VitRegex.compileRegex] Invalid hex escape \xNN at position N in: <pattern>'
    A \x escape was followed by characters that are not valid hex digits
    (0-9, a-f, A-F). Example of valid use: \x41 \xFF \x0d.

  '[VitRegex.compileRegex] Incomplete hex escape \x at position N (it needs two hex digits) in: <pattern>'
    A \x stands in the pattern without two hex digits after it.

  '[VitRegex.compileRegex] Invalid hex escape inside character class in: <pattern>'
    A \xNN inside [...] was followed by non-hex characters.

  '[VitRegex.compileRegex] Incomplete hex escape inside character class in: <pattern>'
    A \xNN inside [...] did not have two hex digits available.

  '[VitRegex.compileRegex] Trailing backslash at end of pattern in: <pattern>'
    An escape is not closed - there is a \ at the end of the pattern

  '[VitRegex.compileRegex] Unknown escape sequence \X at position N in: <pattern>'
    A \ is followed by a letter VitRegex does not know, such as \X or \y.
    For the letter itself, leave out the \. For a backslash, write \\.

  '[VitRegex.compileRegex] \b{X} at position N is not supported (for the text itself write \{) in: <pattern>'
  '[VitRegex.compileRegex] \B{X} at position N is not supported (for the text itself write \{) in: <pattern>'
    \b{wb}, \b{sb}, \b{gcb} and \b{lb} are special boundaries of Perl and PCRE2.
    Use \b, or \b\{wb} when you look for the text {wb}.

  '[VitRegex.compileRegex] \N{ at position N is not followed by a count: \N{U+41} and \N{name} are not supported (write \x41) in: <pattern>'
    Only a count such as {3} may follow \N.

  '[VitRegex.compileRegex] Unknown escape sequence \X inside a character class in: <pattern>'
    The same inside [...]: a \ is followed by a letter or digit that has no
    meaning in a class, such as [\R].

  '[VitRegex.compileRegex] \0 before a digit, at position N: octal codes are not supported, write \x and two hex digits in: <pattern>'
  '[VitRegex.compileRegex] \0 before a digit inside a character class: octal codes are not supported, write \x and two hex digits in: <pattern>'
    For the character with octal code 012 write \x0A. For a null followed by
    the digit 1 write \x001.

  '[VitRegex.compileRegex] \k at position N is not followed by <name>, {name} or 'name' in: <pattern>'
    \k is only a named backreference, written \k<name>.

  '[VitRegex.compileRegex] A group number or name is expected at position N in: <pattern>'
    After \g or (?+ for example, no number and no name was found.

  '[VitRegex.compileRegex] There are not so many groups before position N in: <pattern>'
    \g{-2}, (?-2) or (?(-2)...) counts back past the first group.

  '[VitRegex.compileRegex] A backreference to group N, which does not exist, in: <pattern>'
    \N, \g{N} or \gN with a number the pattern does not have, as in (a)\2.
    Octal codes such as \101 give this message too: write \x41.

  '[VitRegex.compileRegex] A call of group N, which does not exist, in: <pattern>'
  '[VitRegex.compileRegex] A condition on group N, which does not exist, in: <pattern>'
    (?N) or (?(N)...) with a number or a name the pattern does not have.

  '[VitRegex.compileRegex] The condition at position N is not a group number, <name>, 'name', R, R1, R&name, DEFINE or a lookaround, in: <pattern>'
    A name in a condition needs < > around it: (?(<name>)...).

  '[VitRegex.compileRegex] More than two alternatives after a condition, at position N in: <pattern>'
    Put the alternatives in a group: (?(1)(?:a|b)|c).

  '[VitRegex.compileRegex] Too many conditions inside conditions, at position N in: <pattern>'
    The condition of a condition holds another condition, and so on, more than
    about ten deep. Conditions inside the yes or no part do not count.

  '[VitRegex.compileRegex] A | in (?(DEFINE)...), at position N in: <pattern>'
    A (?(DEFINE)...) has no second part. A | inside one of its groups is fine.

  '[VitRegex.compileRegex] A name is missing at position N in: <pattern>'
  '[VitRegex.compileRegex] No > after the name at position N in: <pattern>'
    A group, backreference, call or condition has no name, or its name is not
    closed. \g{ and \g{} give the first of these.

  '[VitRegex.compileRegex] \p at position N is not followed by {name} or a letter in: <pattern>'
    Write \p{Lu} or \pL.

  '[VitRegex.compileRegex] Unknown property \p{X} at position N in: <pattern>'
    VitRegex has no property or script with this name (see section 3.13).

  '[VitRegex.compileRegex] \c at position N is not followed by a letter or one of @ [ ] ^ _ ? in: <pattern>'
    \cA to \cZ are the control characters 1 to 26. (Digits and other signs are
    accepted, as in Perl, but are of little use.)

  '[VitRegex.compileRegex] Named backreference at position N has no name or no closing > in: <pattern>'
    A \k<name> has nothing between < and >, or no closing >.

  '[VitRegex.compileRegex] Comment (?# at position N has no closing ) in: <pattern>'
    A (?# comment is not closed.

  '[VitRegex.compileRegex] Balancing groups (?<name-other>...) are not supported, at position N in: <pattern>'
    A .NET balancing group, (?<name-other>...) or (?<-other>...).

  '[VitRegex.compileRegex] Unsupported group syntax (?X at position N in: <pattern>'
    A group kind VitRegex does not have, such as (?| .

  '[VitRegex.compileRegex] Duplicate named group 'name' at position N in: <pattern>'
    One name is given to two groups that are not in different alternatives.

  '[VitRegex.compileRegex] Duplicate named group 'name' outside of alternation in: <pattern>'
    The same, found when the whole pattern was read: (?:(?<n>a)|b)(?<n>c)
    When the pattern has a call, a group with {0} counts as well.

  '[VitRegex.compileRegex] Unknown POSIX class [:name:] in: <pattern>'
    A POSIX class name VitRegex does not know, such as [[:al1:]] or
    [[:digit :]].

  '[VitRegex.compileRegex] POSIX [.a.] at position N is not supported (for the character [ itself write \[) in: <pattern>'
    The POSIX forms [.a.] and [=a=] inside [...] are not supported.

  '[VitRegex.compileRegex] \X cannot be used inside a character class in: <pattern>'
    \R \N \B \A \Z \z \K or \G inside [...], where they have no meaning.

  '[VitRegex.compileRegex] Invalid character class range: start (N) > end (M) in: <pattern>'
    A range in [...] whose start is after its end, as in [z-a].

COMPILATION WARNINGS
These two set lastError but compileRegex() still returns true.

  '[VitRegex.compileRegex] Warning: {0} quantifier finishing at position N makes preceding group impossible - group removed in: <pattern> Note: group numbers after this are unaffected.'
    A group with {0} can never match, so it is left out of the pattern.

  '[VitRegex.compileRegex] Warning: {0} quantifier finishing at position N makes preceding token impossible - token removed in: <pattern>'
    The same for a single character or class, as in xa{0}b.

INTERNAL MESSAGES ABOUT A PATTERN
These should never appear. Please report them as a bug.

  '[VitRegex.compileRegex] A call of a group that {0} has removed, in: <pattern>'
    A call such as (?1) has lost its group.

  '[VitRegex.scanForAlternation] requested pEndPos of N is higher than max M'
    A place past the end of the compiled pattern was asked for.

RUNTIME ERRORS (findPos / match / matchAll / split / replace)

  '[VitRegex.findPos] no pattern is compiled: compileRegex was not called, or it failed'
  '[VitRegex.match] no pattern is compiled: compileRegex was not called, or it failed'
  '[VitRegex.matchAll] no pattern is compiled: compileRegex was not called, or it failed'
  '[VitRegex.split] no pattern is compiled: compileRegex was not called, or it failed'
    You asked for a search but gave no pattern, and none was compiled before.
    Call compileRegex() first and test what it returns, or give the pattern in
    the call itself. replace() and matchPositions() use findPos(), so they
    give the first of these.
    When a compile was tried and failed you see the message of that compile
    instead, because it says what is wrong with the pattern.

  '[VitRegex.findPos] called with a start position below 1. You need to explicitly set start position (usually to 1) to avoid calling wrong overload.'
  '[VitRegex.match] called with a start position below 1. You may need to explicitly set start position (usually to 1) to avoid calling wrong overload.'
  '[VitRegex.matchAll] called with a start position below 1. You may need to explicitly set start position (usually to 1) to avoid calling wrong overload.'
  '[VitRegex.split] called with a start position below 1. You may need to explicitly set start position (usually to 1) to avoid calling wrong overload.'
    The pStart parameter was less than 1. This usually means the wrong
    overload was called. Always pass an explicit start position (usually 1).
    replace() gives the first of these.

  '[VitRegex.findPos] the StringTheory given as the text is NULL: the reference has no object (was NEW forgotten?)'
  '[VitRegex.match] the StringTheory given as the text is NULL: the reference has no object (was NEW forgotten?)'
  '[VitRegex.matchAll] the StringTheory given as the text is NULL: the reference has no object (was NEW forgotten?)'
  '[VitRegex.split] the StringTheory given as the text is NULL: the reference has no object (was NEW forgotten?)'
    The text was given as a reference to a StringTheory that has no object:
    NEW was forgotten, for example. Nothing is searched, and the result is 0
    or ''. (matchPositions() and replace() give the findPos message.) A
    reference to an object that was disposed is not NULL and is not noticed.

  '[VitRegex.matchAll] the pattern has no group with the name or number X'
    matchAll() or matchAllRegex() was asked for a group that is not in the
    pattern. Check the spelling of the name.

  '[VitRegex.matchAll] no match groups found. Error: N'
  '[VitRegex.split] no match groups found. Error: N'
    Internal error - match groups queue is in an unexpected state.

  '[VitRegex.matchAll] invalid character range for group from N to M'
    Internal error - a captured group has positions outside the text bounds.

  '[VitRegex.tryMatch] Pattern too complex - recursion limit exceeded'
    The pattern required more recursion than the allowed maximum. For
    complex patterns on large texts this may indicate catastrophic
    backtracking. The limit can be adjusted via the maxRecursionDepth
    property.

  '[VitRegex.tryMatch] maxFlowSteps passed at one place: from there repeated groups are matched one repetition at a time, and a match may have been missed'
    Set together with flowStepsExceeded. The search goes on, so a match may
    still be found; this says only that one may have been missed.

  '[VitRegex.tryMatch] maxRecursionDepth reached in a repeated group: it was matched one repetition at a time, so a match may have been missed or a later one found instead'
    A repeated group needed more depth than maxRecursionDepth, so it was
    matched the simpler way. The search goes on, and what it finds is a real
    match, but it may not be the first one (or one may have been missed).

  '[VitRegex.tryMatch] maxMatchSteps passed at one place: the search was stopped, and a match may have been missed'
    Set together with recursionExceeded. The search gives no match.

  '[VitRegex.tryMatch] Endless recursion: a group calls itself at the same place inside a lookaround or an atomic part: the search was stopped'
    The pattern would go on for ever at this place: change the pattern.
    Set together with recursionExceeded. The search gives no match.

  '[VitRegex.findPos] maxSearchTime passed: the search was stopped, and a match may have been missed'
    Set together with searchTimedOut and recursionExceeded. The search took
    longer than the time you allowed in maxSearchTime. It gives no match.

  '[VitRegex.getGroup] the text that was searched is no longer there: it was freed or changed after the search. Read the groups before that'
    From getGroup(), getNamedGroup() or debugInfo(). They give nothing.

  '[VitRegex.tryMatch] The contents of a negative lookahead or lookbehind reached maxRecursionDepth or maxFlowSteps, so their "no match" cannot be trusted: the search gives no match'
    Set together with recursionExceeded. A repeated group inside (?!...) or
    (?<!...) reached a limit and was matched one repetition at a time. That
    can miss a match, and here a missed match would give a wrong answer.

  '[VitRegex.tryMatch] Unexpected empty pattern value'
    Internal error - a literal token has no value. This should never occur
    in normal use. Please report it as a bug.
```
