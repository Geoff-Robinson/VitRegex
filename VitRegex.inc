!===============================================================================
! VitRegex.inc - Powerful Regular Expression Engine for Clarion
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
! THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY of ANY KIND, EXPRESS OR
! IMPLIED, INCLUDING BUT not LIMITED to THE WARRANTIES of MERCHANTABILITY,
! FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
! THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
! LIABILITY, WHETHER IN AN ACTION of CONTRACT, TORT OR OTHERWISE, ARISING
! FROM, OUT of OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
! IN THE SOFTWARE.
!
!===============================================================================
! requires Capesoft's stringTheory
!===============================================================================
! version 2026-02-06 initial beta 1
!   warning: BETA - a) things including interfaces and methods may/will change
!                   b) more testing required
!                   c) please notify the author of any bugs found along with
!                      a test case demonstrating the bug.
!                   d) I have found regex101.com to be good for checking results
!
!===============================================================================
!
! QUEUE INDEXING CONVENTIONS
! --------------------------
! matchGroups Queue:
!   Position [1] = Group 0 (the full/complete match)
!   Position [2] = Group 1 (first capturing group)
!   Position [3] = Group 2 (second capturing group)
!   etc.
!
! groupNames Queue (StringTheory lines):
!   Line [1] = Name for Group 1 (not Group 0 - Group 0 has no name)
!   Line [2] = Name for Group 2
!   Line [3] = Name for Group 3
!   etc.
!   Note: Padded with empty lines to maintain alignment with groupID
!
! IMPORTANT: When accessing groups:
!   - GetGroup(0) retrieves full match from matchGroups[1]
!   - GetGroup(1) retrieves group 1 from matchGroups[2]
!   - Named group lookup: groupNames[groupID] gives name for that groupID
!
!===============================================================================

!-------------------------------------------------------------------------------
! patternQType - Compiled Pattern Storage
!-------------------------------------------------------------------------------
! Stores the tokenized/compiled representation of the regex pattern.
! Each token represents one element of the regex (literal, quantifier, group, etc.)
!-------------------------------------------------------------------------------
patternQType     QUEUE,TYPE
tokenType         string(1)        ! Single character token type identifier (see TOKEN TYPES below)
value             &StringTheory    ! The actual value/content of this token
quantMin          long             ! Minimum repetitions for quantifiers (default 1)
quantMax          long             ! Maximum repetitions for quantifiers (-1 = infinite, default 1)
isNegated         BOOL             ! true if this is a negated character class [^...]
isLazy            BOOL             ! true if quantifier is lazy (*?, +?, ??, {n,m}?)
groupID           long             ! Capturing group ID (0 = non-capturing, >0 = capturing group number)
caseInsensitive   BOOL             ! true if (?i) mode active when this token compiled
isAtomic          BOOL             ! true if possessive quantifier (*+, ++, ?+, {n,m}+) or atomic group (?>)
                end

!-------------------------------------------------------------------------------
! TOKEN TYPES (tokenType field values):
!-------------------------------------------------------------------------------
! 'L' = Literal character (e.g., 'a', 'b', '1', etc.)
! 'A' = Any character (.) - matches any char except newline (unless dotAll mode)
! 'D' = Digit (\d) - matches [0-9]
! 'W' = Word character (\w) - matches [a-zA-Z0-9_]
! 'S' = Whitespace (\s) - matches space, tab, CR, LF
! 'H' = Horizontal whitespace (\h) - matches space, tab, non-breaking space
! 'I' = Vertical whitespace (\v) - matches LF, VT, FF, CR
! 'X' = Non-digit (\D) - matches anything except [0-9]
! 'Y' = Non-word character (\W) - matches anything except [a-zA-Z0-9_]
! 'Z' = Non-whitespace (\S) - matches anything except whitespace
! 'C' = Character class ([...]) - value contains the class definition
! 'G' = Group delimiter - value is '(' or ')'
! 'Q' = Assertion (lookahead/lookbehind) - value indicates type ('=', '!', '<=', '<!')
! 'R' = Backreference (\1-\9 or \k<name>) - value is the group number to reference
! 'N' = Start anchor (^)
! 'E' = End anchor ($)
! 'B' = Word boundary (\b)
! 'V' = Non-word boundary (\B)
! 'O' = Alternation operator (|)
!-------------------------------------------------------------------------------

!-------------------------------------------------------------------------------
! matchGroupQType - Match Group Results
!-------------------------------------------------------------------------------
! Stores the start/end positions for each captured group in a successful match.
! Position [1] is always Group 0 (full match).
! Position [2] is Group 1, etc.
!-------------------------------------------------------------------------------
matchGroupQType QUEUE,TYPE
startPos          long             ! Starting position in text (1-based, 0 = not matched)
endPos            long             ! Ending position in text (inclusive)
groupID           long             ! The group ID this entry represents (0 = full match)
                end

!-------------------------------------------------------------------------------
! groupStackQType - Backtracking Stack for Nested Groups
!-------------------------------------------------------------------------------
! Used during matching to track nested group state for backtracking.
! Pushed when entering a group, popped when exiting successfully.
! Restored on backtrack failures.
!-------------------------------------------------------------------------------
groupStackQType  QUEUE,TYPE
groupID           long             ! Which group this stack entry belongs to
startTextPos      long             ! Text position where this group started matching
startPatternPos   long             ! Pattern position of the opening '('
                 end

!-------------------------------------------------------------------------------
! stPoolQType - stringTheory Object Pool
!-------------------------------------------------------------------------------
! Memory optimization: reuses stringTheory objects instead of constantly
! allocating/deallocating them during pattern compilation.
!-------------------------------------------------------------------------------
stPoolQType      QUEUE,TYPE
st                &StringTheory    ! Pooled stringTheory object
                 end


!===============================================================================
! VitRegex CLASS - Main Regular Expression Engine
!===============================================================================
VitRegex         CLASS,TYPE,MODULE('VitRegex.clw'),LINK('VitRegex.clw',stringTheoryLinkMode),DLL(stringTheoryDLLMode)

!-------------------------------------------------------------------------------
! Class Data Members
!-------------------------------------------------------------------------------
patterns           &patternQType     ! Compiled pattern tokens
matchGroups        &matchGroupQType  ! Captured group results (matchGroups[1]=Group 0, [2]=Group 1, etc.)
groupStack         &groupStackQType  ! Stack for handling recursive group backtracking
stPool             &stPoolQType      ! Object pool for stringTheory instances
compiledPattern    &StringTheory     ! The original regex pattern that was compiled
lastError          &StringTheory     ! Last error message from compilation or matching
stTmp              &StringTheory     ! Temporary stringTheory for internal use
GroupNames         &StringTheory     ! Named groups storage (uses lines queue: [1]=name for Group 1, [2]=Group 2, etc.)
matchedText        &string           ! Reference to the text that was matched (for backreferences)
compilerRetCode    bool              ! Last compilation result (true = success)
groupCounter       long              ! Counter for assigning group IDs during compilation
caseInsensitive    bool              ! Global case-insensitive mode flag (set by (?i))
multiLine          bool              ! Multiline mode flag (set by (?m)) - ^ and $ match line boundaries
dotAll             bool              ! DotAll mode flag (set by (?s)) - . matches newlines
extendedMode       bool              ! Extended mode flag (set by (?x)) - ignore whitespace and allow comments

!-------------------------------------------------------------------------------
! Lifecycle Methods
!-------------------------------------------------------------------------------
Construct              Procedure()                              ! Constructor - initializes all queues and objects
Destruct               Procedure()                              ! Destructor - cleans up all allocated memory
Start                  Procedure()                              ! Resets all state for a new pattern compilation

!-------------------------------------------------------------------------------
! Compilation Methods
!-------------------------------------------------------------------------------
CompileRegex           Procedure(*string pattern), BOOL         ! Compiles a regex pattern into internal token format
CompileRegex           Procedure(string pattern), BOOL          ! Overload for value parameter
CompileRegex           Procedure(StringTheory pattern), BOOL    ! Overload for stringTheory parameter

!-------------------------------------------------------------------------------
! Internal Compilation Support
!-------------------------------------------------------------------------------
FreePatterns           Procedure()                              ! Releases all pattern tokens and returns stringTheory objects to pool
InitialiseMatchGroups  Procedure()                              ! Resets match group positions (keeps groupID intact)

!-------------------------------------------------------------------------------
! Matching Methods
!-------------------------------------------------------------------------------
! All Match methods return the 1-based position where the match was found (0 = no match)
!-------------------------------------------------------------------------------
Match                  Procedure(StringTheory pSt, string pRegex, long pStart=1), long           ! Compile pattern and match
Match                  Procedure(stringTheory pSt, *string pRegex, long pStart=1), long          ! Overload
Match                  Procedure(stringTheory pSt, stringTheory pRegex, long pStart=1), long     ! Overload
Match                  Procedure(StringTheory pSt, long pStart=1), long                          ! Match using pre-compiled pattern
Match                  Procedure(*string pText, long pStart=1), long                             ! Match string using pre-compiled pattern

!-------------------------------------------------------------------------------
! Core Matching Engine (RECURSIVE)
!-------------------------------------------------------------------------------
! This is the heart of the regex engine. It uses recursive backtracking to
! try all possible match paths until it finds a match or exhausts all options.
!
! ALGORITHM OVERVIEW:
! 1. Check if we've reached the end of pattern (success case)
! 2. Get current pattern token
! 3. Handle special cases:
!    - Zero-width assertions (lookahead/lookbehind)
!    - Groups (opening/closing brackets)
!    - Backreferences
!    - Alternation
! 4. Handle quantifiers (greedy, lazy, possessive)
! 5. Handle simple matches (literals, character classes, anchors)
! 6. On failure, try next alternation branch if available
!-------------------------------------------------------------------------------
TryMatch               Procedure(*string pText, long textPos, long patternPos=1, long patternEnd=0), BOOL

!-------------------------------------------------------------------------------
! MatchAll Methods
!-------------------------------------------------------------------------------
! Finds ALL occurrences of the pattern in the text.
! Results are stored in pText's lines queue.
! Returns the number of matches found.
!
! pPositions mode:
!   false = stores matched text strings
!   true = stores position pairs (startPos, endPos)
!
! pGroupNumber:
!   0 = return full matches (Group 0)
!   N = return only Group N captures
!-------------------------------------------------------------------------------
MatchAll               Procedure(StringTheory pText, *string pGroupName, bool pPositions=false), long
MatchAll               Procedure(StringTheory pText, string pGroupName, bool pPositions=false), long
MatchAll               Procedure(StringTheory pText, long pStart=1, bool pPositions=false, long pGroupNumber=0),long

!-------------------------------------------------------------------------------
! Group Access Methods
!-------------------------------------------------------------------------------
! REMEMBER THE INDEXING:
!   GetGroup(0) returns the full match (stored in matchGroups[1])
!   GetGroup(1) returns first group (stored in matchGroups[2])
!   GetGroup(N) returns Nth group (stored in matchGroups[N+1])
!-------------------------------------------------------------------------------
GetGroupIndex          Procedure(string pName), long            ! Returns group number for a named group (0 if not found)
GetGroupIndex          Procedure(*string pName), long           ! Overload
GetGroup               Procedure(long pIndex),string            ! Returns captured text for group N (0-based index)

GetNamedGroup          Procedure(*string pName), string         ! Returns captured text for named group
GetNamedGroup          Procedure(string pName), string          ! Overload
GetNamedGroup          Procedure(StringTheory pName), string    ! Overload

!-------------------------------------------------------------------------------
! Replace Methods
!-------------------------------------------------------------------------------
! Replaces all matches in pText with pReplacement string.
! Replacement can include:
!   $0 or $& = full match
!   $1-$9 = captured groups
!   ${name} = named groups
! Returns the number of replacements made.
!-------------------------------------------------------------------------------
Replace                Procedure(StringTheory pText, string pRegex, string pReplacement,long pStart=1), long
GetSubstitution        Procedure(*string pTemplate),string      ! Internal: processes replacement template with group substitutions

!-------------------------------------------------------------------------------
! Character Classification Methods
!-------------------------------------------------------------------------------
! These implement the character class checks for escape sequences
!-------------------------------------------------------------------------------
isDigit                Procedure(String pChar),BOOL             ! \d - matches [0-9]
isWordChar             Procedure(String pChar),BOOL             ! \w - matches [a-zA-Z0-9_]
isWhiteSpace           Procedure(String pChar),BOOL             ! \s - matches space, tab, CR, LF
isHorizontalWhitespace Procedure(String pChar),BOOL             ! \h - matches space, tab, non-breaking space
isVerticalWhitespace   Procedure(String pChar),BOOL             ! \v - matches LF, VT, FF, CR

!-------------------------------------------------------------------------------
! Pattern Matching Support
!-------------------------------------------------------------------------------
CheckChar              Procedure(string pChar, string pTokenType, long patternPos),BOOL  ! Tests if character matches token

!-------------------------------------------------------------------------------
! Pattern Navigation Helpers
!-------------------------------------------------------------------------------
! These methods navigate through the compiled pattern structure
!-------------------------------------------------------------------------------
GetNextAlt             Procedure(long pStart, long pEnd), long  ! Finds next alternation (|) at same nesting level
GetMatchingBracket     Procedure(long pStart), long             ! Finds closing ) for an opening ( (or vice versa)
GetEndOfAltLevel       Procedure(long pStart, long pEnd), long  ! Finds end of current alternation level

!-------------------------------------------------------------------------------
! Debugging and Utility
!-------------------------------------------------------------------------------
DebugInfo              Procedure(stringTheory pSt, bool pTrace=true, bool pLog=true, <string pFileName>)  ! Dumps pattern info

Pad                    Procedure(stringTheory pText, long pLen),string   ! Pads text to specified length
Pad                    Procedure(string pText, long pLen),string         ! Overload
Pad                    Procedure(*string pText, long pLen),string        ! Overload
timeStamp              Procedure(),string                                ! Returns formatted timestamp string

!-------------------------------------------------------------------------------
! Object Pool Management
!-------------------------------------------------------------------------------
getStFromPool          Procedure(),*stringTheory               ! Gets a stringTheory object from pool (or creates new)
addStToPool            Procedure(stringTheory pSt)             ! Returns a stringTheory object to the pool
 end
