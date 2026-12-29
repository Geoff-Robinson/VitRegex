# 4. API Reference

## 4.1 Class Initialization

### Declaration

```
  regex   VitRegex

Declares a VitRegex object. No arguments are required.
```

### `construct()`

```
Called automatically when the object is declared. Initialises all internal
queues, StringTheory objects, and the object pool. Never call this manually.
```

### `destruct()`

```
Called automatically when the object goes out of scope. Frees all allocated
memory. Never call this manually.
```

### `start()`

```
Resets the object to a clean state, ready for a new pattern compilation.
Clears: compiled tokens, match group queue, group stack, named group list,
all optimisation data, and all mode flags. Called automatically by
compileRegex() -- you rarely need to call it directly.

  regex.start()
```

### Public Properties

```
  compiledPattern   StringTheory  The most recently compiled pattern string
  lastError         StringTheory  Error message from last failed operation. To see
                                  whether a search found something, test what it
                                  returned, not lastError.
  maxRecursionDepth long          Maximum recursion depth in TryMatch (default 3500)
  maxFlowSteps      long          How many times at one place of the text a repeated
                                  group may be matched again in another way (default
                                  100000). Past it, for the rest of that search,
                                  repeated groups are matched one repetition after
                                  another without looking back into a repetition.
                                  It keeps patterns such as (a+)+\1[bc] from taking for ever.
  maxMatchSteps     long          How many steps a search may take at one place of
                                  the text (default 10,000,000, as PCRE's match_limit).
                                  Past it the search stops with no match,
                                  recursionExceeded is set and lastError says why.
                                  It keeps patterns such as (?:a|ab?){30}c, which
                                  backtrack outside any repeated group, from taking
                                  for ever.
  maxSearchTime     long          The longest time one call may take, in hundredths of a
                                  second (default 0 = no limit). Past it the search stops
                                  with no match, searchTimedOut and recursionExceeded are
                                  set and lastError says why. The searches of one
                                  matchAll, split or replace count together.
  searchTimedOut    bool          TRUE after a search that was stopped by maxSearchTime
  codePage          long          The Windows code page that \p{...} uses for the characters
                                  above 127 (default 0 = the one of Windows). It takes
                                  effect at the next compile or search with a pattern.
  traceMaxChars     long          Debug version only: how many characters of the text the
                                  trace lines show (default 0 = all of them)
  recursionExceeded bool          TRUE after a search that reached maxRecursionDepth where
                                  it could not go round, or passed maxMatchSteps or
                                  maxSearchTime: that search gave no match.
  flowStepsExceeded bool          TRUE after a search that passed maxFlowSteps at one
                                  place: from there repeated groups were matched the
                                  simpler way, so a match may have been missed
                                  (lastError says so too).
                                  After matchAll, split or replace both flags tell what
                                  ANY of their searches met, not only the last.
  kAnchorPos        long          Internal: position set by \K (0 = not used)

NOTE ON kAnchorPos: This property is updated by the \K escape sequence
during matching (see section 5.8). It is reset to 0 at the start of each
findPos() call and before each individual match attempt. It is exposed as
a public property for diagnostic purposes but you do not normally need to
read or write it directly.
```

CONFIGURING maxRecursionDepth

```
The default depth of 3500 handles virtually all real-world patterns, and it
uses most of the stack that a Clarion program normally has. You may lower it
when your program has little stack left:

  regex.maxRecursionDepth = 2048    ! more conservative limit

A higher value needs a larger stack: set one in your project first. With the
normal stack a program compiled in debug mode can crash at about 4000.

A repeated group that reaches the limit is matched one repetition at a time.
The match found then is a real one, but it may start later than the first one,
or a match may be missed. No flag is set for this, but lastError says so.

To limit the time a search may take, for patterns or texts that come from
outside, set maxSearchTime, in hundredths of a second:

  regex.maxSearchTime = 200         ! stop after 2 seconds

There is no such limit unless you set one. On a very long text the stop can
come a little later than the time you set. After matchAll, split or replace
was stopped in this way, what was found or replaced up to then is there, but
the rest of the text was not searched: check searchTimedOut.

maxMatchSteps and maxFlowSteps limit the work at ONE place of the text. You
can lower them as well (but do not lower maxRecursionDepth for this):

  regex.maxMatchSteps = 100000      ! give up much sooner

0 or a negative number does not mean "no limit" for maxRecursionDepth,
maxMatchSteps and maxFlowSteps. With
maxRecursionDepth or maxMatchSteps at 0 almost every search stops at once and
finds nothing, with recursionExceeded set. With maxFlowSteps at 0 a repeated
group that can match in more than one way, as in (a|ab)+c, can miss its match,
with flowStepsExceeded set. lastError says which limit was reached.

** warning : if you set the depth too high your program may exhaust the
             stack and either freeze or crash or "do something else bad"!

             if you alter the defaults be sure to test and remember that
             for some reason when compiling in release mode there seems
             to be *less* available stack headspace.
```

## 4.2 Compilation Methods

### `compileRegex(pattern) -> bool`

```
Compiles a regex pattern into internal token format. Returns TRUE on success,
FALSE on failure. On failure, check lastError.getValue() for the reason.
After a failed compile no pattern is compiled: every search gives nothing
until a pattern compiles, and getGroupIndex() may still answer for a name
that the failed pattern held.

OVERLOADS

  regex.compileRegex(string       pPattern), bool
  regex.compileRegex(*string      pPattern), bool
  regex.compileRegex(StringTheory pPattern), bool

NOTES
  - If the same pattern was compiled on the previous call, compilation is
    skipped and the cached result is reused immediately (see section 6.1).
  - After successful compilation, optimisation analyses run automatically:
    literal prefix/suffix extraction, first character bitmap, minimum length
    calculation, and required token identification etc.
  - Stores the pattern string in compiledPattern for reference.
  - A pattern in a fixed STRING is compiled with the spaces that fill it:
    with pat STRING(20) and pat = 'abc', compileRegex(pat) looks for abc
    followed by 17 spaces. Use clip(): regex.compileRegex(clip(pat)). The
    same holds for every method that takes a pattern.

EXAMPLE

  if ~regex.compileRegex('(\d{{4})-(\d{{2})-(\d{{2})')
    message('Pattern error: ' & regex.lastError.getValue())
    return
  end

ERROR CONDITIONS
  - Unmatched parentheses
  - Invalid quantifier syntax (e.g. {5,3} where min > max)
  - Unknown escape sequence (a \ before a letter VitRegex does not know)
  - Malformed named group syntax
  - (every message is listed in section 11)
```

## 4.3 Matching Methods

### `findPos() -> long`

```
Searches for the compiled pattern in the text. Returns the 1-based start
position of the match, or 0 if not found. After a successful call, group
captures are available via getGroup().

OVERLOADS (compile + search in one call)

  regex.findPos(StringTheory pSt,  string       pRegex, long pStart), long
  regex.findPos(StringTheory pSt,  *string      pRegex, long pStart), long
  regex.findPos(StringTheory pSt,  StringTheory pRegex, long pStart=1), long
  regex.findPos(string       pText, string      pRegex, long pStart), long

OVERLOADS (using pre-compiled pattern)

  regex.findPos(StringTheory pSt,  long pStart=1), long
  regex.findPos(string       pText, long pStart=1), long
  regex.findPos(*string      pText, long pStart=1), long    ! core implementation

PARAMETERS

  pSt / pText   The text to search in
  pRegex        Pattern to compile before searching (compile-and-search forms)
  pStart        1-based position to begin searching from. Must be >= 1.
                Passing 0 is treated as an error and logged.

ALWAYS GIVE pStart WITH A PATTERN IN A STRING

  regex.findPos(st, '34') does not look for 34. Clarion takes the second value
  as the start position, so this looks for the pattern compiled last, from
  position 34 on, and gives no message. Write regex.findPos(st, '34', 1).
  The same holds for match() and split(). With a pattern that is not a number
  the start becomes 0, and lastError says so.

READ THE GROUPS BEFORE YOU CHANGE THE TEXT

  The groups are places in your text, not copies of it. See getGroup() in 4.6.

AFTER A SUCCESSFUL MATCH

  matchGroups[1].startPos  -- 1-based start of the reported match
                              (adjusted by \K if present in the pattern)
  matchGroups[1].endPos    -- 1-based end of the full match (inclusive)
  getGroup(0)              -- full match text (from startPos to endPos)
  getGroup(N)              -- text of capturing group N

EXAMPLE

  pos = regex.findPos('Order #12345 received', '#\d+', 1)
  if pos
    message('Found ' & regex.getGroup(0) & ' at position ' & pos)
  end
```

- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

### `match() -> string`

```
Searches for the pattern and returns the matched text, or an empty string
if no match is found. Internally calls findPos() and slices the result.

OVERLOADS (compile + search in one call)

  regex.match(StringTheory pSt,   string       pRegex, long pStart), string
  regex.match(StringTheory pSt,   *string      pRegex, long pStart), string
  regex.match(StringTheory pSt,   StringTheory pRegex, long pStart), string
  regex.match(string       pText, string       pRegex, long pStart), string

OVERLOADS (using pre-compiled pattern)

  regex.match(StringTheory pSt,  long pStart=1), string
  regex.match(string       pText, long pStart=1), string
  regex.match(*string      pText, long pStart=1), string    ! core implementation

ALWAYS GIVE pStart WITH A PATTERN IN A STRING

  regex.match('Version: 3.14', '\d+') does not look for \d+. Clarion takes
  the second value as the start position of regex.match(pText, pStart): the start becomes
  0, nothing is searched and lastError says so. Write
  regex.match('Version: 3.14', '\d+', 1).

EXAMPLE

  result = regex.match('Version: 3.14.159', '\d+\.\d+', 1)
  message(result)   ! => '3.14'
```

- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

### `matchPositions() -> string`

```
Searches for the pattern and returns the matched text, the start position,
and the end position in one call. Useful when iterating through all matches
without using matchAll().  Also note that matchAll() finds non-overlapping
matches so if you, for some reason, wanted *all* matches then use this.

OVERLOADS (compile + search in one call)

  regex.matchPositions(StringTheory pSt, string       pRegex, *long pStart, *long pEnd), string
  regex.matchPositions(StringTheory pSt, *string      pRegex, *long pStart, *long pEnd), string
  regex.matchPositions(StringTheory pSt, StringTheory pRegex, *long pStart, *long pEnd), string

OVERLOADS (using pre-compiled pattern)

  regex.matchPositions(StringTheory pSt,    *long pStart, *long pEnd), string
  regex.matchPositions(string        pText, *long pStart, *long pEnd), string
  regex.matchPositions(*string       pText, *long pStart, *long pEnd), string   ! core

PARAMETERS

  pStart   IN:  position to begin searching from (below 1 is taken as 1)
           OUT: match start position (adjusted by \K if applicable), or 0
  pEnd     OUT: match end position (inclusive), or 0 if no match found

RETURNS
  The matched text, or an empty string if no match.

NOTE
  pStart and pEnd *must* be long variables as they are passed by
  reference/address and not by value.

ITERATION PATTERN

  startPos = 1
  loop
    matched = regex.matchPositions(st, '\d+', startPos, endPos)
    if ~startPos then break.
    ! process matched here...
    if endPos < startPos    ! a match of no length (endPos = startPos - 1)
      startPos += 1         ! step over one character, or the same match is found again
    else
      startPos = endPos + 1 ! advance past the end of this match
    end
  end

note usually you want non-overlapping matches hence the lines at the
bottom of the loop. A match of no length (for example of \b, of $ or of
a*) is reported with pEnd = pStart - 1; it can also be found one place past
the last character of the text.

    startPos = endPos + 1   ! advance past the end of this match

if, however, you actually want *all* matches including overlapping
ones, then simply advance startPos by one:

    startPos += 1 ! advance to next start position for overlapping matches
```

## 4.4 Bulk Operations

### `matchAll() -> long`

```
Finds all non-overlapping matches in a text and stores them in the text's
StringTheory lines queue. Returns the count of matches found.

OVERLOADS (using pre-compiled pattern)

  regex.matchAll(StringTheory pText), long
  regex.matchAll(StringTheory pText, long pStart), long
  regex.matchAll(StringTheory pText, long pStart=1, bool pPositions), long
  regex.matchAll(StringTheory pText, long pStart=1, bool pPositions=false,
                 string pGroup), long
```

- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

### `matchAllRegex() -> long`

```
As matchAll() but also accepts a pattern to compile before searching.

OVERLOADS (StringTheory regex)

  regex.matchAllRegex(StringTheory pText, StringTheory pRegex), long
  regex.matchAllRegex(StringTheory pText, StringTheory pRegex, long pStart), long
  regex.matchAllRegex(StringTheory pText, StringTheory pRegex, long pStart=1,
                      bool pPositions), long
  regex.matchAllRegex(StringTheory pText, StringTheory pRegex, long pStart=1,
                      bool pPositions=false, string pGroup), long

OVERLOADS (string regex)

  regex.matchAllRegex(StringTheory pText, string  pRegex), long
  regex.matchAllRegex(StringTheory pText, string  pRegex, long pStart), long
  regex.matchAllRegex(StringTheory pText, string  pRegex, long pStart=1,
                      bool pPositions), long
  regex.matchAllRegex(StringTheory pText, string  pRegex, long pStart=1,
                      bool pPositions=false, string pGroup), long

OVERLOADS (*string regex)

  regex.matchAllRegex(StringTheory pText, *string pRegex), long
  regex.matchAllRegex(StringTheory pText, *string pRegex, long pStart), long
  regex.matchAllRegex(StringTheory pText, *string pRegex, long pStart=1,
                      bool pPositions), long
  regex.matchAllRegex(StringTheory pText, *string pRegex, long pStart=1,
                      bool pPositions=false, string pGroup), long

PARAMETERS

  pText        Text to search. Existing lines are CLEARED before results are stored.
  pStart       1-based position to start from (default 1)
  pPositions   FALSE (default): store matched text
               TRUE: store position pairs (see below)
  pGroup       Which part of each match to store:
                 '' or '0'   = full match (default)
                 '1' to 'N'  = that capturing group number
                 name string = named group. When several groups share the
                               name, each match gives the one that took part
               If the pattern has no such group, the result is 0 and lastError
               says so.

POSITIONS MODE

  When pPositions = TRUE, each match produces TWO consecutive lines in the
  queue: start position followed by end position. Return value = match count
  (not line count):

    count = regex.matchAllRegex(st, '\d+', 1, true)
    loop x = 1 to st.records() by 2
      startPos = st.getLine(x)
      endPos   = st.getLine(x+1)  ! be careful of zero width matches - see below
      ! do something with positions
    end

ZERO-WIDTH MATCHES

  Zero-width assertions (e.g. \b, ^) produce an empty string entry and the
  engine advances one character to prevent an infinite loop (over a CR LF as
  one: there is no other empty match between the CR and the LF).
  An empty match is taken only once at any one place, also after a \K:
  o?\K on 'xo' gives two matches, at 1 and at 3.

  Important note: in "Positions Mode" a zero width match is indicated by having
                  the end position one LESS than the start position.  So
                  be careful if slicing the positions!

  When you ask for the positions of a group and that group took no part in a
  match, both numbers are 0.

EXAMPLE -- extract all quoted strings

  st.setValue('Say "hello" then "goodbye" to them')
  count = regex.matchAllRegex(st, '"([^"]+)"', 1, false, 1)
  ! st.getLine(1) = 'hello'
  ! st.getLine(2) = 'goodbye'
```

- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

### `split() -> long`

```
Divides text at each match of the pattern and stores the parts between
matches in the StringTheory lines queue. Returns the number of parts.

OVERLOADS (compile + split)

  regex.split(StringTheory pText, string       pRegex, long pStart), long
  regex.split(StringTheory pText, *string      pRegex, long pStart), long
  regex.split(StringTheory pText, StringTheory pRegex, long pStart=1), long

OVERLOAD (pre-compiled)

  regex.split(StringTheory pText, long pStart=1), long

BEHAVIOUR DETAILS

  - pStart is where splitting begins (you usually set it to 1). With a higher
    number the text before it is left out of the result: 'a,b,c' split at a
    comma from position 3 gives 'b' and 'c'.
  - pText's existing lines are cleared before results are stored.
  - If the pattern has no matches, the original text is returned as a single
    entry (split count = 1).
  - Matches at the very start produce an empty string as the first entry.
  - Matches at the very end produce an empty string as the last entry.
  - Consecutive matches produce empty strings between them.
  - Zero-width matches split at a position without consuming a character;
    the character at the match position goes into the next part.

EXAMPLE -- split on any whitespace run

  st.setValue('one   two  three four')
  regex.split(st, '\s+', 1)
  ! Records: 'one', 'two', 'three', 'four'
```

## 4.5 Replacement Methods

### `replace() -> long`

```
Replaces all non-overlapping matches of a pattern in a StringTheory object
with a replacement string. Modifies pText in place. Returns the number of
replacements made.

  replace               Procedure(StringTheory pText, string pRegex,  string pReplacement, long pStart), long, proc
  replace               Procedure(StringTheory pText, *string pRegex, string pReplacement, long pStart), long, proc
  replace               Procedure(StringTheory pText, StringTheory pRegex, string pReplacement, long pStart=1), long, proc
  ! the following one does the actual work
  replace               Procedure(StringTheory pText, string pReplacement, long pStart=1), long, proc  ! uses precompiled regex

PARAMETERS

  pText          The StringTheory object to modify
  pRegex         The pattern to search for
  pReplacement   The replacement template (see Appendix G)
  pStart         1-based position to start replacing from (you usually set to 1).
                 The text before pStart is kept as it is.

NOTES
  - Always give pStart when the pattern is in a string. With only three values,
    as in regex.replace(st, '\d+', '1'), Clarion takes '\d+' for the replacement
    and '1' for the start position, and uses the pattern compiled last.
  - A STRING variable is filled with spaces up to its full length, and they are
    put into the text too. Use clip() when the replacement is in a STRING:
    regex.replace(st, '\d+', clip(newText), 1)
  - The replacement template is pre-compiled into a binary token list before
    the search loop begins, so substitution tokens ($1, ${name}, etc.) are
    parsed only once, not once per match.
  - Replacement proceeds left to right. The search position advances past
    the end of each match before looking for the next one, ensuring no match
    is replaced more than once.
  - After a match of no length the search goes on one character further (the
    same in matchAll and split): a* replaced by - in 'baaac' gives '-b--c-'.
    A CR LF counts as one character here.
  - The pattern is compiled on the first call; subsequent calls with the same
    pattern string reuse the cached compilation.
  - If the pattern does not match anywhere in the text, replace() returns 0
    immediately without building the replacement template, avoiding unnecessary
    work on non-matching calls.
  - When \K is used in the pattern, the prefix matched before \K is preserved
    in the output; only the portion from the \K position onward is replaced.
  - After replace() the groups are empty: getGroup() returns ''. (The text
    they pointed into has been replaced.)

EXAMPLE -- swap first and last name

  st.setValue('Smith, John; Jones, Mary; Brown, David')
  regex.replace(st, '(\w+), (\w+)', '$2 $1', 1)
  ! Result: 'John Smith; Mary Jones; David Brown'

EXAMPLE -- replace only what follows a fixed prefix, leaving prefix intact

  st.setValue('ID-12345 and ID-67890')
  regex.replace(st, 'ID-\K\d+', 'XXXXX', 1)
  ! Result: 'ID-XXXXX and ID-XXXXX'

See Appendix G for the complete replacement template syntax reference.
```

## 4.6 Group Access Methods

### `getGroup(pIndex) -> string`

```
Returns the text captured by group number pIndex after a findPos(), match(),
or matchPositions() call.

  regex.getGroup(long pIndex), string

- pIndex is 0-based: getGroup(0) = full match, getGroup(1) = first group.
- Returns '' if the group did not participate in the match.
- Returns '' if pIndex is out of range.
- Read the groups before you change the text. VitRegex keeps only the places
  where the groups were found, not a copy of them. If you change the
  StringTheory you searched in and then call getGroup(), getNamedGroup() or
  debugInfo(), you get whatever stands at those places now - or
  nothing, when the memory of a long text has gone back to Windows. lastError
  then says so.

EXAMPLE

  regex.findPos('2026-02-06', '(\d+)-(\d+)-(\d+)', 1)
  message(regex.getGroup(0))   ! => '2026-02-06'
  message(regex.getGroup(1))   ! => '2026'
  message(regex.getGroup(2))   ! => '02'
  message(regex.getGroup(3))   ! => '06'
```

- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

### `getGroupIndex(pName) -> long`

```
Returns the 1-based group number for a named group, or 0 if not found.

  regex.getGroupIndex(string  pName), long
  regex.getGroupIndex(*string pName), long

EXAMPLE

  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  idx = regex.getGroupIndex('year')   ! => 1
```

- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

### `getNamedGroup(pName) -> string`

```
Returns the captured text for the named group, or '' if it did not match.

  regex.getNamedGroup(string       pName), string
  regex.getNamedGroup(*string      pName), string
  regex.getNamedGroup(StringTheory pName), string

Where multiple groups share the same name (e.g. across alternation branches),
the first of them that took part in the match is returned (its text may be
empty). \k<name> in the pattern means the same group.

EXAMPLE

  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  regex.findPos('Today is 2026-02-06', 1)
  message(regex.getNamedGroup('year'))    ! => '2026'
  message(regex.getNamedGroup('month'))   ! => '02'
  message(regex.getNamedGroup('day'))     ! => '06'
```

## 4.7 Utility Methods

### `debugInfo(pSt, pTrace, pLog, pFileName)`

```
Generates a detailed diagnostic dump of the compiled pattern and current
match state. Useful when debugging unexpected matching behaviour.

  regex.debugInfo(StringTheory pSt, bool pTrace=true, bool pLog=true,
                  <string pFileName>)

PARAMETERS

  pSt         Receives the complete diagnostic text
  pTrace      TRUE: write each line to the Clarion trace log (default TRUE)
  pLog        TRUE: save to a text file (default TRUE)
  pFileName   Optional prefix for the output filename.
              Default: 'RegexDebug <timestamp>.txt'
              The date, the time and .txt are added to it. The file is made in
              the current folder. For another folder give the whole path, as
              in 'C:\logs\myregex'. The folder must exist.

OUTPUT INCLUDES
  - The compiled pattern string, or a line that says no pattern is compiled
  - The message in lastError, and whether the last search reached a limit
  - A table of all tokens: index, type code, group ID, value, group name,
    quantMin/Max, isLazy, isAtomic, and the modes in force for the token
    (i, s and m, as in (?i), (?s) and (?m)). Brackets that only group are not
    in the table: (?:abc) is shown as the literal abc, and (?:\w)+ as \w with
    the quantifier 1,inf.
  - All match group queue entries with startPos, endPos, and captured text
  - Named group assignments

WHEN TO USE
  - When a pattern produces unexpected matches or non-matches
  - When investigating performance on a specific input
  - When sharing a bug report -- include the debugInfo output
```

THE OTHER METHODS IN VitRegex.inc

```
VitRegex.inc declares many more methods than this section describes, among
them tryMatch(), freePatterns(), simplifyGroups(), linkPatterns(), the
analyse...() and lookbehind...() methods, checkChar(), isWordChar(), pad(),
timeStamp(), getStFromPool() and returnStToPool(), and the class VitDynaLong.
They are the engine's own. Do not call them from your program: they rely on
what compileRegex() and findPos() have set up, and they can change in any
version.
```
