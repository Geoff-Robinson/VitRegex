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
MEMBER

  Include('VitRegex.inc'),ONCE
  Include('stringTheory.inc'),ONCE

  Map
  end

!===============================================================================
! VitRegex.Construct - Constructor
!===============================================================================
! Initializes all queues and stringTheory objects.
!===============================================================================
VitRegex.Construct Procedure()
!===============================================================================
  code
  self.stPool           &= new stPoolQType        ! Object pool for stringTheory reuse
  self.patterns         &= new patternQType       ! Compiled pattern tokens
  self.matchGroups      &= new matchGroupQType    ! Match results (remember: [1]=Group 0, [2]=Group 1, etc.)
  self.groupStack       &= new groupStackQType    ! Backtracking stack
  self.lastError        &= new stringTheory       ! Error messages
  self.compiledPattern  &= new stringTheory       ! Stores original pattern
  self.stTmp            &= new stringTheory       ! Temp workspace
  self.GroupNames       &= new stringTheory       ! Named groups ([1]=name for Group 1, [2]=Group 2, etc.)

!===============================================================================
! VitRegex.Destruct - Destructor
!===============================================================================
! Cleans up all allocated memory.
! IMPORTANT: Disposes stPool LAST to ensure pattern values are returned first.
!===============================================================================
VitRegex.Destruct Procedure()
!===============================================================================
x long,auto
  code
  ! Free pattern values (RETURNS stringTheory objects to pool)
  self.freePatterns()
  dispose(self.patterns)

  ! Dispose queues
  dispose(self.matchGroups)
  dispose(self.groupStack)

  ! Dispose stringTheory objects
  dispose(self.lastError)
  dispose(self.compiledPattern)
  dispose(self.stTmp)
  dispose(self.GroupNames)

  ! Clear out stPool LAST (after all pattern values returned)
  loop x = 1 to records(self.stPool)
    get(self.stPool,x)
    dispose(self.stPool.st)
  end
  dispose(self.stPool)

!===============================================================================
! VitRegex.FreePatterns - Release Pattern Memory
!===============================================================================
! RETURNS all stringTheory objects in patterns to the pool for reuse.
! This is a memory optimization to avoid constant allocation/deallocation.
!===============================================================================
VitRegex.FreePatterns  Procedure()
!===============================================================================
x long,auto
  code
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)
    ! Return the stringTheory to the pool (don't dispose it)
    if not self.patterns.value &= null then self.addStToPool(self.patterns.value).
  end
  free(self.patterns)

!===============================================================================
! VitRegex.InitialiseMatchGroups - Reset Match Positions
!===============================================================================
! Clears startPos and endPos but KEEPS groupID intact.
! Used before each match attempt to reset state while preserving structure.
!===============================================================================
VitRegex.InitialiseMatchGroups  Procedure()
!===============================================================================
x             long,auto
  code
  loop x = 1 to records(self.matchGroups)
    get(self.matchGroups, x)
    self.matchGroups.startPos = 0   ! Reset to "not matched"
    self.matchGroups.endPos = 0     ! Reset to "not matched"
    put(self.matchGroups)
  end

!===============================================================================
! VitRegex.Start - Reset All State
!===============================================================================
! Prepares the engine for a new pattern compilation.
! Clears all previous state including patterns, groups, and mode flags.
!===============================================================================
VitRegex.Start  Procedure()
!===============================================================================
  code
  self.freePatterns()            ! Return stringTheory objects to pool
  free(self.matchGroups)         ! Clear match results
  free(self.groupStack)          ! Clear backtracking stack

  self.compiledPattern.free()    ! Clear stored pattern
  self.lastError.free()          ! Clear errors
  self.groupNames.freeLines()    ! Clear named groups

  ! Reset counters and flags
  self.groupCounter = 0
  self.caseInsensitive = false
  self.multiLine = false
  self.dotAll    = false
  self.extendedMode = false

!===============================================================================
! VitRegex.CompileRegex (overloads)
!===============================================================================
! These convert different parameter types to *string before calling main compile
!===============================================================================
VitRegex.CompileRegex  Procedure(string pRegex)
!===============================================================================
  code
  return self.CompileRegex(pRegex)

VitRegex.CompileRegex  Procedure(stringTheory pRegex)
  code
  return self.CompileRegex(pRegex.getValuePtr())

!===============================================================================
! VitRegex.CompileRegex - Main Pattern Compiler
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
VitRegex.CompileRegex  Procedure(*string pRegex)
!===============================================================================
x                        long, auto
y                        long, auto
len                      long, auto
c                        string(1)
b                        byte,over(c)
tokenType                string(1)
tokenValue               stringTheory,static,thread
inEscapeSequence         long(false)
bracketCount             long
quantend                 long
quantMin                 long
quantMax                 long
isLazy                   bool
isAtomic                 bool
thisGroupID              long
thisGroupName            stringTheory,static,thread
isCapturing              bool
isAssertion              bool
assertionType            string(3)
foundGroup               long
nameEnd                  long
  code
  len = len(clip(pRegex))
  self.stTmp.trace('================================')
  self.stTmp.trace('[VitRegex] Compiling pRegex: ' & pRegex)

  ! Validate input
  if ~len or ~pRegex
    self.lastError.setValue('Empty Regex sent to compile')
    self.compilerRetCode = false
    return false
  end

  ! Check if already compiled (optimization)
  if self.compiledPattern.getValue() = pRegex then return self.compilerRetCode.

  ! Reset all state
  self.Start()

  ! Create matchGroups[1] for Group 0 (the full match)
  clear(self.matchGroups)
  add(self.matchGroups)    ! Position [1] = Group 0

  !-----------------------------------------------------------------------------
  ! MAIN COMPILATION loop - Process each character
  !-----------------------------------------------------------------------------
  loop x = 1 to len
    c = pRegex[x]

    ! Initialize token variables for this character
    tokenType = ''
    tokenValue.free()
    thisGroupID = 0
    thisGroupName.free()
    isCapturing = true
    isAtomic = false
    isAssertion = false
    assertionType = ''
    quantMin = 1                                             ! Default: match exactly once
    quantMax = 1                                             ! Default: match exactly once
    isLazy = false

    !---------------------------------------------------------------------------
    ! ESCAPE SEQUENCE PROCESSING
    !---------------------------------------------------------------------------
    ! Handles backslash sequences like \d, \w, \s, \xNN, \k<name>, etc.
    !---------------------------------------------------------------------------
    if inEscapeSequence
      case b                                                 ! b is effectively val(c) as it is a byte over string(1)
      ! Digit class: \d matches [0-9]
      of 100 ; tokenType = 'D' ; tokenValue.setValue('\d')   ! 'd'

      ! Word char class: \w matches [a-zA-Z0-9_]
      of 119 ; tokenType = 'W' ; tokenValue.setValue('\w')   ! 'w'

      ! Whitespace class: \s matches space, tab, CR, LF
      of 115 ; tokenType = 'S' ; tokenValue.setValue('\s')   ! 's'

      ! Word boundary: \b (zero-width assertion)
      of 98 ; tokenType = 'B' ; tokenValue.setValue('\b')    ! 'b'

      ! NEGATED versions (uppercase)
      of 68 ; tokenType = 'X' ; tokenValue.setValue('\D')    ! 'D'  ! Non-digit
      of 87 ; tokenType = 'Y' ; tokenValue.setValue('\W')    ! 'W'  ! Non-word
      of 83 ; tokenType = 'Z' ; tokenValue.setValue('\S')    ! 'S'  ! Non-whitespace
      of 66 ; tokenType = 'V' ; tokenValue.setValue('\V')    ! 'B'  ! Non-word boundary

      ! Backreferences: \1 through \9
      of 49 to 57 ; tokenType = 'R' ; tokenValue.setValue(c) ! '1' to '9'

      ! Horizontal whitespace: \h matches space, tab, NBSP
      of 104 ; tokenType = 'H' ; tokenValue.setValue('\h')   ! 'h'

      ! Vertical whitespace: \v matches LF, VT, FF, CR
      of 118 ; tokenType = 'I' ; tokenValue.setValue('\v')   ! 'v'

      !-------------------------------------------------------------------------
      ! Hex Escape: \xNN
      !-------------------------------------------------------------------------
      ! Converts hex digits to character: \x41 = 'A'
      ! Evaluates '0NNh' as Clarion hex literal, then converts to char
      !-------------------------------------------------------------------------
      of 120                                                 ! 'x'
        if x + 2 <= len
          tokenType = 'L'                                    ! Literal character
          ! Evaluates hex string '0NNh' to integer, then converts to char
          tokenValue.setValue(chr(evaluate('0' & pRegex[x+1 : x+2] & 'h')))
          x += 2                                             ! Skip the two hex digits
        else
          ! Invalid hex escape - treat as literal 'x'
          tokenType = 'L' ; tokenValue.setValue('x')
        end

      !-------------------------------------------------------------------------
      ! Named Backreference: \k<name>
      !-------------------------------------------------------------------------
      ! References a previously captured named group
      ! Syntax: \k<groupname>
      !-------------------------------------------------------------------------
      of 107 ! 'k'
        if x + 1 <= len and pRegex[x+1] = '<<'
          nameEnd = self.stTmp.FindChar('>', x+2,,pRegex)
          if nameEnd > x+2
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
              ! Named group not found - compilation error
              self.lastError.setValue('Named backreference not found: ' & thisGroupName.getValue())
              self.compilerRetCode = false
              return false
            end
            thisGroupName.free()
          else
            ! No closing > found - treat as literal
            tokenType = 'L'
            tokenValue.setValue('k')
          end
        else
          ! Not followed by < - treat as literal
          tokenType = 'L'
          tokenValue.setValue('k')
        end

      ! All other escaped characters become literals
      else
        tokenType = 'L'
        tokenValue.setValue(c)
      end
      inEscapeSequence = false

    else
      !-------------------------------------------------------------------------
      ! EXTendED MODE HANDLING: (?x)
      !-------------------------------------------------------------------------
      ! In extended mode:
      ! - Whitespace is ignored (unless escaped or in character class)
      ! - # starts a comment that continues to end of line
      ! This allows more readable regex patterns
      !-------------------------------------------------------------------------
      if self.extendedMode
        ! Skip whitespace characters
        if self.isWhiteSpace(c) then cycle.

        ! Handle comments: # to end of line
        if c = '#'
          loop while x < len
            x += 1
            ! Stop at CR or LF
            if val(pRegex[x]) = 13 or val(pRegex[x]) = 10 then break.
          end
          cycle
        end
      end

      !-------------------------------------------------------------------------
      ! QUANTIFIERS: * + ? {n,m}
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
      case b                ! val(c)
      of 42 orof 43 orof 63 ! '*' orof '+' orof '?'
        y = records(self.patterns)
        if y > 0
          ! Modify the PREVIOUS token's QUANTIFIERs
          get(self.patterns, y)
          case b            !val(c)
          of 42 ; self.patterns.quantMin = 0 ; self.patterns.quantMax = -1 ! '*'  ! -1 means infinite
          of 43 ; self.patterns.quantMin = 1 ; self.patterns.quantMax = -1 ! '+'  ! -1 means infinite
          of 63 ; self.patterns.quantMin = 0 ; self.patterns.quantMax = 1  ! '?'
          end

          ! Check for lazy (?) or possessive (+) modifier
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
        end
        cycle                                         ! Don't create a new token for QUANTIFIERs

      !-------------------------------------------------------------------------
      ! COUNTED QUANTIFIER: {n,m}
      !-------------------------------------------------------------------------
      ! {n} = exactly n times
      ! {n,} = n or more times
      ! {n,m} = between n and m times
      ! Can be made lazy with ? or possessive with +
      !-------------------------------------------------------------------------
      of 123                                          ! this is '{{' where {{ represents a single {
        loop quantend = x+1 to len
          if pRegex[quantend] <> '}' then cycle.      ! Find closing }
          if quantend > x+1
            ! Extract the QUANTIFIER value(s)
            tokenValue.setValue(pRegex[x+1 : quantend-1])
            tokenValue.split(',',,,,st:clip,st:left)  ! Split on comma

            y = records(self.patterns)
            if y > 0
              ! Note we modify the PREVIOUS token
              get(self.patterns, y)

              ! First number is the minimum
              self.patterns.quantMin = tokenValue.getLine(1)

              ! Handle the different forms
              case tokenValue.records()
              of 1  ! {n} - exact count
                self.patterns.quantMax = self.patterns.quantMin
              of 2  ! {n,m} or {n,}
                self.patterns.quantMax = tokenValue.getLine(2)
                if ~self.patterns.quantMax then self.patterns.quantMax = -1. ! {n,} means infinite
              end

              x = quantend

              ! Check for lazy or possessive modifier
              if x < len and pRegex[quantend+1] = '?'
                self.patterns.isLazy = true
                x += 1
              elsif x < len and pRegex[quantend+1] = '+'
                self.patterns.isAtomic = true
                x += 1
              end
              put(self.patterns)
            end
          end
          break
        end
        cycle

      !-------------------------------------------------------------------------
      ! BACKSLASH: Start escape sequence
      !-------------------------------------------------------------------------
      of 92 ; inEscapeSequence = true                    ! '\'

      !-------------------------------------------------------------------------
      ! DOT: Match any character (except newline unless (?s) mode)
      !-------------------------------------------------------------------------
      of 46 ; tokenType = 'A' ; tokenValue.setValue('.') ! <dot>

      !-------------------------------------------------------------------------
      ! CHARACTER CLASS: [...]
      !-------------------------------------------------------------------------
      ! [abc] = match a, b, or c
      ! [^abc] = match anything except a, b, or c
      ! [a-z] = match any letter from a to z
      ! Special chars lose meaning inside [...] except ^ at start and -
      !-------------------------------------------------------------------------
      of 91                                              ! '['
        y = x
        ! Find the closing ]
        loop
          y = self.stTmp.FindChar(']', y+1,,pRegex)
          if ~y then break.                              ! No closing ] found
          if pRegex[y-1] = '\' then cycle.               ! Escaped ] - keep looking
          break
        end
        if y and y > x+1
          ! Create character class token
          tokenType = 'C'
          tokenValue.setValue(pRegex[x+1 : y-1])         ! Everything between [ and ]
          x = y
        else
          ! No closing ] - treat [ as literal
          tokenType = 'L'
          tokenValue.setValue('[')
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
      ! (?<name> = named capturing group
      ! (?i) = case insensitive mode
      ! (?m) = multiline mode
      ! (?s) = dotall mode
      ! (?x) = extended mode
      ! (?-i) = turn off case insensitive
      !-------------------------------------------------------------------------
      of 40 ! '('
        if x + 2 <= len and pRegex[x+1] = '?'
          ! Special construct starting with (?
          case val(pRegex[x+2])
          !---------------------------------------------------------------------
          ! NON-CAPTURING GROUP: (?:...)
          !---------------------------------------------------------------------
          of 58 ; isCapturing = false ; x += 2                   ! <colon>

          !---------------------------------------------------------------------
          ! ATOMIC GROUP: (?>...)
          !---------------------------------------------------------------------
          ! Once matched, no backtracking into this group allowed
          !---------------------------------------------------------------------
          of 62 ; isCapturing = false ; isAtomic = true ; x += 2 ! '>'

          !---------------------------------------------------------------------
          ! INLINE MODifIERS: Change matching mode
          !---------------------------------------------------------------------
          ! These affect all subsequent pattern elements
          !---------------------------------------------------------------------
          of 105 ! 'i'  ! Case insensitive mode
            self.caseInsensitive = true
            x += 2
            if x+1 <= len and pRegex[x+1] = ')' then x += 1.
            cycle
          of 109 ! 'm'  ! Multiline mode (^ and $ match line boundaries)
            self.multiLine = true
            x += 2
            if x+1 <= len and pRegex[x+1] = ')' then x += 1.
            cycle
          of 115 ! 's'  ! DotAll mode (. matches newlines)
            self.dotAll = true
            x += 2
            if x+1 <= len and pRegex[x+1] = ')' then x += 1.
            cycle
          of 120 ! 'x'  ! Extended mode (ignore whitespace, allow comments)
            self.extendedMode = true
            x += 2
            if x+1 <= len and pRegex[x+1] = ')' then x += 1.
            cycle

          !---------------------------------------------------------------------
          ! TURN ofF MODifIERS: (?-i) (?-m) etc.
          !---------------------------------------------------------------------
          of 45  ! '-'
            if x + 3 <= len
              if pRegex[x+3] = 'i'
                self.caseInsensitive = false
                x += 3
                if x+1 <= len and pRegex[x+1] = ')' then x += 1.
                cycle
              elsif pRegex[x+3] = 'm'
                self.multiLine = false
                x += 3
                if x+1 <= len and pRegex[x+1] = ')' then x += 1.
                cycle
              elsif pRegex[x+3] = 's'
                self.dotAll = false
                x += 3
                if x+1 <= len and pRegex[x+1] = ')' then x += 1.
                cycle
              elsif pRegex[x+3] = 'x'
                self.extendedMode = false
                x += 3
                if x+1 <= len and pRegex[x+1] = ')' then x += 1.
                cycle
              end
            end

          !---------------------------------------------------------------------
          ! POSITIVE LOOKAHEAD: (?=...)
          !---------------------------------------------------------------------
          ! Matches if pattern ahead matches, but doesn't consume characters
          !---------------------------------------------------------------------
          of 61   ! '='
            isAssertion = true
            assertionType = '='
            x += 2

          !---------------------------------------------------------------------
          ! NEGATIVE LOOKAHEAD: (?!...)
          !---------------------------------------------------------------------
          ! Matches if pattern ahead does not match
          !---------------------------------------------------------------------
          of 33   ! '!'
            isAssertion = true
            assertionType = '!'
            x += 2

          !---------------------------------------------------------------------
          ! LOOKBEHIND AND NAMED GROUPS: (?<...
          !---------------------------------------------------------------------
          ! (?<=...) = positive lookbehind
          ! (?<!...) = negative lookbehind
          ! (?<name>...) = named capturing group
          !---------------------------------------------------------------------
          of 60  ! < or '<<' where << represents a single <
            if x + 3 <= len
              if pRegex[x+3] = '=' or pRegex[x+3] = '!'
                ! Lookbehind assertion
                isAssertion = true
                assertionType = '<<' & pRegex[x+3]                  ! '<=' or '<!'
                x += 3
              else
                ! Named capturing group: (?<name>...)
                y = x+2
                loop
                  y = self.stTmp.FindChar('>', y+1,,pRegex)
                  if ~y then break.                                 ! No closing >
                  if pRegex[y-1] = '\' then cycle.                  ! Escaped >

                  ! Extract the group name
                  thisGroupName.setValue(pRegex[x+3 : y-1])
                  isCapturing = true
                  x = y
                  self.stTmp.trace('[Compile] Found Named Group: ' & thisGroupName.getValue())
                  break
                end
              end
            end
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

      !-------------------------------------------------------------------------
      ! CLOSING PARENTHESIS: )
      !-------------------------------------------------------------------------
      of 41 ! ')'
        if bracketCount > 0
          tokenType = 'G'
          tokenValue.setValue(')')
          bracketCount -= 1
        else
          ! Unmatched ) - treat as literal
          tokenType = 'L'
          tokenValue.setValue(')')
        end

      !-------------------------------------------------------------------------
      ! ANCHORS
      !-------------------------------------------------------------------------
      of 94 ; tokenType = 'N' ; tokenValue.setValue('^')  ! '^'  ! Start of line/string
      of 36 ; tokenType = 'E' ; tokenValue.setValue('$')  ! '$'  ! End of line/string

      !-------------------------------------------------------------------------
      ! ALTERNATION: |
      !-------------------------------------------------------------------------
      ! Matches left side OR right side
      !-------------------------------------------------------------------------
      of 124 ; tokenType = 'O' ; tokenValue.setValue('|') ! '|'

      !-------------------------------------------------------------------------
      ! DEFAULT: Literal character
      !-------------------------------------------------------------------------
      else   ; tokenType = 'L' ; tokenValue.setValue(c)
      end
    end

    !---------------------------------------------------------------------------
    ! add TOKEN to PATTERNS QUEUE
    !---------------------------------------------------------------------------
    if tokenType
      clear(self.patterns)
      self.patterns.tokenType = tokenType
      self.patterns.value &= self.getStFromPool()           ! Get stringTheory from pool
      self.patterns.value.setValue(tokenValue)
      self.patterns.quantMin = quantMin
      self.patterns.quantMax = quantMax
      self.patterns.isLazy   = isLazy
      self.patterns.groupID  = thisGroupID
      self.patterns.caseInsensitive = self.caseInsensitive  ! Capture current mode
      self.patterns.isAtomic = isAtomic
      add(self.patterns)

      !-------------------------------------------------------------------------
      ! REGISTER CAPTURING GROUP
      !-------------------------------------------------------------------------
      ! If this is a capturing group, create entries in matchGroups and groupNames
      !-------------------------------------------------------------------------
      if thisGroupId
        ! Handle named groups
        if thisGroupName._dataEnd
          self.stTmp.trace('adding name entry for groupId ' & thisGroupId)

          ! Explicitly pad groupNames to ensure the index matches the GroupID
          ! This is necessary because groupNames[N] must correspond to Group N
          loop while self.groupNames.records() < thisGroupId
             self.groupNames.addLine('')
          end
          self.groupNames.setLine(thisGroupId, thisGroupName.ValuePtr[1 : thisGroupName._dataEnd])
        end

        ! Add matchGroup entry for this group
        ! REMEMBER: matchGroups[1] = Group 0, matchGroups[2] = Group 1, etc.
        clear(self.matchGroups)
        self.matchGroups.groupId = thisGroupId
        add(self.matchGroups)
        self.stTmp.trace('added match group entry ' & records(Self.matchGroups) & ' with groupId = ' & thisGroupId)
      end
    end
  end

  self.stTmp.trace('finished compile of ' & pregex)
  self.debugInfo(self.compiledPattern,true,false)

  ! Store the compiled pattern for future reference
  self.compiledPattern.setValue(pRegex)
  self.compilerRetCode = true

  return true

!===============================================================================
! VitRegex.Match (overloads)
!===============================================================================
! These compile the pattern (if needed) and then delegate to Match(*string)
!===============================================================================
VitRegex.Match  Procedure(stringTheory pSt, string pRegex, long pStart=1)
  code
  if ~self.CompileRegex(pRegex) then return 0.
  return self.Match(pSt.getValuePtr(), pStart)

VitRegex.Match  Procedure(stringTheory pSt, *string pRegex, long pStart=1)
  code
  if ~self.CompileRegex(pRegex) then return 0.
  return self.Match(pSt.getValuePtr(), pStart)

VitRegex.Match  Procedure(stringTheory pSt, stringTheory pRegex, long pStart=1)
  code
  if ~self.CompileRegex(pRegex.getValuePtr()) then return 0.
  return self.Match(pSt.getValuePtr(), pStart)

VitRegex.Match  Procedure(stringTheory pSt, long pStart=1)   ! uses existing compiled regex
  code
  return self.Match(pSt.getValuePtr(), pStart)

!===============================================================================
! VitRegex.Match - Main Match Entry Point
!===============================================================================
! Searches for the pattern in pText starting at position pStart.
! RETURNS the 1-based position where match was found, or 0 if no match.
!
! ALGORITHM:
! 1. Reset match group positions
! 2. Try matching at each position from pStart to end of string
! 3. First successful match wins (leftmost match)
! 4. On success, stores full match position in matchGroups[1]
!===============================================================================
VitRegex.Match  Procedure(*string pText, long pStart=1)
!===============================================================================
x             long,auto
  code

  self.stTmp.trace('[VitRegex.Match] ================================')
  self.stTmp.trace('[VitRegex.Match] Start: ' & pStart & ' TextLen: ' & size(pText))
  self.stTmp.trace('[VitRegex.Match] pText = [' & pText & ']')

  ! Reset all match positions (but keep group structure)
  self.initialiseMatchGroups()

  ! Validate input
  if ~address(pText)
    self.matchedText &= null
    self.lastError.setValue('[VitRegex.Match] was sent null text field')
    self.stTmp.trace('[VitRegex.Match] was sent null text field')
    return 0
  end

  ! Store reference to text (needed for backreferences)
  self.matchedText &= pText

  !-----------------------------------------------------------------------------
  ! TRY MATCHING AT EACH POSITION
  !-----------------------------------------------------------------------------
  ! Loop from pStart to one past end of string (for end-anchored matches)
  !-----------------------------------------------------------------------------
  loop x = pStart to size(pText) + 1
    if self.TryMatch(pText, x, 1)
      ! Match found! Record the starting position
      get(self.matchGroups, 1)  ! Get Group 0 (full match)
      self.matchGroups.startPos = x
      put(self.matchGroups)

      self.stTmp.trace('[VitRegex.Match] Success! Index: ' & x & |
                  ' Match: [' & pText[self.matchGroups.startPos : self.matchGroups.endPos] & ']' & |
                  ' matchedText = [' & self.matchedText & ']')
      return x  ! Return position where match was found
    end
  end

  return 0      ! No match found

!===============================================================================
! VitRegex.MatchAll (overloads for named groups)
!===============================================================================
VitRegex.MatchAll Procedure(StringTheory pText, string pGroupName, bool pPositions=false)
!==============================================================================
  code
  return self.MatchAll(pText, 1, pPositions, self.GetGroupIndex(pGroupName))

VitRegex.MatchAll Procedure(StringTheory pText, *string pGroupName, bool pPositions=false)
  code
  return self.MatchAll(pText, 1, pPositions, self.GetGroupIndex(pGroupName))

!===============================================================================
! VitRegex.MatchAll - Find All Matches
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
! QUEUE INDEXING notE:
!   pGroupNumber is 0-based (0=full match, 1=first group)
!   But internally we add 1 for matchGroups queue access
!   Because matchGroups[1] = Group 0, matchGroups[2] = Group 1, etc.
!===============================================================================
VitRegex.MatchAll  Procedure(stringTheory pText, long pStart=1, bool pPositions=false, long pGroupNumber=0)
!===============================================================================
x             long,auto
advanceTo     long,auto
  code

  ! Clear any previous results
  pText.freeLines()

  self.stTmp.trace('[MatchAll] Text: ' & pText.getValue())
  self.stTmp.trace('[MatchAll] Pattern: ' & self.compiledPattern.getValue())
  self.stTmp.trace('[MatchAll] Requested Group: ' & pGroupNumber)

  ! Convert group number to queue index
  ! pGroupNumber is 0-based, but matchGroups is 1-based with offset
  if pGroupNumber < 1 or pGroupNumber > self.groupCounter
    pGroupNumber = 1   ! Default to Group 0 (full match) = matchGroups[1]
  else
    pGroupNumber += 1  ! Convert to matchGroups index
  end

  !-----------------------------------------------------------------------------
  ! FIND ALL NON-OVERLAPPING MATCHES
  !-----------------------------------------------------------------------------
  loop x = pStart to pText._DataEnd
    self.stTmp.trace('about to trymatch at pos ' & x & ' txt char = ' & pText.sub(x))

    if self.TryMatch(pText.getValuePtr(), x, 1)
      ! Match found at position x
      get(self.matchGroups, 1)  ! Get Group 0 (full match)
      if errorcode()
        self.stTmp.trace('Error in matchAll - no match groups found. Error: ' & errorcode())
        break
      end

      ! Determine where to continue searching (after this match)
      advanceTo = self.matchGroups.endPos
      self.stTmp.trace('[MatchAll] x = ' & x & ' advanceTo = ' & advanceTo & |
                           ' matched string = [' & pText.valuePtr[x : advanceTo] & ']')

      ! Extract the requested group (or full match)
      if pGroupNumber > 1
        ! User wants a specific group, not the full match
        get(self.matchGroups, pGroupNumber)
        if errorcode()
          self.stTmp.trace('[MatchAll] matchgroup for group ' & pGroupNumber & ' not found')
        else
          if pPositions
            ! Store position pair
            pText.addLine(self.matchGroups.startPos)
            pText.addLine(self.matchGroups.endPos)
          else
            ! Store matched text
            pText.addLine(st:end, pText.valuePtr[self.matchGroups.startPos : self.matchGroups.endPos])
          end
        end
        x = advanceTo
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
        ! Zero-width match - advance by 1 to avoid infinite loop
        self.stTmp.trace('Zero-width match detected at ' & x)
      end
    end
  end

  ! Return count
  if pPositions
    return pText.records() / 2  ! Each match = 2 records (start, end)
  else
    return pText.records()
  end

!===============================================================================
! VitRegex.Replace - Replace All Matches
!===============================================================================
! Replaces all occurrences of the pattern with the replacement string.
! Replacement string can contain:
!   $0 or $& = full match
!   $1-$9 = captured groups
!   ${name} = named groups
!
! RETURNS the number of replacements made.
!===============================================================================
VitRegex.Replace Procedure(stringTheory pText, string pRegex, string pReplacement, long pStart=1)
!===============================================================================
stOut       stringTheory
x           long,auto
matchPos    long,auto
count       long
  code
  self.stTmp.trace('[Replace] Template: ' & pReplacement)

  ! Compile the pattern
  if not self.CompileRegex(pRegex) then return 0.

  x = pStart
  loop while x <= pText._dataend + 1

    ! Find next match
    matchPos = self.Match(pText, x)
    if ~matchPos then break.  ! No more matches

    count += 1

    ! Copy text before the match
    if matchPos > x
      stOut.Append(pText.valuePtr[x : matchPos - 1])
    end

    ! Append the replacement (with substitutions)
    stOut.Append(self.getSubstitution(pReplacement))

    ! Get match end position
    get(self.matchGroups, 1)

    ! Handle zero-width matches
    if self.matchGroups.endPos < matchPos
      ! Zero-width match - include the character at matchPos
      if matchPos <= pText._dataend
        stOut.Append(pText.valuePtr[matchPos])
      end
      x = matchPos + 1
    else
      ! Normal match - continue after match end
      x = self.matchGroups.endPos + 1
    end
  end

  ! Append any remaining text
  if x <= pText._dataend
    stOut.Append(pText.valuePtr[x : pText._dataend])
  end

  ! Replace original text with result
  pText._stealValue(stOut)
  return count

!===============================================================================
! VitRegex.getSubstitution - Process Replacement Template
!===============================================================================
! Processes a replacement template and substitutes group references.
!
! SUBSTITUTIONS:
!   $0 or $& = full match (matchGroups[1])
!   $1-$9 = captured groups (matchGroups[2] through matchGroups[10])
!   ${name} = named group
!   $$ = literal $
!===============================================================================
VitRegex.getSubstitution Procedure(*string pTemplate)
!===============================================================================
x           long
c           string(1)
grpIdx      long
nameend     long
  code
  self.stTmp.free()

  ! Process each character in the template
  loop x = 1 to size(pTemplate)
    c = pTemplate[x]

    if c = '$' and x < size(pTemplate)
      ! Dollar sign - check for substitution
      case val(pTemplate[x+1])
      !-------------------------------------------------------------------------
      ! $0 or $& = Full match (Group 0)
      !-------------------------------------------------------------------------
      of 48 orof 38                  ! '0' orof '&'
        get(self.matchGroups, 1)     ! Group 0 is at position [1]
        self.stTmp.Append(self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos])
        x += 1

      !-------------------------------------------------------------------------
      ! $1-$9 = Captured groups
      !-------------------------------------------------------------------------
      of 49 to 57                    ! '1' to '9'
        ! Convert character to queue index
        ! Group N is at matchGroups[N+1]
        grpIdx = pTemplate[x+1] + 1  ! '1' -> 2, '2' -> 3, etc.

        if grpIdx <= records(self.matchGroups)
          get(self.matchGroups, grpIdx)
          ! Only substitute if group actually matched
          if self.matchGroups.startPos > 0 and self.matchGroups.startPos <= self.matchGroups.endPos
            self.stTmp.Append(self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos])
          end
        end
        x += 1

      !-------------------------------------------------------------------------
      ! ${name} = Named group
      !-------------------------------------------------------------------------
      of 123 ! '{{' where this is a SINGLE character
        nameEnd = x+1
        loop
          nameend = self.stTmp.FindChar('}', nameEnd+1,,pTemplate)
          if ~nameEnd then self.stTmp.Append('$'); break.  ! No closing }
          if pTemplate[nameEnd - 1] = '\' then cycle.      ! Escaped }

          self.stTmp.trace('[Sub] Extract Name: [' & pTemplate[x+2 : nameend-1] & ']')

          ! Substitute the named group value
          self.stTmp.Append(self.GetNamedGroup(pTemplate[x+2 : nameend-1]))
          x = nameend
          break
        end

      ! Unknown $ sequence - output literal $
      else
        self.stTmp.Append('$')
      end
    else
      ! Regular character - just append
      self.stTmp.Append(c)
    end
  end

  ! Return the result
  if self.stTmp._dataend
    return self.stTmp.valuePtr[1 : self.stTmp._dataend]
  else
    return ''
  end

!===============================================================================
! VitRegex.TryMatch - Core Recursive Matching Engine
!===============================================================================
! This is the heart of the regex engine. Uses recursive backtracking to
! try all possible match paths until finding a match or exhausting options.
!
! ALGORITHM OVERVIEW:
! 1. Check if we've matched the entire pattern (success!)
! 2. Get current pattern token
! 3. Handle special token types:
!    - 'Q' = Zero-width assertions (lookahead/lookbehind)
!    - 'G' = Groups (opening/closing parentheses)
!    - 'R' = Backreferences
!    - 'O' = Alternation
! 4. Handle QUANTIFIERs (greedy, lazy, possessive)
! 5. Handle simple matches (literals, character classes, anchors)
! 6. On failure, try alternation if available
!
! PARAMETERS:
!   pText - The text being matched
!   textPos - Current position in text (1-based)
!   patternPos - Current position in pattern tokens (1-based)
!   patternEnd - Last pattern position to consider (0 = use all)
!
! RETURNS:
!   true if match succeeds from this position
!   false if no match possible
!
! notE: This function is RECURSIVE. Each call may spawn multiple
! recursive calls for QUANTIFIERs, alternation, and nested groups.
!===============================================================================
VitRegex.TryMatch  Procedure(*string pText, long textPos, long patternPos, long patternEnd=0)
!===============================================================================
len          long,auto
c            string(1),auto
b            byte,over(c)
matchCount   long
scanPos      long
matched      BOOL
nextAlt      long
bracketPos   long
thisGroupID  long
refIdx       long
refLen       long
assertionOk  bool
lookbackPos  long
assertionType string(3)
qMin         long
qMax         long
qIsLazy      bool
qIsAtomic    bool
retVal       bool
oldStart     long
oldEnd       long
z            long
foundStackEntry long
isAtomicGroup bool
matches      stringTheory,static,thread
nextPos      long
checkPos     long
  code
  self.stTmp.trace('[TryMatch] entering with TextPos: ' & textPos & ' PatternPos: ' & patternPos)

  len = size(pText)
  if patternEnd = 0 then patternEnd = records(self.patterns).

  !-----------------------------------------------------------------------------
  ! BASE case: Pattern completely matched
  !-----------------------------------------------------------------------------
  if patternPos > patternEnd
    ! Success! Record the end position of the full match
    get(self.matchGroups, 1)  ! Group 0
    if errorcode()
      clear(self.matchGroups)
      self.matchGroups.endPos = textPos - 1
      add(self.matchGroups)
    else
      self.matchGroups.endPos = textPos - 1
      put(self.matchGroups)
    end
    return true
  end

  ! Get current pattern token
  get(self.patterns, patternPos)
  c = self.patterns.tokenType

  !-----------------------------------------------------------------------------
  ! HANDLE SPECIAL TOKEN TYPES
  !-----------------------------------------------------------------------------
  case b ! val(c)
  !-----------------------------------------------------------------------------
  ! 'Q' - ZERO-WIDTH ASSERTIONS (Lookahead/Lookbehind)
  !-----------------------------------------------------------------------------
  ! These don't consume characters - they just check if a pattern matches
  ! (or doesn't match) at the current position or behind it.
  !
  ! Types:
  !   '=' = Positive lookahead (?=...)
  !   '!' = Negative lookahead (?!...)
  !   '<=' = Positive lookbehind (?<=...)
  !   '<!' = Negative lookbehind (?<!...)
  !-----------------------------------------------------------------------------
  of 81 ! 'Q'
    self.stTmp.trace('[Regex.TryMatch] Zero-Width Assertions ''Q''')
    assertionType = self.patterns.value.getValue()
    bracketPos = self.getMatchingBracket(patternPos)
    assertionOk = false

    !---------------------------------------------------------------------------
    ! POSITIVE LOOKAHEAD: (?=...)
    !---------------------------------------------------------------------------
    ! Matches if the pattern inside matches at current position
    ! Does not consume any characters
    !---------------------------------------------------------------------------
    if assertionType = '='
      if self.TryMatch(pText, textPos, patternPos + 1, bracketPos - 1) then assertionOk = true.

    !---------------------------------------------------------------------------
    ! NEGATIVE LOOKAHEAD: (?!...)
    !---------------------------------------------------------------------------
    ! Matches if the pattern inside does not match at current position
    !---------------------------------------------------------------------------
    elsif assertionType = '!'
      if ~self.TryMatch(pText, textPos, patternPos + 1, bracketPos - 1) then assertionOk = true.

    !---------------------------------------------------------------------------
    ! POSITIVE LOOKBEHIND: (?<=...)
    !---------------------------------------------------------------------------
    ! Matches if pattern matches ending at current position
    ! Try matching from various earlier positions
    !---------------------------------------------------------------------------
    elsif assertionType = '<='
      loop lookbackPos = textPos-1 to 1 by -1
        if self.TryMatch(pText, lookbackPos, patternPos + 1, bracketPos - 1)
          get(self.matchGroups, 1)
          ! Check if match ends exactly at current position
          if self.matchGroups.endPos = textPos - 1
            assertionOk = true
            break
          end
        end
      end

    !---------------------------------------------------------------------------
    ! NEGATIVE LOOKBEHIND: (?<!...)
    !---------------------------------------------------------------------------
    ! Matches if pattern does not match ending at current position
    !---------------------------------------------------------------------------
    elsif assertionType = '<!'
      assertionOk = true         ! Assume success unless we find a match
      loop lookbackPos = textPos-1 to 1 by -1
        if self.TryMatch(pText, lookbackPos, patternPos + 1, bracketPos - 1)
          get(self.matchGroups, 1)
          if self.matchGroups.endPos = textPos - 1
            assertionOk = false  ! Found a match - assertion fails
            break
          end
        end
      end
    end

    ! If assertion succeeded, continue with rest of pattern
    if assertionOk
      return self.TryMatch(pText, textPos, bracketPos + 1, patternEnd)
    else
      ! Assertion failed - try alternation if available
      nextAlt = self.getNextAlt(patternPos, patternEnd)
      if nextAlt then return self.TryMatch(pText, textPos, nextAlt + 1, patternEnd).
      return false
    end

  !-----------------------------------------------------------------------------
  ! 'G' - GROUP HANDLING (Opening or Closing Parenthesis)
  !-----------------------------------------------------------------------------
  ! Groups can have QUANTIFIERs: (pattern){n,m}
  ! QUANTIFIERs are stored on the CLOSING bracket token
  !-----------------------------------------------------------------------------
  of 71 ! 'G'
    if self.patterns.value.getValue() = '('
      !-------------------------------------------------------------------------
      ! OPENING BRACKET: (
      !-------------------------------------------------------------------------
      self.stTmp.trace('[TryMatch] Opening bracket - GroupID: ' & self.patterns.groupID & |
                        ' isAtomic: ' & self.patterns.isAtomic)
      thisGroupID = self.patterns.groupID
      isAtomicGroup = self.patterns.isAtomic
      bracketPos  = self.getMatchingBracket(patternPos)

      ! Get QUANTIFIERs from the CLOSING bracket
      get(self.patterns, bracketPos)
      self.stTmp.trace('[TryMatch] Closing bracket QUANTIFIERs - Min: ' & self.patterns.quantMin & |
                        ' Max: ' & self.patterns.quantMax & ' isAtomic: ' & self.patterns.isAtomic)
      qMin = self.patterns.quantMin
      qMax = self.patterns.quantMax
      qIsAtomic = self.patterns.isAtomic

      !-------------------------------------------------------------------------
      ! STRATEGY 1: Flow-Through Recursion (Simple Groups)
      !-------------------------------------------------------------------------
      ! For groups without QUANTIFIERs and not atomic, use simple recursion
      ! This is more efficient and maintains cleaner stack state
      !-------------------------------------------------------------------------
      if qMin = 1 and qMax = 1 and not qIsAtomic and not isAtomicGroup
        ! Push group state onto stack
        clear(self.groupStack)
        self.groupStack.groupID = thisGroupID
        self.groupStack.startTextPos = textPos
        self.groupStack.startPatternPos = patternPos
        add(self.groupStack)

        ! Jump into group content (skip opening bracket)
        retVal = self.TryMatch(pText, textPos, patternPos + 1, patternEnd)

        ! Pop stack (cleanup) ONLY if closing bracket didn't already pop it
        get(self.groupStack, records(self.groupStack))
        if ~errorcode() and self.groupStack.groupID = thisGroupID
            delete(self.groupStack)
        end

        if retVal then return true.
        ! Fall through to alternation check
      end

      !-------------------------------------------------------------------------
      ! STRATEGY 2: Iterative Match for Quantified/Atomic Groups
      !-------------------------------------------------------------------------
      ! For groups with QUANTIFIERs (a+), (a*), (a{2,5}), etc.
      ! This implements greedy matching with backtracking
      !
      ! ALGORITHM:
      ! 1. GREEDY PHASE: Match the group as many times as possible
      ! 2. BACKTRACKING PHASE: Try each match count from max down to min
      ! 3. For each count, update group capture and try rest of pattern
      ! 4. If possessive, don't backtrack (stop after first try)
      !-------------------------------------------------------------------------
      matches.freeLines()  ! Use lines queue as a stack for match positions
      scanPos = textPos
      matchCount = 0

      !-------------------------------------------------------------------------
      ! PHASE 1: GREEDY CONSUMPTION
      !-------------------------------------------------------------------------
      ! Match the group as many times as possible (up to qMax)
      !-------------------------------------------------------------------------
      loop
        ! Check if we've hit the maximum
        if qMax <> -1 and matchCount >= qMax then break.

        ! Try to match the group content in isolation
        if self.TryMatch(pText, scanPos, patternPos + 1, bracketPos - 1)
           get(self.matchGroups, 1)  ! Get where this group match ended
           nextPos = self.matchGroups.endPos + 1

           ! Zero-width infinite loop guard
           if nextPos = scanPos then break.

           ! Store this match position and continue
           matches.AddLine(nextPos)
           scanPos = nextPos
           matchCount += 1
        else
           break  ! Can't match any more
        end
      end

      !-------------------------------------------------------------------------
      ! PHASE 2: BACKTRACKING
      !-------------------------------------------------------------------------
      ! Try each possible match count from maximum down to minimum
      ! This implements greedy matching (prefer more matches)
      !-------------------------------------------------------------------------
      loop z = matchCount to 0 by -1
         ! Check if we've met the minimum requirement
         if z < qMin then break.           ! Too few matches - fail

         ! Determine text position for this match count
         if z = 0
            checkPos = textPos             ! No matches - stay at start
         else
            checkPos = matches.getLine(z)  ! After z matches
         end

         !-----------------------------------------------------------------------
         ! UPDATE GROUP CAPTURE
         !-----------------------------------------------------------------------
         ! Record what this group captured with this match count
         ! Note: We must set the groupId explicitly to prevent corruption
         !-----------------------------------------------------------------------
         if thisGroupID > 0
           if thisGroupID + 1 <= records(self.matchGroups)
             get(self.matchGroups, thisGroupID + 1)  ! Remember: Group N at position N+1
             if ~errorcode()
               if z > 0
                 ! Group matched - set start and end positions
                 if z = 1
                    self.matchGroups.startPos = textPos
                 else
                    self.matchGroups.startPos = matches.getLine(z-1)
                 end
                 self.matchGroups.endPos = matches.getLine(z) - 1
               else
                 ! Group didn't match - set to 0
                 self.matchGroups.startPos = 0
                 self.matchGroups.endPos = 0
               end
               put(self.matchGroups)
             end
           end
         end

         ! Try to match rest of pattern after this group
         if self.TryMatch(pText, checkPos, bracketPos + 1, patternEnd) then return true.

         ! Possessive QUANTIFIER - no backtracking allowed
         if qIsAtomic then break.
      end

      ! All attempts failed - try alternation
      nextAlt = self.getNextAlt(patternPos, patternEnd)
      if nextAlt then return self.TryMatch(pText, textPos, nextAlt + 1, patternEnd).
      return false

    elsif self.patterns.value.getValue() = ')'
      !-------------------------------------------------------------------------
      ! CLOSING BRACKET: )
      !-------------------------------------------------------------------------
      ! This is reached when using Strategy 1 (flow-through recursion)
      ! We need to record the group capture and continue
      !-------------------------------------------------------------------------
      self.stTmp.trace('[TryMatch] CLOSING BRACKET at pattern ' & patternPos & |
                        ' textPos=' & textPos & ' stackRecords=' & records(self.groupStack))

      if records(self.groupStack) > 0
        get(self.groupStack, records(self.groupStack))
        thisGroupID = self.groupStack.groupID

        ! Store stack values for potential restore on backtrack
        z = self.groupStack.startTextPos
        foundStackEntry = self.groupStack.startPatternPos

        !-----------------------------------------------------------------------
        ! SAVE AND UPDATE GROUP CAPTURE
        !-----------------------------------------------------------------------
        if thisGroupID > 0
           if thisGroupID + 1 <= records(self.matchGroups)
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

        ! Try to match rest of pattern
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd)
          return true  ! Success!
        end

        !-----------------------------------------------------------------------
        ! BACKTRACKING: Restore state after failure
        !-----------------------------------------------------------------------
        ! Restore stack entry
        self.groupStack.groupID = thisGroupID
        self.groupStack.startTextPos = z
        self.groupStack.startPatternPos = foundStackEntry
        add(self.groupStack)

        ! Restore match group entry
        if thisGroupID > 0
          if thisGroupID + 1 <= records(self.matchGroups)
            get(self.matchGroups, thisGroupID + 1)
            self.matchGroups.startPos = oldStart
            self.matchGroups.endPos   = oldEnd
            put(self.matchGroups)
          end
        end

        return false  ! Failed
      end

      ! Stack mismatch or empty - just continue
      return self.TryMatch(pText, textPos, patternPos + 1, patternEnd)
    end

  !-----------------------------------------------------------------------------
  ! 'R' - BACKREFERENCES (\1 through \9)
  !-----------------------------------------------------------------------------
  ! Matches the same text that was captured by a previous group
  ! Example: (abc)\1 matches "abcabc"
  !
  ! QUEUE INDEXING:
  !   \1 references Group 1, which is at matchGroups[2]
  !   \2 references Group 2, which is at matchGroups[3]
  !   etc.
  !-----------------------------------------------------------------------------
  of 82 ! 'R'
    self.stTmp.trace('[Regex.TryMatch] 2. Handle Backreferences \1 ... \9')

    ! Convert group number to queue index
    ! Group N is stored at matchGroups[N+1]
    refIdx = self.patterns.value.getValue() + 1

    if refIdx <= records(self.matchGroups)
      get(self.matchGroups, refIdx)

      ! Check if the referenced group actually matched
      if errorcode() or self.matchGroups.startPos < 1  |
                      or self.matchGroups.endPos > len  |
                      or self.matchGroups.endPos < self.matchGroups.startPos
        refLen = 0                                      ! Group didn't match - backreference matches empty string
      else
        reflen = self.matchGroups.endPos - self.matchGroups.startPos + 1
      end

      if refLen = 0
        ! Empty backreference - just continue
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      else
        ! Compare current text with the captured group text
        self.stTmp.trace('[Regex.TryMatch] backrefs: matchtext size = ' & size(self.matchedText) & |
          ' startPos = ' & self.matchGroups.startPos & ' endPos = ' & self.matchGroups.startPos & |
          ' value = ' & sub(self.matchedText,self.matchGroups.startPos, refLen))
        self.stTmp.trace('[Regex.TryMatch] backrefs: text size = ' & size(pText) & ' textPos = ' & textPos & ' startPos = ' & self.matchGroups.startPos)

        ! Must match exactly what the group captured
        if sub(pText,textPos,refLen) = self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos]
          if self.TryMatch(pText, textPos + refLen, patternPos + 1, patternEnd) then return true.
        end
      end
    end

    ! Backreference failed - try alternation
    nextAlt = self.getNextAlt(patternPos, patternEnd)
    if nextAlt then return self.TryMatch(pText, textPos, nextAlt + 1, patternEnd).
    return false

  !-----------------------------------------------------------------------------
  ! 'O' - ALTERNATION (|)
  !-----------------------------------------------------------------------------
  ! Matches left side OR right side
  ! Example: cat|dog matches either "cat" or "dog"
  !
  ! When we encounter |, we've already tried the left side (and it failed)
  ! So we skip to the end of this alternation level and continue
  !-----------------------------------------------------------------------------
  of 79 ! 'O'
    bracketPos = self.getEndOfAltLevel(patternPos, patternEnd)
    return self.TryMatch(pText, textPos, bracketPos, patternEnd)
  end

  !-----------------------------------------------------------------------------
  ! COMPLEX QUANTIFIERS (Greedy, Lazy, Possessive)
  !-----------------------------------------------------------------------------
  ! If this token has non-standard QUANTIFIERs, handle them specially
  !
  ! GREEDY QUANTIFIERS (default):
  !   * = 0 or more (match as many as possible, backtrack if needed)
  !   + = 1 or more
  !   ? = 0 or 1
  !   {n,m} = between n and m
  !
  ! LAZY QUANTIFIERS:
  !   *? = match as few as possible
  !   +? = match as few as possible
  !   ?? = prefer 0 over 1
  !   {n,m}? = prefer n over m
  !
  ! POSSESSIVE QUANTIFIERS (no backtracking):
  !   *+ = match as many as possible, don't give back
  !   ++ = match as many as possible, don't give back
  !   ?+ = match if possible, don't give back
  !   {n,m}+ = match as many as possible, don't give back
  !-----------------------------------------------------------------------------
  if self.patterns.quantMin <> 1 or self.patterns.quantMax <> 1 or self.patterns.isLazy or self.patterns.isAtomic
    qMin = self.patterns.quantMin
    qMax = self.patterns.quantMax
    qIsLazy = self.patterns.isLazy
    qIsAtomic = self.patterns.isAtomic

    !---------------------------------------------------------------------------
    ! LAZY MATCHING: Match as few as possible
    !---------------------------------------------------------------------------
    if qIsLazy
      matchCount = 0
      loop
        ! Try to match rest of pattern with current match count
        if matchCount >= qMin
          if self.TryMatch(pText, textPos, patternPos + 1, patternEnd)
            return true  ! Success with minimal matches
          end
        end

        ! Can't match rest - try matching one more of this token
        if (qMax <> -1 and matchCount >= qMax) or textPos > len then break.
        matched = self.CheckChar(pText[textPos], c, patternPos)
        if matched then textPos += 1; matchCount += 1; else break.
      end

    !---------------------------------------------------------------------------
    ! GREEDY MATCHING: Match as many as possible, then backtrack
    !---------------------------------------------------------------------------
    else
      matchCount = 0
      scanPos = textPos

      ! Consume as many matches as possible
      loop
        if qMax <> -1 and matchCount >= qMax then break.
        if scanPos > len then break.
        if self.CheckChar(pText[scanPos], c, patternPos) then scanPos += 1; matchCount += 1; else break.
      end

      ! Try each match count from max down to min (backtracking)
      loop while matchCount >= qMin
        if self.TryMatch(pText, textPos + matchCount, patternPos + 1, patternEnd) then return true.
        if qIsAtomic then break.  ! Possessive - no backtracking
        matchCount -= 1
      end
    end

    ! Quantified match failed - try alternation
    nextAlt = self.getNextAlt(patternPos, patternEnd)
    if nextAlt then return self.TryMatch(pText, textPos, nextAlt + 1, patternEnd).
    return false
  end

  !-----------------------------------------------------------------------------
  ! SIMPLE MATCHES & ANCHORS
  !-----------------------------------------------------------------------------
  ! Handle tokens that match exactly once (quantMin=1, quantMax=1)
  !-----------------------------------------------------------------------------
  case b ! val(c)
  !-----------------------------------------------------------------------------
  ! 'N' - START of LINE ANCHOR (^)
  !-----------------------------------------------------------------------------
  of 78  ! 'N'
    if self.multiLine
      ! In multiline mode, ^ matches after any newline
      if textPos = 1 or (textPos > 1 and self.isVerticalWhitespace(pText[textPos-1]))
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    else
      ! Normal mode: ^ only matches at string start
      if textPos = 1 and self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
    end

  !-----------------------------------------------------------------------------
  ! 'E' - end of LINE ANCHOR ($)
  !-----------------------------------------------------------------------------
  of 69 ! 'E'
    if self.multiLine
      ! In multiline mode, $ matches before any newline or at string end
      if textPos > len or (textPos <= len and self.isVerticalWhitespace(pText[textPos]))
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    else
      ! Normal mode: $ only matches at string end
      if textPos > len and self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
    end

  !-----------------------------------------------------------------------------
  ! 'B' - WORD BOUNDARY (\b)
  !-----------------------------------------------------------------------------
  ! Matches the position between a word character and a non-word character
  !-----------------------------------------------------------------------------
  of 66 ! 'B'
    if textPos = 1
      ! At string start - boundary if first char is word char
      if self.isWordChar(pText[1])
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    elsif textPos > len
      ! At string end - boundary if last char is word char
      if self.isWordChar(pText[len])
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    else
      ! In middle - boundary if word char status changes
      if self.isWordChar(pText[textPos]) <> self.isWordChar(pText[textPos-1])
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    end

  !-----------------------------------------------------------------------------
  ! 'V' - NON-WORD BOUNDARY (\B)
  !-----------------------------------------------------------------------------
  ! Matches positions where word boundary does not exist
  !-----------------------------------------------------------------------------
  of 86 ! 'V'
    if textPos = 1
      if not self.isWordChar(pText[1])
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    elsif textPos > len
      if not self.isWordChar(pText[len])
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    else
      if self.isWordChar(pText[textPos]) = self.isWordChar(pText[textPos-1])
        if self.TryMatch(pText, textPos, patternPos + 1, patternEnd) then return true.
      end
    end

  !-----------------------------------------------------------------------------
  ! DEFAULT: Character Matching
  !-----------------------------------------------------------------------------
  ! For literals, character classes, escape sequences, etc.
  !-----------------------------------------------------------------------------
  else
    if textPos > 0 and textPos <= len and self.CheckChar(pText[textPos], c, patternPos)
      if self.TryMatch(pText, textPos + 1, patternPos + 1, patternEnd) then return true.
    end
  end

  ! All match attempts failed - try alternation if available
  nextAlt = self.getNextAlt(patternPos, patternEnd)
  if nextAlt then return self.TryMatch(pText, textPos, nextAlt + 1, patternEnd).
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
!===============================================================================
VitRegex.checkChar Procedure(string pChar, string pTokenType, long patternPos)
!===============================================================================
cls         &string     ! Pointer to character class definition
x           long,auto
isNegated   bool,auto
matchFound  bool,auto
localCaseInsensitive bool,auto
  code
  ! Validate input
  if size(pTokenType) <> 1 or ~pTokenType then return false.

  ! Get pattern token to check local flags (like case insensitivity)
  get(self.patterns, patternPos)
  localCaseInsensitive = self.patterns.caseInsensitive

  case val(pTokenType)
  !-----------------------------------------------------------------------------
  ! 'L' - LITERAL CHARACTER
  !-----------------------------------------------------------------------------
  of 76 ! 'L'
    if localCaseInsensitive
      return choose(upper(pChar) = upper(self.patterns.value.getValue()))
    else
      return choose(pChar = self.patterns.value.getValue())
    end

  !-----------------------------------------------------------------------------
  ! 'A' - ANY CHARACTER (.)
  !-----------------------------------------------------------------------------
  ! In normal mode: matches anything except newlines
  ! In dotAll mode (?s): matches everything including newlines
  !-----------------------------------------------------------------------------
  of 65 ! 'A'
    if self.dotAll
      return true                                     ! Matches everything
    else
      return choose(not self.isVerticalWhitespace(pChar))
    end

  !-----------------------------------------------------------------------------
  ! ESCAPE SEQUENCES
  !-----------------------------------------------------------------------------
  of 68 ; return self.isDigit(pChar)                  ! 'D'              ! \d = [0-9]
  of 87 ; return self.isWordChar(pChar)               ! 'W'           ! \w = [a-zA-Z0-9_]
  of 83 ; return self.isWhiteSpace(pChar)             ! 'S'         ! \s = space, tab, CR, LF
  of 72 ; return self.isHorizontalWhitespace(pChar)   ! 'H'  ! \h = space, tab, NBSP
  of 73 ; return self.isVerticalWhitespace(pChar)     ! 'I'    ! \v = LF, VT, FF, CR
  of 88 ; return choose(not self.isDigit(pChar))      ! 'X'     ! \D = not digit
  of 89 ; return choose(not self.isWordChar(pChar))   ! 'Y'  ! \W = not word char
  of 90 ; return choose(not self.isWhiteSpace(pChar)) ! 'Z' ! \S = not whitespace

  !-----------------------------------------------------------------------------
  ! 'C' - CHARACTER CLASS ([...])
  !-----------------------------------------------------------------------------
  ! Syntax:
  !   [abc] = matches a, b, or c
  !   [^abc] = matches anything except a, b, or c (negated)
  !   [a-z] = matches any character from a to z (range)
  !   [a-zA-Z0-9] = multiple ranges
  !-----------------------------------------------------------------------------
  of 67 ! 'C'
    if ~self.patterns.value._dataEnd then return false.  ! Empty class
    cls &= self.patterns.value.getValuePtr()

    self.stTmp.trace('[regex-checkchar] class = ' & cls & ' TokenType = ' & pTokenType)

    ! Check for negation (^)
    if cls[1] = '^'
      isNegated = true
      x = 2  ! Start after ^
    else
      isNegated = false
      x = 1
    end

    matchFound = false

    ! Process character class elements
    loop while x <= self.patterns.value._dataEnd
      !-------------------------------------------------------------------------
      ! CHECK FOR RANGE: a-z
      !-------------------------------------------------------------------------
      if x + 2 <= self.patterns.value._dataEnd and cls[x+1] = '-'
        ! This is a range like a-z or 0-9
        if localCaseInsensitive
          if upper(pChar) >= upper(cls[x])  and |
             upper(pChar) <= upper(cls[x+2])
            matchFound = true
            break
          end
        else
          if pChar >= cls[x]  and |
             pChar <= cls[x+2]
            matchFound = true
            break
          end
        end
        x += 3  ! Skip past range
      !-------------------------------------------------------------------------
      ! INDIVIDUAL CHARACTER
      !-------------------------------------------------------------------------
      else
        if localCaseInsensitive
          if upper(pChar) = upper(cls[x])
            matchFound = true
            break
          end
        else
          if pChar = cls[x]
            matchFound = true
            break
          end
        end
        x += 1
      end
    end

    ! Return result (XOR with negation)
    ! If negated: match when not found
    ! If not negated: match when found
    return choose(isNegated <> matchFound)
  end

  return false

!===============================================================================
! PATTERN NAVIGATION HELPERS
!===============================================================================
! These methods help navigate through the compiled pattern structure
!===============================================================================

!===============================================================================
! VitRegex.getNextAlt - Find Next Alternation at Same Level
!===============================================================================
! Finds the next | (alternation) token at the same nesting level.
! Used to skip to the next alternative when one branch fails.
!
! Example: In (a|b|c), if 'a' fails, this finds the | before 'b'
!
! RETURNS: Position of next | at same level, or 0 if none found
!===============================================================================
VitRegex.getNextAlt Procedure(long pStart, long pend)
!===============================================================================
x   long,auto
lvl long,auto
  code
  lvl = 0         ! Track nesting level

  loop x = pStart to pend
    get(self.patterns, x)

    ! Track nesting level
    if self.patterns.tokenType = 'G'
      if self.patterns.value.getValue() = '('
        lvl += 1  ! Going deeper
      else
        lvl -= 1  ! Coming back out
      end
    ! Found alternation at our level (lvl = 0)
    elsif self.patterns.tokenType = 'O' and lvl = 0
      return x
    end
  end

  return 0        ! No alternation found

!===============================================================================
! VitRegex.getMatchingBracket - Find Matching Parenthesis
!===============================================================================
! Finds the closing ) for an opening ( (or vice versa).
! Properly handles nested groups.
!
! RETURNS: Position of matching bracket
!===============================================================================
VitRegex.getMatchingBracket Procedure(long pStart)
!===============================================================================
x   long,auto
lvl long,auto
  code
  lvl = 0

  loop x = pStart to records(self.patterns)
    get(self.patterns, x)

    ! Count nesting level
    if self.patterns.tokenType = 'G' or self.patterns.tokenType = 'Q'
      if self.patterns.value.getValue() = '(' or self.patterns.tokenType = 'Q'
        lvl += 1
      elsif self.patterns.value.getValue() = ')'
        lvl -= 1
      end

      ! Found matching bracket when level RETURNS to 0
      if lvl = 0 then return x.
    end
  end

  return 0  ! No matching bracket found

!===============================================================================
! VitRegex.getEndOfAltLevel - Find End of Alternation Level
!===============================================================================
! Finds the position after the last alternative at this level.
! Used when processing alternation to skip to the continuation point.
!
! Example: In (a|b|c)d, when processing |, this finds the position of 'd'
!
! RETURNS: Position after last alternative, or pend+1 if at end
!===============================================================================
VitRegex.getEndOfAltLevel Procedure(long pStart, long pend)
!===============================================================================
x   long,auto
lvl long,auto
  code
  lvl = 0

  loop x = pStart to pEnd
    get(self.patterns, x)

    ! Track nesting
    if self.patterns.tokenType = 'G'
      if self.patterns.value.getValue() = '('
        lvl += 1
      else
        lvl -= 1
      end

      ! If level goes negative, we've found the closing bracket
      if lvl < 0 then return x.
    end
  end

  return pend + 1  ! Reached end of pattern

!===============================================================================
! CHARACTER CLASSifICATION METHODS
!===============================================================================
! These implement the various character class tests
!===============================================================================

!===============================================================================
! VitRegex.isDigit - Test for Digit Character
!===============================================================================
! RETURNS true if character is 0-9
! Used by \d escape sequence
!===============================================================================
VitRegex.isDigit Procedure(string pChar)
  code
  if size(pChar) < 1 then return false.
  return choose(pChar[1] >= '0' and pChar[1] <= '9')

!===============================================================================
! VitRegex.isWordChar - Test for Word Character
!===============================================================================
! RETURNS true if character is a-z, A-Z, 0-9, or _
! Used by \w escape sequence and \b word boundary
!===============================================================================
VitRegex.isWordChar Procedure(string pChar)

  code
  if size(pChar) < 1 then return false.
  case val(pChar[1])
  of 97 to 122 orof 65 to 90 orof 48 to 57 orof 95 ! 'a' to 'z' orof 'A' to 'Z' orof '0' to '9' orof '_'
    return true
  end
  return false

!===============================================================================
! VitRegex.isWhiteSpace - Test for Whitespace
!===============================================================================
! RETURNS true if character is space, tab, CR, or LF
! Used by \s escape sequence
!===============================================================================
VitRegex.isWhiteSpace Procedure(string pChar)
  code
  if size(pChar) < 1 then return false.
  case val(pChar[1])
  of 32 orof 9 orof 13 orof 10 ! <space> orof <tab> orof <carriage return> orof <line feed> ! space tab CR LF
    return true
  end
  return false

!===============================================================================
! VitRegex.isHorizontalWhitespace - Test for Horizontal Whitespace
!===============================================================================
! RETURNS true if character is space, tab, or non-breaking space
! Used by \h escape sequence
!===============================================================================
VitRegex.isHorizontalWhitespace Procedure(string pChar)
  code
  if size(pChar) < 1 then return false.
  case val(pChar[1])
  of 32 orof 9 orof 160 ! Space, Tab, Non-Breaking Space
    return true
  end
  return false

!===============================================================================
! VitRegex.isVerticalWhitespace - Test for Vertical Whitespace
!===============================================================================
! RETURNS true if character is LF, VT, FF, or CR
! Used by \v escape sequence and dotAll mode
!===============================================================================
VitRegex.isVerticalWhitespace Procedure(string pChar)
  code
  if size(pChar) < 1 then return false.
  case val(pChar[1])
  of 10 orof 11 orof 12 orof 13 ! LF, VT, FF, CR
    return true
  end
  return false

!===============================================================================
! GROUP ACCESS METHODS
!===============================================================================

!===============================================================================
! VitRegex.GetGroupIndex (overload)
!===============================================================================
VitRegex.GetGroupIndex Procedure(string pName)
!===============================================================================
  code
  return self.GetGroupIndex(pName)

!===============================================================================
! VitRegex.GetGroupIndex - Look Up Group Number by Name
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
VitRegex.GetGroupIndex Procedure(*string pName)
!===============================================================================
x long,auto
  code
  self.stTmp.trace('[GetGroupIndex] Looking for Name: [' & pName & ']')

  ! Scan the groupNames to find which ID belongs to this name
  loop x = 1 to records(self.groupNames)
    if self.groupNames.getLine(x) = pName
      self.stTmp.trace('[GetGroupIndex] Match found at ' & x)
      return x  ! Return the group number (which equals the line number)
    end
  end

  self.stTmp.trace('[GetGroupIndex] No match found. Returning 0.')
  return 0      ! Not found

!===============================================================================
! VitRegex.GetGroup - Get Captured Text by Group Number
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
VitRegex.GetGroup Procedure(long pIndex)
  code
  ! Note: group index is 0-based so we add 1 to get correct queue position
  ! The first entry (index 0 and queue entry 1) is the COMPLETE match
  pIndex += 1

  ! Validate index
  if pIndex < 1 or pIndex > records(self.matchGroups) then return ''.

  get(self.matchGroups, pIndex)

  ! Check if group actually matched
  if errorcode() or self.matchGroups.startPos < 1 |
                 or self.matchGroups.endPos < self.matchGroups.startPos |
                 or self.matchGroups.endPos > size(self.matchedText)
    return ''  ! Group didn't match or is invalid
  else
    return self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos]
  end

!===============================================================================
! VitRegex.getNamedGroup (overloads)
!===============================================================================
VitRegex.getNamedGroup  Procedure(string pName)
  code
  return self.getNamedGroup(pName)

VitRegex.getNamedGroup  Procedure(stringTheory pName)
  code
  return self.getNamedGroup(pName.getValuePtr())

!===============================================================================
! VitRegex.getNamedGroup - Get Captured Text by Group Name
!===============================================================================
! RETURNS the text captured by a named group.
!
! notE: In alternation, multiple groups with the same name can exist.
! This RETURNS the FIRST non-empty match found.
!
! RETURNS: Captured text, or '' if group didn't match or doesn't exist
!===============================================================================
VitRegex.getNamedGroup Procedure(*string pName)
!===============================================================================
x  long,auto
grpId long,auto
  code
  ! Look up the group ID for this name
  grpId = self.GetGroupIndex(pName)

  ! Scan all match groups looking for this groupId
  loop x = 1 to records(self.matchGroups)
    get(self.matchGroups, x)
    if self.matchGroups.groupId <> grpId then cycle.

    ! Check if this group actually participated in the match
    if self.matchGroups.startPos < 1
      ! It exists but was skipped (e.g., non-participating branch of OR)
      ! Continue looking - a later group with same name might have matched
      cycle
    end

    ! Check for zero-width match (valid empty string)
    if self.matchGroups.endPos < self.matchGroups.startPos then return ''.

    ! Return the captured text
    return self.matchedText[self.matchGroups.startPos : self.matchGroups.endPos]
  end

  return ''  ! Not found or didn't match

!===============================================================================
! VitRegex.DebugInfo - Generate Debug Output
!===============================================================================
! Creates a detailed dump of the compiled pattern and match groups.
! Useful for debugging pattern compilation and match results.
!
! Parameters:
!   pSt - stringTheory to store the debug output
!   pTrace - If true, send output to trace log
!   pLog - If true, save output to file
!   pFileName - Optional filename (default: 'RegexDebug <timestamp>.txt')
!===============================================================================
VitRegex.DebugInfo Procedure(stringTheory pSt, bool pTrace=true, bool pLog=true, <string pFileName>)
!===============================================================================
x       long,auto
qMax    string(10)
  code
  pSt.setValue('Compiled Regex: ' & self.compiledPattern.getValue() & '<13,10,13,10>')

  pSt.append('Idx     Type    GrpID     Value             Name              Quant           Lazy    Atomic<13,10>')
  pSt.append(all('-', 85) & '<13,10>')

  ! Dump all pattern tokens
  loop x = 1 to records(self.patterns)
    get(self.patterns, x)

    ! Format quantMax (-1 = infinite)
    if self.patterns.quantMax = -1
      qMax = 'inf'
    else
      qMax = self.patterns.quantMax
    end

    pSt.append(self.Pad(x, 5) & ' | ' & |
               self.Pad(self.patterns.tokenType, 5) & ' | ' & |
               self.Pad(self.patterns.groupID, 6) & ' | ' & |
               self.Pad(self.patterns.value, 15) & ' | ')

    ! Show group name if this is a group
    if ~self.patterns.groupID
      pSt.append(all(' ',15))
    else
      ! Use groupID directly to look up name (groupNames[N] = name for Group N)
      pSt.append(self.Pad(self.groupNames.getLine(self.patterns.groupID), 15))
    end

    pSt.append(' | ' & self.Pad(self.patterns.quantMin & ',' & qMax, 12) & ' | ' & |
               choose(~self.patterns.isLazy, 'No','Yes') & ' | ' & |
               choose(self.patterns.isAtomic, 'Yes', 'No') & '<13,10>')
  end

  ! Dump match groups info
  pSt.append('<13,10>---------------------<13,10>' & |
      self.groupCounter & ' Matched groups so expect ' & self.groupCounter+1 & ' queue entries.<13,10>' & |
      'Actual queue entries = ' & records(self.matchGroups) & |
            '<13,10>---------------------<13,10>')

  ! Show all group names
  loop x = 1 to self.groupNames.records()
    pSt.append('name for groupId ' & x & ' ' & self.groupNames.getLine(x) & '<13,10>')
  end
  self.groupNames.join('|')
  pSt.append('combined names: ' & self.groupNames.getValue() & '<13,10,13,10>')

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
          choose(self.matchGroups.startPos > 0 and self.matchGroups.endPos >= self.matchGroups.startPos, |
          sub(self.matchedText, self.matchGroups.startPos, self.matchGroups.endPos - self.matchGroups.startPos + 1),'') & ']<13,10>')
  end

  ! Output to trace if requested
  if pTrace
    self.stTmp.setValue(pSt)
    self.stTmp.split('<13,10>')
    loop x = 1 to self.stTmp.records()
      get(self.stTmp.lines,x)
      self.stTmp.trace(self.stTmp.lines.line)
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
! VitRegex.Pad (overloads)
!===============================================================================
! Pads text to a specified length with spaces
!===============================================================================
VitRegex.Pad Procedure(stringTheory pSt, long pLen)
  code
  return self.pad(pSt.getValuePtr(),pLen)

VitRegex.Pad Procedure(string pText, long pLen)
  code
  return self.pad(pText,pLen)

VitRegex.Pad Procedure(*string pText, long pLen)
clipLen long,auto
  code
  if ~address(pText) or ~pText then return all(' ',pLen).
  clipLen = len(clip(pText))
  if clipLen >= pLen then return pText[1 : clipLen].
  return pText[1 : clipLen] & all(' ', pLen - clipLen)

!===============================================================================
! VitRegex.TimeStamp - Generate Timestamp string
!===============================================================================
! RETURNS formatted timestamp for debug file naming
!===============================================================================
VitRegex.TimeStamp Procedure()
lClock long,auto
  code
  lClock = clock()
  return ' on ' & format(today(),@d12) & ' at ' & format(lClock,@T05) & format(lClock%100,@N02)

!===============================================================================
! OBJECT POOL METHODS
!===============================================================================
! These manage the stringTheory object pool for memory efficiency
!===============================================================================

!===============================================================================
! VitRegex.getStFromPool - Get stringTheory from Pool
!===============================================================================
! RETURNS a stringTheory object from the pool, or creates a new one if empty.
! This avoids constant allocation/deallocation during compilation.
!===============================================================================
VitRegex.getStFromPool Procedure()
st  &stringTheory
  code
  if records(self.stPool) < 1
    ! Pool empty - allocate new object
    st &= new stringTheory
  else
    ! Reuse object from pool
    get(self.stPool, records(self.stPool))
    st &= self.stPool.st
    delete(self.stPool)
    st._dataEnd = 0  ! Reset without disposing memory
  end
  return st

!===============================================================================
! VitRegex.addStToPool - Return stringTheory to Pool
!===============================================================================
! RETURNS a stringTheory object to the pool for reuse.
! The object is not disposed - it's kept for future use.
!===============================================================================
VitRegex.addStToPool  Procedure(stringTheory pSt)
  code
  self.stPool.st &= pSt
  add(self.stPool)
  pSt &= null  ! Clear caller's reference
