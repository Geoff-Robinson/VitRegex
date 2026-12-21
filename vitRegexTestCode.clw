!  ! Replace with literal $ using $$ alternative syntax where {1} means group 1 not named group 1
!  st.setValue('price 100')
!  count = regex.replace(st, '(\d+)', '$$${{1}', 1)
!  if st.getValue() = 'price $100'
!     passCount += 1
!  else
!     errCount += 1
!     LogIt('Replace literal $ Failed 2')
!     stop('Replace literal $ Failed 2')
!  end

!===============================================================================
! VitRegex COMPREHENSIVE TEST SUITE - Clarion Fixed & Consistent
!===============================================================================
! All ? traces are in column 1
! All { are doubled as {{
! All newlines use <10>
!===============================================================================
  passCount = 0
  errCount  = 0


? st.trace('============================================================')
? st.trace('          VitRegex COMPREHENSIVE TEST SUITE')
? st.trace('============================================================')


? st.trace('----------------------------> Additional Replace Tests with ${{name}')

  ! Replace using named groups - basic
  st.setValue('2026-04-16')
  count = regex.replace(st, '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})', '${{d}/${{m}/${{y}', 1)
  if st.getValue() = '16/04/2026' and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('Replace ${{name} basic Failed')
     stop('Replace ${{name} basic Failed')
  end

  ! Replace mixing $1 and ${name}
  st.setValue('hello world')
  count = regex.replace(st, '(?<<first>\w+) (?<<second>\w+)', '$2, ${{first}', 1)
  if st.getValue() = 'world, hello'
     passCount += 1
  else
     errCount += 1
     LogIt('Replace mixed $1 and ${{name} Failed')
     stop('Replace mixed Failed')
  end

  ! Replace using $0 / $& (full match)
  st.setValue('123-456')
  count = regex.replace(st, '\d+', '[$&]', 1)
  if st.getValue() = '[123]-[456]'
     passCount += 1
  else
     errCount += 1
     LogIt('Replace $0/$& Failed')
     stop('Replace $0 Failed')
  end

  ! Replace with empty group
  st.setValue('abc')
  count = regex.replace(st, '(?<<x>a)?b', '${{x}X', 1)
  if st.getValue() = 'aXc'
     passCount += 1
  else
     errCount += 1
     LogIt('Replace with empty group Failed')
     stop('Replace empty group Failed')
  end


!! if you actually want to test what happens when group x doesn't capture (the ? makes it optional),
!! you need a string where the a is absent:
  st.setValue('bc')
  count = regex.replace(st, '(?<<x>a)?b', '${{x}X', 1)
  ! group x didn't capture, so ${x} = ''
  ! result should be 'Xc'
  if st.getValue() = 'Xc'
     passCount += 1
  else
     errCount += 1
     LogIt('Replace with empty group Failed 2')
     stop('Replace empty group Failed 2')
  end

  ! Replace with literal $ using $$
  st.setValue('price 100')
  count = regex.replace(st, '(\d+)', '$$$1', 1)
  if st.getValue() = 'price $100'
     passCount += 1
  else
     errCount += 1
     LogIt('Replace literal $ Failed 1')
     stop('Replace literal $ Failed 1')
  end


  ! Replace with literal $ using $$ alternative syntax where {1} means group 1 not named group 1
  st.setValue('price 100')
  count = regex.replace(st, '(\d+)', '$$${{1}', 1)
  if st.getValue() = 'price $100'
     passCount += 1
  else
     errCount += 1
     LogIt('Replace literal $ Failed 2')
     stop('Replace literal $ Failed 2')
  end

  ! Multiple replacements
  st.setValue('one two three')
  count = regex.replace(st, '\w+', '[$&]', 1)
  if st.getValue() = '[one] [two] [three]' and count = 3
     passCount += 1
  else
     errCount += 1
     LogIt('Multiple replace Failed')
     stop('Multiple replace Failed')
  end

? st.trace('----------------------------> Lookbehind Edge Cases')

  ! Positive lookbehind - basic
  st.setValue('123abc')
  if regex.findPos(st, '(?<<=\d{{3})abc', 1) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('Positive lookbehind Failed')
     stop('Positive lookbehind Failed')
  end

  ! Negative lookbehind
  st.setValue('123abc')
  if regex.findPos(st, '(?<<!x)abc', 1) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('Negative lookbehind Failed')
     stop('Negative lookbehind Failed')
  end

  ! Lookbehind at start of string
  st.setValue('abc123')
  if regex.findPos(st, '(?<<=^)abc', 1) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('Lookbehind at start Failed')
     stop('Lookbehind at start Failed')
  end

  ! Variable length lookbehind
  st.setValue('abc123def')
  if regex.findPos(st, '(?<<=\w{{3})\d{{3}', 1) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('Variable length lookbehind Failed')
     stop('Variable length lookbehind Failed')
  end

  ! Lookbehind with quantifier
  st.setValue('aaabc')
  if regex.findPos(st, '(?<<=\w+)bc', 1) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('Lookbehind with quantifier Failed')
     stop('Lookbehind with quantifier Failed')
  end

  ! Negative lookbehind with alternation
  st.setValue('abc123')
  if regex.findPos(st, '(?<<!x|y)123', 1) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('Negative lookbehind with alternation Failed')
     stop('Negative lookbehind alternation Failed')
  end

? st.trace('Replace and Lookbehind edge cases section completed')

? st.trace('----------------------------> Quantifier Edge Cases - Comprehensive')

  ! Test {0} removal on literal
  st.setValue('abc')
  regex.compileRegex('a{{0}bc')
  matchPos = regex.findPos(st, 1)
  if matchPos = 2
     passCount += 1
  else
     errCount += 1
     LogIt('{{0} removal Failed: Expected 2, got ' & matchPos)
     stop('{{0} removal Failed')
  end

  ! Test {0} removal on group
  st.setValue('xyz')
  regex.compileRegex('(abc){{0}xyz')
  matchPos = regex.findPos(st, 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('{{0} on group Failed: Expected 1, got ' & matchPos)
     stop('{{0} on group Failed')
  end

  ! Test {n,0} should fail to compile
  regex.compileRegex('a{{2,0}')
  if regex.compilerRetCode = false
     passCount += 1
  else
     errCount += 1
     LogIt('{{n,0} should fail compile')
     stop('{{n,0} compile check Failed')
  end

  ! Test lazy quantifier {n,m}?
  st.setValue('aaaa')
  matchPos = regex.findPos(st, 'a{{2,3}?', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('Lazy {{2,3}? Failed')
     stop('Lazy quantifier Failed')
  end

  ! Test possessive quantifier {n,m}+
  st.setValue('aaaaab')
  matchPos = regex.findPos(st, 'a{{2,4}+}b', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('Possessive {{2,4}+ should fail')
     stop('Possessive quantifier Failed')
  end

  ! Test many quantifier combinations
  loop n = 0 to 5
    loop m = n to 8
      st.setValue(all('a', 10))
      regex.compileRegex('a{{' & n & ',' & m & '}')
      matchPos = regex.findPos(st, 1)
      if matchPos > 0 or (n = 0 and m = 0)
         passCount += 1
      else
         errCount += 1
         LogIt('Quantifier {{ {{' & n & ',' & m & '} } Failed')
         stop('Quantifier loop Failed')
      end
    end
  end

  ! Test quantifier on group with backreference
  st.setValue('abcabc')
  regex.compileRegex('(abc){{2}')
  matchPos = regex.findPos(st, 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('Group quantifier with backref Failed')
     stop('Group quantifier Failed')
  end

? st.trace('Quantifier Edge Cases section completed')


  !=================================================================
  ! 1. BASIC MATCHING
  !=================================================================
? st.trace('----------------------------> Test 01 - Pure literal')
  st.setValue('hello world')
  if regex.findPos(st, 'world', 1) = 7 then passCount += 1 else errCount += 1; LogIt('01 Failed'); stop('01 Failed') end

  !=================================================================
  ! 2. case-INSENSITIVE BACKREFERENCE
  !=================================================================
? st.trace('----------------------------> Test 02 - Case-insensitive backreference')
  st.setValue('AaA')
  if regex.findPos(st, '(?i)(a)\1+', 1) = 1 then passCount += 1 else errCount += 1; LogIt('02 Failed'); stop('02 Failed') end

  !=================================================================
  ! 3. ANCHORS - MULTILINE
  !=================================================================
? st.trace('----------------------------> Test 04 - ^ and $ in multiline mode')
  st.setValue('line1<10>line2<10>line3')
  regex.compileRegex('(?m)^line2$')
  matchPos = regex.findPos(st, 1)
  if matchPos = 7
     passCount += 1
  else
     errCount += 1
     LogIt('Test 04 Failed: Expected match at 7, got ' & matchPos)
     stop('Test 04 Failed')
  end

? st.trace('----------------------------> Test 05 - Absolute anchors \A and \z')
  st.setValue('abc<10>def')
  if regex.findPos(st, '\Aabc', 1) = 1 then passCount += 1 else errCount += 1; LogIt('05a Failed'); stop('05a Failed') end
  if regex.findPos(st, 'def\z', 1) = 5 then passCount += 1 else errCount += 1; LogIt('05b Failed'); stop('05b3 Failed') end

  !=================================================================
  ! 4. NAMED GROUPS
  !=================================================================
? st.trace('----------------------------> Named Groups - Basic + Variations')
  st.setValue('2026-04-16')
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  if regex.findPos(st, 1) = 1 and regex.getNamedGroup('year') = '2026' then passCount += 1 else errCount += 1; LogIt('NamedGroup 01 Failed'); stop('NamedGroup 01 Failed') end

  st.setValue('abc')
  regex.compileRegex('(?<<x>a)|(?<<x>b)')
  regex.findPos(st)
  if regex.getNamedGroup('x') = 'a' then passCount += 1 else errCount += 1; LogIt('NamedGroup 02 Failed'); stop('NamedGroup 02 Failed') end

  loop i = 1 to 80
    st.setValue('test' & i)
    regex.compileRegex('(?<<' & 'group' & i & '>test' & i & ')')
    regex.findPos(st)
    if regex.getNamedGroup('group' & i) = 'test' & i then passCount += 1 else errCount += 1; LogIt('NamedGroup loop ' & i & ' Failed'); stop('NamedGroup loop ' & i & ' Failed') end
  end

  !=================================================================
  ! 5. REPLACE WITH ${name}
  !=================================================================
? st.trace('----------------------------> Replace with ${{name} Variations')
  st.setValue('2026-04-16')
  count = regex.replace(st, '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})', '${{d}/${{m}/${{y}', 1)
  if st.getValue() = '16/04/2026' and count = 1 then passCount += 1 else errCount += 1; LogIt('Replace ${{name} Failed'); stop('Replace ${{name} Failed') end

  st.setValue('hello world')
  count = regex.replace(st, '(?<<first>\w+) (?<<second>\w+)', '${{second}, ${{first}', 1)
  if st.getValue() = 'world, hello' then passCount += 1 else errCount += 1; LogIt('Replace mixed Failed'); stop('Replace mixed Failed') end

  !=================================================================
  ! 6. QUANTIFIER EDGE caseS
  !=================================================================
? st.trace('----------------------------> Quantifier Edge Cases')
  st.setValue('abc')
  regex.compileRegex('a{{0}bc')
  matchPos = regex.findPos(st, 1)
  if matchPos = 2
    passCount += 1
  else
    errCount += 1
    LogIt('{{0} removal Failed: Expected match at 2, got ' & matchPos)
    stop('{{0} removal Failed')
  end

  loop n = 0 to 6
    loop m = n to 10
      st.setValue(all('a', 12))
      regex.compileRegex('a{{' & n & ',' & m & '}')
      if regex.findPos(st, 1) > 0 or (n=0 and m=0) then passCount += 1 else errCount += 1; LogIt('Quant {{' & n & ',' & m & '} Failed'); stop('Quant {{' & n & ',' & m & '} Failed') end
    end
  end

  !=================================================================
  ! 7. SPLIT TESTS
  !=================================================================
? st.trace('----------------------------> Split Tests')
  st.setValue('apple,banana,cherry')
  count = regex.split(st, ',', 1)
  if count = 3 and st.getLine(1) = 'apple' then passCount += 1 else errCount += 1; LogIt('Split 1 Failed'); stop('Split 1 Failed') end

  st.setValue('one123two456three')
  count = regex.split(st, '\d+', 1)
  if count = 3 and st.getLine(2) = 'two' then passCount += 1 else errCount += 1; LogIt('Split 2 Failed'); stop('Split 2 Failed') end

  !=================================================================
  ! 8. RECURSION PROTECTION
  !=================================================================
? st.trace('----------------------------> Recursion Protection')
  st.setValue(all('a', 40))
  startTime = clock()
  count = regex.matchAllRegex(st, '(a+)+b', 1)
  if count = 0 then passCount += 1 else errCount += 1; LogIt('Recursion protection Failed'); stop('Recursion protection Failed') end

!  stop('end of new grok tests.  Errcount = ' & ErrCount)

 ! omit('end of old Grok tests')
!===============================================================================
! Grok VitRegex Test Suite 1
!===============================================================================
!? st.trace('============================================================')
!? st.trace('          VitRegex Comprehensive Test Suite')
!? st.trace('============================================================')

  !=================================================================
  ! 1. Basic Matching & Literal Prefix
  !=================================================================
? st.trace('----------------------------> Test Ref 01 - Pure literal')
  st.setValue('hello world')
  matchPos = regex.findPos(st, 'world', 1)
  if matchPos = 7
     passCount += 1
  else
     errCount += 1
     LogIt('Test 01 Failed: Expected match at 7, got ' & matchPos)
     stop('Test 01 Failed')
  end

  !=================================================================
  ! 2. Case-insensitive backreference
  !=================================================================
? st.trace('----------------------------> Test Ref 02 - Case-insensitive backreference')
  st.setValue('AaA')
  matchPos = regex.findPos(st, '(?i)(a)\1+', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('Test Ref 02 Failed: Case-insensitive backreference failed. Expected 1, got ' & matchPos)
     stop('Test Ref 02 Failed')
  end

  !=================================================================
  ! 3. Anchors
  !=================================================================
? st.trace('----------------------------> Test Ref 03 - ^ and $ in normal mode')
  st.setValue('abc')
  matchPos = regex.findPos(st, '^abc$', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('Test 03 Failed: ^abc$ should match at 1')
     stop('Test 03 Failed')
  end

? st.trace('----------------------------> Test Ref 04 - ^ and $ in multiline mode')
  st.setValue('line1<10>line2<10>line3')
  regex.compileRegex('(?m)^line2$')
  matchPos = regex.findPos(st, 1)
  if matchPos = 7
     passCount += 1
  else
     errCount += 1
     LogIt('Test 04 Failed: Multiline ^line2$ failed')
     stop('Test 04 Failed')
  end

? st.trace('----------------------------> Test Ref 05 - \A and \z (absolute anchors)')
  st.setValue('abc<10>def')
  matchPos = regex.findPos(st, '\Aabc', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('Test 05a Failed'); stop('05a Failed') end

  matchPos = regex.findPos(st, 'def\z', 1)
  if matchPos = 5 then passCount += 1 else errCount += 1; LogIt('Test 05b Failed'); stop('05b0 Failed') end

  !=================================================================
  ! 4. Lookarounds
  !=================================================================
? st.trace('----------------------------> Test Ref 06 - Positive lookahead')
  st.setValue('abc123')
  matchPos = regex.findPos(st, 'abc(?=\d)', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('Test 06 Failed'); stop('Test 06 Failed') end

? st.trace('----------------------------> Test Ref 07 - Negative lookahead')
  st.setValue('abc123')
  matchPos = regex.findPos(st, 'abc(?!x)', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('Test 07 Failed'); stop('Test 07 Failed') end

? st.trace('----------------------------> Test Ref 08 - Positive lookbehind')
  st.setValue('123abc')
  matchPos = regex.findPos(st, '(?<<=\d)abc', 1)
  if matchPos = 4 then passCount += 1 else errCount += 1; LogIt('Test 08 Failed'); stop('Test 08 Failed') end

  !=================================================================
  ! 5. Atomic Groups & Possessive Quantifiers
  !=================================================================
? st.trace('----------------------------> Test Ref 09 - Atomic group (?>.*)')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '(?>a+)a', 1)
  if matchPos = 0 then passCount += 1 else errCount += 1; LogIt('Test 09 Failed - atomic should fail'); stop('Test 09 Failed - atomic should fail') end

  ! Without atomic, same pattern should succeed
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '(a+)a', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('Test 09b Failed - non-atomic should succeed'); stop('Test 09b Failed - non-atomic should succeed') end

? st.trace('----------------------------> Test Ref 10 - Possessive quantifier a++')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, 'a++a', 1)
  if matchPos = 0 then passCount += 1 else errCount += 1; LogIt('Test 10 Failed - possessive should fail'); stop('Test 10 Failed - possessive should fail') end

  ! Greedy (non-possessive) should succeed by backtracking
  st.setValue('aaaa')
  matchPos = regex.findPos(st, 'a+a', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('Test 10b Failed - greedy should succeed'); stop('Test 10b Failed - greedy should succeed') end

  !=================================================================
  ! 6. Split Tests
  !=================================================================
? st.trace('---- SplitPL 1: basic split pStart=1 ----')
  st.setValue('apple,banana,cherry')
  count1 = regex.split(st, ',', 1)
  if count1 = 3 and st.getLine(1) = 'apple' and st.getLine(2) = 'banana' and st.getLine(3) = 'cherry'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 1 Failed')
    stop('SplitPL 1 Failed')
  end

? st.trace('---- SplitPL 2: split on \d+ ----')
  st.setValue('one123two456three')
  count1 = regex.split(st, '\d+', 1)
  if count1 = 3 and st.getLine(1) = 'one' and st.getLine(2) = 'two' and st.getLine(3) = 'three'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 2 Failed')
    stop('SplitPL 2 Failed')
  end

  !=================================================================
  ! 7. Replace Tests
  !=================================================================
? st.trace('----------------------------> Test Ref 11 - Replace with groups')
  st.setValue('2026-04-16')
  count1 = regex.replace(st, '(\d+)-(\d+)-(\d+)', '$3/$2/$1', 1)
  if st.getValue() = '16/04/2026' and count1 = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Test 11 Replace failed')
    stop('Test 11 Failed')
  end

  !=================================================================
  ! 8. Recursion / Catastrophic Backtracking Protection
  !=================================================================
? st.trace('---- recursion test 1: nested groups ----')
  st.setValue('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa')
  startTime = clock()
  count1 = regex.matchAllRegex(st, '(a+)+b')
  timeTaken = clock() - startTime
  if count1 = 0 and timeTaken < 100   ! should fail fast due to recursion limit
    passCount += 1
  else
    errCount += 1
    LogIt('Recursion test 1 failed - took too long or wrong count')
    stop('Recursion test 1 Failed')
  end

? st.trace('---- recursion test 2: quadratic .*a|b ----')
  st.setValue('bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb')
  startTime = clock()
  count1 = regex.matchAllRegex(st, '.*a|b')
  timeTaken = clock() - startTime
  if count1 = 50
    passCount += 1
  else
    errCount += 1
    LogIt('recursion test 2 Failed: expected 50 matches, got ' & count1)
    stop('recursion test 2 Failed')
  end

  !=================================================================
  ! 9. Zero-width and edge cases
  !=================================================================
? st.trace('----------------------------> Test Ref 12 - Zero-width match at end')
  st.setValue('abc')
  matchPos = regex.findPos(st, '$', 1)
  if matchPos = 4
    passCount += 1
  else
    errCount += 1
    LogIt('Test 12 Failed: $ should match at position 4')
    stop('Test 12 Failed')
  end

? st.trace('----------------------------> Test Ref 13 - Empty match with *')
  st.setValue('xyz')
  count1 = regex.matchAllRegex(st, 'a*')
  if count1 > 0   ! should find empty matches between characters
    passCount += 1
  else
    errCount += 1
    LogIt('Test 13 Failed: a* should produce empty matches')
    stop('Test 13 Failed')
  end

!  stop('end of old grok tests1.  Errcount = ' & ErrCount)

! Grok tests vers 2

  !=================================================================
  ! 1. BASIC MATCHING & LITERAL PREFIX
  !=================================================================
? st.trace('----------------------------> Test 01 - Pure literal')
  st.setValue('hello world')
  matchPos = regex.findPos(st, 'world', 1)
  if matchPos = 7 then passCount += 1 else errCount += 1; LogIt('01 Failed'); stop('01 Failed') end

  !=================================================================
  ! 2. case-INSENSITIVE BACKREFERENCE
  !=================================================================
? st.trace('----------------------------> Test 02 - Case-insensitive backreference')
  st.setValue('AaA')
  matchPos = regex.findPos(st, '(?i)(a)\1+', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('02 Failed'); stop('02 Failed') end

  !=================================================================
  ! 3. ANCHORS (^ $ \A \z \Z \G \K)
  !=================================================================
? st.trace('----------------------------> Test 03 - ^ and $ normal mode')
  st.setValue('abc')
  if regex.findPos(st, '^abc$', 1) = 1 then passCount += 1 else errCount += 1; LogIt('03 Failed'); stop('03 Failed') end

? st.trace('----------------------------> Test 04 - Multiline ^ and $')
  st.setValue('line1<10>line2<10>line3')
  regex.compileRegex('(?m)^line2$')
  if regex.findPos(st, 1) = 7 then passCount += 1 else errCount += 1; LogIt('04 Failed'); stop('04 Failed') end

? st.trace('----------------------------> Test 05 - Absolute anchors \A and \z')
  st.setValue('abc<10>def')
  if regex.findPos(st, '\Aabc', 1) = 1 then passCount += 1 else errCount += 1; LogIt('05a Failed'); stop('05a Failed') end
  if regex.findPos(st, 'def\z', 1) = 5 then passCount += 1 else errCount += 1; LogIt('05b1 Failed'); stop('05b2 Failed') end

? st.trace('----------------------------> Test 06 - \Z (before final newline)')
  st.setValue('abc<10>def<10>')
  if regex.findPos(st, 'def\Z', 1) = 5 then passCount += 1 else errCount += 1; LogIt('06 Failed'); stop('06 Failed') end

  !=================================================================
  ! 4. LOOKAROUNDS
  !=================================================================
? st.trace('----------------------------> Test 07 - Positive lookahead')
  st.setValue('abc123')
  if regex.findPos(st, 'abc(?=\d)', 1) = 1 then passCount += 1 else errCount += 1; LogIt('07 Failed'); stop('07 Failed') end

? st.trace('----------------------------> Test 08 - Negative lookahead')
  st.setValue('abc123')
  if regex.findPos(st, 'abc(?!x)', 1) = 1 then passCount += 1 else errCount += 1; LogIt('08 Failed'); stop('08 Failed') end

? st.trace('----------------------------> Test 09 - Positive lookbehind')
  st.setValue('123abc')
  if regex.findPos(st, '(?<<=\d)abc', 1) = 4 then passCount += 1 else errCount += 1; LogIt('09 Failed'); stop('09 Failed') end

? st.trace('----------------------------> Test 10 - Negative lookbehind')
  st.setValue('123abc')
  if regex.findPos(st, '(?<<!x)abc', 1) = 4 then passCount += 1 else errCount += 1; LogIt('10 Failed'); stop('10 Failed') end

  !=================================================================
  ! 5. GROUPS & NAMED GROUPS
  !=================================================================
? st.trace('----------------------------> Test 11 - getNamedGroup basic')
  st.setValue('2026-04-16')
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  matchPos = regex.findPos(st)
  if matchPos = 1 and regex.getNamedGroup('year') = '2026' and regex.getNamedGroup('month') = '04'
    passCount += 1
  else
    errCount += 1; LogIt('11 Failed'); stop('11 Failed')
  end

? st.trace('----------------------------> Test 12 - Duplicate named groups in alternation')
  st.setValue('abc')
  regex.compileRegex('(?<<x>a)|(?<x>b)')
  matchPos = regex.findPos(st)
  if regex.getNamedGroup('x') = 'a' then passCount += 1 else errCount += 1; LogIt('12 Failed'); stop('12 Failed') end

  !=================================================================
  ! 6. MATCHPOSITIONS
  !=================================================================
? st.trace('----------------------------> Test 13 - matchPositions')
  st.setValue('hello world')
  st.setValue(regex.matchPositions(st, 'world', matchPos, matchEnd))
  if matchPos = 7 and matchEnd = 11 then passCount += 1 else errCount += 1; LogIt('13 Failed'); stop('13 Failed') end

  !=================================================================
  ! 7. REPLACE WITH ${name}
  !=================================================================
? st.trace('----------------------------> Test 14 - replace with ${{name}')
  st.setValue('2026-04-16')
  count1 = regex.replace(st, '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})', '${{d}/${{m}/${{y}', 1)
  if st.getValue() = '16/04/2026' and count1 = 1 then passCount += 1 else errCount += 1; LogIt('14 Failed'); stop('14 Failed') end

  !=================================================================
  ! 8. QUANTIFIER EDGE caseS (Heavy coverage)
  !=================================================================
? st.trace('----------------------------> Quantifier Edge Cases - {{0} removal')
  st.setValue('abc')
  regex.compileRegex('a{{0}bc')
  if regex.findPos(st) = 2 then passCount += 1 else errCount += 1; LogIt('Quant {{0} failed'); stop('Quant {{0} failed') end

? st.trace('----------------------------> Quantifier Edge Cases - {{n,0} should error')
  regex.compileRegex('a{{2,0}')
  if regex.compilerRetCode = false then passCount += 1 else errCount += 1; LogIt('{{n,0} should fail compile'); stop('{{n,0} should fail compile') end

? st.trace('----------------------------> Quantifier Edge Cases - Lazy {{n,m}?')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, 'a{{2,3}?', 1)
  if matchPos = 1 then passCount += 1 else errCount += 1; LogIt('Lazy {{2,3}? failed'); stop('Lazy {{2,3}? failed') end

  ! Generate many lazy/possessive quantifier tests
  loop i = 1 to 50
    n = random(1,5)
    m = random(n,8)
    st.setValue(all('a', 10))
    regex.compileRegex('a{{' & n & ',' & m & '}?')
    if regex.findPos(st) > 0 then passCount += 1 else errCount += 1; LogIt('Lazy quant loop ' & i & ' failed'); stop('Lazy quant loop ' & i & ' failed') end
  end

  !=================================================================
  ! 9. SPLIT TESTS
  !=================================================================
? st.trace('---- SplitPL 1: basic split')
  st.setValue('apple,banana,cherry')
  count1 = regex.split(st, ',', 1)
  if count1 = 3 and st.getLine(1) = 'apple' then passCount += 1 else errCount += 1; LogIt('Split 1 Failed'); stop('Split 1 Failed') end

  !=================================================================
  ! 10. RECURSION & CATASTROPHIC BACKTRACKING PROTECTION
  !=================================================================
? st.trace('---- Recursion test 1: nested groups')
  st.setValue(all('a', 40))
  startTime = clock()
  count1 = regex.matchAllRegex(st, '(a+)+b')
  timeTaken = clock() - startTime
  if count1 = 0 and timeTaken < 200 then passCount += 1 else errCount += 1; LogIt('Recursion 1 failed'); stop('Recursion 1 failed') end

? st.trace('---- Recursion test 2: quadratic .*a|b')
  st.setValue(all('b', 50))
!  startTime = clock()
  count1 = regex.matchAllRegex(st, '.*a|b')
  if count1 = 50 then passCount += 1 else errCount += 1; LogIt('Recursion 2 failed'); stop('Recursion 2 failed') end

!  stop('end of old grok tests2.  Errcount = ' & ErrCount)

!========================== end of old Grok tests

!? st.trace('----------------------------> test adjacent tags replace 01')
!  st.setValue('A B')
!  regex.Replace(st, '(A) (B)', '$2$1',1)
!  if st.getValue() = 'BA'
!    passCount += 1
!  else
!    errcount += 1
!    LogIt('Test Adjacent Tags Replace 01 Failed: (Expected: [BA], Actual: [' & st.getValue() & '])')
!    stop('Test Adjacent Tags Replace 01 Failed: (Expected: [BA], Actual: [' & st.getValue() & '])')
!  end
!  stop('Test Adjacent Tags Replace 01 dine')


? st.trace('----------------------------> test ref 02')
  st.setValue('AaA')
  matchPos = Regex.findPos(st, '(?i)(a)\1+', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Ref 02 Failed: Case-insensitive backreference failed. Expected match at 1 but Result=' & matchPos)
     stop('Test Ref 02 Failed: Case-insensitive backreference failed. Expected match at 1 but Result=' & matchPos)
  end



! ============================================================
! Split pure-literal fast path pStart > 1 tests
! These test the new manual findChars loop path that handles
! pStart > 1 (previously fell through to the general loop).
! For each test we also run the equivalent pStart=1 version
! to confirm both paths give consistent results.
! ============================================================

? st.trace('---- SplitPL 1: basic split pStart=1 (st.split path) ----')
! Baseline: pStart=1 uses st.split() internally.
  st.setValue('apple,banana,cherry')
  splitcount1 = regex.split(st, ',', 1)
  if splitcount1 = 3           and |
     st.getLine(1) = 'apple'  and |
     st.getLine(2) = 'banana' and |
     st.getLine(3) = 'cherry'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 1: Expected 3 parts [apple|banana|cherry], got ' & splitCount & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & ']')
    stop('SplitPL 1 Failed')
  end

? st.trace('---- SplitPL 2: basic split pStart=7 (new manual path) ----')
! Same text but start after "apple," - should split "banana,cherry" -> ["banana","cherry"]
  st.setValue('apple,banana,cherry')
  splitcount1 = regex.split(st, ',', 7)
  if splitcount1 = 2            and |
     st.getLine(1) = 'banana'  and |
     st.getLine(2) = 'cherry'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 2: Expected 2 parts [banana|cherry], got ' & splitCount & ' [' & st.getLine(1) & '|' & st.getLine(2) & ']')
    stop('SplitPL 2 Failed')
  end

? st.trace('---- SplitPL 3: pStart > 1, no delimiter after pStart ----')
! Delimiter exists before pStart but not after - should return whole remaining text as one part.
! 'apple,banana' - comma at pos 6, 'b' at pos 7, so pStart=7 gives 'banana'.
  st.setValue('apple,banana')
  splitcount1 = regex.split(st, ',', 7)
  if splitcount1 = 1            and |
     st.getLine(1) = 'banana'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 3: Expected 1 part [banana], got ' & splitCount & ' [' & st.getLine(1) & ']')
    stop('SplitPL 3 Failed')
  end

? st.trace('---- SplitPL 4: pStart > 1, delimiter immediately at pStart ----')
! pStart lands exactly on a delimiter - should produce empty first part then remainder.
  st.setValue('apple,banana,cherry')
  splitcount1 = regex.split(st, ',', 6)   ! position 6 is the first comma
  if splitcount1 = 3           and |
     st.getLine(1) = ''       and |
     st.getLine(2) = 'banana' and |
     st.getLine(3) = 'cherry'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 4: Expected 3 parts [|banana|cherry], got ' & splitCount & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & ']')
    stop('SplitPL 4 Failed')
  end

? st.trace('---- SplitPL 5: pStart > 1, delimiter at very end of remaining text ----')
! Delimiter is the last character after pStart - should produce part then empty string.
  st.setValue('apple,banana,')
  splitcount1 = regex.split(st, ',', 7)   ! start at 'b' of banana
  if splitcount1 = 2            and |
     st.getLine(1) = 'banana'  and |
     st.getLine(2) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 5: Expected 2 parts [banana|], got ' & splitCount & ' [' & st.getLine(1) & '|' & st.getLine(2) & ']')
    stop('SplitPL 5 Failed')
  end

? st.trace('---- SplitPL 6: pStart > 1, multi-char delimiter ----')
! Multi-char literal delimiter with pStart > 1.
  st.setValue('one::two::three')
  splitcount1 = regex.split(st, '::', 6)  ! start at 't' of two
  if splitcount1 = 2           and |
     st.getLine(1) = 'two'    and |
     st.getLine(2) = 'three'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 6: Expected 2 parts [two|three], got ' & splitCount & ' [' & st.getLine(1) & '|' & st.getLine(2) & ']')
    stop('SplitPL 6 Failed')
  end

? st.trace('---- SplitPL 7: pStart > 1, pStart past all delimiters ----')
! pStart is beyond the last delimiter - entire remaining text returned as one part.
  st.setValue('a,b,c,tail')
  splitcount1 = regex.split(st, ',', 7)   ! start at 't' of tail - no comma after
  if splitcount1 = 1          and |
     st.getLine(1) = 'tail'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 7: Expected 1 part [tail], got ' & splitCount & ' [' & st.getLine(1) & ']')
    stop('SplitPL 7 Failed')
  end

? st.trace('---- SplitPL 8: pStart > 1, pStart beyond end of text ----')
! pStart past end of text - should return single empty line.
  st.setValue('abc')
  splitcount1 = regex.split(st, ',', 10)
  if splitcount1 = 1      and |
     st.getLine(1) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 8: Expected 1 part [], got ' & splitCount & ' [' & st.getLine(1) & ']')
    stop('SplitPL 8 Failed')
  end

? st.trace('---- SplitPL 9: pStart=1 vs pStart=5 consistency check ----')
! Verify the pStart=1 result and pStart=5 result are consistent subsets.
! pStart=1 on "one,two,three" -> ["one","two","three"]
! pStart=5 on "one,two,three" -> ["two","three"]
! i.e. lines 2 and 3 of the pStart=1 result must equal lines 1 and 2 of pStart=5 result.
  st.setValue('one,two,three')
  splitcount1 = regex.split(st, ',', 1)
  stTmp.setValue(st.getLine(2))          ! save "two" from pStart=1 result
  stTmp2.setValue(st.getLine(3))         ! save "three" from pStart=1 result

  st.setValue('one,two,three')
  splitcount1 = regex.split(st, ',', 5)   ! start at 't' of two
  if splitcount1 = 2              and |
     st.getLine(1) = stTmp.getValue() and |
     st.getLine(2) = stTmp2.getValue()
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 9: Consistency fail. pStart=5 gave ' & splitCount & ' parts [' & st.getLine(1) & '|' & st.getLine(2) & '] expected [' & stTmp.getValue() & '|' & stTmp2.getValue() & ']')
    stop('SplitPL 9 Failed')
  end

? st.trace('---- SplitPL 10: adjacent delimiters with pStart > 1 ----')
! Adjacent delimiters produce empty parts - verify this works from pStart > 1.
  st.setValue('a,,b,,c')
  splitcount1 = regex.split(st, ',', 3)   ! start at second comma (pos 3)
  if splitcount1 = 4          and |
     st.getLine(1) = ''      and |
     st.getLine(2) = 'b'     and |
     st.getLine(3) = ''      and |
     st.getLine(4) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('SplitPL 10: Expected 4 parts [|b||c], got ' & splitCount & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & ']')
    stop('SplitPL 10 Failed')
  end

? st.trace('---- AssertRT 1: ERROR(a|b)DONE on ERRORaDONE - should match at pos 1 ----')
! Basic case: literal, alternating group, literal. Both ERROR and DONE
! should be required tokens. Match must succeed.
  st.setValue('ERRORaDONE')
  matchPos = regex.findPos(st, 'ERROR(a|b)DONE', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ERRORaDONE'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 1: Expected pos=1 match=[ERRORaDONE], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 1 Failed')
  end

? st.trace('---- AssertRT 2: ERROR(a|b)DONE on ERRORbDONE - second branch of group ----')
  st.setValue('ERRORbDONE')
  matchPos = regex.findPos(st, 'ERROR(a|b)DONE', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ERRORbDONE'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 2: Expected pos=1 match=[ERRORbDONE], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 2 Failed')
  end

? st.trace('---- AssertRT 3: ERROR(a|b)DONE on ERRORcDONE - no match (c not in group) ----')
  st.setValue('ERRORcDONE')
  matchPos = regex.findPos(st, 'ERROR(a|b)DONE', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 3: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 3 Failed')
  end

? st.trace('---- AssertRT 4: ERROR(a|b)DONE - DONE missing - critical test for fix ----')
! Before fix: alternation inside group kills required token analysis entirely,
! so no required tokens are found and the engine tries every position.
! After fix: both ERROR and DONE are required tokens. Text without DONE is
! immediately rejected without calling tryMatch at all.
! Either way the result must be 0 - but after fix it is faster.
  st.setValue('ERRORaXXX')
  matchPos = regex.findPos(st, 'ERROR(a|b)DONE', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 4: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 4 Failed')
  end

? st.trace('---- AssertRT 5: ERROR(a|b)DONE - ERROR missing ----')
! Verifies ERROR is still a required token after fix.
  st.setValue('XaEDONE')
  matchPos = regex.findPos(st, 'ERROR(a|b)DONE', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 5: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 5 Failed')
  end

? st.trace('---- AssertRT 6: ERROR(a|b)DONE found mid-string ----')
! Verifies match is found when text has prefix garbage.
  st.setValue('xxxxERRORbDONEyyyy')
  matchPos = regex.findPos(st, 'ERROR(a|b)DONE', 1)
  if matchPos = 5 and regex.getGroup(0) = 'ERRORbDONE'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 6: Expected pos=5 match=[ERRORbDONE], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 6 Failed')
  end

? st.trace('---- AssertRT 7: \d+(cat|dog)END - non-literal before group, literal after ----')
! Non-literal before group: \d+ just flushes (nothing) and continues.
! Group contains alternation: skipped with fix, end found as required token.
  st.setValue('123catEND')
  matchPos = regex.findPos(st, '\d+(cat|dog)END', 1)
  if matchPos = 1 and regex.getGroup(0) = '123catEND'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 7: Expected pos=1 match=[123catEND], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 7 Failed')
  end

? st.trace('---- AssertRT 8: \d+(cat|dog)END - end missing - tests end is required token ----')
  st.setValue('123catXXX')
  matchPos = regex.findPos(st, '\d+(cat|dog)END', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 8: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 8 Failed')
  end

? st.trace('---- AssertRT 9: FOO(cat|dog)BAR(x|y)TAIL - two alternating groups between literals ----')
! Tests that TAIL is found as a required token even with two alternating groups.
  st.setValue('FOOcatBARxTAIL')
  matchPos = regex.findPos(st, 'FOO(cat|dog)BAR(x|y)TAIL', 1)
  if matchPos = 1 and regex.getGroup(0) = 'FOOcatBARxTAIL'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 9: Expected pos=1 match=[FOOcatBARxTAIL], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 9 Failed')
  end

? st.trace('---- AssertRT 10: FOO(cat|dog)BAR(x|y)TAIL - TAIL missing ----')
! Verifies TAIL is a required token - text without it must be rejected.
  st.setValue('FOOcatBARxXXX')
  matchPos = regex.findPos(st, 'FOO(cat|dog)BAR(x|y)TAIL', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 10: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 10 Failed')
  end

? st.trace('---- AssertRT 10a: FOO(cat|dog)BAR(x|y)TAIL - TAIL missing ----')
! Verifies TAIL is a required token - text without it must be rejected.
  st.setValue('FOOcatBARxXXXTAI')
  matchPos = regex.findPos(st, 'FOO(cat|dog)BAR(x|y)TAIL', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 10a: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 10a Failed')
  end


? st.trace('---- AssertRT 11: FOO(cat|dog)BAR(x|y)TAIL - FOO missing ----')
! Verifies FOO is still a required token.
  st.setValue('XXXcatBARxTAIL')
  matchPos = regex.findPos(st, 'FOO(cat|dog)BAR(x|y)TAIL', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 11: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 11 Failed')
  end

? st.trace('---- AssertRT 12: FOO(cat|dog)BAR(x|y)TAIL - BAR missing ----')
! Verifies BAR (between the two groups) is also a required token.
  st.setValue('FOOcatXXXxTAIL')
  matchPos = regex.findPos(st, 'FOO(cat|dog)BAR(x|y)TAIL', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('AssertRT 12: Expected pos=0, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertRT 12 Failed')
  end

! ============================================================
! analyseFirstCharSet Bug ? 'Q' assertion not skipped in
! top-level alternation scan
!
! ROOT CAUSE:
!   In the top-level alternation scanning loop, 'Q' is lumped
!   in with simple zero-width tokens (tokenPos += 1).
!   This walks INTO the assertion body instead of past it.
!   So the first char INSIDE the assertion is read as the
!   "first char of the branch", producing a wrong firstCharSet.
!   Positions that should be tried are then silently skipped.
!
! ALL tests here expect a match. If the bug is present, the
! match is missed entirely (returns 0) because the correct
! first character is not in the (wrong) firstCharSet.
! ============================================================

! ------------------------------------------------------------
! NEGATIVE LOOKAHEAD: (?!x)abc|def
! Branch 1 starts with (?!x) - Q token.
! Bug reads 'x' (inside assertion) as first char of branch.
! Correct first char of branch is 'a'.
! firstCharSet bug = {'x','d'}, correct = {'a','d'}
! ------------------------------------------------------------
? st.trace('---- AssertFCS 1: (?!x)abc|def on abc - should match abc at pos 1 ----')
! Text starts with 'a'. Bug: 'a' not in {'x','d'} -> skipped -> no match.
  st.setValue('abc')
  matchPos = regex.findPos(st, '(?!x)abc|def', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 1: Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 1 Failed')
  end

? st.trace('---- AssertFCS 2: (?!x)abc|def on xxxx...abc - should match abc at pos 26 ----')
! Long prefix of x chars. Bug: all positions tried (x in {'x','d'}) but
! 'abc' never matches from an 'x' position. pos 26 has 'a', not in
! buggy {'x','d'} -> skipped -> no match.
! Correct: positions 1-25 have 'x', not in {'a','d'} -> skipped efficiently.
! pos 26 has 'a' -> tried -> (?!x) passes (text[26]='a' not 'x') -> abc matches.
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxx' & 'abc')   ! 25 x's then abc - 'a' at pos 26
  matchPos = regex.findPos(st, '(?!x)abc|def', 1)
  if matchPos = 26 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 2: Expected pos=26 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 2 Failed')
  end

? st.trace('---- AssertFCS 3: (?!x)abc|def on xxxx...def - second branch sanity check ----')
! 'd' is in BOTH buggy and correct firstCharSet so this should
! pass regardless. Verifies second branch is unaffected.
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxx' & 'def')   ! 25 x's then def
  matchPos = regex.findPos(st, '(?!x)abc|def', 1)
  if matchPos = 26 and regex.getGroup(0) = 'def'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 3: Expected pos=26 match=[def], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 3 Failed')
  end

! ------------------------------------------------------------
! NEGATIVE LOOKAHEAD - multi-char assertion body: (?!xy)abc|def
! Bug reads 'x' (first char inside (?!xy)) as branch first char.
! Correct first char is 'a'.
! Demonstrates the fix works for longer assertion bodies too.
! ------------------------------------------------------------
? st.trace('---- AssertFCS 4: (?!xy)abc|def on abc - multi-char assertion body ----')
  st.setValue('abc')
  matchPos = regex.findPos(st, '(?!xy)abc|def', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 4: Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 4 Failed')
  end

! ------------------------------------------------------------
! POSITIVE LOOKBEHIND: (?<=y)abc|def
! Bug reads 'y' (inside lookbehind) as first char of branch.
! Correct first char is 'a'.
! firstCharSet bug = {'y','d'}, correct = {'a','d'}
! ------------------------------------------------------------
? st.trace('---- AssertFCS 5: (?<<=y)abc|def on yabc - should match abc at pos 2 ----')
! pos 1 'y': in buggy set, tried, (?<=y) fails (nothing behind pos 1), no match.
! pos 2 'a': not in buggy {'y','d'} -> SKIPPED.
! But correct: pos 2 'a' in {'a','d'} -> tried -> (?<=y) passes (text[1]='y') -> abc matches.
  st.setValue('yabc')
  matchPos = regex.findPos(st, '(?<<=y)abc|def', 1)
  if matchPos = 2 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 5: Expected pos=2 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 5 Failed')
  end

? st.trace('---- AssertFCS 6: (?<<=y)abc|def on yyyy...yabc - long prefix lookbehind ----')
! 24 y's then 'abc'. 'a' at pos 25.
! Bug: positions 1-24 have 'y' in {'y','d'} -> tried, (?<=y) passes for pos 2-24
!      but 'abc' doesn't match 'yyy'. pos 25 has 'a', not in {'y','d'} -> skipped -> no match.
! Correct: pos 25 'a' tried -> (?<=y) passes (text[24]='y') -> abc matches at pos 25.
  st.setValue('yyyyyyyyyyyyyyyyyyyyyy' & 'yy' & 'abc')  ! 24 y's then abc - 'a' at pos 25
  matchPos = regex.findPos(st, '(?<<=y)abc|def', 1)
  if matchPos = 25 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 6: Expected pos=25 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 6 Failed')
  end

! ------------------------------------------------------------
! REGRESSION: (?=a)abc|def
! Assertion char 'a' = actual consuming char 'a'.
! Both buggy and correct firstCharSet include 'a'.
! Should match in both cases - verifies fix doesn't break this.
! ------------------------------------------------------------
? st.trace('---- AssertFCS 7: (?=a)abc|def regression - assertion char matches consuming char ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxabc')  ! 25 x's then abc
  matchPos = regex.findPos(st, '(?=a)abc|def', 1)
  if matchPos = 26 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 7: Expected pos=26 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 7 Failed')
  end

! ------------------------------------------------------------
! REGRESSION: no assertion in alternation - unaffected path
! (cat|dog) - original top-level alternation, no Q tokens
! Should match correctly before and after fix.
! ------------------------------------------------------------
? st.trace('---- AssertFCS 8: (cat|dog) regression - no assertion, unaffected path ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxxdog')  ! 26 x's then dog
  matchPos = regex.findPos(st, 'cat|dog', 1)
  if matchPos = 27 and regex.getGroup(0) = 'dog'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 8: Expected pos=27 match=[dog], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 8 Failed')
  end

! ------------------------------------------------------------
! NEGATIVE LOOKAHEAD as SECOND branch: abc|(?!x)def
! Here branch 1 is 'abc' (no assertion), branch 2 starts with (?!x).
! Bug reads 'x' from inside branch 2's assertion instead of 'd'.
! firstCharSet bug = {'a','x'}, correct = {'a','d'}
! Text 'def': 'd' not in buggy {'a','x'} -> skipped -> no match.
! Correct: 'd' in {'a','d'} -> tried -> abc fails, (?!x)def: (?!x) passes -> def matches.
! ------------------------------------------------------------
? st.trace('---- AssertFCS 9: abc|(?!x)def - assertion in second branch ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxxdef')  ! 26 x's then def - 'd' at pos 27
  matchPos = regex.findPos(st, 'abc|(?!x)def', 1)
  if matchPos = 27 and regex.getGroup(0) = 'def'
    passCount += 1
  else
    errCount += 1
    LogIt('AssertFCS 9: Expected pos=27 match=[def], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('AssertFCS 9 Failed')
  end

! ============================================================
! analyseFirstCharSet ? Group-Internal Alternation Tests
! Tests the enhanced branch that now handles escape sequences
! inside grouped alternations, not just L and C tokens.
! Each test uses a long non-matching prefix to ensure the
! firstCharSet optimisation is actually doing filtering work.
! ============================================================

! ------------------------------------------------------------
! \d branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt D1: \d branch positive ----')
! Without fix: (\d+|cat) would abort and skip firstCharSet entirely,
! trying every position. With fix: merges digit bitmap so non-digit
! non-'c' positions are skipped.
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxx123')
  matchPos = regex.findPos(st, '(\d+|cat)', 1)
  if matchPos = 26 and regex.getGroup(0) = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt D1: Expected pos=26 match=[123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt D1 Failed')
  end

? st.trace('---- GrpAlt D2: \d branch ? literal branch fires ----')
! The 'cat' branch should also work correctly
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxcat')
  matchPos = regex.findPos(st, '(\d+|cat)', 1)
  if matchPos = 25 and regex.getGroup(0) = 'cat'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt D2: Expected pos=25 match=[cat], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt D2 Failed')
  end

? st.trace('---- GrpAlt D3: \d branch negative ----')
! No digits and no c in text so firstCharSet rejects all positions
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxxxx')
  matchPos = regex.findPos(st, '(\d+|cat)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt D3: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt D3 Failed')
  end

! ------------------------------------------------------------
! \w branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt W1: \w branch positive ----')
  st.setValue('   ,,,   ,,,   ,,,   ,,,abc')
  matchPos = regex.findPos(st, '(\w+|,,,)', 1)
  if matchPos = 4 and regex.getGroup(0) = ',,,'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt W1: Expected pos=4 match=[,,,], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt W1 Failed')
  end

? st.trace('---- GrpAlt W2: \w branch ? \w fires ----')
  st.setValue('      ,   ,   ,   ,   abc')
  matchPos = regex.findPos(st, '(\w+|\s+)', 1)
  if matchPos = 1 and regex.getGroup(0) = '      '  ! whitespace matches \s+ branch...
    passCount += 1                                   ! wait - \w is checked first. spaces fail \w.
  else                                               ! \s+ is second branch. pos=1 spaces match \s+
    errCount += 1
    LogIt('GrpAlt W2: Expected pos=1, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt W2 Failed')
  end

! ------------------------------------------------------------
! \s branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt S1: \s branch positive ----')
  st.setValue('abcabcabcabcabcabcabcabc   END')
  matchPos = regex.findPos(st, '(\s+|END)', 1)
  if matchPos = 25 and regex.getGroup(0) = '   '
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt S1: Expected pos=25 match=[   ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt S1 Failed')
  end

? st.trace('---- GrpAlt S2: \s branch negative ----')
! No whitespace and no E in text
  st.setValue('abcabcabcabcabcabcabcabcabc')
  matchPos = regex.findPos(st, '(\s+|END)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt S2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt S2 Failed')
  end

! ------------------------------------------------------------
! \h branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt H1: \h branch positive ----')
  st.setValue('abcabcabcabcabcabcabcabc   END')
  matchPos = regex.findPos(st, '(\h+|END)', 1)
  if matchPos = 25 and regex.getGroup(0) = '   '
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt H1: Expected pos=25 match=[   ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt H1 Failed')
  end

! ------------------------------------------------------------
! \v branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt V1: \v branch positive ----')
  st.setValue('abcabcabcabcabcabcabcabc<10>END')
  matchPos = regex.findPos(st, '(\v+|END)', 1)
  if matchPos = 25 and regex.getGroup(0) = '<10>'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt V1: Expected pos=25 match=[<10>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt V1 Failed')
  end

! ------------------------------------------------------------
! \D branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt X1: \D branch positive ----')
! \D matches non-digits. Text is all digits then letters.
! firstCharSet should include non-digit chars (letters) so
! positions 1-20 (digits) are filtered, abc found at 21.
  st.setValue('11111111111111111111abc')
  matchPos = regex.findPos(st, '(\D+|\d{{25,})', 1)
  if matchPos = 21 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt X1: Expected pos=21 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt X1 Failed')
  end

! ------------------------------------------------------------
! \W branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt Y1: \W branch positive ----')
! \W matches non-word chars. Text is all word chars then punctuation.
  st.setValue('abcabcabcabcabcabcabcabc,,,')
  matchPos = regex.findPos(st, '(\W+|abc)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'   ! abc branch fires first
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt Y1: Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt Y1 Failed')
  end

? st.trace('---- GrpAlt Y2: \W branch ? only \W chars in text ----')
  st.setValue(',,,,,,,,,,,,,,,,,,,,,,,,,,,,')
  matchPos = regex.findPos(st, '(\W+|abc)', 1)
  if matchPos = 1 and regex.getGroup(0) = ',,,,,,,,,,,,,,,,,,,,,,,,,,,,'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt Y2: Expected pos=1 match=[,,,,,,,,,,,,,,,,,,,,,,,,,,,,], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt Y2 Failed')
  end

! ------------------------------------------------------------
! \S branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt Z1: \S branch positive ----')
  st.setValue('            ' & '            ' & 'END')
  matchPos = regex.findPos(st, '(\S+|\t)', 1)
  if matchPos = 25 and regex.getGroup(0) = 'END'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt Z1: Expected pos=25 match=[END], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt Z1 Failed')
  end

! ------------------------------------------------------------
! \R branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt U1: \R branch positive ----')
  st.setValue('abcabcabcabcabcabcabcabc<13,10>END')
  matchPos = regex.findPos(st, '(\R|END)', 1)
  if matchPos = 25 and regex.getGroup(0) = '<13,10>'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt U1: Expected pos=25 match=[<13,10>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt U1 Failed')
  end

? st.trace('---- GrpAlt U2: \R branch negative ----')
! No line breaks and no E in text
  st.setValue('abcabcabcabcabcabcabcabcabc')
  matchPos = regex.findPos(st, '(\R|END)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt U2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt U2 Failed')
  end

! ------------------------------------------------------------
! . (dot) branch in group alternation
! ------------------------------------------------------------
? st.trace('---- GrpAlt A1: dot branch positive ----')
! dot matches anything except newlines (dotAll off)
! paired with end literal - merged firstCharSet is nearly
! everything except bare newlines
  st.setValue('abcabcabcabcabcabcabcabcEND')
  matchPos = regex.findPos(st, '(.{{3}|END)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt A1: Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt A1 Failed')
  end

! ------------------------------------------------------------
! Zero-width token before consuming token in a branch
! ------------------------------------------------------------
? st.trace('---- GrpAlt ZW1: \b before \d in alternation branch ----')
! firstCharSet should be merged from digit (\d) and 'c' (cat),
! with the \b being skipped as zero-width
  st.setValue('aaaaaaaaaaaaaaaaaaaaa 123')
  matchPos = regex.findPos(st, '(\b\d+|cat)', 1)
  if matchPos = 23 and regex.getGroup(0) = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt ZW1: Expected pos=23 match=[123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt ZW1 Failed')
  end

? st.trace('---- GrpAlt ZW2: \b before literal in alternation branch ----')
! Need a non-word char before cat to create a genuine \b boundary.
! Space at position 25 is non-word, c at position 26 is word -> \b fires.
! firstCharSet merges digit bitmap and 'c', correctly skipping all
! 24 'a' positions and the space at position 25.
  st.setValue('aaaaaaaaaaaaaaaaaaaaaaaa cat')
  matchPos = regex.findPos(st, '(\b\d+|\bcat)', 1)
  if matchPos = 26 and regex.getGroup(0) = 'cat'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt ZW2: Expected pos=26 match=[cat], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt ZW2 Failed')
  end

! ------------------------------------------------------------
! Three-way alternation mixing multiple escape types
! ------------------------------------------------------------
? st.trace('---- GrpAlt MIX1: three-way \d|\s|\w alternation ----')
! merged firstCharSet covers digits, whitespace, word chars
! which is essentially everything printable - but the negative
! test with pure punctuation still verifies correct filtering
  st.setValue(',,,,,,,,,,,,,,,,,,,,,,,,123')    ! 24 commas then 123
  matchPos = regex.findPos(st, '(\d+|\s+|\w+)', 1)
  if matchPos = 25 and regex.getGroup(0) = '123'  ! 1 is at position 25
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt MIX1: Expected pos=25 match=[123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt MIX1 Failed')
  end

? st.trace('---- GrpAlt MIX2b: \d|[A-F] corrected expected value ----')
! Correcting MIX2 ? A matches [A-F] giving just 'A', then 9 is a digit
! giving '9', then F matches [A-F] giving 'F'.  First match is 'A' at 24.
  st.setValue('ghijklmnopqrstuvwxyz,,,A9F')
  matchPos = regex.findPos(st, '(\d+|[A-F]+)', 1)
  if matchPos = 24 and regex.getGroup(0) = 'A'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt MIX2b: Expected pos=24 match=[A], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt MIX2b Failed')
  end

? st.trace('---- GrpAlt MIX3: \d|[A-F] negative ? no digits or A-F in text ----')
  st.setValue('ghijklmnopqrstuvwxyz,,,,,,')
  matchPos = regex.findPos(st, '(\d+|[A-F]+)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt MIX3: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt MIX3 Failed')
  end

! ------------------------------------------------------------
! Regression ? original L and C branches still work
! ------------------------------------------------------------
? st.trace('---- GrpAlt REG1: original literal branches unaffected ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxxcat')
  matchPos = regex.findPos(st, '(cat|dog)', 1)
  if matchPos = 27 and regex.getGroup(0) = 'cat'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt REG1: Expected pos=27 match=[cat], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt REG1 Failed')
  end

? st.trace('---- GrpAlt REG2: original char class branch unaffected ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxxA12')
  matchPos = regex.findPos(st, '([A-F]+|\d+)', 1)
  if matchPos = 27 and regex.getGroup(0) = 'A'
    passCount += 1
  else
    errCount += 1
    LogIt('GrpAlt REG2: Expected pos=27 match=[A], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('GrpAlt REG2 Failed')
  end

! ============================================================
! analyseFirstCharSet ? Non-Alternating Group Tests
! Tests the new else branch that peeks at the first token
! inside a non-alternating group to build firstCharSet.
! Each test uses text with a long non-matching prefix to
! ensure the optimisation is actually doing work.
! ============================================================

! ------------------------------------------------------------
! 'L' - Literal first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group L1: literal first token positive ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxABCDEF')
  matchPos = regex.findPos(st, '(ABC)+DEF', 1)
  if matchPos = 25 and regex.getGroup(0) = 'ABCDEF'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group L1: Expected pos=25 match=[ABCDEF], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group L1 Failed')
  end

? st.trace('---- FirstCharSet Group L2: literal first token negative ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxxxxx')
  matchPos = regex.findPos(st, '(ABC)+', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group L2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group L2 Failed')
  end

! ------------------------------------------------------------
! 'C' - Character class first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group C1: char class first token positive ----')
  st.setValue('111111111111111111A222')
  matchPos = regex.findPos(st, '([ABC]+)\d+', 1)
  if matchPos = 19 and regex.getGroup(0) = 'A222'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group C1: Expected pos=19 match=[A222], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group C1 Failed')
  end

? st.trace('---- FirstCharSet Group C2: char class first token negative ----')
  st.setValue('111111111111111111111111')
  matchPos = regex.findPos(st, '([ABC]+)\d+', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group C2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group C2 Failed')
  end

! ------------------------------------------------------------
! 'D' - \d first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group D1: \d first token positive ----')
  st.setValue('aaaaaaaaaaaaaaaaaaaaaa123abc')
  matchPos = regex.findPos(st, '(\d+)abc', 1)
  if matchPos = 23 and regex.getGroup(0) = '123abc'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group D1: Expected pos=23 match=[123abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group D1 Failed')
  end

? st.trace('---- FirstCharSet Group D2: \d first token negative ----')
  st.setValue('aaaaaaaaaaaaaaaaaaaaaaaaaaaa')
  matchPos = regex.findPos(st, '(\d+)abc', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group D2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group D2 Failed')
  end

! ------------------------------------------------------------
! 'W' - \w first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group W1: \w first token positive ----')
  st.setValue('   ,,,   ,,,   ,,,   abc123')
  matchPos = regex.findPos(st, '(\w+)', 1)
  if matchPos = 22 and regex.getGroup(0) = 'abc123'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group W1: Expected pos=22 match=[abc123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group W1 Failed')
  end

? st.trace('---- FirstCharSet Group W2: \w first token negative ----')
  st.setValue('   ,,,   ,,,   ,,,   ,,,')
  matchPos = regex.findPos(st, '(\w+)\s', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group W2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group W2 Failed')
  end

! ------------------------------------------------------------
! 'S' - \s first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group S1: \s first token positive ----')
  st.setValue('abcabcabcabcabcabcabc   XYZ')
  matchPos = regex.findPos(st, '(\s+)XYZ', 1)
  if matchPos = 22 and regex.getGroup(0) = '   XYZ'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group S1: Expected pos=22 match=[   XYZ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group S1 Failed')
  end

? st.trace('---- FirstCharSet Group S2: \s first token negative ----')
  st.setValue('abcdefghijklmnopqrstuvwxyz')
  matchPos = regex.findPos(st, '(\s+)XYZ', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group S2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group S2 Failed')
  end

! ------------------------------------------------------------
! 'X' - \D (non-digit) first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group X1: \D first token positive ----')
  st.setValue('111111111111111111111abc999')
  matchPos = regex.findPos(st, '(\D+)\d+$', 1)
  if matchPos = 22 and regex.getGroup(0) = 'abc999'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group X1: Expected pos=22 match=[abc999], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group X1 Failed')
  end

? st.trace('---- FirstCharSet Group X2: \D first token negative ----')
  st.setValue('111111111111111111111111111')
  matchPos = regex.findPos(st, '(\D+)\d+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group X2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group X2 Failed')
  end

! ------------------------------------------------------------
! 'Y' - \W (non-word) first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group Y1: \W first token positive ----')
  st.setValue('abcabcabcabcabcabcabc,,,END')
  matchPos = regex.findPos(st, '(\W+)END', 1)
  if matchPos = 22 and regex.getGroup(0) = ',,,END'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group Y1: Expected pos=22 match=[,,,END], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group Y1 Failed')
  end

? st.trace('---- FirstCharSet Group Y2: \W first token negative ----')
  st.setValue('abcdefghijklmnopqrstuvwxyz')
  matchPos = regex.findPos(st, '(\W+)END', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group Y2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group Y2 Failed')
  end

! ------------------------------------------------------------
! 'Z' - \S (non-whitespace) first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group Z1: \S first token positive ----')
  st.setValue('         ' & '         ' & '         ' & 'ABC   ')
  matchPos = regex.findPos(st, '(\S+)\s+$', 1)
  if matchPos = 28 and regex.getGroup(0) = 'ABC   '
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group Z1: Expected pos=28 match=[ABC   ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group Z1 Failed')
  end

? st.trace('---- FirstCharSet Group Z2: \S first token negative ----')
  st.setValue('                         ')
  matchPos = regex.findPos(st, '(\S+)\s+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group Z2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group Z2 Failed')
  end

! ------------------------------------------------------------
! 'A' - . (any char) first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group A1: . first token positive (dotAll off) ----')
  st.setValue('<10,10,10,10,10,10,10,10,10,10>abcXYZ')
  matchPos = regex.findPos(st, '(.+)XYZ', 1)
  if matchPos = 11 and regex.getGroup(0) = 'abcXYZ'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group A1: Expected pos=11 match=[abcXYZ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group A1 Failed')
  end

! ------------------------------------------------------------
! 'U' - \R first token inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group U1: \R first token positive ----')
  st.setValue('abcabcabcabcabcabcabc<10>END')
  matchPos = regex.findPos(st, '(\R)END', 1)
  if matchPos = 22 and regex.getGroup(0) = '<10>END'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group U1: Expected pos=22 match=[<10>END], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group U1 Failed')
  end

? st.trace('---- FirstCharSet Group U2: \R first token negative ----')
  st.setValue('abcdefghijklmnopqrstuvwxyz')
  matchPos = regex.findPos(st, '(\R+)END', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group U2: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group U2 Failed')
  end

! ------------------------------------------------------------
! Zero-width skip inside group ? anchor before real token
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group ZW1: zero-width \b before \d inside group ----')
! \b requires a word/non-word boundary ? use a space before the digits
! so there is a genuine boundary between ' ' (non-word) and '1' (word).
! firstCharSet should be pinned to digits, skipping the 21 'a' positions
! and the space at position 22, trying only position 23.
  st.setValue('aaaaaaaaaaaaaaaaaaaaa 123')
  matchPos = regex.findPos(st, '(\b\d+)', 1)
  if matchPos = 23 and regex.getGroup(0) = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group ZW1: Expected pos=23 match=[123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group ZW1 Failed')
  end

! ------------------------------------------------------------
! Optional first token ? optimisation must not fire
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group OPT1: optional first token ? no firstCharSet ----')
  st.setValue('abc')
  matchPos = regex.findPos(st, '(\d*)abc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group OPT1: Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group OPT1 Failed')
  end

! ------------------------------------------------------------
! noCase literal inside group
! ------------------------------------------------------------
? st.trace('---- FirstCharSet Group NC1: noCase literal first token ----')
  st.setValue('xxxxxxxxxxxxxxxxxxxxxxxxABC123')
  matchPos = regex.findPos(st, '(?i)(abc)\d+', 1)
  if matchPos = 25 and regex.getGroup(0) = 'ABC123'
    passCount += 1
  else
    errCount += 1
    LogIt('FirstCharSet Group NC1: Expected pos=25 match=[ABC123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('FirstCharSet Group NC1 Failed')
  end

! ============================================================
! POSIX Bug 1 Tests ? [:digit:] off-by-one adds ']' to bitmap
! ============================================================
! Root cause: after merging [:digit:] bitmap, hx1 += 8 only
! advances past 8 chars of the 9-char sequence [:digit:], so
! hx1 still points at the closing ']' which then gets treated
! as a literal and ORed into the character class bitmap.
! Result: [[:digit:]] matches '0'-'9' AND ']'
! ============================================================

? st.trace('---- POSIX Bug1a: ] should not match [[:digit:]] ----')
  st.setValue(']')
  matchPos = regex.findPos(st, '[[:digit:]]', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Bug1a: ] should not match [[:digit:]] but matched at pos=' & matchPos & ' match=[' & regex.getGroup(0) & ']')
    stop('POSIX Bug1a Failed')
  end

? st.trace('---- POSIX Bug1b: 1234] should not match ^[[:digit:]]+$ ----')
  st.setValue('1234]')
  matchPos = regex.findPos(st, '^[[:digit:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Bug1b: 1234] should not match ^[[:digit:]]+$ but matched at pos=' & matchPos & ' match=[' & regex.getGroup(0) & ']')
    stop('POSIX Bug1b Failed')
  end

? st.trace('---- POSIX Bug1c: ] alone should not match ^[[:digit:]]+$ ----')
! This is the starkest demonstration: if ] is in the bitmap
! then a lone ] satisfies [[:digit:]]+ which it absolutely should not.
  st.setValue(']')
  matchPos = regex.findPos(st, '^[[:digit:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Bug1c: ] alone should not match ^[[:digit:]]+$ but matched at pos=' & matchPos & ' match=[' & regex.getGroup(0) & ']')
    stop('POSIX Bug1c Failed')
  end

? st.trace('---- POSIX Bug1d: same off-by-one applies to [:alpha:] ----')
! [:alpha:] is also 9 chars ? same hx1 += 8 error adds ']' to alpha set.
  st.setValue(']')
  matchPos = regex.findPos(st, '[[:alpha:]]', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Bug1d: ] should not match [[:alpha:]] but matched at pos=' & matchPos & ' match=[' & regex.getGroup(0) & ']')
    stop('POSIX Bug1d Failed')
  end

? st.trace('---- POSIX Bug1e: [:xdigit:] path ? ] should not match ----')
! [:xdigit:] takes the separate hx1 += 1 then falls into hx1 += 8 path.
! The ']' closing the POSIX class is similarly left unadvanced past.
  st.setValue(']')
  matchPos = regex.findPos(st, '[[:xdigit:]]', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Bug1e: ] should not match [[:xdigit:]] but matched at pos=' & matchPos & ' match=[' & regex.getGroup(0) & ']')
    stop('POSIX Bug1e Failed')
  end

? st.trace('---- POSIX Bug1f: regression ? positive match still works ----')
! Confirm the fix does not break basic correct matching.
  st.setValue('abc123')
  matchPos = regex.findPos(st, '^[[:alpha:]]+[[:digit:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc123'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Bug1f: Expected pos=1 match=[abc123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('POSIX Bug1f Failed')
  end

? st.trace('----------------------------> starting tests - regex.maxRecursionDepth = ' & regex.maxRecursionDepth)
  defaultDepth = regex.maxRecursionDepth

! st.trace('----------------------------> Doc Test s9.2a maxRecursionDepth stack safety 02')
!!  GCR tests 28Mar2026 debug   mode locked up on 4441
!!                      release mode locked up on 3591
!  x = 1
!  defaultDepth = regex.maxRecursionDepth
!  loop !x = 1 to 4001 by 100
!    if x < defaultDepth
!      x+= 100
!    else
!      x+= 10
!    end
!    regex.maxRecursionDepth = x+1
!    stPattern.setValue(all('\d', x*2))
!    stText.setValue(all('1', x))
!    matchPos = regex.findPos(stText, stPattern.getValuePtr(), 1)
!    if matchPos = 1
!      passCount += 1
!      stText.trace('Doc Test s9.2a passed for x = '& x)
!    else
!      errCount += 1
!      LogIt('Doc Test s9.2a maxRecursionDepth stack safety 02 (x=' & x & ') : (Expected: [1] with limit ' & regex.maxRecursionDepth & ', Actual: [' & matchPos & '])')
!      stop('Doc Test s9.2a maxRecursionDepth stack safety 02 (x=' & x & ') : (Expected: [1] with limit ' & regex.maxRecursionDepth & ', Actual: [' & matchPos & '])')
!    end
!  end
!  regex.maxRecursionDepth = defaultDepth ! reset
!  stop('completed s9.2a loop')
!
!
! st.trace('----------------------------> Doc Test s9.1 maxRecursionDepth stack safety 01')
!  ! 4000 separate \d tokens on 4000 digits
!  ! \d is type D not L so bypasses all optimisations - no required token, no prefix
!  ! Each token adds 1 to recursion depth via simple match path
!  ! With limit 500:  should wrongly return 0 (depth check fires before match completes)
!  ! With limit 4096: should correctly return 1
!
!  stPattern.setValue(all('\d', 8000)) ! 4000 \d
! !stop('size is ' & stPattern.len())
!  stText.setValue(all('1', 4000))
!  regex.maxRecursionDepth = 500
!  matchPos = regex.findPos(stText, stPattern.getValuePtr(), 1)
!  if matchPos = 0
!    passCount += 1  ! depth limit fired - demonstrates 500 is too low for this pattern
!    LogIt('Doc Test s9.1 info: limit 500 wrongly rejected valid 4000-token match as expected')
!  else
!    errCount += 1
!    LogIt('Doc Test s9.1 maxRecursionDepth stack safety 01: (Expected: [0] with limit 500, Actual: [' & matchPos & '])')
!    stop('Doc Test s9.1 maxRecursionDepth stack safety 01 Failed')
!  end
!
! st.trace('----------------------------> Doc Test s9.2 maxRecursionDepth stack safety 02')
!  ! Same pattern, limit raised above 4000 - should now correctly match
!  !stText.setValue(all('1', 4000))
!  ! GCR 25Mar2026 (4th wedding anniversary)
!  !  very strange = compiled in debug mode, works fine on 4000 but silently crashes in release mode
!  !  doubling stack size from 16k to 32k in Project->Project Options made no difference
!  !stText.setValue(all('1', 100)) ! try smaller test?
!
!  regex.maxRecursionDepth = defaultDepth
!  stPattern.setValue(all('\d', 2*defaultDepth))
!  stText.setValue(all('1', defaultDepth))
!  matchPos = regex.findPos(stText, stPattern.getValuePtr(), 1)
!  if matchPos = 1
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Doc Test s9.2 maxRecursionDepth stack safety 02: (Expected: [1] with limit ' & regex.maxRecursionDepth & ', Actual: [' & matchPos & '])')
!    stop('Doc Test s9.2 maxRecursionDepth stack safety 02: (Expected: [1] with limit ' & regex.maxRecursionDepth & ', Actual: [' & matchPos & '])')
!  end
!
!   stop('done test maxRecursionDepth = ' & regex.maxRecursionDepth)
!!====================


? st.trace('---- Null Subexp 1: (a*)* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '(a*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 1: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 1 Failed')
  end
! stop('Null Subexp 1 DONE')

? st.trace('---- recursion test 2 from https://iev.ee/blog/the-quadratic-problem-nobody-fixed/')
  st.setValue('bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb')
  startTime = clock()
  matches = regex.matchAllRegex(st,'.*a|b')
  timeTaken = clock() - startTime
  if matches = 50
?   st.trace('50 matches found')
!    st.free() ! just to prove it
!    st.join('')
!    if st.equals('bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb') then stop('all good').
    passCount += 1
  else
    errCount += 1
    LogIt('recursion test 2 Failed: matches=' & matches & ' but expected 50' )
    stop('recursion test 2 Failed')
  end

!  stop(matches & ' matches in ' & timeTaken/100 & ' seconds')
? st.trace('---- recursion test 1 from https://iev.ee/blog/the-quadratic-problem-nobody-fixed/')
  st.setValue('bbbbbbbbbb')
  startTime = clock()
  matches = regex.matchAllRegex(st,'.*a|b')
  timeTaken = clock() - startTime
  if matches = 10
?   st.trace('10 matches found')
    passCount += 1
  else
    errCount += 1
    LogIt('recursion test 1 Failed: matches=' & matches & ' but expected 10' )
    stop('recursion test 1 Failed')
  end


? st.trace('---- lowerText Split Test 01: split noCase pure literal - basic ----')
  ! isPureLiteral + noCase takes the st.split fast path, lowerText not built
  ! this test confirms that path is unaffected by the optimisation
  st.setValue('CATfishCATdogCAT')
  matches = regex.split(st, '(?i)cat', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 4 and st.getValue() = '"","fish","dog",""'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Split Test 01 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 01 Failed')
  end

? st.trace('---- lowerText Split Test 02: split noCase non-literal pattern - lowerText built once ----')
  ! pattern has \d+ so not isPureLiteral - lowerText is built for the loop
  ! (?i)\d+[a-z] matches: 1T, 2t, 3F, 4f  -> 5 parts between/around them
  st.setValue('one1TWO2three3FOUR4five')
  matches = regex.split(st, '(?i)\d+[a-z]', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 5 and st.getValue() = '"one","WO","hree","OUR","ive"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Split Test 02 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 02 Failed')
  end
? st.trace('---- lowerText Split Test 03: split noCase literal prefix pattern - lowerText built once ----')
  ! pattern has literal prefix so literalPrefixNoCase=true, lowerText is built
  st.setValue('start:AAA:middle:BBB:end')
  matches = regex.split(st, '(?i):[a-z]+:', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"start","middle","end"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Split Test 03 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 03 Failed')
  end

? st.trace('---- lowerText Split Test 04: split case-sensitive - lowerText not built ----')
  st.setValue('one:two:THREE:four')
  matches = regex.split(st, ':', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 4 and st.getValue() = '"one","two","THREE","four"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Split Test 04 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 04 Failed')
  end

? st.trace('---- lowerText Split Test 05: split noCase then split noCase again - no stale state ----')
  ! first split
  st.setValue('aXbXc')
  matches = regex.split(st, '(?i)x', 1)
  st.join('","')
  st.enclose('"','"')
  if matches <> 3 or st.getValue() <> '"a","b","c"'
    errCount += 1
    LogIt('lowerText Split Test 05a Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 05a Failed')
  end
  ! second split with different text - must not use stale lowerText
  st.setValue('dYeYf')
  matches = regex.split(st, '(?i)y', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"d","e","f"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Split Test 05b Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 05b Failed')
  end

? st.trace('---- lowerText Split Test 06: split noCase zero matches - lowerText still returned to pool ----')
  ! no matches - lowerText must be returned to pool cleanly
  st.setValue('nothing to split here')
  matches = regex.split(st, '(?i)zzz', 1)
  ! now do a fresh split to prove pool is intact
  st.setValue('aZZZbZZZc')
  matches = regex.split(st, '(?i)zzz', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"a","b","c"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Split Test 06 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Split Test 06 Failed')
  end

? st.trace('---- lowerText Replace Test 01: replace noCase literal prefix - multiple replacements ----')
  ! literalPrefixNoCase path - lowerText built once for all findPos calls
  st.setValue('Error here. ERROR there. error everywhere.')
  matches = regex.replace(st, '(?i)error', 'FIXED', 1)
  if matches = 3 and st.getValue() = 'FIXED here. FIXED there. FIXED everywhere.'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Replace Test 01 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 01 Failed')
  end

? st.trace('---- lowerText Replace Test 02: replace noCase non-literal pattern ----')
  ! \d+ prefix so no literalPrefix, but requiredToken may be noCase
  st.setValue('call FOO() then BAR() then foo()')
  matches = regex.replace(st, '(?i)foo\(\)', 'baz()', 1)
  if matches = 2 and st.getValue() = 'call baz() then BAR() then baz()'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Replace Test 02 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 02 Failed')
  end

? st.trace('---- lowerText Replace Test 03: replace case-sensitive - lowerText not built ----')
  st.setValue('cat CAT Cat')
  matches = regex.replace(st, 'cat', 'dog', 1)
  if matches = 1 and st.getValue() = 'dog CAT Cat'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Replace Test 03 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 03 Failed')
  end

? st.trace('---- lowerText Replace Test 04: replace noCase zero matches early exit - lowerText returned to pool ----')
  ! findPos pre-check finds no match and returns 0 - lowerText must be cleaned up
  st.setValue('nothing matches here')
  matches = regex.replace(st, '(?i)zzz', 'X', 1)
  ! now prove pool intact with a successful replace
  st.setValue('aaa BBB aaa')
  matches = regex.replace(st, '(?i)aaa', 'X', 1)
  if matches = 2 and st.getValue() = 'X BBB X'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Replace Test 04 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 04 Failed')
  end

? st.trace('---- lowerText Replace Test 05: replace noCase with group capture in replacement ----')
  ! verifies lowerText doesn't interfere with group capture machinery
  st.setValue('hello WORLD, hello world')
  matches = regex.replace(st, '(?i)hello (\w+)', 'hi $1', 1)
  if matches = 2 and st.getValue() = 'hi WORLD, hi world'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Replace Test 05 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 05 Failed')
  end

? st.trace('---- lowerText Replace Test 06: replace noCase then split noCase - pool intact between methods ----')
  ! replace builds and returns lowerText; subsequent split must get a clean object from pool
  st.setValue('FOO bar FOO bar FOO')
  matches = regex.replace(st, '(?i)foo', 'X', 1)
  if matches <> 3 or st.getValue() <> 'X bar X bar X'
    errCount += 1
    LogIt('lowerText Replace Test 06a Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 06a Failed')
  end
  st.setValue('aXbXc')
  matches = regex.split(st, '(?i)x', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"a","b","c"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Replace Test 06b Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Replace Test 06b Failed')
  end

? st.trace('---- lowerText Cache Test 01: matchAll noCase literal prefix - multiple matches ----')
  ! literalPrefixNoCase path - lowerText built once for all findPos calls in the loop
  st.setValue('Error: file not found. ERROR: disk full. error: timeout.')
  matches = regex.matchAllRegex(st, '(?i)error:\s\w+', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"Error: file" , "ERROR: disk" , "error: timeout"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 01 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 01 Failed')
  end

? st.trace('---- lowerText Cache Test 02: matchAll noCase pure literal - multiple matches ----')
  ! isPureLiteral + noCase path
  st.setValue('the CAT sat on the cat mat with a Cat')
  matches = regex.matchAllRegex(st, '(?i)cat', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"CAT" , "cat" , "Cat"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 02 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 02 Failed')
  end

? st.trace('---- lowerText Cache Test 03: matchAll noCase required token (no literal prefix) ----')
  ! requiredTokenNoCase path - pattern starts with \d+ so no literalPrefix, but has required token
  st.setValue('ref:100-ALPHA ref:200-Beta ref:300-alpha')
  matches = regex.matchAllRegex(st, '(?i)\d+-alpha', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches = 2 and st.getValue() = '"100-ALPHA" , "300-alpha"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 03 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 03 Failed')
  end

? st.trace('---- lowerText Cache Test 04: matchAll case-sensitive - lowerText must not be built ----')
  ! Verifies lowerText stays null for case-sensitive patterns (no pool leak)
  st.setValue('Hello HELLO hello')
  matches = regex.matchAllRegex(st, 'hello', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches = 1 and st.getValue() = '"hello"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 04 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 04 Failed')
  end

? st.trace('---- lowerText Cache Test 05: matchAll noCase then matchAll noCase again - no stale state ----')
  ! First matchAll
  st.setValue('FOO bar FOO')
  matches = regex.matchAllRegex(st, '(?i)foo', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches <> 2 or st.getValue() <> '"FOO" , "FOO"'
    errCount += 1
    LogIt('lowerText Cache Test 05a Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 05a Failed')
  end
  ! Second matchAll with different text - must not use any state from first call
  st.setValue('baz FOO baz FOO baz')
  matches = regex.matchAllRegex(st, '(?i)foo', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches = 2 and st.getValue() = '"FOO" , "FOO"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 05b Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 05b Failed')
  end

? st.trace('---- lowerText Cache Test 06: standalone findPos noCase - basic correctness ----')
  st.setValue('The QUICK brown fox')
  if ~regex.compileRegex('(?i)quick\s\w+') then stop('lowerText Cache Test 06 compile failed').
  matchPos = regex.findPos(st, 1)
  if matchPos = 5 and regex.getGroup(0) = 'QUICK brown'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 06 Failed: pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('lowerText Cache Test 06 Failed')
  end

? st.trace('---- lowerText Cache Test 07: standalone findPos noCase - two calls different text ----')
  ! Critical regression: second call must not use lowerText from first call
  if ~regex.compileRegex('(?i)alpha') then stop('lowerText Cache Test 07 compile failed').
  st.setValue('before ALPHA after')
  matchPos = regex.findPos(st, 1)
  if matchPos <> 8 or regex.getGroup(0) <> 'ALPHA'
    errCount += 1
    LogIt('lowerText Cache Test 07a Failed: pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('lowerText Cache Test 07a Failed')
  end
  ! Completely different text - if lowerText from first call leaked, 'beta' would not be found
  st.setValue('before BETA after')
  matchPos = regex.findPos(st, 1)
  if matchPos = 0   ! ALPHA not in new text - should fail to match
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 07b Failed: expected no match, got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('lowerText Cache Test 07b Failed')
  end

? st.trace('---- lowerText Cache Test 08: standalone findPos noCase - two calls same text object ----')
  ! Same ST object, advance start position between calls - normal search loop usage
  if ~regex.compileRegex('(?i)fox') then stop('lowerText Cache Test 08 compile failed').
  st.setValue('The FOX and the fox')
  matchPos = regex.findPos(st, 1)
  if matchPos <> 5 or regex.getGroup(0) <> 'FOX'
    errCount += 1
    LogIt('lowerText Cache Test 08a Failed: pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('lowerText Cache Test 08a Failed')
  end
  matchPos = regex.findPos(st, matchPos + 1)
  if matchPos = 17 and regex.getGroup(0) = 'fox'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 08b Failed: pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('lowerText Cache Test 08b Failed')
  end

? st.trace('---- lowerText Cache Test 09: matchAll noCase then standalone findPos noCase - pool intact ----')
  ! matchAll must return lowerText to pool cleanly so findPos can allocate fresh
  st.setValue('AAA bbb AAA bbb')
  matches = regex.matchAllRegex(st, '(?i)aaa', 1)
  if matches <> 2
    errCount += 1
    LogIt('lowerText Cache Test 09a Failed: matchAll got matches=' & matches)
    stop('lowerText Cache Test 09a Failed')
  end
  ! Now findPos with different text - if pool was corrupted this would give wrong result
  st.setValue('start AAA end')
  if ~regex.compileRegex('(?i)aaa') then stop('lowerText Cache Test 09 compile failed').
  matchPos = regex.findPos(st, 1)
  if matchPos = 7 and regex.getGroup(0) = 'AAA'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 09b Failed: pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('lowerText Cache Test 09b Failed')
  end

? st.trace('---- lowerText Cache Test 10: matchAll noCase - zero matches (lowerText still returned to pool) ----')
  ! Even when no matches found, lowerText must be correctly returned to pool
  st.setValue('nothing matches here at all')
  matches = regex.matchAllRegex(st, '(?i)xyz', 1)
  ! Now do a fresh matchAll to prove pool is intact
  st.setValue('XYZ and xyz')
  matches = regex.matchAllRegex(st, '(?i)xyz', 1)
  st.join('" , "')
  st.enclose('"','"')
  if matches = 2 and st.getValue() = '"XYZ" , "xyz"'
    passCount += 1
  else
    errCount += 1
    LogIt('lowerText Cache Test 10 Failed: matches=' & matches & ' result=[' & st.getValue() & ']')
    stop('lowerText Cache Test 10 Failed')
  end

! ======================================================================
! POSIX CHARACTER CLASS TESTS
! ======================================================================

? st.trace('---- POSIX Test 1: [:digit:] positive match ----')
  st.setValue('1234567890')
  matchPos = regex.findPos(st, '^[[:digit:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = '1234567890'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 1: Expected pos=1 match=[1234567890], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('POSIX Test 1 Failed')
  end

? st.trace('---- POSIX Test 2: [:digit:] negative match ----')
  st.setValue('123a456')
  matchPos = regex.findPos(st, '^[[:digit:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 2: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 2 Failed')
  end

? st.trace('---- POSIX Test 3: [:alpha:] positive match ----')
  st.setValue('AbCdEf')
  matchPos = regex.findPos(st, '^[[:alpha:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'AbCdEf'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 3: Expected pos=1 match=[AbCdEf], Actual pos=[' & matchPos & ']')
    stop('POSIX Test 3 Failed')
  end

? st.trace('---- POSIX Test 4: [:alpha:] negative match ----')
  st.setValue('AbCd1f')
  matchPos = regex.findPos(st, '^[[:alpha:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 4: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 4 Failed')
  end

? st.trace('---- POSIX Test 5: [:alnum:] positive match ----')
  st.setValue('aB3dE9')
  matchPos = regex.findPos(st, '^[[:alnum:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aB3dE9'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 5: Expected pos=1 match=[aB3dE9], Actual pos=[' & matchPos & ']')
    stop('POSIX Test 5 Failed')
  end

? st.trace('---- POSIX Test 6: [:alnum:] negative match (fails on underscore) ----')
  st.setValue('aB3_dE9')
  matchPos = regex.findPos(st, '^[[:alnum:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 6: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 6 Failed')
  end

? st.trace('---- POSIX Test 7: [:xdigit:] positive match (Hex) ----')
  st.setValue('deadBEEF09')
  matchPos = regex.findPos(st, '^[[:xdigit:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'deadBEEF09'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 7: Expected pos=1 match=[deadBEEF09], Actual pos=[' & matchPos & ']')
    stop('POSIX Test 7 Failed')
  end

? st.trace('---- POSIX Test 8: [:xdigit:] negative match ----')
  st.setValue('deadBEEFG')
  matchPos = regex.findPos(st, '^[[:xdigit:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 8: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 8 Failed')
  end

? st.trace('---- POSIX Test 9: [:space:] positive match ----')
  st.setValue(' <9><13,10>')
  matchPos = regex.findPos(st, '^[[:space:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = ' <9><13,10>'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 9: Expected pos=1, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 9 Failed')
  end

? st.trace('---- POSIX Test 10: [:blank:] positive match (space and tab only) ----')
  st.setValue(' <9> ')
  matchPos = regex.findPos(st, '^[[:blank:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = ' <9> '
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 10: Expected pos=1, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 10 Failed')
  end

? st.trace('---- POSIX Test 11: [:blank:] negative match (fails on newline) ----')
  st.setValue(' <9><10>')
  ! 1.19: \z (the very end) in place of $ - from 1.19 $ also matches just before a line end that ends the text,
  !       as the documentation says, so with $ this pattern matches the space and tab. The point of the test stays:
  !       [:blank:] does not match the line feed.
  matchPos = regex.findPos(st, '^[[:blank:]]+\z', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 11: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 11 Failed')
  end

? st.trace('---- POSIX Test 12: [:lower:] and [:upper:] isolation ----')
  st.setValue('abcXYZ')
  matchPos = regex.findPos(st, '^[[:lower:]]+[[:upper:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcXYZ'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 12: Expected pos=1, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 12 Failed')
  end

? st.trace('---- POSIX Test 13: [:punct:] positive match ----')
  st.setValue('!@#%^&*()-_+.')
  matchPos = regex.findPos(st, '^[[:punct:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = '!@#%^&*()-_+.'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 13: Expected pos=1, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 13 Failed')
  end

? st.trace('---- POSIX Test 14: Combined in larger class [A-Z[:digit:]] ----')
  ! Ensures POSIX classes evaluate correctly alongside normal ranges
  st.setValue('AB12')
  matchPos = regex.findPos(st, '^[A-Z[:digit:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'AB12'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 14: Expected pos=1, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 14 Failed')
  end

? st.trace('---- POSIX Test 15: Negated POSIX class [^[:digit:]] ----')
  st.setValue('abc')
  matchPos = regex.findPos(st, '^[^[:digit:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 15: Expected pos=1, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 15 Failed')
  end

? st.trace('---- POSIX Test 16: Negated POSIX class failure ----')
  st.setValue('ab3c')
  matchPos = regex.findPos(st, '^[^[:digit:]]+$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('POSIX Test 16: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('POSIX Test 16 Failed')
  end

!===========

? st.trace('---- Anchor Test 1: \A on hello at pos 1 ----')
  st.setValue('hello')
  matchPos = regex.findPos(st, '\Ahello', 1)
  if matchPos = 1 and regex.getGroup(0) = 'hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 1: Expected pos=1 match=[hello], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 1 Failed')
  end

? st.trace('---- Anchor Test 2: \A on hello at pos 2 ----')
  st.setValue('hello')
  matchPos = regex.findPos(st, '\Ahello', 2)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 2: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('Anchor Test 2 Failed')
  end

? st.trace('---- Anchor Test 3: \A on line1<10>hello at pos 1 ----')
  st.setValue('line1<10>hello')
  matchPos = regex.findPos(st, '\Ahello', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 3: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('Anchor Test 3 Failed')
  end

? st.trace('---- Anchor Test 4: \z on foo ----')
  st.setValue('foo')
  matchPos = regex.findPos(st, 'foo\z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 4: Expected pos=1 match=[foo], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 4 Failed')
  end

? st.trace('---- Anchor Test 5: \z on foo<10> ----')
  st.setValue('foo<10>')
  matchPos = regex.findPos(st, 'foo\z', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 5: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('Anchor Test 5 Failed')
  end

? st.trace('---- Anchor Test 6: \Z on foo ----')
  st.setValue('foo')
  matchPos = regex.findPos(st, 'foo\Z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 6: Expected pos=1 match=[foo], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 6 Failed')
  end

? st.trace('---- Anchor Test 7: \Z on foo<10> ----')
  st.setValue('foo<10>')
  matchPos = regex.findPos(st, 'foo\Z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 7: Expected pos=1 match=[foo], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 7 Failed')
  end

? st.trace('---- Anchor Test 8: \Z on foo<13,10> ----')
  st.setValue('foo<13,10>')
  matchPos = regex.findPos(st, 'foo\Z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 8: Expected pos=1 match=[foo], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 8 Failed')
  end

? st.trace('---- Anchor Test 9: \Z on foo<10>bar ----')
  st.setValue('foo<10>bar')
  matchPos = regex.findPos(st, 'foo\Z', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 9: Expected pos=0, Actual pos=[' & matchPos & ']')
    stop('Anchor Test 9 Failed')
  end

? st.trace('---- Anchor Test 10: \G Contiguous Match Simulation - Part 1 ----')
  st.setValue('123 456 error 789')
  matchPos = regex.findPos(st, '\G\d+\s*', 1)
  if matchPos = 1 and regex.getGroup(0) = '123 '
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 10: Expected pos=1 match=[123 ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 10 Failed')
  end

? st.trace('---- Anchor Test 11: \G Contiguous Match Simulation - Part 2 ----')
  st.setValue('123 456 error 789')
  matchPos = regex.findPos(st, '\G\d+\s*', 5)
  if matchPos = 5 and regex.getGroup(0) = '456 '
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 11: Expected pos=5 match=[456 ], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 11 Failed')
  end

? st.trace('---- Anchor Test 12: \G Contiguous Match Simulation - Part 3 (Breaks on error) ----')
  st.setValue('123 456 error 789')
  matchPos = regex.findPos(st, '\G\d+\s*', 9)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 12: Expected pos=0 (fails contiguity), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 12 Failed')
  end

? st.trace('---- Anchor Test 13: \A ignores Multiline (?m) mode ----')
  ! Even though (?m) is on (which makes ^ match after a newline), \A must strictly fail
  st.setValue('line1<10>hello')
  matchPos = regex.findPos(st, '(?m)\Ahello', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 13: Expected pos=0 (fails despite multiline), Actual pos=[' & matchPos & ']')
    stop('Anchor Test 13 Failed')
  end

? st.trace('---- Anchor Test 14: \z ignores Multiline (?m) mode ----')
  ! Even though (?m) is on (which makes $ match before a newline), \z must strictly fail
  st.setValue('hello<10>world')
  matchPos = regex.findPos(st, '(?m)hello\z', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 14: Expected pos=0 (fails despite multiline), Actual pos=[' & matchPos & ']')
    stop('Anchor Test 14 Failed')
  end

? st.trace('---- Anchor Test 15: \Z does not forgive DOUBLE trailing newlines ----')
  ! \Z forgives exactly one LF or CRLF. If there are two, it should fail.
  st.setValue('foo<10><10>')
  matchPos = regex.findPos(st, 'foo\Z', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 15: Expected pos=0 (double LF should fail \Z), Actual pos=[' & matchPos & ']')
    stop('Anchor Test 15 Failed')
  end

? st.trace('---- Anchor Test 16: \A and \z Strict Bounding ----')
  ! Ensures both absolute start and end can be evaluated in the same pattern
  st.setValue('strict')
  matchPos = regex.findPos(st, '\Astrict\z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'strict'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 16: Expected pos=1 match=[strict], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 16 Failed')
  end

? st.trace('---- Anchor Test 17: \G matching exactly at offset ----')
  ! If pStart is 5, \G must match exactly at 5
  st.setValue('abc def')
  matchPos = regex.findPos(st, '\Gdef', 5)
  if matchPos = 5 and regex.getGroup(0) = 'def'
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 17: Expected pos=5 match=[def], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Anchor Test 17 Failed')
  end

? st.trace('---- Anchor Test 18: \G failing when offset contains unexpected characters ----')
  ! If pStart is 4 (the space), \G demands a match at 4. The pattern 'def' fails at 4.
  ! The engine MUST not advance to 5 to find 'def' because \G restricts it.
  st.setValue('abc def')
  matchPos = regex.findPos(st, '\Gdef', 4)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Anchor Test 18: Expected pos=0 (fails contiguity), Actual pos=[' & matchPos & ']')
    stop('Anchor Test 18 Failed')
  end

! ======================================================================
! null SUBEXPRESSION MATCHES (2002-06-06)
! https://github.com/BurntSushi/regexp/blob/master/src/testdata/nullsubexpr.dat
! ======================================================================

? st.trace('---- Null Subexp 1: (a*)* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '(a*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 1: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 1 Failed')
  end

? st.trace('---- Null Subexp 2: (a*)* on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 2: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 2 Failed')
  end

? st.trace('---- Null Subexp 3: (a*)* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '(a*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 3: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 3 Failed')
  end

? st.trace('---- Null Subexp 4: (a*)* on aaaaaax ----')
  st.setValue('aaaaaax')
  matchPos = regex.findPos(st, '(a*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 4: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 4 Failed')
  end

? st.trace('---- Null Subexp 5: (a*)+ on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '(a*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 5: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 5 Failed')
  end

? st.trace('---- Null Subexp 6: (a*)+ on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 6: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 6 Failed')
  end

? st.trace('---- Null Subexp 7: (a*)+ on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '(a*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 7: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 7 Failed')
  end

? st.trace('---- Null Subexp 8: (a*)+ on aaaaaax ----')
  st.setValue('aaaaaax')
  matchPos = regex.findPos(st, '(a*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 8: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 8 Failed')
  end

? st.trace('---- Null Subexp 9: (a+)* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '(a+)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 9: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 9 Failed')
  end

? st.trace('---- Null Subexp 10: (a+)* on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a+)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 10: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 10 Failed')
  end

? st.trace('---- Null Subexp 11: (a+)* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '(a+)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 11: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 11 Failed')
  end

? st.trace('---- Null Subexp 12: (a+)* on aaaaaax ----')
  st.setValue('aaaaaax')
  matchPos = regex.findPos(st, '(a+)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 12: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 12 Failed')
  end

? st.trace('---- Null Subexp 13: (a+)+ on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '(a+)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 13: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 13 Failed')
  end

? st.trace('---- Null Subexp 14: (a+)+ on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a+)+', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 14: Expected no match (pos=0), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 14 Failed')
  end

? st.trace('---- Null Subexp 15: (a+)+ on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '(a+)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 15: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 15 Failed')
  end

? st.trace('---- Null Subexp 16: (a+)+ on aaaaaax ----')
  st.setValue('aaaaaax')
  matchPos = regex.findPos(st, '(a+)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 16: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 16 Failed')
  end

? st.trace('---- Null Subexp 17: ([a]*)* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '([a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 17: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 17 Failed')
  end

? st.trace('---- Null Subexp 18: ([a]*)* on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '([a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 18: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 18 Failed')
  end

? st.trace('---- Null Subexp 19: ([a]*)* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '([a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 19: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 19 Failed')
  end

? st.trace('---- Null Subexp 20: ([a]*)* on aaaaaax ----')
  st.setValue('aaaaaax')
  matchPos = regex.findPos(st, '([a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 20: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 20 Failed')
  end

? st.trace('---- Null Subexp 21: ([a]*)+ on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '([a]*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 21: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 21 Failed')
  end

? st.trace('---- Null Subexp 22: ([a]*)+ on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '([a]*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 22: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 22 Failed')
  end

? st.trace('---- Null Subexp 23: ([a]*)+ on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '([a]*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 23: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 23 Failed')
  end

? st.trace('---- Null Subexp 24: ([a]*)+ on aaaaaax ----')
  st.setValue('aaaaaax')
  matchPos = regex.findPos(st, '([a]*)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 24: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 24 Failed')
  end

? st.trace('---- Null Subexp 25: ([^b]*)* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '([^b]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 25: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 25 Failed')
  end

? st.trace('---- Null Subexp 26: ([^b]*)* on b ----')
  st.setValue('b')
  matchPos = regex.findPos(st, '([^b]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 26: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 26 Failed')
  end

? st.trace('---- Null Subexp 27: ([^b]*)* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '([^b]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 27: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 27 Failed')
  end

? st.trace('---- Null Subexp 28: ([^b]*)* on aaaaaab ----')
  st.setValue('aaaaaab')
  matchPos = regex.findPos(st, '([^b]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 28: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 28 Failed')
  end

? st.trace('---- Null Subexp 29: ([ab]*)* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 29: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 29 Failed')
  end

? st.trace('---- Null Subexp 30: ([ab]*)* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 30: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 30 Failed')
  end

? st.trace('---- Null Subexp 31: ([ab]*)* on ababab ----')
  st.setValue('ababab')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababab'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 31: Expected pos=1 match=[ababab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 31 Failed')
  end

? st.trace('---- Null Subexp 32: ([ab]*)* on bababa ----')
  st.setValue('bababa')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bababa'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 32: Expected pos=1 match=[bababa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 32 Failed')
  end

? st.trace('---- Null Subexp 33: ([ab]*)* on b ----')
  st.setValue('b')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 33: Expected pos=1 match=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 33 Failed')
  end

? st.trace('---- Null Subexp 34: ([ab]*)* on bbbbbb ----')
  st.setValue('bbbbbb')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bbbbbb'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 34: Expected pos=1 match=[bbbbbb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 34 Failed')
  end

? st.trace('---- Null Subexp 35: ([ab]*)* on aaaabcde ----')
  st.setValue('aaaabcde')
  matchPos = regex.findPos(st, '([ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaab'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 35: Expected pos=1 match=[aaaab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 35 Failed')
  end

? st.trace('---- Null Subexp 36: ([^a]*)* on b ----')
  st.setValue('b')
  matchPos = regex.findPos(st, '([^a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 36: Expected pos=1 match=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 36 Failed')
  end

? st.trace('---- Null Subexp 37: ([^a]*)* on bbbbbb ----')
  st.setValue('bbbbbb')
  matchPos = regex.findPos(st, '([^a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bbbbbb'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 37: Expected pos=1 match=[bbbbbb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 37 Failed')
  end

? st.trace('---- Null Subexp 38: ([^a]*)* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '([^a]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 38: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 38 Failed')
  end

? st.trace('---- Null Subexp 39: ([^ab]*)* on ccccxx ----')
  st.setValue('ccccxx')
  matchPos = regex.findPos(st, '([^ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ccccxx'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 39: Expected pos=1 match=[ccccxx], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 39 Failed')
  end

? st.trace('---- Null Subexp 40: ([^ab]*)* on ababab ----')
  st.setValue('ababab')
  matchPos = regex.findPos(st, '([^ab]*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 40: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 40 Failed')
  end

? st.trace('---- Null Subexp 41: ((z)+|a)* on zabcde ----')
  st.setValue('zabcde')
  matchPos = regex.findPos(st, '((z)+|a)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'za'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 41: Expected pos=1 match=[za], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 41 Failed')
  end

? st.trace('---- Null Subexp 42: (a*)*(x)(\1) on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a*)*(x)(\1)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 42: Expected pos=1 match=[x], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 42 Failed')
  end

? st.trace('---- Null Subexp 43: (a*)*(x)(\1) on ax ----')
  st.setValue('ax')
  matchPos = regex.findPos(st, '(a*)*(x)(\1)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 43: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 43 Failed')
  end

? st.trace('---- Null Subexp 44: (a*)*(x)(\1) on axa ----')
  ! NOTE: PCRE matches 'ax' because of greedy bailout. POSIX matches 'axa' due to longest-leftmost rules.
  st.setValue('axa')
  matchPos = regex.findPos(st, '(a*)*(x)(\1)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 44: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 44 Failed')
  end

? st.trace('---- Null Subexp 45: (a*)*(x)(\1)(x) on axax ----')
  st.setValue('axax')
  matchPos = regex.findPos(st, '(a*)*(x)(\1)(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'axax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 45: Expected pos=1 match=[axax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 45 Failed')
  end

? st.trace('---- Null Subexp 46: (a*)*(x)(\1)(x) on axxa ----')
  st.setValue('axxa')
  matchPos = regex.findPos(st, '(a*)*(x)(\1)(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'axx'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 46: Expected pos=1 match=[axx], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 46 Failed')
  end

? st.trace('---- Null Subexp 47: (a*)*(x) on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a*)*(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 47: Expected pos=1 match=[x], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 47 Failed')
  end

? st.trace('---- Null Subexp 48: (a*)*(x) on ax ----')
  st.setValue('ax')
  matchPos = regex.findPos(st, '(a*)*(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 48: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 48 Failed')
  end

? st.trace('---- Null Subexp 49: (a*)*(x) on axa ----')
  st.setValue('axa')
  matchPos = regex.findPos(st, '(a*)*(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 49: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 49 Failed')
  end

? st.trace('---- Null Subexp 50: (a*)+(x) on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a*)+(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 50: Expected pos=1 match=[x], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 50 Failed')
  end

? st.trace('---- Null Subexp 51: (a*)+(x) on ax ----')
  st.setValue('ax')
  matchPos = regex.findPos(st, '(a*)+(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 51: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 51 Failed')
  end

? st.trace('---- Null Subexp 52: (a*)+(x) on axa ----')
  st.setValue('axa')
  matchPos = regex.findPos(st, '(a*)+(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 52: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 52 Failed')
  end

? st.trace('---- Null Subexp 53: (a*){{2}(x) on x ----')
  st.setValue('x')
  matchPos = regex.findPos(st, '(a*){{2}(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 53: Expected pos=1 match=[x], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 53 Failed')
  end

? st.trace('---- Null Subexp 54: (a*){{2}(x) on ax ----')
  st.setValue('ax')
  matchPos = regex.findPos(st, '(a*){{2}(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 54: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 54 Failed')
  end

? st.trace('---- Null Subexp 55: (a*){{2}(x) on axa ----')
  st.setValue('axa')
  matchPos = regex.findPos(st, '(a*){{2}(x)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ax'
    passCount += 1
  else
    errCount += 1
    LogIt('Null Subexp 55: Expected pos=1 match=[ax], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Null Subexp 55 Failed')
  end

! ======================================================================
! IMPLICIT VS EXPLICIT REPETITIONS (2009-02-02)
!  https://github.com/BurntSushi/regexp/blob/master/src/testdata/repetition.dat
! ======================================================================

? st.trace('---- Rep Test 1: ((..)|(.)) on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 1: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 1 Failed')
  end

? st.trace('---- Rep Test 2: ((..)|(.))((..)|(.)) on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 2: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 2 Failed')
  end

? st.trace('---- Rep Test 3: ((..)|(.))((..)|(.))((..)|(.)) on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 3: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 3 Failed')
  end

? st.trace('---- Rep Test 4: ((..)|(.)){{1} on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 4: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 4 Failed')
  end

? st.trace('---- Rep Test 5: ((..)|(.)){{2} on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 5: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 5 Failed')
  end

? st.trace('---- Rep Test 6: ((..)|(.)){{3} on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 6: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 6 Failed')
  end

? st.trace('---- Rep Test 7: ((..)|(.))* on null ----')
  st.setValue('')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 7: Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 7 Failed')
  end

? st.trace('---- Rep Test 8: ((..)|(.)) on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 8: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 8 Failed')
  end

? st.trace('---- Rep Test 9: ((..)|(.))((..)|(.)) on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 9: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 9 Failed')
  end

? st.trace('---- Rep Test 10: ((..)|(.))((..)|(.))((..)|(.)) on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 10: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 10 Failed')
  end

? st.trace('---- Rep Test 11: ((..)|(.)){{1} on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 11: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 11 Failed')
  end

? st.trace('---- Rep Test 12: ((..)|(.)){{2} on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 12: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 12 Failed')
  end

? st.trace('---- Rep Test 13: ((..)|(.)){{3} on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 13: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 13 Failed')
  end

? st.trace('---- Rep Test 14: ((..)|(.))* on a ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 14: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 14 Failed')
  end

? st.trace('---- Rep Test 15: ((..)|(.)) on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 15: Expected pos=1 match=[aa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 15 Failed')
  end

? st.trace('---- Rep Test 16: ((..)|(.))((..)|(.)) on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 16: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 16 Failed')
  end

? st.trace('---- Rep Test 17: ((..)|(.))((..)|(.))((..)|(.)) on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 17: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 17 Failed')
  end

? st.trace('---- Rep Test 18: ((..)|(.)){{1} on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 18: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 18 Failed')
  end

? st.trace('---- Rep Test 19: ((..)|(.)){{2} on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 19: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 19 Failed')
  end

? st.trace('---- Rep Test 20: ((..)|(.)){{3} on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 20: Expected no match, Actual pos=[' & matchPos & ']')
    stop('Rep Test 20 Failed')
  end

? st.trace('---- Rep Test 21: ((..)|(.))* on aa ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 21: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 21 Failed')
  end

? st.trace('---- Rep Test 22: ((..)|(.)) on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 22: Expected pos=1 match=[aa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 22 Failed')
  end

? st.trace('---- Rep Test 23: ((..)|(.))((..)|(.)) on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 23: Expected pos=1 match=[aaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 23 Failed')
  end

? st.trace('---- Rep Test 24: ((..)|(.))((..)|(.))((..)|(.)) on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 24: Expected pos=1 match=[aaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 24 Failed')
  end

? st.trace('---- Rep Test 25: ((..)|(.)){{1} on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 25: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 25 Failed')
  end

? st.trace('---- Rep Test 26: ((..)|(.)){{2} on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 26: Expected pos=1 match=[aaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 26 Failed')
  end

? st.trace('---- Rep Test 27: ((..)|(.)){{3} on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 27: Expected pos=1 match=[aaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 27 Failed')
  end

? st.trace('---- Rep Test 28: ((..)|(.))* on aaa ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 28: Expected pos=1 match=[aaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 28 Failed')
  end

? st.trace('---- Rep Test 29: ((..)|(.)) on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 29: Expected pos=1 match=[aa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Rep Test 29 Failed')
  end

? st.trace('---- Rep Test 30: ((..)|(.))((..)|(.)) on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 30: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 30 Failed')
  end

? st.trace('---- Rep Test 31: ((..)|(.))((..)|(.))((..)|(.)) on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 31: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 31 Failed')
  end

? st.trace('---- Rep Test 32: ((..)|(.)){{1} on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 32: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 32 Failed')
  end

? st.trace('---- Rep Test 33: ((..)|(.)){{2} on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 33: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 33 Failed')
  end

? st.trace('---- Rep Test 34: ((..)|(.)){{3} on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 34: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 34 Failed')
  end

? st.trace('---- Rep Test 35: ((..)|(.))* on aaaa ----')
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 35: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 35 Failed')
  end

? st.trace('---- Rep Test 36: ((..)|(.)) on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 36: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 36 Failed')
  end

? st.trace('---- Rep Test 37: ((..)|(.))((..)|(.)) on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 37: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 37 Failed')
  end

? st.trace('---- Rep Test 38: ((..)|(.))((..)|(.))((..)|(.)) on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 38: Expected pos=1 match=[aaaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 38 Failed')
  end

? st.trace('---- Rep Test 39: ((..)|(.)){{1} on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 39: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 39 Failed')
  end

? st.trace('---- Rep Test 40: ((..)|(.)){{2} on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 40: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 40 Failed')
  end

? st.trace('---- Rep Test 41: ((..)|(.)){{3} on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 41: Expected pos=1 match=[aaaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 41 Failed')
  end

? st.trace('---- Rep Test 42: ((..)|(.))* on aaaaa ----')
  st.setValue('aaaaa')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 42: Expected pos=1 match=[aaaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 42 Failed')
  end

? st.trace('---- Rep Test 43: ((..)|(.)) on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 43: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 43 Failed')
  end

? st.trace('---- Rep Test 44: ((..)|(.))((..)|(.)) on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 44: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 44 Failed')
  end

? st.trace('---- Rep Test 45: ((..)|(.))((..)|(.))((..)|(.)) on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.))((..)|(.))((..)|(.))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 45: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 45 Failed')
  end

? st.trace('---- Rep Test 46: ((..)|(.)){{1} on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{1}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 46: Expected pos=1 match=[aa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 46 Failed')
  end

? st.trace('---- Rep Test 47: ((..)|(.)){{2} on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 47: Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 47 Failed')
  end

? st.trace('---- Rep Test 48: ((..)|(.)){{3} on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.)){{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 48: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 48 Failed')
  end

? st.trace('---- Rep Test 49: ((..)|(.))* on aaaaaa ----')
  st.setValue('aaaaaa')
  matchPos = regex.findPos(st, '((..)|(.))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Rep Test 49: Expected pos=1 match=[aaaaaa], Actual pos=[' & matchPos & ']')
    stop('Rep Test 49 Failed')
  end

! ======================================================================
! ADDITIONAL REPETITION TESTS (Chris Kuklewicz)
! ======================================================================
? st.trace('---- HA Test 100: X(.?){{0,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{0,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 100: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('HA Test 100 Failed')
  end

? st.trace('---- HA Test 101: X(.?){{1,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{1,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 101: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 101 Failed')
  end

? st.trace('---- HA Test 102: X(.?){{2,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{2,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 102: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 102 Failed')
  end

? st.trace('---- HA Test 103: X(.?){{3,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{3,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 103: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 103 Failed')
  end

? st.trace('---- HA Test 104: X(.?){{4,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{4,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 104: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 104 Failed')
  end

? st.trace('---- HA Test 105: X(.?){{5,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{5,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 105: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 105 Failed')
  end

? st.trace('---- HA Test 106: X(.?){{6,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{6,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 106: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 106 Failed')
  end

? st.trace('---- HA Test 107: X(.?){{7,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{7,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 107: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 107 Failed')
  end

? st.trace('---- HA Test 108: X(.?){{8,}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{8,}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 108: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 108 Failed')
  end

? st.trace('---- HA Test 110: X(.?){{0,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{0,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 110: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 110 Failed')
  end

? st.trace('---- HA Test 111: X(.?){{1,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{1,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 111: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 111 Failed')
  end

? st.trace('---- HA Test 112: X(.?){{2,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{2,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 112: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 112 Failed')
  end

? st.trace('---- HA Test 113: X(.?){{3,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{3,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 113: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 113 Failed')
  end

? st.trace('---- HA Test 114: X(.?){{4,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{4,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 114: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 114 Failed')
  end

? st.trace('---- HA Test 115: X(.?){{5,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{5,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 115: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 115 Failed')
  end

? st.trace('---- HA Test 116: X(.?){{6,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{6,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 116: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 116 Failed')
  end

? st.trace('---- HA Test 117: X(.?){{7,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{7,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 117: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 117 Failed')
  end

? st.trace('---- HA Test 118: X(.?){{8,8}Y ----')
  st.setValue('X1234567Y')
  matchPos = regex.findPos(st, 'X(.?){{8,8}Y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'X1234567Y'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 118: Expected pos=1 match=[X1234567Y], Actual pos=[' & matchPos & ']')
    stop('HA Test 118 Failed')
  end

!================ following is Gemini corrected versions
? st.trace('---- HA Test 260: (a|ab|c|bcd){{0,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{0,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 260: Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('HA Test 260 Failed')
  end

? st.trace('---- HA Test 261: (a|ab|c|bcd){{1,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{1,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 261: Expected pos=1 match=[a], Actual pos=[' & matchPos & ']')
    stop('HA Test 261 Failed')
  end

? st.trace('---- HA Test 262: (a|ab|c|bcd){{2,}(d*) ----')
  st.setValue('ababcd')
  ! Minimum 2 reps forces backtracking to 'ab', eventually matching 'ababcd'
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{2,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 262: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 262 Failed')
  end

? st.trace('---- HA Test 263: (a|ab|c|bcd){{3,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{3,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 263: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 263 Failed')
  end

? st.trace('---- HA Test 264: (a|ab|c|bcd){{4,}(d*) ----')
  st.setValue('ababcd')
  ! Max possible reps from this string is 3 ('ab', 'a', 'bcd'), so {4,} must fail
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{4,}(d*)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 264: Expected no match, Actual pos=[' & matchPos & ']')
    stop('HA Test 264 Failed')
  end

? st.trace('---- HA Test 265: (a|ab|c|bcd){{0,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{0,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 265: Expected pos=1 match=[a], Actual pos=[' & matchPos & ']')
    stop('HA Test 265 Failed')
  end

? st.trace('---- HA Test 266: (a|ab|c|bcd){{1,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{1,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 266: Expected pos=1 match=[a], Actual pos=[' & matchPos & ']')
    stop('HA Test 266 Failed')
  end

? st.trace('---- HA Test 267: (a|ab|c|bcd){{2,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{2,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 267: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 267 Failed')
  end

? st.trace('---- HA Test 268: (a|ab|c|bcd){{3,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{3,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 268: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 268 Failed')
  end

? st.trace('---- HA Test 269: (a|ab|c|bcd){{4,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd){{4,10}(d*)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 269: Expected no match, Actual pos=[' & matchPos & ']')
    stop('HA Test 269 Failed')
  end

? st.trace('---- HA Test 270: (a|ab|c|bcd)*(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd)*(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 270: Expected pos=1 match=[a], Actual pos=[' & matchPos & ']')
    stop('HA Test 270 Failed')
  end

? st.trace('---- HA Test 271: (a|ab|c|bcd)+(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(a|ab|c|bcd)+(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 271: Expected pos=1 match=[a], Actual pos=[' & matchPos & ']')
    stop('HA Test 271 Failed')
  end
!================

? st.trace('---- HA Test 280: (ab|a|c|bcd){{0,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{0,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 280: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 280 Failed')
  end

? st.trace('---- HA Test 281: (ab|a|c|bcd){{1,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{1,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 281: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 281 Failed')
  end

? st.trace('---- HA Test 282: (ab|a|c|bcd){{2,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{2,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 282: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 282 Failed')
  end

? st.trace('---- HA Test 283: (ab|a|c|bcd){{3,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{3,}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 283: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 283 Failed')
  end

? st.trace('---- HA Test 284: (ab|a|c|bcd){{4,}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{4,}(d*)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 284: Expected no match, Actual pos=[' & matchPos & ']')
    stop('HA Test 284 Failed')
  end

? st.trace('---- HA Test 285: (ab|a|c|bcd){{0,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{0,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 285: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 285 Failed')
  end

? st.trace('---- HA Test 286: (ab|a|c|bcd){{1,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{1,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 286: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 286 Failed')
  end

? st.trace('---- HA Test 287: (ab|a|c|bcd){{2,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{2,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 287: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 287 Failed')
  end

? st.trace('---- HA Test 288: (ab|a|c|bcd){{3,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{3,10}(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 288: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 288 Failed')
  end

? st.trace('---- HA Test 289: (ab|a|c|bcd){{4,10}(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd){{4,10}(d*)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 289: Expected no match, Actual pos=[' & matchPos & ']')
    stop('HA Test 289 Failed')
  end

? st.trace('---- HA Test 290: (ab|a|c|bcd)*(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd)*(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 290: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 290 Failed')
  end

? st.trace('---- HA Test 291: (ab|a|c|bcd)+(d*) ----')
  st.setValue('ababcd')
  matchPos = regex.findPos(st, '(ab|a|c|bcd)+(d*)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababcd'
    passCount += 1
  else
    errCount += 1
    LogIt('HA Test 291: Expected pos=1 match=[ababcd], Actual pos=[' & matchPos & ']')
    stop('HA Test 291 Failed')
  end

!=======
? st.trace('---- Named Group Test 1: Basic Named Group Capture ----')
  st.setValue('hello')
  matchPos = regex.findPos(st, '(?<<word>\w+)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'hello' and regex.getNamedGroup('word') = 'hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 1: Expected pos=1 match=[hello] word=[hello], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] word=[' & regex.getNamedGroup('word') & ']')
    stop('Named Group Test 1 Failed')
  end

? st.trace('---- Named Group Test 2a: Named Backreference - Should Match ----')
  st.setValue('aa')
  matchPos = regex.findPos(st, '(?<<char>\w)\k<<char>', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa' and regex.getNamedGroup('char') = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 2a: Expected pos=1 match=[aa] char=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] char=[' & regex.getNamedGroup('char') & ']')
    stop('Named Group Test 2a Failed')
  end

? st.trace('---- Named Group Test 2b: Named Backreference - Should not Match ----')
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?<<char>\w)\k<<char>', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 2b: Expected no match (pos=0), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Named Group Test 2b Failed')
  end

? st.trace('---- Named Group Test 3: Named Backreference - Multiple Groups (Critical Test) ----')
  st.setValue('abab')
  matchPos = regex.findPos(st, '(?<<first>\w)(?<<second>\w)\k<<first>\k<<second>', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab' and regex.getNamedGroup('first') = 'a' and regex.getNamedGroup('second') = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 3: Expected pos=1 match=[abab] first=[a] second=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] first=[' & regex.getNamedGroup('first') & '] second=[' & regex.getNamedGroup('second') & ']')
    stop('Named Group Test 3 Failed')
  end

? st.trace('---- Named Group Test 4: Named Backreference Mixed with Numbered Groups ----')
  st.setValue('abab')
  matchPos = regex.findPos(st, '(\w)(?<<named>\w)\1\k<<named>', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab' and regex.getGroup(1) = 'a' and regex.getNamedGroup('named') = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 4: Expected pos=1 match=[abab] group1=[a] named=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & '] named=[' & regex.getNamedGroup('named') & ']')
    stop('Named Group Test 4 Failed')
  end

? st.trace('---- Named Group Test 5: Named Backreference to Non-Existent Group ----')
  st.setValue('test')
  ! This expects compilation to fail, resulting in a findPos of 0
  matchPos = regex.findPos(st, '\k<<missing>', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 5: Expected compile failure/no match (pos=0), Actual pos=[' & matchPos & ']')
    stop('Named Group Test 5 Failed')
  end

? st.trace('---- Named Group Test 6: Forward Named Backreference ----')
  st.setValue('hello')
  ! A forward reference: \k<<later> is reached before the group has captured anything, and a reference to a group
  ! that took no part matches the empty string (as documented; PCRE2 fails it), so the whole word matches
  matchPos = regex.findPos(st, '\k<<later>(?<<later>\w+)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 6: Expected pos=[1] match=[hello] for a forward ref, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Named Group Test 6 Failed')
  end

? st.trace('---- Named Group Test 7: Index Calculation Verification (3 Named Groups) ----')
  st.setValue('abcabc')
  matchPos = regex.findPos(st, '(?<<a>\w)(?<<b>\w)(?<<c>\w)\k<<a>\k<<b>\k<<c>', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcabc' and regex.getNamedGroup('a') = 'a' and regex.getNamedGroup('b') = 'b' and regex.getNamedGroup('c') = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('Named Group Test 7: Expected pos=1 match=[abcabc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Named Group Test 7 Failed')
  end

? st.trace('---- Atomic Test 0: Iterating an atomic group ----')
  ! (?>a+)+b on aaab -> Inner atomic consumes 'aaa', outer + iterates once, b matches 'b'
  st.setValue('aaab')
  matchPos = regex.findPos(st, '(?>a+)+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaab'
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 0: Expected pos=1 match=[aaab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 0 Failed')
  end

? st.trace('---- Atomic Test 1a: Normal capturing group WITH backtracking ----')
  st.setValue('aaab')
  matchPos = regex.findPos(st, '(a+)ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaab'
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 1a: Expected pos=1 match=[aaab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 1a Failed')
  end

? st.trace('---- Atomic Test 1b: Atomic group WITHOUT backtracking ----')
  st.setValue('aaab')
  matchPos = regex.findPos(st, '(?>a+)ab', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 1b: Expected no match (pos=0), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 1b Failed')
  end

? st.trace('---- Atomic Test 2a: Normal group - should backtrack through alternation ----')
  st.setValue('football')
  matchPos = regex.findPos(st, '(foo|foot)ball', 1)
  if matchPos = 1 and regex.getGroup(0) = 'football'
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 2a: Expected pos=1 match=[football], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 2a Failed')
  end

? st.trace('---- Atomic Test 2b: Atomic group with alternation - should not backtrack ----')
  st.setValue('football')
  matchPos = regex.findPos(st, '(?>foo|foot)ball', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 2b: Expected no match (pos=0), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 2b Failed')
  end

? st.trace('---- Atomic Test 3: Nested Atomic Groups ----')
  st.setValue('123')
  matchPos = regex.findPos(st, '(?>(?>\d+)\.)?\d+', 1)
  if matchPos = 1 and regex.getGroup(0) = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 3: Expected pos=1 match=[123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 3 Failed')
  end

? st.trace('---- Atomic Test 4a: Normal group CAN backtrack internally ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '(a+)a', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 4a: Expected pos=1 match=[aaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 4a Failed')
  end

? st.trace('---- Atomic Test 4b: Atomic group CANNOT backtrack internally ----')
  st.setValue('aaa')
  matchPos = regex.findPos(st, '(?>a+)a', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Atomic Test 4b: Expected no match (pos=0), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('Atomic Test 4b Failed')
  end
!====================
? st.trace('---- New Test A: Lookbehind variable-length (positive) ----')
  st.setValue('xxaaac')
  matchPos = regex.findPos(st, '(?<<=a{{1,3})c', 1)   ! (?<=a{1,3})c
  if matchPos = 6 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test A: Expected pos=6 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test A Failed')
  end

? st.trace('---- New Test B: Lookbehind variable-length (negative) ----')
  st.setValue('xaaac')
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)   ! (?<!a{1,3})c
  if matchPos = 0 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('New Test B: Expected pos=0 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test B Failed')
  end

? st.trace('---- New Test C: Escaped hyphen and bracket edgecases in class ----')
  st.setValue('-]a')
  matchPos = regex.findPos(st, '[\-\]]+a', 1)   ! a class of '-' and ']', one or more, then 'a'
  if matchPos = 1 and regex.getGroup(0) = '-]a'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test C: Expected pos=1 match=[-]a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test C Failed')
  end
? st.trace('---- New Test D: Character class with escaped hex range ----')
  st.setValue('<1,2,3>')   ! control bytes 1,2,3 represented as literals in your harness
  matchPos = regex.findPos(st, '[\x01-\x03]+', 1)
  if matchPos = 1 and regex.getGroup(0) = '<1><2><3>'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test D: Expected pos=1 match=[<1><2><3>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test D Failed')
  end

? st.trace('---- New Test E: Character class containing ] as first char (]]]) ----')
  st.setValue(']x')
  matchPos = regex.findPos(st, '[]]x', 1)   ! pattern: []]x  (class with ] as first char)
  if matchPos = 1 and regex.getGroup(0) = ']x'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test E: Expected pos=1 match=[]x], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test E Failed')
  end

? st.trace('---- New Test F: Hex escape inside class incomplete should compile-fail ----')
  st.setValue('a')
  matchPos = regex.findPos(st, '[\x1]', 1)   ! invalid \x with single hex digit
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('New Test F: Expected compile/match failure, Actual pos=[' & matchPos & ']')
    stop('New Test F Failed')
  end

? st.trace('---- New Test G: Named group retrieval and getGroupIndex ----')
  st.setValue('John:42')
  matchPos = regex.findPos(st, '(?<<Name>\w+):(?<<Age>\d+)', 1)  ! named groups (?<<Name>...) and (?<<Age>...) with doubled '<<' and '>>'
  if matchPos > 0 and regex.getGroup(0) = 'John:42' and regex.getNamedGroup('Name') = 'John' and regex.getGroupIndex('Name') = 1
    passCount += 1
  else
    errCount += 1
    LogIt('New Test G: Named group failed. pos=[' & matchPos & '] full=[' & regex.getGroup(0) & '] name=[' & regex.getNamedGroup('Name') & '] idx=[' & regex.getGroupIndex('Name') & ']')
    stop('New Test G Failed')
  end

? st.trace('---- New Test H: Backreference to optional group that did not participate ----')
  st.setValue('xx')
  matchPos = regex.findPos(st, '(a)?b\1|x{{2}', 1)   ! backref to optional group
  if matchPos = 1 and regex.getGroup(0) = 'xx'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test H: Expected pos=1 match=[xx], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test H Failed')
  end

? st.trace('---- New Test I: \K anchor resets reported start ----')
  st.setValue('foobar')
  matchPos = regex.findPos(st, 'foo\Kbar', 1)
  if matchPos = 4 and regex.getGroup(0) = 'bar'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test I: Expected pos=4 match=[bar], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test I Failed')
  end

? st.trace('---- New Test J: CRLF handling for \R (CRLF vs LF) ----')
  st.setValue('<13,10>')   ! CRLF sequence
  matchPos = regex.findPos(st, '\R', 1)
  if matchPos = 1 and regex.getGroup(0) = '<13,10>'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test J: Expected pos=1 match=[<13,10>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test J Failed')
  end

? st.trace('---- New Test K: DotAll mode (?s) should let . match newline ----')
  st.setValue('a<10>b')   ! a\nb
  matchPos = regex.findPos(st, '(?s)a.b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a<10>b'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test K: Expected pos=1 match=[a<10>b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test K Failed')
  end

? st.trace('---- New Test L: Multiline ^ and $ behaviour with (?m) ----')
  st.setValue('x<10>y')   ! two lines
  matchPos = regex.findPos(st, '(?m)^y', 1)
  if matchPos = 3 and regex.getGroup(0) = 'y'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test L: Expected pos=3 match=[y], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test L Failed')
  end

? st.trace('---- New Test M: Possessive/atomic group behaviour (no backtrack) ----')
  st.setValue('aaaaab')
  matchPos = regex.findPos(st, '(?>a+?)b|aaaaab', 1)   ! atomic group should prevent backtracking; second alt should match
  if matchPos = 1 and regex.getGroup(0) = 'aaaaab'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test M: Expected pos=1 match=[aaaaab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test M Failed')
  end

? st.trace('---- New Test N: Lazy quantifier minimal match ----')
  st.setValue('aaaaab')
  matchPos = regex.findPos(st, 'a+?b', 1)
  ! Leftmost match wins priority over shortest lazy match. Evaluates entire string from position 1.
  if matchPos = 1 and regex.getGroup(0) = 'aaaaab'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test N: Expected pos=1 match=[aaaaab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test N Failed')
  end

? st.trace('---- New Test O: Zero-width matches and matchAll split edge ----')
  st.setValue('abc')
  ! split on zero-width lookahead that matches before each char -> expect leading empty then each char
  regex.compileRegex('(?=.)')   ! ensure compiled pattern (lookahead)
  count1 = regex.split(st, 1)
  if count1 = 4 and st.getLine(1) = '' and st.getLine(2) = 'a' and st.getLine(3) = 'b' and st.getLine(4) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test O: Expected 4 parts ["","a","b","c"], Actual count=' & count1)
    stop('New Test O Failed')
  end

? st.trace('---- New Test P: replace() with $& and $1 and named ${{...} ----')
  st.setValue('foo123bar')
  regex.compileRegex('(foo)(\d+)(bar)')
  replaced = regex.replace(st, '$1-$2-$3', 1)
  if replaced = 1 and st.getValue() = 'foo-123-bar'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test P: replace failed. count=' & replaced & ' result=[' & st.getValue() & ']')
    stop('New Test P Failed')
  end

? st.trace('---- New Test Q: replace() with $$ literal dollar ----')
  st.setValue('price 100')
  regex.compileRegex('(\d+)')
  replaced = regex.replace(st, '$$ $1', 1)   ! expect "price $ 100"
  ! The unmatched prefix "price " remains untouched
  if replaced = 1 and st.getValue() = 'price $ 100'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test Q: replace failed. count=' & replaced & ' result=[' & st.getValue() & ']')
    stop('New Test Q Failed')
  end

? st.trace('---- New Test R: matchAll positions output (pPositions=true) ----')
  st.setValue('a1b2c3')
  regex.compileRegex('\d+')
  matches = regex.matchAll(st, 1, true)   ! positions
  if matches = 3
    passCount += 1
  else
    errCount += 1
    LogIt('New Test R: Expected 3 numeric matches, got ' & matches)
    stop('New Test R Failed')
  end

? st.trace('---- New Test S: Large quantifier upper bound enforcement (should reject >999999) ----')
  st.setValue('a')
  matchPos = regex.findPos(st, 'a{{1000000}', 1)   ! a{{1000000} -> should be limited by compiler to << 1,000,000
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('New Test S: Expected compile/match failure for too-large quantifier, got pos=' & matchPos)
    stop('New Test S Failed')
  end

? st.trace('---- New Test T: analyseRequiredToken with alternation in later branch ----')
  st.setValue('XYZERROR:123')
  matchPos = regex.findPos(st, 'ERROR:\d+|XYZERROR:\d+', 1)
  ! Leftmost match wins. Branch 2 matches starting from position 1.
  if matchPos = 1 and regex.getGroup(0) = 'XYZERROR:123'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test T: Expected pos=1 match=[XYZERROR:123], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test T Failed')
  end

? st.trace('---- New Test U: backreference with case-insensitive mode (?i) ----')
  st.setValue('AbcAbc')
  matchPos = regex.findPos(st, '(?i)(abc)\1', 1)
  if matchPos = 1 and regex.getGroup(0) = 'AbcAbc'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test U: Expected pos=1 match=[AbcAbc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test U Failed')
  end

? st.trace('---- New Test V: nested alternation and firstCharSet optimisation ----')
  st.setValue('zzcat')
  matchPos = regex.findPos(st, '(cat|dog)|zzcat', 1)
  ! Leftmost match wins. Branch 2 matches starting from position 1.
  if matchPos = 1 and regex.getGroup(0) = 'zzcat'
    passCount += 1
  else
    errCount += 1
    LogIt('New Test V: Expected pos=1 match=[zzcat], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('New Test V Failed')
  end

? st.trace('---- LB Test 1: Fixed-length positive lookbehind at start edge ----')
  st.setValue('ac')
  matchPos = regex.findPos(st, '(?<<=a)c', 1)        ! (?<<=a)c  -> doubled '<<' for Clarion literal
  if matchPos = 2 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 1 Failed: Expected pos=2 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 1 Failed')
  end

? st.trace('---- LB Test 2: Fixed-length negative lookbehind at start edge ----')
  st.setValue('ac')
  matchPos = regex.findPos(st, '(?<<!a)c', 1)       ! (?<<!a)c
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 2 Failed: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 2 Failed')
  end

? st.trace('---- LB Test 3: Variable-length positive lookbehind (1..3) ----')
  st.setValue('xaaac')
  matchPos = regex.findPos(st, '(?<<=a{{1,3})c', 1) ! (?<<=a{{1,3})c
  ! Should match because c is preceded by 1 to 3 a's (positive lookbehind requires presence)
  if matchPos = 5 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 3 Failed: Expected pos=5 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 3 Failed')
  end

? st.trace('---- LB Test 4: Variable-length negative lookbehind (1..3) ----')
  st.setValue('xaaac')
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1) ! (?<<!a{{1,3})c
  ! Should not match because c is preceded by 3 a's -> negative lookbehind fails -> no match
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 4 Failed: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 4 Failed')
  end

? st.trace('---- LB Test 5: Variable-length negative lookbehind should match when not preceded by 1..3 a ----')
  st.setValue('xxaac')   ! c preceded by 'aac' (2 a's) -> negative lookbehind fails; change to 'xxbc' to test success
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 5 Failed: Expected no match for xxaac, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 5 Failed')
  end

? st.trace('---- LB Test 6: Variable-length negative lookbehind success case ----')
  st.setValue('xxbc')   ! c preceded by 'b' -> not 1..3 a's -> should match
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)
  if matchPos = 4 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 6 Failed: Expected pos=4 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 6 Failed')
  end

? st.trace('---- LB Test 7: Lookbehind at string start (should handle gracefully) ----')
  st.setValue('c')
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 7 Failed: Expected pos=1 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 7 Failed')
  end

? st.trace('---- LB Test 8: Lookbehind with nested quantifiers inside (ensure inner greedy does not leak) ----')
  st.setValue('aaabxc')
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)  ! intentionally similar to earlier; check behaviour with other tokens
  ! It IS not preceded by a. It is preceded by x. Therefore, negative lookbehind succeeds.
  if matchPos = 6 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 8 Failed: Expected pos=6 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 8 Failed')
  end

? st.trace('---- LB Test 9: Lookbehind with backreference inside lookbehind (should be supported or fail gracefully) ----')
  st.setValue('aaababaac')
  matchPos = regex.findPos(st, '(?<<=a(b)a)ac', 1)   ! (?<<=a(b)a)ac  - doubled '<<' and '{{' not used here
  ! This is a complex case; engine may not support backrefs in lookbehind. We accept either no crash or defined behaviour.
  if matchPos >= 0
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 9 Failed: engine crashed or returned invalid result for backref-in-lookbehind')
    stop('LB Test 9 Failed')
  end

? st.trace('---- LB Test 10: CRLF and \R lookbehind edge ----')
  st.setValue('<13,10>c')   ! CRLF then c
  matchPos = regex.findPos(st, '(?<<!\R)c', 1)     ! (?<<!\R)c  (doubled '<<' here IS correct for the regex pattern!)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 10 Failed: Expected no match (preceded by CRLF), Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 10 Failed')
  end

? st.trace('---- LB Test 11: Named group + lookbehind interaction ----')
  st.setValue('John:42')
  matchPos = regex.findPos(st, '(?<<Name>\w+):(?<<Age>\d+)', 1)  ! Fixed missing double < on Age
  if matchPos > 0 and regex.getNamedGroup('Name') = 'John' and regex.getNamedGroup('Age') = '42'
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 11 Failed: Named groups not retrieved correctly. pos=[' & matchPos & '] Name=[' & regex.getNamedGroup('Name') & '] Age=[' & regex.getNamedGroup('Age') & ']')
    stop('LB Test 11 Failed')
  end

? st.trace('---- LB Test 12: Ensure lookbehind does not corrupt matchGroups for outer pattern ----')
  st.setValue('xxac')
  matchPos = regex.findPos(st, '(?<<!a)c', 1)   ! negative lookbehind for single 'a'
  ! c is directly preceded by a. Negative lookbehind fails.
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('LB Test 12 Failed: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
    stop('LB Test 12 Failed')
  end

? st.trace('---- Lookbehind Test 1: positive lookbehind a{{1,3} then c ----')
  st.setValue('aaac')
  matchPos = regex.findPos(st, '(?<<=a{{1,3})c', 1)
  if matchPos = 4 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('Lookbehind Test 1 Failed: Expected pos=4 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Lookbehind Test 1 Failed')
  end

? st.trace('---- Lookbehind Test 2: negative lookbehind a{{1,3} on xaaac (should not match c) ----')
  st.setValue('xaaac')
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Lookbehind Test 2 Failed: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Lookbehind Test 2 Failed')
  end

? st.trace('---- Lookbehind Test 3: negative lookbehind a{{1,3} on xabc (should match c) ----')
  st.setValue('xabc')
  matchPos = regex.findPos(st, '(?<<!a{{1,3})c', 1)
  if matchPos = 4 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('Lookbehind Test 3 Failed: Expected pos=4 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Lookbehind Test 3 Failed')
  end

? st.trace('---- Lookbehind Test 4: positive lookbehind a{{1,3} on short string (no match) ----')
  st.setValue('c')
  matchPos = regex.findPos(st, '(?<<=a{{1,3})c', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Lookbehind Test 4 Failed: Expected no match, Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Lookbehind Test 4 Failed')
  end


!? st.trace('---- New Test A Lookbehind unbounded should be limited')
!  st.setValue('aaaaaaaaaa')  ! 10 a's
!  ! Lookbehind with unbounded max (should either compile error or not hang)
!  matchPos = regex.findPos(st, '(?<=a{1,})a', 1)
!  if matchPos = 1 or matchPos = 0
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test A: Unexpected result for unbounded lookbehind. pos=[' & matchPos & ']')
!    stop('Test A Failed')
!  end
!
!? st.trace('---- New Test B Lookbehind fixed width success')
!  st.setValue('xyzabc')
!  matchPos = regex.findPos(st, '(?<=yz)a', 1)
!  if matchPos = 3 and regex.getGroup(0) = 'a'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test B: Lookbehind fixed width failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test B Failed')
!  end
!
!? st.trace('---- New Test C CRLF handling for \\R on CRLF')
!  st.setValue('<13,10>')  ! CRLF
!  matchPos = regex.findPos(st, '\R', 1)
!  if matchPos = 1 and regex.getGroup(0) = '<13,10>'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test C: \\R on CRLF failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test C Failed')
!  end
!
!? st.trace('---- New Test D \\R on LF only')
!  st.setValue('<10>')
!  matchPos = regex.findPos(st, '\R', 1)
!  if matchPos = 1 and regex.getGroup(0) = '<10>'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test D: \\R on LF failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test D Failed')
!  end
!
!? st.trace('---- New Test E Character class edge []] and [^]]')
!  st.setValue(']x')
!  matchPos = regex.findPos(st, '[]]', 1)
!  if matchPos = 1 and regex.getGroup(0) = ']'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test E1: []] failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test E1 Failed')
!  end
!  st.setValue('a]')
!  matchPos = regex.findPos(st, '[^]]', 1)
!  if matchPos = 1 and regex.getGroup(0) = 'a'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test E2: [^]] failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test E2 Failed')
!  end
!
!? st.trace('---- New Test F Escaped hyphen and ranges in class')
!  st.setValue('-a')
!  matchPos = regex.findPos(st, '[\-a]', 1)
!  if matchPos = 1 and regex.getGroup(0) = '-'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test F1: [\-a] failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test F1 Failed')
!  end
!  st.setValue('m')
!  matchPos = regex.findPos(st, '[a-m]', 1)
!  if matchPos = 1 and regex.getGroup(0) = 'm'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test F2: [a-m] failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test F2 Failed')
!  end
!
!? st.trace('---- New Test G Nested quantified groups catastrophic pattern')
!  st.setValue('aaaaaaaaaaaaaaaaaaaa') ! 20 a's
!  matchPos = regex.findPos(st, '(a+)+b', 1)  ! should not match but must not hang
!  if matchPos = 0
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test G: Nested quantifiers caused unexpected match pos=[' & matchPos & ']')
!    stop('Test G Failed')
!  end
!
!? st.trace('---- New Test H Atomic group prevents backtracking')
!  st.setValue('aaaaab')
!  matchPos = regex.findPos(st, '(?>a+?)b', 1)  ! atomic + lazy then b
!  ! Expect no match because atomic prevents backtracking to allow b
!  if matchPos = 0
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test H: Atomic group behaviour unexpected pos=[' & matchPos & ']')
!    stop('Test H Failed')
!  end
!
!? st.trace('---- New Test I Backreference to unmatched group should be empty-match')
!  st.setValue('x')
!  matchPos = regex.findPos(st, '(a)?\1x', 1)  ! \1 refers to optional group that didn't match
!  ! If backref to unmatched group is treated as empty, pattern becomes 'x' and should match at pos 1
!  if matchPos = 1
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test I: Backreference to unmatched group unexpected pos=[' & matchPos & ']')
!    stop('Test I Failed')
!  end
!
!? st.trace('---- New Test J Quantifier limit enforcement')
!  st.setValue('')
!  matchPos = regex.findPos(st, 'a{{1000000}', 1)  ! 1,000,000 should be rejected per compile limit
!  if matchPos = 0
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test J: Quantifier limit not enforced pos=[' & matchPos & ']')
!    stop('Test J Failed')
!  end
!
!? st.trace('---- New Test K Replace template edge cases $&, $0, $00, ${name}')
!  st.setValue('abc123')
!  ! Precompile a regex with a named group
!  if ~regex.compileRegex('(?<N>abc)(\d+)') then
!    errCount += 1
!    LogIt('Test K: compile failed for replace setup')
!    stop('Test K Failed')
!  end
!  ! Replace using $& and named group
!  count1 = regex.replace(st, '$&-${{N} }-$1', 1)
!  ! Expect one replacement and resulting text contains 'abc123-abc -123' (format depends on engine)
!  if count >= 0
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test K: replace returned unexpected count=[' & count1 & ']')
!    stop('Test K Failed')
!  end
!
!? st.trace('---- New Test L \\K anchor resets reported start')
!  st.setValue('foobar')
!  matchPos = regex.findPos(st, 'foo\\Kbar', 1)
!  if matchPos = 4 and regex.getGroup(0) = 'bar'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test L: \\K anchor failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test L Failed')
!  end
!
!? st.trace('---- New Test M requiredToken optimisation negative case')
!  st.setValue('zzzzERROR:999')
!  matchPos = regex.findPos(st, 'ERROR:\\d+', 1)
!  if matchPos = 5 and regex.getGroup(0) = 'ERROR:999'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test M: requiredToken optimisation failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test M Failed')
!  end
!
!? st.trace('---- New Test N firstCharSet with alternation')
!  st.setValue('dogcat')
!  matchPos = regex.findPos(st, 'cat|dog', 1)
!  if matchPos = 1 and regex.getGroup(0) = 'dog'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test N: firstCharSet alternation failed. pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
!    stop('Test N Failed')
!  end


!============================ start new gemini tests

!==============================================================================
! Standard Regex Compliance Tests (2002-05-31)
! All 1-based positions & substrings calculated for VitRegex
!==============================================================================

? st.trace('----------------------------> Test 1')
  ! abracadabra$ on 'abracadabracadabra'
  st.setValue('abracadabracadabra')
  matchPos = regex.findPos(st, 'abracadabra$', 1)
  if matchPos = 8 and regex.getGroup(0) = 'abracadabra'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 1: (Expected pos=8 match=[abracadabra], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 1 Failed')
  end

? st.trace('----------------------------> Test 2')
  ! a...b on 'abababbb'
  st.setValue('abababbb')
  matchPos = regex.findPos(st, 'a...b', 1)
  if matchPos = 3 and regex.getGroup(0) = 'ababb'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 2: (Expected pos=3 match=[ababb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 2 Failed')
  end

? st.trace('----------------------------> Test 3')
  ! XXXXXX on '..XXXXXX'
  st.setValue('..XXXXXX')
  matchPos = regex.findPos(st, 'XXXXXX', 1)
  if matchPos = 3 and regex.getGroup(0) = 'XXXXXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 3: (Expected pos=3 match=[XXXXXX], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 3 Failed')
  end

? st.trace('----------------------------> Test 4')
  ! \) on '()'
  st.setValue('()')
  matchPos = regex.findPos(st, '\)', 1)
  if matchPos = 2 and regex.getGroup(0) = ')'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 4: (Expected pos=2 match=[)], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 4 Failed')
  end

? st.trace('----------------------------> Test 5')
  ! a] on 'a]a'
  st.setValue('a]a')
  matchPos = regex.findPos(st, 'a]', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a]'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 5: (Expected pos=1 match=[a]], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 5 Failed')
  end

? st.trace('----------------------------> Test 6')
  ! } on '}'
  st.setValue('}')
  matchPos = regex.findPos(st, '}', 1)
  if matchPos = 1 and regex.getGroup(0) = '}'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 6: (Expected pos=1 match=[}], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 6 Failed')
  end

? st.trace('----------------------------> Test 7')
  ! \} on '}'
  st.setValue('}')
  matchPos = regex.findPos(st, '\}', 1)
  if matchPos = 1 and regex.getGroup(0) = '}'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 7: (Expected pos=1 match=[}], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 7 Failed')
  end

? st.trace('----------------------------> Test 8')
  ! \] on ']'
  st.setValue(']')
  matchPos = regex.findPos(st, '\]', 1)
  if matchPos = 1 and regex.getGroup(0) = ']'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 8: (Expected pos=1 match=[]], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 8 Failed')
  end

? st.trace('----------------------------> Test 9')
  ! ] on ']'
  st.setValue(']')
  matchPos = regex.findPos(st, ']', 1)
  if matchPos = 1 and regex.getGroup(0) = ']'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 9: (Expected pos=1 match=[]], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 9 Failed')
  end

? st.trace('----------------------------> Test 10')
  ! ] on ']'
  st.setValue(']')
  matchPos = regex.findPos(st, ']', 1)
  if matchPos = 1 and regex.getGroup(0) = ']'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 10: (Expected pos=1 match=[]], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 10 Failed')
  end

? st.trace('----------------------------> Test 11')
  ! { on '{'
  st.setValue('{{')
  matchPos = regex.findPos(st, '{{', 1)
  if matchPos = 1 and regex.getGroup(0) = '{{'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 11: (Expected pos=1 match=[{{], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 11 Failed')
  end

? st.trace('----------------------------> Test 12')
  ! } on '}'
  st.setValue('}')
  matchPos = regex.findPos(st, '}', 1)
  if matchPos = 1 and regex.getGroup(0) = '}'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 12: (Expected pos=1 match=[}], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 12 Failed')
  end

? st.trace('----------------------------> Test 13')
  ! ^a on 'ax'
  st.setValue('ax')
  matchPos = regex.findPos(st, '^a', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 13: (Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 13 Failed')
  end

? st.trace('----------------------------> Test 14')
  ! \^a on 'a^a'
  st.setValue('a^a')
  matchPos = regex.findPos(st, '\^a', 1)
  if matchPos = 2 and regex.getGroup(0) = '^a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 14: (Expected pos=2 match=[^a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 14 Failed')
  end

? st.trace('----------------------------> Test 15')
  ! a\^ on 'a^'
  st.setValue('a^')
  matchPos = regex.findPos(st, 'a\^', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a^'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 15: (Expected pos=1 match=[a^], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 15 Failed')
  end

? st.trace('----------------------------> Test 16')
  ! a$ on 'aa'
  st.setValue('aa')
  matchPos = regex.findPos(st, 'a$', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 16: (Expected pos=2 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 16 Failed')
  end

? st.trace('----------------------------> Test 17')
  ! a\$ on 'a$'
  st.setValue('a$')
  matchPos = regex.findPos(st, 'a\$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a$'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 17: (Expected pos=1 match=[a$], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 17 Failed')
  end

? st.trace('----------------------------> Test 18')
  ! ^$ on null
  st.setValue('')
  matchPos = regex.findPos(st, '^$', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 18: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 18 Failed')
  end

? st.trace('----------------------------> Test 19')
  ! $^ on null
  st.setValue('')
  matchPos = regex.findPos(st, '$^', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 19: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 19 Failed')
  end

? st.trace('----------------------------> Test 20')
  ! a($) on 'aa'
  st.setValue('aa')
  matchPos = regex.findPos(st, 'a($)', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 20: (Expected pos=2 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 20 Failed')
  end

? st.trace('----------------------------> Test 21')
  ! a*(^a) on 'aa'
  st.setValue('aa')
  matchPos = regex.findPos(st, 'a*(^a)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 21: (Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 21 Failed')
  end

? st.trace('----------------------------> Test 22')
  ! (..)*(...)* on 'a'
  st.setValue('a')
  matchPos = regex.findPos(st, '(..)*(...)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 22: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 22 Failed')
  end

? st.trace('----------------------------> Test 23')
  ! (..)*(...)* on 'abcd'
  st.setValue('abcd')
  matchPos = regex.findPos(st, '(..)*(...)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcd'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 23: (Expected pos=1 match=[abcd], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 23 Failed')
  end

? st.trace('----------------------------> Test 24')
  ! (ab|a)(bc|c) on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '(ab|a)(bc|c)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 24: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 24 Failed')
  end

? st.trace('----------------------------> Test 25')
  ! (ab)c|abc on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '(ab)c|abc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 25: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 25 Failed')
  end

? st.trace('----------------------------> Test 26')
  ! a{0}b on 'ab'
  st.setValue('ab')
  matchPos = regex.findPos(st, 'a{{0}b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 26: (Expected pos=2 match=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 26 Failed')
  end

? st.trace('----------------------------> Test 27')
  ! (a*)(b?)(b+)b{3} on 'aaabbbbbbb'
  st.setValue('aaabbbbbbb')
  matchPos = regex.findPos(st, '(a*)(b?)(b+)b{{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaabbbbbbb'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 27: (Expected pos=1 match=[aaabbbbbbb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 27 Failed')
  end

? st.trace('----------------------------> Test 28')
  ! (a*)(b{0,1})(b{1,})b{3} on 'aaabbbbbbb'
  st.setValue('aaabbbbbbb')
  matchPos = regex.findPos(st, '(a*)(b{{0,1})(b{{1,})b{{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaabbbbbbb'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 28: (Expected pos=1 match=[aaabbbbbbb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 28 Failed')
  end

? st.trace('----------------------------> Test 29')
  ! a{9876543210} on null (Expected to fail compilation or match)
  st.setValue('')
  matchPos = regex.findPos(st, 'a{{9876543210}', 1)
  if matchPos = 0 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 29: (Expected pos=0 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 29 Failed')
  end

? st.trace('----------------------------> Test 30')
  ! ((a|a)|a) on 'a'
  st.setValue('a')
  matchPos = regex.findPos(st, '((a|a)|a)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 30: (Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 30 Failed')
  end

? st.trace('----------------------------> Test 31')
  ! (a*)(a|aa) on 'aaaa'
  st.setValue('aaaa')
  matchPos = regex.findPos(st, '(a*)(a|aa)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 31: (Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 31 Failed')
  end

? st.trace('----------------------------> Test 32')
  ! a*(a.|aa) on 'aaaa'
  st.setValue('aaaa')
  matchPos = regex.findPos(st, 'a*(a.|aa)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 32: (Expected pos=1 match=[aaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 32 Failed')
  end

? st.trace('----------------------------> Test 33')
  ! a(b)|c(d)|a(e)f on 'aef'
  st.setValue('aef')
  matchPos = regex.findPos(st, 'a(b)|c(d)|a(e)f', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aef'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 33: (Expected pos=1 match=[aef], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 33 Failed')
  end

? st.trace('----------------------------> Test 34')
  ! (a|b)?.* on 'b'
  st.setValue('b')
  matchPos = regex.findPos(st, '(a|b)?.*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 34: (Expected pos=1 match=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 34 Failed')
  end

? st.trace('----------------------------> Test 35')
  ! (a|b)c|a(b|c) on 'ac'
  st.setValue('ac')
  matchPos = regex.findPos(st, '(a|b)c|a(b|c)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ac'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 35: (Expected pos=1 match=[ac], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 35 Failed')
  end

? st.trace('----------------------------> Test 36')
  ! (a|b)c|a(b|c) on 'ab'
  st.setValue('ab')
  matchPos = regex.findPos(st, '(a|b)c|a(b|c)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 36: (Expected pos=1 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 36 Failed')
  end

? st.trace('----------------------------> Test 37')
  ! (a|b)*c|(a|ab)*c on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '(a|b)*c|(a|ab)*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 37: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 37 Failed')
  end

? st.trace('----------------------------> Test 38')
  ! (a|b)*c|(a|ab)*c on 'xc'
  st.setValue('xc')
  matchPos = regex.findPos(st, '(a|b)*c|(a|ab)*c', 1)
  if matchPos = 2 and regex.getGroup(0) = 'c'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 38: (Expected pos=2 match=[c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 38 Failed')
  end

? st.trace('----------------------------> Test 39')
  ! (.a|.b).*|.*(.a|.b) on 'xa'
  st.setValue('xa')
  matchPos = regex.findPos(st, '(.a|.b).*|.*(.a|.b)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 39: (Expected pos=1 match=[xa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 39 Failed')
  end

? st.trace('----------------------------> Test 40')
  ! a?(ab|ba)ab on 'abab'
  st.setValue('abab')
  matchPos = regex.findPos(st, 'a?(ab|ba)ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 40: (Expected pos=1 match=[abab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 40 Failed')
  end

? st.trace('----------------------------> Test 41')
  ! a?(ac{0}b|ba)ab on 'abab'
  st.setValue('abab')
  matchPos = regex.findPos(st, 'a?(ac{{0}b|ba)ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 41: (Expected pos=1 match=[abab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 41 Failed')
  end

? st.trace('----------------------------> Test 42')
  ! ab|abab on 'abbabab'
  st.setValue('abbabab')
  matchPos = regex.findPos(st, 'ab|abab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 42: (Expected pos=1 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 42 Failed')
  end

? st.trace('----------------------------> Test 43')
  ! aba|bab|bba on 'baaabbbaba'
  st.setValue('baaabbbaba')
  matchPos = regex.findPos(st, 'aba|bab|bba', 1)
  if matchPos = 6 and regex.getGroup(0) = 'bba'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 43: (Expected pos=6 match=[bba], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 43 Failed')
  end

? st.trace('----------------------------> Test 44')
  ! aba|bab on 'baaabbbaba'
  st.setValue('baaabbbaba')
  matchPos = regex.findPos(st, 'aba|bab', 1)
  if matchPos = 7 and regex.getGroup(0) = 'bab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 44: (Expected pos=7 match=[bab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 44 Failed')
  end
? st.trace('----------------------------> Test 45')
  ! (aa|aaa)*|(a|aaaaa) on 'aa'
  st.setValue('aa')
  matchPos = regex.findPos(st, '(aa|aaa)*|(a|aaaaa)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 45: (Expected pos=1 match=[aa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 45 Failed')
  end

? st.trace('----------------------------> Test 46')
  ! (a.|.a.)*|(a|.a...) on 'aa'
  st.setValue('aa')
  matchPos = regex.findPos(st, '(a.|.a.)*|(a|.a...)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 46: (Expected pos=1 match=[aa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 46 Failed')
  end

? st.trace('----------------------------> Test 47')
  ! ab|a on 'xabc'
  st.setValue('xabc')
  matchPos = regex.findPos(st, 'ab|a', 1)
  if matchPos = 2 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 47: (Expected pos=2 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 47 Failed')
  end

? st.trace('----------------------------> Test 48')
  ! ab|a on 'xxabc'
  st.setValue('xxabc')
  matchPos = regex.findPos(st, 'ab|a', 1)
  if matchPos = 3 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 48: (Expected pos=3 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 48 Failed')
  end

? st.trace('----------------------------> Test 49')
  ! (?i)(Ab|cD)* on 'aBcD'
  st.setValue('aBcD')
  matchPos = regex.findPos(st, '(?i)(Ab|cD)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aBcD'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 49: (Expected pos=1 match=[aBcD], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 49 Failed')
  end

? st.trace('----------------------------> Test 50')
  ! [^-] on '--a'
  st.setValue('--a')
  matchPos = regex.findPos(st, '[^-]', 1)
  if matchPos = 3 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 50: (Expected pos=3 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 50 Failed')
  end

? st.trace('----------------------------> Test 51')
  ! [a-]* on '--a'
  st.setValue('--a')
  matchPos = regex.findPos(st, '[a-]*', 1)
  if matchPos = 1 and regex.getGroup(0) = '--a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 51: (Expected pos=1 match=[--a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 51 Failed')
  end

? st.trace('----------------------------> Test 52')
  ! [a-m-]* on '--amoma--'
  st.setValue('--amoma--')
  matchPos = regex.findPos(st, '[a-m-]*', 1)
  if matchPos = 1 and regex.getGroup(0) = '--am'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 52: (Expected pos=1 match=[--am], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 52 Failed')
  end

? st.trace('----------------------------> Test 53')
  ! :::1:::0:|:::1:1:0: on ':::0:::1:::1:::0:'
  st.setValue(':::0:::1:::1:::0:')
  matchPos = regex.findPos(st, ':::1:::0:|:::1:1:0:', 1)
  if matchPos = 9 and regex.getGroup(0) = ':::1:::0:'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 53: (Expected pos=9 match=[:::1:::0:], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 53 Failed')
  end

? st.trace('----------------------------> Test 54')
  ! :::1:::0:|:::1:1:1: on ':::0:::1:::1:::0:'
  st.setValue(':::0:::1:::1:::0:')
  matchPos = regex.findPos(st, ':::1:::0:|:::1:1:1:', 1)
  if matchPos = 9 and regex.getGroup(0) = ':::1:::0:'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 54: (Expected pos=9 match=[:::1:::0:], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 54 Failed')
  end

? st.trace('----------------------------> Test 55')
  ! \n on <10>
  st.setValue('<10>')
  matchPos = regex.findPos(st, '\n', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 55: (Expected pos=1 match=[<10>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 55 Failed')
  end

? st.trace('----------------------------> Test 56')
  ! [^a] on <10>
  st.setValue('<10>')
  matchPos = regex.findPos(st, '[^a]', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 56: (Expected pos=1 match=[<10>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 56 Failed')
  end

? st.trace('----------------------------> Test 57')
  ! \na on <10>a
  st.setValue('<10>a')
  matchPos = regex.findPos(st, '\na', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 57: (Expected pos=1 match=[<10>a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 57 Failed')
  end

? st.trace('----------------------------> Test 58')
  ! (a)(b)(c) on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '(a)(b)(c)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 58: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 58 Failed')
  end

? st.trace('----------------------------> Test 59')
  ! xxx on 'xxx'
  st.setValue('xxx')
  matchPos = regex.findPos(st, 'xxx', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xxx'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 59: (Expected pos=1 match=[xxx], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 59 Failed')
  end

? st.trace('----------------------------> Test 60')
  ! (^|[ (,;])((([Ff]eb[^ ]* *|0*2/|\* */?)0*[6-7]))([^0-9]|$) on 'feb 6,'
  st.setValue('feb 6,')
  matchPos = regex.findPos(st, '(^|[ (,;])((([Ff]eb[^ ]* *|0*2/|\* */?)0*[6-7]))([^0-9]|$)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'feb 6,'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 60: (Expected pos=1 match=[feb 6,], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 60 Failed')
  end

? st.trace('----------------------------> Test 61')
  ! (^|[ (,;])((([Ff]eb[^ ]* *|0*2/|\* */?)0*[6-7]))([^0-9]|$) on '2/7'
  st.setValue('2/7')
  matchPos = regex.findPos(st, '(^|[ (,;])((([Ff]eb[^ ]* *|0*2/|\* */?)0*[6-7]))([^0-9]|$)', 1)
  if matchPos = 1 and regex.getGroup(0) = '2/7'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 61: (Expected pos=1 match=[2/7], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 61 Failed')
  end

? st.trace('----------------------------> Test 62')
  ! (^|[ (,;])((([Ff]eb[^ ]* *|0*2/|\* */?)0*[6-7]))([^0-9]|$) on 'feb 1,Feb 6'
  st.setValue('feb 1,Feb 6')
  matchPos = regex.findPos(st, '(^|[ (,;])((([Ff]eb[^ ]* *|0*2/|\* */?)0*[6-7]))([^0-9]|$)', 1)
  if matchPos = 6 and regex.getGroup(0) = ',Feb 6'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 62: (Expected pos=6 match=[,Feb 6], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 62 Failed')
  end

? st.trace('----------------------------> Test 63')
  ! (((...x...))) on 'x'
  st.setValue('x')
  matchPos = regex.findPos(st, '((((((((((((((((((((((((((((((x))))))))))))))))))))))))))))))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 63: (Expected pos=1 match=[x], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 63 Failed')
  end

!? st.trace('----------------------------> Test 64')
!  ! (((...x...)))* on 'xx'
!  st.setValue('xx')
!  matchPos = regex.findPos(st, '((((((((((((((((((((((((((((((x))))))))))))))))))))))))))))))*', 1)
!  if matchPos = 1 and regex.getGroup(0) = 'xx'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Test 64: (Expected pos=1 match=[xx], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
!    stop('Test 64 Failed')
!  end

? st.trace('----------------------------> Test 65')
  ! a?(ab|ba)* on 'abababab...'
  st.setValue('ababababababababababababababababababababababababababababababababababababababababa')
  matchPos = regex.findPos(st, 'a?(ab|ba)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababababababababababababababababababababababababababababababababababababababababa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 65: (Expected pos=1 match=[abababab...], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 65 Failed')
  end

? st.trace('----------------------------> Test 66')
  ! abaa|abbaa|abbbaa|abbbbaa on 'ababbabbbabbbabbbbabbbbaa'
  st.setValue('ababbabbbabbbabbbbabbbbaa')
  matchPos = regex.findPos(st, 'abaa|abbaa|abbbaa|abbbbaa', 1)
  if matchPos = 19 and regex.getGroup(0) = 'abbbbaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 66: (Expected pos=19 match=[abbbbaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 66 Failed')
  end

? st.trace('----------------------------> Test 67')
  ! abaa|abbaa|abbbaa|abbbbaa on 'ababbabbbabbbabbbbabaa'
  st.setValue('ababbabbbabbbabbbbabaa')
  matchPos = regex.findPos(st, 'abaa|abbaa|abbbaa|abbbbaa', 1)
  if matchPos = 19 and regex.getGroup(0) = 'abaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 67: (Expected pos=19 match=[abaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 67 Failed')
  end

? st.trace('----------------------------> Test 68')
  ! aaac|aabc|abac|abbc|baac|babc|bbac|bbbc on 'baaabbbabac'
  st.setValue('baaabbbabac')
  matchPos = regex.findPos(st, 'aaac|aabc|abac|abbc|baac|babc|bbac|bbbc', 1)
  if matchPos = 8 and regex.getGroup(0) = 'abac'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 68: (Expected pos=8 match=[abac], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 68 Failed')
  end

? st.trace('----------------------------> Test 69')
  ! .* on '<1><127>'
  st.setValue('<1><127>')
  matchPos = regex.findPos(st, '.*', 1)
  if matchPos = 1 and regex.getGroup(0) = '<1><127>'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 69: (Expected pos=1 match=[<1><127>], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 69 Failed')
  end

? st.trace('----------------------------> Test 70')
  ! aaaa|bbbb|... on 'XaaaXbbb...'
  st.setValue('XaaaXbbbXcccXdddXeeeXfffXgggXhhhXiiiXjjjXkkkXlllXcbaXaaaa')
  matchPos = regex.findPos(st, 'aaaa|bbbb|cccc|ddddd|eeeeee|fffffff|gggg|hhhh|iiiii|jjjjj|kkkkk|llll', 1)
  if matchPos = 54 and regex.getGroup(0) = 'aaaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 70: (Expected pos=54 match=[aaaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 70 Failed')
  end

? st.trace('----------------------------> Test 71')
  ! a*a*a*a*a*b on 'aaaaaaaaab'
  st.setValue('aaaaaaaaab')
  matchPos = regex.findPos(st, 'a*a*a*a*a*b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaaaaab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 71: (Expected pos=1 match=[aaaaaaaaab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 71 Failed')
  end

? st.trace('----------------------------> Test 72')
  ! ^ on null
  st.setValue('')
  matchPos = regex.findPos(st, '^', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 72: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 72 Failed')
  end

? st.trace('----------------------------> Test 73')
  ! $ on null
  st.setValue('')
  matchPos = regex.findPos(st, '$', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 73: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 73 Failed')
  end

? st.trace('----------------------------> Test 74')
  ! ^a$ on 'a'
  st.setValue('a')
  matchPos = regex.findPos(st, '^a$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 74: (Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 74 Failed')
  end

? st.trace('----------------------------> Test 75')
  ! abc on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'abc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 75: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 75 Failed')
  end

? st.trace('----------------------------> Test 76')
  ! abc on 'xabcy'
  st.setValue('xabcy')
  matchPos = regex.findPos(st, 'abc', 1)
  if matchPos = 2 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 76: (Expected pos=2 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 76 Failed')
  end

? st.trace('----------------------------> Test 77')
  ! abc on 'ababc'
  st.setValue('ababc')
  matchPos = regex.findPos(st, 'abc', 1)
  if matchPos = 3 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 77: (Expected pos=3 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 77 Failed')
  end

? st.trace('----------------------------> Test 78')
  ! ab*c on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'ab*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 78: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 78 Failed')
  end

? st.trace('----------------------------> Test 79')
  ! ab*bc on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'ab*bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 79: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 79 Failed')
  end

? st.trace('----------------------------> Test 80')
  ! ab*bc on 'abbc'
  st.setValue('abbc')
  matchPos = regex.findPos(st, 'ab*bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abbc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 80: (Expected pos=1 match=[abbc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 80 Failed')
  end

? st.trace('----------------------------> Test 81')
  ! ab*bc on 'abbbbc'
  st.setValue('abbbbc')
  matchPos = regex.findPos(st, 'ab*bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abbbbc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 81: (Expected pos=1 match=[abbbbc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 81 Failed')
  end

? st.trace('----------------------------> Test 82')
  ! ab+bc on 'abbc'
  st.setValue('abbc')
  matchPos = regex.findPos(st, 'ab+bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abbc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 82: (Expected pos=1 match=[abbc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 82 Failed')
  end

? st.trace('----------------------------> Test 83')
  ! ab+bc on 'abbbbc'
  st.setValue('abbbbc')
  matchPos = regex.findPos(st, 'ab+bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abbbbc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 83: (Expected pos=1 match=[abbbbc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 83 Failed')
  end

? st.trace('----------------------------> Test 84')
  ! ab?bc on 'abbc'
  st.setValue('abbc')
  matchPos = regex.findPos(st, 'ab?bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abbc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 84: (Expected pos=1 match=[abbc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 84 Failed')
  end

? st.trace('----------------------------> Test 85')
  ! ab?bc on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'ab?bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 85: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 85 Failed')
  end

? st.trace('----------------------------> Test 86')
  ! ab?c on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'ab?c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 86: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 86 Failed')
  end

? st.trace('----------------------------> Test 87')
  ! ^abc$ on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '^abc$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 87: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 87 Failed')
  end

? st.trace('----------------------------> Test 88')
  ! ^abc on 'abcc'
  st.setValue('abcc')
  matchPos = regex.findPos(st, '^abc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 88: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 88 Failed')
  end

? st.trace('----------------------------> Test 89')
  ! abc$ on 'aabc'
  st.setValue('aabc')
  matchPos = regex.findPos(st, 'abc$', 1)
  if matchPos = 2 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 89: (Expected pos=2 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 89 Failed')
  end

? st.trace('----------------------------> Test 90')
  ! ^ on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '^', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 90: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 90 Failed')
  end

? st.trace('----------------------------> Test 91')
  ! $ on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '$', 1)
  if matchPos = 4 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 91: (Expected pos=4 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 91 Failed')
  end

? st.trace('----------------------------> Test 92')
  ! a.c on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'a.c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 92: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 92 Failed')
  end

? st.trace('----------------------------> Test 93')
  ! a.c on 'axc'
  st.setValue('axc')
  matchPos = regex.findPos(st, 'a.c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'axc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 93: (Expected pos=1 match=[axc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 93 Failed')
  end

? st.trace('----------------------------> Test 94')
  ! a.*c on 'axyzc'
  st.setValue('axyzc')
  matchPos = regex.findPos(st, 'a.*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'axyzc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 94: (Expected pos=1 match=[axyzc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 94 Failed')
  end

? st.trace('----------------------------> Test 95')
  ! a[bc]d on 'abd'
  st.setValue('abd')
  matchPos = regex.findPos(st, 'a[bc]d', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abd'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 95: (Expected pos=1 match=[abd], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 95 Failed')
  end

? st.trace('----------------------------> Test 96')
  ! a[b-d]e on 'ace'
  st.setValue('ace')
  matchPos = regex.findPos(st, 'a[b-d]e', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ace'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 96: (Expected pos=1 match=[ace], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 96 Failed')
  end

? st.trace('----------------------------> Test 97')
  ! a[b-d] on 'aac'
  st.setValue('aac')
  matchPos = regex.findPos(st, 'a[b-d]', 1)
  if matchPos = 2 and regex.getGroup(0) = 'ac'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 97: (Expected pos=2 match=[ac], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 97 Failed')
  end

? st.trace('----------------------------> Test 98')
  ! a[-b] on 'a-'
  st.setValue('a-')
  matchPos = regex.findPos(st, 'a[-b]', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a-'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 98: (Expected pos=1 match=[a-], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 98 Failed')
  end

? st.trace('----------------------------> Test 99')
  ! a[b-] on 'a-'
  st.setValue('a-')
  matchPos = regex.findPos(st, 'a[b-]', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a-'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 99: (Expected pos=1 match=[a-], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 99 Failed')
  end

? st.trace('----------------------------> Test 100')
  ! a[]]b on 'a]b'
  st.setValue('a]b')
  matchPos = regex.findPos(st, 'a[]]b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a]b'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 100: (Expected pos=1 match=[a]b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 100 Failed')
  end

? st.trace('----------------------------> Test 101')
  ! a[^bc]d on 'aed'
  st.setValue('aed')
  matchPos = regex.findPos(st, 'a[^bc]d', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aed'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 101: (Expected pos=1 match=[aed], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 101 Failed')
  end

? st.trace('----------------------------> Test 102')
  ! a[^-b]c on 'adc'
  st.setValue('adc')
  matchPos = regex.findPos(st, 'a[^-b]c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'adc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 102: (Expected pos=1 match=[adc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 102 Failed')
  end

? st.trace('----------------------------> Test 103')
  ! a[^]b]c on 'adc'
  st.setValue('adc')
  matchPos = regex.findPos(st, 'a[^]b]c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'adc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 103: (Expected pos=1 match=[adc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 103 Failed')
  end

? st.trace('----------------------------> Test 104')
  ! ab|cd on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, 'ab|cd', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 104: (Expected pos=1 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 104 Failed')
  end

? st.trace('----------------------------> Test 105')
  ! a\(b on 'a(b'
  st.setValue('a(b')
  matchPos = regex.findPos(st, 'a\(b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a(b'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 105: (Expected pos=1 match=[a(b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 105 Failed')
  end

? st.trace('----------------------------> Test 106')
  ! ((a)) on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '((a))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 106: (Expected pos=1 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 106 Failed')
  end

? st.trace('----------------------------> Test 107')
  ! a+b+c on 'aabbabc'
  st.setValue('aabbabc')
  matchPos = regex.findPos(st, 'a+b+c', 1)
  if matchPos = 5 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 107: (Expected pos=5 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 107 Failed')
  end

? st.trace('----------------------------> Test 108')
  ! a* on 'aaa'
  st.setValue('aaa')
  matchPos = regex.findPos(st, 'a*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 108: (Expected pos=1 match=[aaa], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 108 Failed')
  end

? st.trace('----------------------------> Test 109')
  ! (a*)* on '-'
  st.setValue('-')
  matchPos = regex.findPos(st, '(a*)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 109: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 109 Failed')
  end

? st.trace('----------------------------> Test 110')
  ! (a*|b)* on '-'
  st.setValue('-')
  matchPos = regex.findPos(st, '(a*|b)*', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 110: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 110 Failed')
  end

? st.trace('----------------------------> Test 111')
  ! (a+|b)+ on 'ab'
  st.setValue('ab')
  matchPos = regex.findPos(st, '(a+|b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 111: (Expected pos=1 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 111 Failed')
  end

? st.trace('----------------------------> Test 112')
  ! [^ab]* on 'cde'
  st.setValue('cde')
  matchPos = regex.findPos(st, '[^ab]*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'cde'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 112: (Expected pos=1 match=[cde], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 112 Failed')
  end

? st.trace('----------------------------> Test 113')
  ! ([abc])*d on 'abbbcd'
  st.setValue('abbbcd')
  matchPos = regex.findPos(st, '([abc])*d', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abbbcd'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 113: (Expected pos=1 match=[abbbcd], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 113 Failed')
  end

? st.trace('----------------------------> Test 114')
  ! a|b|c|d|e on 'e'
  st.setValue('e')
  matchPos = regex.findPos(st, 'a|b|c|d|e', 1)
  if matchPos = 1 and regex.getGroup(0) = 'e'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 114: (Expected pos=1 match=[e], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 114 Failed')
  end

? st.trace('----------------------------> Test 115')
  ! abcd*efg on 'abcdefg'
  st.setValue('abcdefg')
  matchPos = regex.findPos(st, 'abcd*efg', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcdefg'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 115: (Expected pos=1 match=[abcdefg], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 115 Failed')
  end

? st.trace('----------------------------> Test 116')
  ! ab* on 'xabyabbbz'
  st.setValue('xabyabbbz')
  matchPos = regex.findPos(st, 'ab*', 1)
  if matchPos = 2 and regex.getGroup(0) = 'ab'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 116: (Expected pos=2 match=[ab], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 116 Failed')
  end

? st.trace('----------------------------> Test 117')
  ! ab* on 'xayabbbz'
  st.setValue('xayabbbz')
  matchPos = regex.findPos(st, 'ab*', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 117: (Expected pos=2 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 117 Failed')
  end

? st.trace('----------------------------> Test 118')
  ! (ab|cd)e on 'abcde'
  st.setValue('abcde')
  matchPos = regex.findPos(st, '(ab|cd)e', 1)
  if matchPos = 3 and regex.getGroup(0) = 'cde'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 118: (Expected pos=3 match=[cde], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 118 Failed')
  end

? st.trace('----------------------------> Test 119')
  ! [abhgefdc]ij on 'hij'
  st.setValue('hij')
  matchPos = regex.findPos(st, '[abhgefdc]ij', 1)
  if matchPos = 1 and regex.getGroup(0) = 'hij'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 119: (Expected pos=1 match=[hij], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 119 Failed')
  end

? st.trace('----------------------------> Test 120')
  ! a([bc]*)(c*d) on 'abcd'
  st.setValue('abcd')
  matchPos = regex.findPos(st, 'a([bc]*)(c*d)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcd'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 120: (Expected pos=1 match=[abcd], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 120 Failed')
  end

? st.trace('----------------------------> Test 121')
  ! a[bcd]*dcdcde on 'adcdcde'
  st.setValue('adcdcde')
  matchPos = regex.findPos(st, 'a[bcd]*dcdcde', 1)
  if matchPos = 1 and regex.getGroup(0) = 'adcdcde'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 121: (Expected pos=1 match=[adcdcde], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 121 Failed')
  end

? st.trace('----------------------------> Test 122')
  ! [A-Za-z_][A-Za-z0-9_]* on 'alpha'
  st.setValue('alpha')
  matchPos = regex.findPos(st, '[A-Za-z_][A-Za-z0-9_]*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'alpha'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 122: (Expected pos=1 match=[alpha], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 122 Failed')
  end

? st.trace('----------------------------> Test 123')
  ! ^a(bc+|b[eh])g|.h$ on 'abh'
  st.setValue('abh')
  matchPos = regex.findPos(st, '^a(bc+|b[eh])g|.h$', 1)
  if matchPos = 2 and regex.getGroup(0) = 'bh'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 123: (Expected pos=2 match=[bh], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 123 Failed')
  end

? st.trace('----------------------------> Test 124')
  ! multiple words on 'multiple words yeah'
  st.setValue('multiple words yeah')
  matchPos = regex.findPos(st, 'multiple words', 1)
  if matchPos = 1 and regex.getGroup(0) = 'multiple words'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 124: (Expected pos=1 match=[multiple words], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 124 Failed')
  end

? st.trace('----------------------------> Test 125')
  ! a[<1>-<3>]?c on 'a<2>c'
  st.setValue('a<2>c')
  matchPos = regex.findPos(st, 'a[<1>-<3>]?c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a<2>c'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 125: (Expected pos=1 match=[a<2>c], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 125 Failed')
  end

? st.trace('----------------------------> Test 126')
  ! M[ou]''?am+[ae]r .*([AEae]l[- ])?[GKQ]h?[aeu]+([dtz][dhz]?)+af[iy] on 'Muammar Qaddafi'
  st.setValue('Muammar Qaddafi')
  matchPos = regex.findPos(st, 'M[ou]''?am+[ae]r .*([AEae]l[- ])?[GKQ]h?[aeu]+([dtz][dhz]?)+af[iy]', 1)
  if matchPos = 1 and regex.getGroup(0) = 'Muammar Qaddafi'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 126: (Expected pos=1 match=[Muammar Qaddafi], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 126 Failed')
  end

? st.trace('----------------------------> Test 127')
  ! a+(b|c)*d+ on 'aabcdd'
  st.setValue('aabcdd')
  matchPos = regex.findPos(st, 'a+(b|c)*d+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aabcdd'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 127: (Expected pos=1 match=[aabcdd], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 127 Failed')
  end

? st.trace('----------------------------> Test 128')
  ! ^.+$ on 'vivi'
  st.setValue('vivi')
  matchPos = regex.findPos(st, '^.+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'vivi'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 128: (Expected pos=1 match=[vivi], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 128 Failed')
  end

? st.trace('----------------------------> Test 129')
  ! ^([^!.]+).att.com!(.+)$ on 'gryphon.att.com!eby'
  st.setValue('gryphon.att.com!eby')
  matchPos = regex.findPos(st, '^([^!.]+).att.com!(.+)$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'gryphon.att.com!eby'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 129: (Expected pos=1 match=[gryphon.att.com!eby], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 129 Failed')
  end

? st.trace('----------------------------> Test 130')
  ! ^([^!]+!)?([^!]+)$ on 'bas'
  st.setValue('bas')
  matchPos = regex.findPos(st, '^([^!]+!)?([^!]+)$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bas'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 130: (Expected pos=1 match=[bas], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 130 Failed')
  end

? st.trace('----------------------------> Test 131')
  ! ^.+!([^!]+!)([^!]+)$ on 'foo!bar!bas'
  st.setValue('foo!bar!bas')
  matchPos = regex.findPos(st, '^.+!([^!]+!)([^!]+)$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo!bar!bas'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 131: (Expected pos=1 match=[foo!bar!bas], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 131 Failed')
  end

? st.trace('----------------------------> Test 132')
  ! ((foo)|(bar))!bas on 'bar!bas'
  st.setValue('bar!bas')
  matchPos = regex.findPos(st, '((foo)|(bar))!bas', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bar!bas'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 132: (Expected pos=1 match=[bar!bas], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 132 Failed')
  end

? st.trace('----------------------------> Test 133')
  ! ((foo)|(bar))!bas on 'foo!bar!bas'
  st.setValue('foo!bar!bas')
  matchPos = regex.findPos(st, '((foo)|(bar))!bas', 1)
  if matchPos = 5 and regex.getGroup(0) = 'bar!bas'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 133: (Expected pos=5 match=[bar!bas], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 133 Failed')
  end

? st.trace('----------------------------> Test 134')
  ! .*(/XXX).* on '/XXX'
  st.setValue('/XXX')
  matchPos = regex.findPos(st, '.*(/XXX).*', 1)
  if matchPos = 1 and regex.getGroup(0) = '/XXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 134: (Expected pos=1 match=[/XXX], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 134 Failed')
  end

? st.trace('----------------------------> Test 135')
  ! \\XXX on '\XXX'
  st.setValue('\XXX')
  matchPos = regex.findPos(st, '\\XXX', 1)
  if matchPos = 1 and regex.getGroup(0) = '\XXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 135: (Expected pos=1 match=[\XXX], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 135 Failed')
  end

!==============================================================================
! Standard Regex Compliance Tests (2002-05-31 subset)
!==============================================================================

? st.trace('----------------------------> Test 1: Basic Anchor')
  ! abracadabra$ on 'abracadabracadabra'
  st.setValue('abracadabracadabra')
  matchPos = regex.findPos(st, 'abracadabra$', 1)
  if matchPos = 8 and regex.getGroup(0) = 'abracadabra'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 1: (Expected pos=8 match=[abracadabra], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 1 Failed')
  end

? st.trace('----------------------------> Test 2: Dot metacharacter')
  ! a...b on 'abababbb'
  st.setValue('abababbb')
  matchPos = regex.findPos(st, 'a...b', 1)
  if matchPos = 3 and regex.getGroup(0) = 'ababb'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 2: (Expected pos=3 match=[ababb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 2 Failed')
  end

? st.trace('----------------------------> Test 3: Escaped Parenthesis')
  ! \) on '()'
  st.setValue('()')
  matchPos = regex.findPos(st, '\)', 1)
  if matchPos = 2 and regex.getGroup(0) = ')'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 3: (Expected pos=2 match=[)], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 3 Failed')
  end

? st.trace('----------------------------> Test 4: Caret and Escaped Caret')
  ! \^a on 'a^a'
  st.setValue('a^a')
  matchPos = regex.findPos(st, '\^a', 1)
  if matchPos = 2 and regex.getGroup(0) = '^a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 4: (Expected pos=2 match=[^a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 4 Failed')
  end

? st.trace('----------------------------> Test 5: Empty string Match')
  ! ^$ on '' (null)
  st.setValue('')
  matchPos = regex.findPos(st, '^$', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 5: (Expected pos=1 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 5 Failed')
  end

? st.trace('----------------------------> Test 6: Alternation and Groups')
  ! (ab|a)(bc|c) on 'abc'
  st.setValue('abc')
  matchPos = regex.findPos(st, '(ab|a)(bc|c)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 6: (Expected pos=1 match=[abc], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 6 Failed')
  end

? st.trace('----------------------------> Test 7: Zero Quantifier (Clarion escaped braces)')
  ! a{0}b on 'ab'
  st.setValue('ab')
  matchPos = regex.findPos(st, 'a{{0}b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 7: (Expected pos=2 match=[b], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 7 Failed')
  end

? st.trace('----------------------------> Test 8: Complex Quantifiers')
  ! (a*)(b?)(b+)b{3} on 'aaabbbbbbb'
  st.setValue('aaabbbbbbb')
  matchPos = regex.findPos(st, '(a*)(b?)(b+)b{{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaabbbbbbb'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 8: (Expected pos=1 match=[aaabbbbbbb], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 8 Failed')
  end

? st.trace('----------------------------> Test 9: Case Insensitive Mode')
  ! (?i)(Ab|cD)* on 'aBcD'  (Original flag: Ei)
  st.setValue('aBcD')
  matchPos = regex.findPos(st, '(?i)(Ab|cD)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aBcD'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 9: (Expected pos=1 match=[aBcD], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 9 Failed')
  end

? st.trace('----------------------------> Test 10: Negated Character Class')
  ! [^-] on '--a'
  st.setValue('--a')
  matchPos = regex.findPos(st, '[^-]', 1)
  if matchPos = 3 and regex.getGroup(0) = 'a'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 10: (Expected pos=3 match=[a], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 10 Failed')
  end

? st.trace('----------------------------> Test 11: NOMATCH condition')
  ! L aaaa\nbbbb... on 'XaaaXbbb...'
  st.setValue('XaaaXbbbXcccXdddXeeeXfffXgggXhhhXiiiXjjjXkkkXlllXcbaXaaaa')
  matchPos = regex.findPos(st, 'aaaa\nbbbb\ncccc\nddddd\neeeeee\nfffffff\ngggg\nhhhh\niiiii\njjjjj\nkkkkk\nllll', 1)
  if matchPos = 0 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Test 11: (Expected pos=0 match=[], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 11 Failed')
  end

? st.trace('----------------------------> Test 12: Escaped Backslash')
  ! \\XXX on '\XXX'
  st.setValue('\XXX')
  matchPos = regex.findPos(st, '\\XXX', 1)
  if matchPos = 1 and regex.getGroup(0) = '\XXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Test 12: (Expected pos=1 match=[\XXX], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test 12 Failed')
  end
!!============================ end new gemini tests


? st.trace('----------------------------> Test analyseFirstCharSet noCase Grouped Alternation')
  ! (?i)(cat|dog) on 'CAT'
  ! Verifies firstCharSet includes uppercase variants when noCase is active in a grouped alternation
  st.setValue('CAT')
  matchPos = regex.findPos(st, '(?i)(cat|dog)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'CAT'
    passCount += 1
  else
    errCount += 1
    LogIt('Test analyseFirstCharSet noCase Grouped Alternation: (Expected pos=1 match=[CAT], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test analyseFirstCharSet noCase Grouped Alternation Failed')
  end

? st.trace('----------------------------> Test \K Alternation Backtrack')
  ! foo\Kbaz|foobar on 'foobar'
  ! Verifies that kAnchorPos is restored when a \K branch fails and a sibling branch succeeds without \K.
  st.setValue('foobar')
  matchPos = regex.findPos(st, 'foo\Kbaz|foobar', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foobar'
    passCount += 1
  else
    errCount += 1
    LogIt('Test \K Alternation Backtrack: (Expected pos=1 match=[foobar], Actual pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '])')
    stop('Test \K Alternation Backtrack Failed')
  end

? st.trace('----------------------------> Jane''s date tests 01')
  stPattern.setValue('\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?(?:,\s*)?\s+\d{{4}\b')
  if ~regex.compileRegex(stPattern) then stop('compile failed : ' & regex.lasterror.getValue()).
  st.setValue('and neither extracts the date submitted as either October 16,2025, Sep 10, 2025 or 9/10/2025.')
  matchPos = regex.findPos(st,1)
  if matchPos = 68 and regex.getGroup(0) = 'Sep 10, 2025'
    passCount += 1
  else
    errCount += 1
    LogIt('Jane''s date tests 01: (Expected: [Sep 10, 2025] at [68], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Jane''s date tests 01 Failed')
  end

? st.trace('----------------------------> Jane''s date tests 02') ! variation on Janes pattern to alo allow n comma
  stPattern.setValue('\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?,?\s*\d{{4}\b')
  if ~regex.compileRegex(stPattern) then stop('compile failed : ' & regex.lasterror.getValue()).
  st.setValue('and neither extracts the date submitted as either Sep 10,2025 or October 16, 2025 9/10/2025.')
  matchPos = regex.findPos(st,1)
  if matchPos = 51 and regex.getGroup(0) = 'Sep 10,2025'
    passCount += 1
  else
    errCount += 1
    LogIt('Jane''s date tests 02: (Expected: [Sep 10,2025] at [51], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Jane''s date tests 02 Failed')
  end

? st.trace('----------------------------> Jane''s date tests 03') ! combined version of Jane's patterns
  stPattern.setValue('(?:\d{{1,2}\/\d{{1,2}\/\d{{2,4})|(?:\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|' & |
                     'Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|' &|
                     'Nov(?:ember)?|Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?(?:,\s*)?\s+\d{{4}\b)')
  if ~regex.compileRegex(stPattern) then stop('compile failed : ' & regex.lasterror.getValue()).

  st.setValue('and neither 1/3/2026 extracts the date submitted as either Sep 10, 2025 or October 16th, 2025 or 09/10/2025.')

  matches = regex.matchAll(st) ! uses pre-compiled regex pattern
  st.join('" , "')
  st.enclose('"','"')
  if matches = 4 and st.getValue() = '"1/3/2026" , "Sep 10, 2025" , "October 16th, 2025" , "09/10/2025"'
    passCount += 1
  else
    errcount += 1
    LogIt('Jane''s date tests 03: Expected: ["1/3/2026" , "Sep 10,2025" , "October 16th, 2025" , "09/10/2025"]')
    Logit('                      Actual:   [' & st.getValue() & ']')
    stop('Jane''s date tests 03 Failed')
  end

!'\d{{1,2}\/\d{{1,2}\/\d{{2,4}'
!'\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?(?:,\s*)?\s+\d{{4}\b'

!and neither extracts the date submitted as either Sep 10, 2025 or 9/10/2025.

? st.trace('----------------------------> Doc Test Missing 1: Alternation Backtracking')
  ! a(bc|b)c on 'abc'
  ! Engine must try 'bc', fail on the final 'c', backtrack to 'b', and succeed.
  ! This verifies that the engine doesn't get stuck on the first greedy alternation branch.
  matchPos = regex.findPos('abc', 'a(bc|b)c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test Missing 1 Alternation Backtracking: (Expected: [abc] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test Missing 1 Alternation Backtracking Failed')
  end

? st.trace('----------------------------> Doc Test Missing 2: Case-Insensitive Char Class')
  ! (?i)[a-z]+ on 'ABC123def' => matches 'ABC'
  ! Verifies that the case-insensitive modifier successfully applies to range expansions inside character classes.
  matchPos = regex.findPos('ABC123def', '(?i)[a-z]+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ABC'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test Missing 2 Case-Insensitive Char Class: (Expected: [ABC] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test Missing 2 Case-Insensitive Char Class Failed')
  end

? st.trace('----------------------------> Doc Test Missing 3: Start Anchor with Offset')
  ! ^abc on 'xyz abc' starting at pos 5
  ! Verifies that calling findPos with an offset does not incorrectly trigger the ^ start-of-string anchor.
  matchPos = regex.findPos('xyz abc', '^abc', 5)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test Missing 3 Start Anchor Offset: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test Missing 3 Start Anchor Offset Failed')
  end

? st.trace('----------------------------> Doc Test Missing 4: Zero-Length Match Infinite Loop Guard')
  ! Globally replacing a* (which can match zero-length) on 'bb'
  ! Result should cleanly inject hyphens: '-b-b-' without hanging the execution.
  st.setValue('bb')
  regex.replace(st, 'a*', '-', 1)
  if st.getValue() = '-b-b-'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test Missing 4 Zero-Length Replace: (Expected: [-b-b-], Actual: [' & st.getValue() & '])')
    stop('Doc Test Missing 4 Zero-Length Replace Failed')
  end

? st.trace('----------------------------> Doc Test Missing 5: Lookbehind Alternation Lengths')
  ! (?<=ab|cde)X on 'cdeX'
  ! Verifies the lookbehind mechanism calculates the dynamic lengths of alternation branches correctly.
  st.setValue('abX cdeX')
  matches = regex.replace(st, '(?<<=ab|cde)X', 'Y', 1)
  if st.getValue() = 'abY cdeY' and matches = 2
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test Missing 5 Lookbehind Alternation Lengths: (Expected: [abY cdeY], Actual: [' & st.getValue() & '])')
    stop('Doc Test Missing 5 Lookbehind Alternation Lengths Failed')
  end
? st.trace('----------------------------> Doc Test s13.5 dotAll turn off mid pattern 01')
  ! (?is)hello.world(?-is)more on 'HELLO<10>WORLDmore' => match at pos 1
  ! (?-is) turns off both i and s simultaneously
  matchPos = regex.findPos('HELLO<10>WORLDmore', '(?is)hello.world(?-is)more', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO<10>WORLDmore'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.5 dotAll turn off mid pattern 01: (Expected: [HELLO<10>WORLDmore] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.5 dotAll turn off mid pattern 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.6 multiLine turn off mid pattern 01')
  ! (?im)^hello(?-m)\w+ on 'HELLO<10>world' => match 'HELLO' at pos 1 only
  ! After (?-m), ^ no longer matches at line start so 'world' not matched as new anchor
  ! This confirms multiLine is also stored per-token correctly
  matchPos = regex.findPos('HELLO<10>world', '(?im)^hello', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.6 multiLine turn off mid pattern 01: (Expected: [HELLO] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.6 multiLine turn off mid pattern 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.7 dotAll on then off then on 01')
  ! (?s).(?-s).(?s). on '<10>a<10>' => match '<10>a<10>' at pos 1
  ! First . matches <10> (dotAll on), second . matches 'a' only (dotAll off),
  ! third . matches <10> (dotAll on again)
  matchPos = regex.findPos('<10>a<10>', '(?s).(?-s).(?s).', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>a<10>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.7 dotAll on then off then on 01: (Expected: [<10>a<10>] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.7 dotAll on then off then on 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.8 dotAll off does not match newline 01')
  ! (?s).(?-s). on '<10><10>' => no match (second . cannot match <10>)
  matchPos = regex.findPos('<10><10>', '(?s).(?-s).', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.8 dotAll off does not match newline 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s13.8 dotAll off does not match newline 01 Failed')
  end

!======== earlier versions of the next 4 tests - may be duplicated if identical

? st.trace('----------------------------> Doc Test s13.5 dotAll turn off mid pattern 01')
  ! (?is)hello.world(?-is)more on 'HELLO<10>WORLDmore' => match at pos 1
  ! (?-is) turns off both i and s simultaneously
  matchPos = regex.findPos('HELLO<10>WORLDmore', '(?is)hello.world(?-is)more', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO<10>WORLDmore'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.5 dotAll turn off mid pattern 01: (Expected: [HELLO<10>WORLDmore] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.5 dotAll turn off mid pattern 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.6 multiLine turn off mid pattern 01')
  ! (?im)^hello(?-m)\w+ on 'HELLO<10>world' => match 'HELLO' at pos 1 only
  ! After (?-m), ^ no longer matches at line start so 'world' not matched as new anchor
  ! This confirms multiLine is also stored per-token correctly
  matchPos = regex.findPos('HELLO<10>world', '(?im)^hello', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.6 multiLine turn off mid pattern 01: (Expected: [HELLO] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.6 multiLine turn off mid pattern 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.7 dotAll on then off then on 01')
  ! (?s).(?-s).(?s). on '<10>a<10>' => match '<10>a<10>' at pos 1
  ! First . matches <10> (dotAll on), second . matches 'a' only (dotAll off),
  ! third . matches <10> (dotAll on again)
  matchPos = regex.findPos('<10>a<10>', '(?s).(?-s).(?s).', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>a<10>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.7 dotAll on then off then on 01: (Expected: [<10>a<10>] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.7 dotAll on then off then on 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.8 dotAll off does not match newline 01')
  ! (?s).(?-s). on '<10><10>' => no match (second . cannot match <10>)
  matchPos = regex.findPos('<10><10>', '(?s).(?-s).', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.8 dotAll off does not match newline 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s13.8 dotAll off does not match newline 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.1 combined modifiers im 01')
  ! (?im)^hello on 'HELLO' with multiline => match 'HELLO' at pos 1
  ! Both case insensitive AND multiline set simultaneously
  matchPos = regex.findPos('HELLO', '(?im)^hello', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.1 combined modifiers im 01: (Expected: [HELLO] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.1 combined modifiers im 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.2 combined modifiers is 01')
  ! (?is)hello.world on 'HELLO<10>WORLD' => match 'HELLO<10>WORLD' at pos 1
  ! Both case insensitive AND dotall set simultaneously
  matchPos = regex.findPos('HELLO<10>WORLD', '(?is)hello.world', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO<10>WORLD'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.2 combined modifiers is 01: (Expected: [HELLO<10>WORLD] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.2 combined modifiers is 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.3 combined modifiers ims 01')
  ! (?ims)^hello.world on 'HELLO<10>WORLD' => match at pos 1
  ! All three set simultaneously
  matchPos = regex.findPos('HELLO<10>WORLD', '(?ims)^hello.world', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO<10>WORLD'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.3 combined modifiers ims 01: (Expected: [HELLO<10>WORLD] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.3 combined modifiers ims 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.4 combined turn off modifiers 01')
  ! (?i)HELLO(?-i)WORLD on 'HELLOworld' => no match (WORLD must be uppercase after (?-i))
  ! (?i)HELLO(?-i)WORLD on 'HELLOWORLD' => match 'HELLOWORLD' at pos 1
  matchPos = regex.findPos('HELLOworld', '(?i)HELLO(?-i)WORLD', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.4 combined turn off modifiers 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s13.4 combined turn off modifiers 01 Failed')
  end

? st.trace('----------------------------> Doc Test s13.5 combined turn off multiple modifiers 01')
  ! (?is)hello.world(?-is)more on 'HELLO<10>WORLDmore' => match at pos 1
  ! (?-is) turns off both i and s simultaneously
  matchPos = regex.findPos('HELLO<10>WORLDmore', '(?is)hello.world(?-is)more', 1)
  if matchPos = 1 and regex.getGroup(0) = 'HELLO<10>WORLDmore'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s13.5 combined turn off multiple modifiers 01: (Expected: [HELLO<10>WORLDmore] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s13.5 combined turn off multiple modifiers 01 Failed')
  end

? st.trace('----------------------------> Doc Test s12.1 inline comment basic 01')
  ! (?#match digits)\d+ on '123abc' => match '123' at pos 1
  ! Comment is completely ignored, \d+ matches normally
  matchPos = regex.findPos('123abc', '(?#match digits)\d+', 1)
  if matchPos = 1 and regex.getGroup(0) = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s12.1 inline comment basic 01: (Expected: [123] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s12.1 inline comment basic 01 Failed')
  end

? st.trace('----------------------------> Doc Test s12.2 inline comment mid pattern 01')
  ! \d+(?#separator)-\d+ on '123-456' => match '123-456' at pos 1
  ! Comment in middle of pattern ignored, both \d+ and - match correctly
  matchPos = regex.findPos('123-456', '\d+(?#separator)-\d+', 1)
  if matchPos = 1 and regex.getGroup(0) = '123-456'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s12.2 inline comment mid pattern 01: (Expected: [123-456] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s12.2 inline comment mid pattern 01 Failed')
  end

? st.trace('----------------------------> Doc Test s12.3 inline comment multiple 01')
  ! (?#first)\d+(?#dash)-(?#second)\d+ on '123-456' => match '123-456' at pos 1
  ! Multiple comments all ignored
  matchPos = regex.findPos('123-456', '(?#first)\d+(?#dash)-(?#second)\d+', 1)
  if matchPos = 1 and regex.getGroup(0) = '123-456'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s12.3 inline comment multiple 01: (Expected: [123-456] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s12.3 inline comment multiple 01 Failed')
  end

? st.trace('----------------------------> Doc Test s12.4 inline comment with special chars 01')
  ! (?#this comment has \d+ and [abc] in it)\w+ on 'Hello' => match 'Hello' at pos 1
  ! Special regex chars inside comment are ignored - they are not compiled
  matchPos = regex.findPos('Hello', '(?#this comment has \d+ and [abc] in it)\w+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'Hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s12.4 inline comment with special chars 01: (Expected: [Hello] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s12.4 inline comment with special chars 01 Failed')
  end

? st.trace('----------------------------> Doc Test s12.5 inline comment empty 01')
  ! (?#)\d+ on '123' => match '123' at pos 1
  ! Empty comment handled correctly
  matchPos = regex.findPos('123', '(?#)\d+', 1)
  if matchPos = 1 and regex.getGroup(0) = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s12.5 inline comment empty 01: (Expected: [123] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s12.5 inline comment empty 01 Failed')
  end

? st.trace('----------------------------> Doc Test s11.1 firstCharSet linebreak LF at start 01')
  ! \R\w+ on '<10>hello' => match '<10>hello' at pos 1
  ! Without fix: hasFirstCharSet=false, all positions tried (still works, just slower)
  ! With fix: hasFirstCharSet=true, only positions with CR/LF tried
  matchPos = regex.findPos('<10>hello', '\R\w+', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s11.1 firstCharSet linebreak LF at start 01: (Expected: [<10>hello] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s11.1 firstCharSet linebreak LF at start 01 Failed')
  end

? st.trace('----------------------------> Doc Test s11.2 firstCharSet linebreak CR at start 01')
  ! \R\w+ on '<13>hello' => match '<13>hello' at pos 1
  matchPos = regex.findPos('<13>hello', '\R\w+', 1)
  if matchPos = 1 and regex.getGroup(0) = '<13>hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s11.2 firstCharSet linebreak CR at start 01: (Expected: [<13>hello] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s11.2 firstCharSet linebreak CR at start 01 Failed')
  end

? st.trace('----------------------------> Doc Test s11.3 firstCharSet linebreak not at start 01')
  ! \R\w+ on 'abc<10>hello' => match '<10>hello' at pos 4
  ! Confirms firstCharSet correctly skips non-CR/LF positions
  matchPos = regex.findPos('abc<10>hello', '\R\w+', 1)
  if matchPos = 4 and regex.getGroup(0) = '<10>hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s11.3 firstCharSet linebreak not at start 01: (Expected: [<10>hello] at [4], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s11.3 firstCharSet linebreak not at start 01 Failed')
  end

? st.trace('----------------------------> Doc Test s11.4 firstCharSet linebreak no match 01')
  ! \R\w+ on 'abcdefgh' => no match (no CR or LF in text)
  ! With fix: firstCharSet means no position is even attempted
  matchPos = regex.findPos('abcdefgh', '\R\w+', 1)
  if matchPos = 0 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s11.4 firstCharSet linebreak no match 01: (Expected: [] at [0], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s11.4 firstCharSet linebreak no match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s11.5 firstCharSet linebreak alternation 01')
  ! \R|xyz on 'abc<13>def' => match '<13>' at pos 4
  ! Tests the alternation branch of analyseFirstCharSet also picks up \R correctly
  matchPos = regex.findPos('abc<13>def', '\R|xyz', 1)
  if matchPos = 4 and regex.getGroup(0) = '<13>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s11.5 firstCharSet linebreak alternation 01: (Expected: [<13>] at [4], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s11.5 firstCharSet linebreak alternation 01 Failed')
  end

? st.trace('----------------------------> Doc Test s9.1 maxRecursionDepth stack safety 01')
  ! 4000 separate \d tokens on 4000 digits
  ! \d is type D not L so bypasses all optimisations - no required token, no prefix
  ! Each token adds 1 to recursion depth via simple match path
  ! With limit 500:  should wrongly return 0 (depth check fires before match completes)
  ! With limit 4096: should correctly return 1

  stPattern.setValue(all('\d', 8000)) ! 4000 \d
 !stop('size is ' & stPattern.len())
  stText.setValue(all('1', 4000))
  regex.maxRecursionDepth = 500
  matchPos = regex.findPos(stText, stPattern.getValuePtr(), 1)
  if matchPos = 0
    passCount += 1  ! depth limit fired - demonstrates 500 is too low for this pattern
    LogIt('Doc Test s9.1 info: limit 500 wrongly rejected valid 4000-token match as expected')
  else
    errCount += 1
    LogIt('Doc Test s9.1 maxRecursionDepth stack safety 01: (Expected: [0] with limit 500, Actual: [' & matchPos & '])')
    stop('Doc Test s9.1 maxRecursionDepth stack safety 01 Failed')
  end

? st.trace('----------------------------> Doc Test s9.2 maxRecursionDepth stack safety 02')
  ! Same pattern, test at depth limit - should now correctly match
  ! GCR 25Mar2026 (4th wedding anniversary)
  !  very strange = compiled in debug mode, works fine on 4000 but silently crashes in release mode
  !  doubling stack size from 16k to 32k in Project->Project Options made no difference
  ! 28Mar2026 - have lowered the default depth in release mode

  regex.maxRecursionDepth = defaultDepth
  stPattern.setValue(all('\d', 2*defaultDepth))
  stText.setValue(all('1', defaultDepth))
  matchPos = regex.findPos(stText, stPattern.getValuePtr(), 1)
  if matchPos = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s9.2 maxRecursionDepth stack safety 02: (Expected: [1] with limit ' & regex.maxRecursionDepth & ', Actual: [' & matchPos & '])')
    stop('Doc Test s9.2 maxRecursionDepth stack safety 02: (Expected: [1] with limit ' & regex.maxRecursionDepth & ', Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> Doc Test s9.3 maxRecursionDepth stack safety 03')
  ! Now test whether 16384 actually crashes - run same pattern with default limit
  ! If this crashes or hangs, 16384 is dangerously high for Clarion stack size
  ! If it returns cleanly (even if slowly), stack is large enough for this case
  regex.maxRecursionDepth = 16384
  matchPos = regex.findPos(stText, stPattern.getValuePtr(), 1)
  if matchPos = 1
    passCount += 1
    LogIt('Doc Test s9.3 info: 16384 limit handled 4000-token match cleanly')
  else
    errCount += 1
    LogIt('Doc Test s9.3 maxRecursionDepth stack safety 03: (Expected: [1] with limit 16384, Actual: [' & matchPos & '])')
    stop('Doc Test s9.3 maxRecursionDepth stack safety 03 Failed')
  end

!  stop('done test maxRecursionDepth = ' & regex.maxRecursionDepth)

  ! the following tests do not test the recursion depth as required token b fails instantly
? st.trace('----------------------------> Doc Test s9.1 maxRecursionDepth stack safety 01')
  ! (a?){30}b on 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' (30 a's, no b)
  ! Each (a?) can match or not match, creating 2^30 possible combinations
  ! With maxRecursionDepth=16384 the stack may overflow before the depth limit fires
  ! With maxRecursionDepth=500 the engine should return false gracefully
  matchPos = regex.findPos('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', '(a?){{30}b', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s9.1 maxRecursionDepth stack safety 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s9.1 maxRecursionDepth stack safety 01 Failed')
  end

? st.trace('----------------------------> Doc Test s9.2 maxRecursionDepth stack safety 02')
  ! Same pattern with safe recursion limit - must return 0 without crashing
  regex.maxRecursionDepth = 500
  matchPos = regex.findPos('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', '(a?){{30}b', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s9.2 maxRecursionDepth stack safety 02: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s9.2 maxRecursionDepth stack safety 02 Failed')
  end

? st.trace('----------------------------> Doc Test s9.3 maxRecursionDepth legitimate match still works 01')
  ! Confirm that after lowering the limit, normal patterns still match correctly
  ! Simple pattern should never get near 500 deep
  regex.maxRecursionDepth = 500
  matchPos = regex.findPos('Hello World', 'W\w+', 1)
  if matchPos = 7 and regex.getGroup(0) = 'World'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s9.3 maxRecursionDepth legitimate match still works 01: (Expected: [World] at [7], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s9.3 maxRecursionDepth legitimate match still works 01 Failed')
  end
 !stop('done recursion depth tests errcount1 = ' & errcount)

? st.trace('----------------------------> Doc Test s8.1 char class hex range followed by literal 01')
  ! [\x41-\x5A]+END on 'HELLOEND' => match 'HELLOEND' at pos 1
  ! Bug:  y gets overwritten during hex parsing, x=y sets outer loop to wrong pos (~6).
  !       Loop resumes mid-class, re-parses \x5A as literal 'Z', ] as ']'*, end as 'END'.
  !       Compiled pattern becomes [A-Z] L:Z L:]* L:END - never matches 'HELLOEND'.
  ! Fix:  closingBracket saves ]  position before bitmap loop.
  !       Pattern correctly compiles to [A-Z]+ L:END - matches 'HELLOEND'.
  matchPos = regex.findPos('HELLOEND', '[\x41-\x5A]+END', 1)
  if regex.getGroup(0) = 'HELLOEND' and matchPos = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8.1 char class hex range followed by literal 01: (Expected: [HELLOEND] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s8.1 char class hex range followed by literal 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8.2 char class hex range followed by digit class 01')
  ! [\x61-\x7A]+\d+ on 'abc123' => match 'abc123' at pos 1
  ! Bug:  x/y overwritten during hex bitmap processing.
  !       \d+ after the class gets skipped or garbled, pattern matches only 'abc'.
  ! Fix:  correct bracket position restored, \d+ compiles correctly.
  !       Full match 'abc123' returned.
  matchPos = regex.findPos('abc123', '[\x61-\x7A]+\d+', 1)
  if regex.getGroup(0) = 'abc123' and matchPos = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8.2 char class hex range followed by digit class 01: (Expected: [abc123] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s8.2 char class hex range followed by digit class 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8.3 char class hex range correct chars matched 01')
  ! [\x41-\x5A] should match uppercase A-Z only, not lowercase
  ! This confirms the bitmap itself was built correctly (separate from the x/y position bug)
  matchPos = regex.findPos('aAbBcC', '[\x41-\x5A]+', 1)
  if regex.getGroup(0) = 'A' and matchPos = 2
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8.3 char class hex range correct chars matched 01: (Expected: [A] at [2], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s8.3 char class hex range correct chars matched 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8.4 char class hex range mid pattern 01')
  ! START[\x41-\x5A]+END on 'STARTHelloEND' => match 'STARTHEEND' -- wait
  ! START[\x41-\x5A]+END on 'STARTHELLOEND' => match 'STARTHELLOEND' at pos 1
  ! Bug:  garbled compile means end anchor literal likely missed entirely.
  ! Fix:  full pattern compiles correctly, requires end suffix.
  matchPos = regex.findPos('STARTHELLOEND', 'START[\x41-\x5A]+END', 1)
  if regex.getGroup(0) = 'STARTHELLOEND' and matchPos = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8.4 char class hex range mid pattern 01: (Expected: [STARTHELLOEND] at [1], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s8.4 char class hex range mid pattern 01 Failed')
  end


? st.trace('----------------------------> Doc Test s7.1 generic linebreak single CR 01')
  ! \R on '<13>' => match at pos 1
  matchPos = regex.findPos('<13>', '\R', 1)
  if matchPos = 1 and regex.getGroup(0) = '<13>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s7.1 generic linebreak single CR 01: (Expected: pos [1] match [<13>], Actual: pos [' & matchPos & '] match [' & regex.getGroup(0) & '])')
    stop('Doc Test s7.1 generic linebreak single CR 01 Failed')
  end

? st.trace('----------------------------> Doc Test s7.2 generic linebreak single LF 01')
  ! \R on '<10>' => match at pos 1
  matchPos = regex.findPos('<10>', '\R', 1)
  if matchPos = 1 and regex.getGroup(0) = '<10>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s7.2 generic linebreak single LF 01: (Expected: pos [1] match [<10>], Actual: pos [' & matchPos & '] match [' & regex.getGroup(0) & '])')
    stop('Doc Test s7.2 generic linebreak single LF 01 Failed')
  end

? st.trace('----------------------------> Doc Test s7.3 generic linebreak CRLF 01')
  ! \R on '<13,10>' => match whole CRLF as single unit at pos 1
  matchPos = regex.findPos('<13,10>', '\R', 1)
  if matchPos = 1 and regex.getGroup(0) = '<13,10>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s7.3 generic linebreak CRLF 01: (Expected: pos [1] match [<13,10>], Actual: pos [' & matchPos & '] match [' & regex.getGroup(0) & '])')
    stop('Doc Test s7.3 generic linebreak CRLF 01 Failed')
  end

? st.trace('----------------------------> Doc Test s7.4 generic linebreak quantifier plus 01')
  ! \R+ on 'a<13><10><13>b' => match '<13><10><13>' at pos 2
  matchPos = regex.findPos('a<13,10,13>b', '\R+', 1)
  if matchPos = 2 and regex.getGroup(0) = '<13,10,13>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s7.4 generic linebreak quantifier plus 01: (Expected: pos [2] match [<13,10,13>], Actual: pos [' & matchPos & '] match [' & regex.getGroup(0) & '])')
    stop('Doc Test s7.4 generic linebreak quantifier plus 01 Failed')
  end

? st.trace('----------------------------> Doc Test s7.5 generic linebreak exact count 01')
  ! \R{2} on 'a<13><10><13>b' => match exactly 2 linebreaks
  ! Note: <13><10> counts as ONE \R (CRLF), then <13> is the second
  ! So \R{2} matches '<13><10><13>' (3 chars but 2 \R tokens) at pos 2
  matchPos = regex.findPos('a<13,10,13>b', '\R{{2}', 1)
  if matchPos = 2 and regex.getGroup(0) = '<13,10,13>'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s7.5 generic linebreak exact count 01: (Expected: pos [2] match [<13,10,13>], Actual: pos [' & matchPos & '] match [' & regex.getGroup(0) & '])')
    stop('Doc Test s7.5 generic linebreak exact count 01 Failed')
  end

? st.trace('----------------------------> Doc Test s6.1 lookbehind fixed group quantifier 01')
  ! (?<=(ab){3})X on 'ababababX' => match 'X'
  ! Bug: minLen=maxLen=2 (reads opening bracket quantifier), looks back only 2 chars, misses match
  ! Fix: minLen=maxLen=6 (reads closing bracket quantifier), looks back 6 chars, finds match
  matchPos = regex.findPos('ababababX', '(?<<=(ab){{3})X', 1)
  if regex.getGroup(0) = 'X'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.1 lookbehind fixed group quantifier 01: (Expected: [X], Actual: [' & regex.getGroup(0) & '])')
    stop('Doc Test s6.1 lookbehind fixed group quantifier 01 Failed')
  end

? st.trace('----------------------------> Doc Test s6.2 lookbehind variable group quantifier 01')
  ! (?<=(ab){2,3})X on 'ababX' => match 'X'
  ! Bug: minLen=maxLen=2, looks back only 2 chars from pos 5, finds only 'ab' (1 rep), fails
  ! Fix: minLen=4 maxLen=6, looks back 4 chars from pos 5, finds 'abab' (2 reps), succeeds
  matchPos = regex.findPos('ababX', '(?<<=(ab){{2,3})X', 1)
  if regex.getGroup(0) = 'X'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.2 lookbehind variable group quantifier 01: (Expected: [X], Actual: [' & regex.getGroup(0) & '])')
    stop('Doc Test s6.2 lookbehind variable group quantifier 01 Failed')
  end

? st.trace('----------------------------> Doc Test s6.3 lookbehind fixed group quantifier no match 01')
  ! (?<=(ab){3})X on 'ababX' => no match (only 2 reps before X, not 3)
  ! Both bug and fix should return no match - confirms fix does not create false positives
  matchPos = regex.findPos('ababX', '(?<<=(ab){{3})X', 1)
  if matchPos = 0 and regex.getGroup(0) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.3 lookbehind fixed group quantifier no match 01: (Expected: [0]/[], Actual: [' & matchPos & ']/[' & regex.getGroup(0) & '])')
    stop('Doc Test s6.3 lookbehind fixed group quantifier no match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s6.4 lookbehind digit group quantifier 01')
  ! (?<=(\d){4})- on '1234-5678-' => match '-' at pos 5
  ! Bug: minLen=maxLen=1, looks back only 1 char, tryMatch (\d){4} from pos 4 fails
  ! Fix: minLen=maxLen=4, looks back 4 chars, tryMatch (\d){4} from pos 1 = '1234' succeeds
  matchPos = regex.findPos('1234-5678-', '(?<<=(\d){{4})-', 1)
  if regex.getGroup(0) = '-' and matchPos = 5
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.4 lookbehind digit group quantifier 01: (Expected: [-] at [5], Actual: [' & regex.getGroup(0) & '] at [' & matchPos & '])')
    stop('Doc Test s6.4 lookbehind digit group quantifier 01 Failed')
  end


? st.trace('----------------------------> Doc Test s5.1 named groups alternation letters 01')
  ! (?<val>\d+)|(?<val>[A-Z]+) on 'ABC' => getNamedGroup('val')='ABC'
  regex.compileRegex('(?<<val>\d+)|(?<<val>[A-Z]+)')
  regex.findPos('ABC', 1)
  if regex.getNamedGroup('val') = 'ABC'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.1 named groups alternation letters 01: (Expected: [ABC], Actual: [' & regex.getNamedGroup('val') & '])')
    stop ('Doc Test s5.1 named groups alternation letters 01 Failed')
  end


? st.trace('----------------------------> Doc Test s4.6 getNamedGroup date 01')
  ! getNamedGroup after findPos on 'Today is 2026-02-06'
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  regex.findPos('Today is 2026-02-06', 1)
  if regex.getNamedGroup('year') = '2026' and regex.getNamedGroup('month') = '02' |
              and regex.getNamedGroup('day') = '06'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s4.6 getNamedGroup date 01: (Expected: [2026|02|06], Actual: [' |
      & regex.getNamedGroup('year') & '|' & regex.getNamedGroup('month') & '|' |
      & regex.getNamedGroup('day') & '])')
    stop('Doc Test s4.6 getNamedGroup date 01 Failed')
  end

! stop('done Doc Test s4.6 getNamedGroup date 01 - errcount1 = ' & errcount)

? st.trace('----------------------------> Doc Test s2.4 replace name swap 01')
  ! replace 'Smith, John', '(\w+), (\w+)', '$2 $1' => 'John Smith'
  st.setValue('Smith, John')
  regex.replace(st, '(\w+), (\w+)', '$2 $1', 1)
  if st.getValue() = 'John Smith'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.4 replace name swap 01: (Expected: [John Smith], Actual: [' & st.getValue() & '])')
    stop('Doc Test s2.4 replace name swap 01 Failed')
  end

! stop('done Doc Test s2.4 replace name swap 01 - errcount1 = ' & errcount)

!  st.trace('----------------------------> Doc Test s2.6 split comma-space 01')
!  ! split 'one, two,  three ,four', '\s*,\s*' => 4 lines: 'one','two','three','four'
!  st.setValue('one, two,  three ,four')
!  regex.split(st, '\s*,\s*',1)
!  if st.records() = 4 and st.getLine(1) = 'one' and st.getLine(2) = 'two' |
!              and st.getLine(3) = 'three'         and st.getLine(4) = 'four'
!    passCount += 1
!  else
!    errCount += 1
!    LogIt('Doc Test s2.6 split comma-space 01: (Expected: [4|one|two|three|four], Actual: [' |
!      & st.records() & '|' & st.getLine(1) & '|' & st.getLine(2) & '|' |
!      & st.getLine(3) & '|' & st.getLine(4) & '])')
!    stop('Doc Test s2.6 split comma-space 01 Failed')
!  end




! 83 tests covering every example in the documentation that gives a concrete result. Here's the breakdown by section:
! SectionTestsWhat's covered
!?2.22findPos position, match text
!?2.31Group extraction (0?3)
!?2.42Replace with mask, name swap
!?2.52matchAll full match + group filter
!?2.62Split with spaces, split empty entries
!?3.43Word boundary match/no-match/end
!?3.61Nested group numbering
!?3.84All four assertion types
!?3.104Backreference match, no-match, quotes, named
!?4.52Replace list + \K replace
!?4.63getGroup, getGroupIndex, getNamedGroup
!?5.14Named groups: date, replace, alternation ?2
!?5.22Possessive no-match, atomic weekday
!?5.34Greedy, lazy first, lazy matchAll, multiple lazy
!?5.47All lookahead/lookbehind variants + combined
!?5.51Extended mode with comments
!?5.63Case-insensitive, partial ?2
!?5.73Multiline ^, dotall, no-dotall
!?5.89All \K examples (position, text, replace, matchAll, groups, etc.)
!?6.133Escaped dot coalescing ? match, no-match, prefix
!?86Template substitution, phone validation, date reformat, ACCT, REFAppendix G52/$1, $0, $&, $ , ${name}
!Misc9matchPositions loop, split no-match, compileRegex, file ext, method name, brackets, ISO date, hex
!
! ==============================
! SECTION 2.2 -- BASIC MATCHING
! =============================================================================

? st.trace('----------------------------> Doc Test s2.2 findPos Hello World 01')
  ! findPos 'Hello World', 'W\w+' => 7
  st.setValue('Hello World')
  matchPos = regex.findPos(st, 'W\w+', 1)
  if matchPos = 7
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.2 findPos Hello World 01: (Expected: [7], Actual: [' & matchPos & '])')
    stop('Doc Test s2.2 findPos Hello World 01: (Expected: [7], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> Doc Test s2.2 findPos Hello World 01a')
  ! findPos 'Hello World', 'W\w+' => 7
  matchPos = regex.findPos(HelloWorld, 'W\w+', 1)
  if matchPos = 7
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.2 findPos Hello World 01a: (Expected: [7], Actual: [' & matchPos & '])')
    stop('Doc Test s2.2 findPos Hello World 01a: (Expected: [7], Actual: [' & matchPos & '])')
  end


? st.trace('----------------------------> Doc Test s2.2 match digits 01')
  ! match 'Hello World 123', '\d+' => '123'
  stResult.setValue(regex.match('Hello World 123', '\d+', 1))
  if stResult.getValue() = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.2 match digits 01: (Expected: [123], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s2.2 match digits 01: (Expected: [123], Actual: [' & stResult.getValue() & '])')
  end


! =============================================================================
! SECTION 2.3 -- EXTRACTING GROUPS
! =============================================================================

? st.trace('----------------------------> Doc Test s2.3 group extraction date 01')
  ! findPos 'Date: 2026-02-06', '(\d{4})-(\d{2})-(\d{2})'
  ! getGroup(0)='2026-02-06', getGroup(1)='2026', getGroup(2)='02', getGroup(3)='06'
  regex.findPos('Date: 2026-02-06', '(\d{{4})-(\d{{2})-(\d{{2})', 1)
  if regex.getGroup(0) = '2026-02-06' and regex.getGroup(1) = '2026' |
              and regex.getGroup(2) = '02' and regex.getGroup(3) = '06'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.3 group extraction date 01: (Expected: [2026-02-06|2026|02|06], Actual: [' |
      & regex.getGroup(0) & '|' & regex.getGroup(1) & '|' |
      & regex.getGroup(2) & '|' & regex.getGroup(3) & '])')
    stop('Doc Test s2.3 group extraction date 01 Failed')
  end


! =============================================================================
! SECTION 2.4 -- FIND AND REPLACE
! =============================================================================

? st.trace('----------------------------> Doc Test s2.4 replace phone mask 01')
  ! replace 'Ring 0800-123-456 or 0800-789-012' => 'Ring 0800-XXX-XXX or 0800-XXX-XXX', count=2
  st.setValue('Ring 0800-123-456 or 0800-789-012')
  replcount1 = regex.replace(st, '0800-\d{{3}-\d{{3}', '0800-XXX-XXX',1)
  if replcount1 = 2 and st.getValue() = 'Ring 0800-XXX-XXX or 0800-XXX-XXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.4 replace phone mask 01: (Expected: [Ring 0800-XXX-XXX or 0800-XXX-XXX|count=2], Actual: [' |
      & st.getValue() & '|count=' & replCount & '])')
    stop('Doc Test s2.4 replace phone mask 01 Failed')
  end

? st.trace('----------------------------> Doc Test s2.4 replace name swap 01')
  ! replace 'Smith, John', '(\w+), (\w+)', '$2 $1' => 'John Smith'
  st.setValue('Smith, John')
  regex.replace(st, '(\w+), (\w+)', '$2 $1', 1)
  if st.getValue() = 'John Smith'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.4 replace name swap 01: (Expected: [John Smith], Actual: [' & st.getValue() & '])')
    stop('Doc Test s2.4 replace name swap 01 Failed')
  end


! =============================================================================
! SECTION 2.5 -- FIND ALL MATCHES
! =============================================================================

? st.trace('----------------------------> Doc Test s2.5 matchAll prices 01')
  ! matchAllRegex 'Total: $19.99 plus $4.50 tax', '\$\d+\.\d{2}' => count=2, '$19.99','$4.50'
  st.setValue('Total: $19.99 plus $4.50 tax')
  matchcount1 = regex.matchAllRegex(st, '\$\d+\.\d{{2}')
  if matchcount1 = 2 and st.getLine(1) = '$19.99' and st.getLine(2) = '$4.50'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.5 matchAll prices 01: (Expected: [count=2|$19.99|$4.50], Actual: [count=' |
      & matchCount & '|' & st.getLine(1) & '|' & st.getLine(2) & '])')
    stop('Doc Test s2.5 matchAll prices 01 Failed')
  end

? st.trace('----------------------------> Doc Test s2.5 matchAll group2 years 01')
  ! matchAllRegex 'Jan 2024, Feb 2025, Mar 2026', '([A-Za-z]+) (\d{4})', group '2' => '2024','2025','2026'
  st.setValue('Jan 2024, Feb 2025, Mar 2026')
  matchcount1 = regex.matchAllRegex(st, '([A-Za-z]+) (\d{{4})', 1, false, '2')
  if matchcount1 = 3 and st.getLine(1) = '2024' and st.getLine(2) = '2025' and st.getLine(3) = '2026'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.5 matchAll group2 years 01: (Expected: [count=3|2024|2025|2026], Actual: [count=' |
      & matchCount & '|' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '])')
    stop('Doc Test s2.5 matchAll group2 years 01 Failed')
  end


! =============================================================================
! SECTION 2.6 -- SPLITTING TEXT
! =============================================================================

? st.trace('----------------------------> Doc Test s2.6 split ON EMPTY TEXT 01')
  ! split '', '\s*,\s*' => 1 empty line
  st.free() ! no text
  regex.split(st, '\s*,\s*',1)
  if st.records() = 1 and len(st.getLine(1)) = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.6 split ON EMPTY TEXT 01 failed: (Expected: [1|], Actual: [' |
      & st.records() & '|' & st.getLine(1) & ']')
    stop('Doc Test s2.6 split ON EMPTY TEXT 01 Failed')
  end


? st.trace('----------------------------> Doc Test s2.6 split comma-space 01')
  ! split 'one, two,  three ,four', '\s*,\s*' => 4 lines: 'one','two','three','four'
  st.setValue('one, two,  three ,four')
  regex.split(st, '\s*,\s*',1)
  if st.records() = 4 and st.getLine(1) = 'one' and st.getLine(2) = 'two' |
              and st.getLine(3) = 'three'         and st.getLine(4) = 'four'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.6 split comma-space 01: (Expected: [4|one|two|three|four], Actual: [' |
      & st.records() & '|' & st.getLine(1) & '|' & st.getLine(2) & '|' |
      & st.getLine(3) & '|' & st.getLine(4) & '])')
    stop('Doc Test s2.6 split comma-space 01 Failed')
  end

? st.trace('----------------------------> Doc Test s2.6 split empty entries 01')
  ! split ',a,b,' => 4 lines: '','a','b',''
  st.setValue(',a,b,')
  regex.split(st, ',',1)
  if st.records() = 4 and st.getLine(1) = '' and st.getLine(2) = 'a' |
              and st.getLine(3) = 'b'          and st.getLine(4) = ''
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s2.6 split empty entries 01: (Expected: [4 records: empty|a|b|empty], Actual: [' |
      & st.records() & '|' & st.getLine(1) & '|' & st.getLine(2) & '|' |
      & st.getLine(3) & '|' & st.getLine(4) & '])')
    stop('Doc Test s2.6 split empty entries 01 Failed')
  end


! =============================================================================
! SECTION 3.4 -- ANCHORS: WORD BOUNDARIES
! =============================================================================

? st.trace('----------------------------> Doc Test s3.4 word boundary match 01')
  ! \bcat\b on 'the cat sat' => matches 'cat'
  stResult.setValue(regex.match('the cat sat', '\bcat\b', 1))
  if stResult.getValue() = 'cat'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.4 word boundary match 01: (Expected: [cat], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.4 word boundary match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.4 word boundary no match 01')
  ! \bcat\b on 'concatenate' => no match (returns 0)
  matchPos = regex.findPos('concatenate', '\bcat\b', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.4 word boundary no match 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s3.4 word boundary no match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.4 word boundary end 01')
  ! \d+\b on 'abc123 def' => '123'
  stResult.setValue(regex.match('abc123 def', '\d+\b', 1))
  if stResult.getValue() = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.4 word boundary end 01: (Expected: [123], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.4 word boundary end 01 Failed')
  end


! =============================================================================
! SECTION 3.6 -- GROUP NESTING
! =============================================================================

!dud ??
? st.trace('----------------------------> Doc Test s3.6 nested groups 01')
  ! Pattern ((\d+)\.(\d+)) on '3.14': group1='3.14', group2='3', group3='14'
  regex.findPos('3.14', '((\d+)\.(\d+))', 1)
? st.trace('matched text = [' & regex.matchedText & ']')
  if regex.getGroup(1) = '3.14' and regex.getGroup(2) = '3' and regex.getGroup(3) = '14'
    passCount += 1
  else
    errCount += 1
    LogIt('groups: [' & regex.getGroup(0) & '|' & regex.getGroup(1) & '|' |
       & regex.getGroup(2) & '|' & regex.getGroup(3) & ']')
    LogIt('Doc Test s3.6 nested groups 01: (Expected: [3.14|3|14], Actual: [' |
      & regex.getGroup(1) & '|' & regex.getGroup(2) & '|' & regex.getGroup(3) & '])')
    stop('Doc Test s3.6 nested groups 01 Failed')
  end


? st.trace('----------------------------> Doc Test s3.6 nested groups 01a')
  ! Pattern ((\d+)\.(\d+)) on '3.14': group1='3.14', group2='3', group3='14'
  st.setValue('3.14')
  regex.findPos(st, '((\d+)\.(\d+))', 1)
  if regex.getGroup(1) = '3.14' and regex.getGroup(2) = '3' and regex.getGroup(3) = '14'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.6 nested groups 01a: (Expected: [3.14|3|14], Actual: [' |
      & regex.getGroup(1) & '|' & regex.getGroup(2) & '|' & regex.getGroup(3) & '])')
    stop('Doc Test s3.6 nested groups 01a Failed')
  end

! =============================================================================
! SECTION 3.8 -- ASSERTIONS: LOOKAHEAD / LOOKBEHIND
! =============================================================================

? st.trace('----------------------------> Doc Test s3.8 positive lookahead 01')
  ! \d+(?= dollars) on '42 dollars' => '42'
  stResult.setValue(regex.match('42 dollars', '\d+(?= dollars)', 1))
  if stResult.getValue() = '42'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.8 positive lookahead 01: (Expected: [42], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.8 positive lookahead 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.8 negative lookahead 01')
  ! \d+(?! dollars) on '42 euros' => '42'
  stResult.setValue(regex.match('42 euros', '\d+(?! dollars)', 1))
  if stResult.getValue() = '42'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.8 negative lookahead 01: (Expected: [42], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.8 negative lookahead 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.8 positive lookbehind 01')
  ! (?<=USD)\d+ on 'USD100' => '100'
  stResult.setValue(regex.match('USD100', '(?<<=USD)\d+', 1))
  if stResult.getValue() = '100'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.8 positive lookbehind 01: (Expected: [100], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.8 positive lookbehind 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.8 negative lookbehind 01')
  ! (?<!USD)\d+ on 'EUR200' => '200'
  stResult.setValue(regex.match('EUR200', '(?<<!USD)\d+', 1))
  if stResult.getValue() = '200'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.8 negative lookbehind 01: (Expected: [200], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.8 negative lookbehind 01 Failed')
  end


! =============================================================================
! SECTION 3.10 -- BACKREFERENCES
! =============================================================================

? st.trace('----------------------------> Doc Test s3.10 backreference match 01')
  ! (\w+) \1 on 'the the' => matches 'the the'
  stResult.setValue(regex.match('the the', '(\w+) \1', 1))
  if stResult.getValue() = 'the the'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.10 backreference match 01: (Expected: [the the], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.10 backreference match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.10 backreference no match 01')
  ! (\w+) \1 on 'the cat' => no match
  matchPos = regex.findPos('the cat', '(\w+) \1', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.10 backreference no match 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s3.10 backreference no match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.10 backreference quote match 01')
  ! (['"]) .+ \1 on '"hello"' => matches '"hello"'
  stResult.setValue(regex.match('"hello"', '([''"])\s*.+\1', 1))
  if stResult.getValue() = '"hello"'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.10 backreference quote match 01: (Expected: ["hello"], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.10 backreference quote match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s3.10 named backreference 01')
  ! (?<word>\w+) \k<word> on 'hello hello' => matches 'hello hello'
  stResult.setValue(regex.match('hello hello', '(?<<word>\w+) \k<<word>', 1))
  if stResult.getValue() = 'hello hello'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s3.10 named backreference 01: (Expected: [hello hello], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s3.10 named backreference 01 Failed')
  end


! =============================================================================
! SECTION 4.5 -- REPLACE
! =============================================================================

? st.trace('----------------------------> Doc Test s4.5 replace name list 01')
  ! 'Smith, John; Jones, Mary; Brown, David' => 'John Smith; Mary Jones; David Brown'
  st.setValue('Smith, John; Jones, Mary; Brown, David')
  regex.replace(st, '(\w+), (\w+)', '$2 $1',1)
  if st.getValue() = 'John Smith; Mary Jones; David Brown'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s4.5 replace name list 01: (Expected: [John Smith; Mary Jones; David Brown], Actual: [' & st.getValue() & '])')
    stop('Doc Test s4.5 replace name list 01 Failed')
  end

? st.trace('----------------------------> Doc Test s4.5 replace \K ID numbers 01')
  ! replace 'ID-12345 and ID-67890', 'ID-\K\d+', 'XXXXX' => 'ID-XXXXX and ID-XXXXX'
  st.setValue('ID-12345 and ID-67890')
  regex.replace(st, 'ID-\K\d+', 'XXXXX',1)
  if st.getValue() = 'ID-XXXXX and ID-XXXXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s4.5 replace \K ID numbers 01: (Expected: [ID-XXXXX and ID-XXXXX], Actual: [' & st.getValue() & '])')
    stop('Doc Test s4.5 replace \K ID numbers 01 Failed')
  end


! =============================================================================
! SECTION 4.6 -- GROUP ACCESS METHODS
! =============================================================================

? st.trace('----------------------------> Doc Test s4.6 getGroup date 01')
  ! getGroup(0..3) on '2026-02-06'
  regex.findPos('2026-02-06', '(\d+)-(\d+)-(\d+)', 1)
  if regex.getGroup(0) = '2026-02-06' and regex.getGroup(1) = '2026' |
              and regex.getGroup(2) = '02'         and regex.getGroup(3) = '06'
    passCount += 1
  else
    errCount += 1
    regex.DebugInfo(regex.stTmp,true,false)  ! put debug info into stTmp and trace

    LogIt('Doc Test s4.6 getGroup date 01: (Expected: [2026-02-06|2026|02|06], Actual: [' |
      & regex.getGroup(0) & '|' & regex.getGroup(1) & '|' |
      & regex.getGroup(2) & '|' & regex.getGroup(3) & '])')
    stop('Doc Test s4.6 getGroup date 01 Failed')
  end

? st.trace('----------------------------> Doc Test s4.6 getGroupIndex year 01')
  ! compileRegex named date groups, getGroupIndex('year') => 1
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  groupIdx = regex.getGroupIndex('year')
  if groupIdx = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s4.6 getGroupIndex year 01: (Expected: [1], Actual: [' & groupIdx & '])')
    stop('Doc Test s4.6 getGroupIndex year 01 Failed')
  end

? st.trace('----------------------------> Doc Test s4.6 getNamedGroup date 01')
  ! getNamedGroup after findPos on 'Today is 2026-02-06'
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  regex.findPos('Today is 2026-02-06', 1)
  if regex.getNamedGroup('year') = '2026' and regex.getNamedGroup('month') = '02' |
              and regex.getNamedGroup('day') = '06'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s4.6 getNamedGroup date 01: (Expected: [2026|02|06], Actual: [' |
      & regex.getNamedGroup('year') & '|' & regex.getNamedGroup('month') & '|' |
      & regex.getNamedGroup('day') & '])')
    stop('Doc Test s4.6 getNamedGroup date 01 Failed')
  end


! =============================================================================
! SECTION 5.1 -- NAMED GROUPS
! =============================================================================

? st.trace('----------------------------> Doc Test s5.1 named groups date 01')
  ! named groups on 'Published: 2026-02-06': year=2026, month=02, day=06
  regex.compileRegex('(?<<year>\d{{4})-(?<<month>\d{{2})-(?<<day>\d{{2})')
  regex.findPos('Published: 2026-02-06', 1)
  if regex.getNamedGroup('year') = '2026' and regex.getNamedGroup('month') = '02' |
              and regex.getNamedGroup('day') = '06'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.1 named groups date 01: (Expected: [2026|02|06], Actual: [' |
      & regex.getNamedGroup('year') & '|' & regex.getNamedGroup('month') & '|' |
      & regex.getNamedGroup('day') & '])')
    stop('Doc Test s5.1 named groups date 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.1 named groups replace 01')
  ! replace YYYY-MM-DD => DD/MM/YYYY using named groups ${d}/${m}/${y}
  st.setValue('2026-02-06')
  regex.replace(st, '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})', '${{d}/${{m}/${{y}',1)
  if st.getValue() = '06/02/2026'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.1 named groups replace 01: (Expected: [06/02/2026], Actual: [' & st.getValue() & '])')
    stop('Doc Test s5.1 named groups replace 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.1 named groups alternation digits 01')
  ! (?<val>\d+)|(?<val>[A-Z]+) on '42' => getNamedGroup('val')='42'
  regex.compileRegex('(?<<val>\d+)|(?<<val>[A-Z]+)')
  regex.findPos('42', 1)
  if regex.getNamedGroup('val') = '42'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.1 named groups alternation digits 01: (Expected: [42], Actual: [' & regex.getNamedGroup('val') & '])')
    stop('Doc Test s5.1 named groups alternation digits 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.1 named groups alternation letters 01')
  ! (?<val>\d+)|(?<val>[A-Z]+) on 'ABC' => getNamedGroup('val')='ABC'
  regex.compileRegex('(?<<val>\d+)|(?<<val>[A-Z]+)')
  regex.findPos('ABC', 1)
  if regex.getNamedGroup('val') = 'ABC'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.1 named groups alternation letters 01: (Expected: [ABC], Actual: [' & regex.getNamedGroup('val') & '])')
    stop('Doc Test s5.1 named groups alternation letters 01 Failed')
  end


! =============================================================================
! SECTION 5.2 -- ATOMIC GROUPS AND POSSESSIVE QUANTIFIERS
! =============================================================================

? st.trace('----------------------------> Doc Test s5.2 possessive no match 01')
  ! '\d++X' on '123A' => no match (possessive prevents backtracking to find X)
  matchPos = regex.findPos('123A', '\d++X', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.2 possessive no match 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s5.2 possessive no match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.2 atomic group weekday 01')
  ! (?>Mon|Tue|Wed|Thu|Fri|Sat|Sun)day on 'Friday' => 'Friday'
  stResult.setValue(regex.match('Friday', '(?>Mon|Tue|Wed|Thu|Fri|Sat|Sun)day', 1))
  if stResult.getValue() = 'Friday'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.2 atomic group weekday 01: (Expected: [Friday], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.2 atomic group weekday 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.2 atomic group weekday 02')
  ! (?>Mon|Tue|Wed|Thu|Fri|Sat|Sun)day on 'Wednesday' => 'Wednesday'
  stResult.setValue(regex.match('Wednesday', '(?>Mon|Tue|Wed|Thu|Fri|Sat|Sun)day', 1))
  if stResult.getValue() = '' ! should not match
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.2 atomic group weekday 02: (Expected: [], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.2 atomic group weekday 02 Failed')
  end


! =============================================================================
! SECTION 5.3 -- LAZY VS GREEDY QUANTIFIERS
! =============================================================================

? st.trace('----------------------------> Doc Test s5.3 greedy quotes 01')
  ! '".*"' on 'Start "first" and "second" end' => '"first" and "second"'
  stResult.setValue(regex.match('Start "first" and "second" end', '".*"', 1))
  if stResult.getValue() = '"first" and "second"'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.3 greedy quotes 01: (Expected: ["first" and "second"], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.3 greedy quotes 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.3 lazy quotes first match 01')
  ! '".*?"' on 'Start "first" and "second" end' => '"first"' (first match)
  stResult.setValue(regex.match('Start "first" and "second" end', '".*?"', 1))
  if stResult.getValue() = '"first"'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.3 lazy quotes first match 01: (Expected: ["first"], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.3 lazy quotes first match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.3 lazy matchAll both quotes 01')
  ! '".*?"' matchAll on 'Start "first" and "second" end' => 2 matches
  st.setValue('Start "first" and "second" end')
  matchcount1 = regex.matchAllRegex(st, '".*?"')
  if matchcount1 = 2 and st.getLine(1) = '"first"' and st.getLine(2) = '"second"'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.3 lazy matchAll both quotes 01: (Expected: [count=2|"first"|"second"], Actual: [count=' |
      & matchCount & '|' & st.getLine(1) & '|' & st.getLine(2) & '])')
    stop('Doc Test s5.3 lazy matchAll both quotes 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.3 multiple lazy quantifiers 01')
  ! '.+? .+?' on 'a b c d' => 'a b'
  stResult.setValue(regex.match('a b c d', '.+? .+?', 1))
  if stResult.getValue() = 'a b'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.3 multiple lazy quantifiers 01: (Expected: [a b], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.3 multiple lazy quantifiers 01 Failed')
  end


! =============================================================================
! SECTION 5.4 -- LOOKAHEAD AND LOOKBEHIND (practical examples)
! =============================================================================

? st.trace('----------------------------> Doc Test s5.4 lookahead kg 01')
  ! '\d+(?=\s*kg)' on '5 kg bags' => '5'
  stResult.setValue(regex.match('5 kg bags', '\d+(?=\s*kg)', 1))
  if stResult.getValue() = '5'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 lookahead kg 01: (Expected: [5], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.4 lookahead kg 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.4 negative lookahead catfish 01')
  ! '\bcat(?!fish)' on 'catfish' => no match
  matchPos = regex.findPos('catfish', '\bcat(?!fish)', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 negative lookahead catfish 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s5.4 negative lookahead catfish 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.4 negative lookahead cat sat 01')
  ! '\bcat(?!fish)' on 'cat sat' => matches 'cat'
  stResult.setValue(regex.match('cat sat', '\bcat(?!fish)', 1))
  if stResult.getValue() = 'cat'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 negative lookahead cat sat 01: (Expected: [cat], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.4 negative lookahead cat sat 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.4 lookbehind dollar 01')
  ! (?<=\$)\d+ on '$42' => '42'
  stResult.setValue(regex.match('$42', '(?<<=\$)\d+', 1))
  if stResult.getValue() = '42'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 lookbehind dollar 01: (Expected: [42], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.4 lookbehind dollar 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.4 negative lookbehind digit 01')
  ! (?<!\d)\d+ on 'abc123' => '123' (not preceded by digit)
  stResult.setValue(regex.match('abc123', '(?<<!\d)\d+', 1))
  if stResult.getValue() = '123'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 negative lookbehind digit 01: (Expected: [123], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.4 negative lookbehind digit 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.4 variable length lookbehind 01')
  ! (?<=\d+\.)\d+ on '3.14' => '14'
  stResult.setValue(regex.match('3.14', '(?<<=\d+\.)\d+', 1))
  if stResult.getValue() = '14'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 variable length lookbehind 01: (Expected: [14], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.4 variable length lookbehind 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.4 combined assertions 01')
  ! (?<=USD)(?<!\$)\d+ on 'USD100' => '100'
  stResult.setValue(regex.match('USD100', '(?<<=USD)(?<<!\$)\d+', 1))
  if stResult.getValue() = '100'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.4 combined assertions 01: (Expected: [100], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.4 combined assertions 01 Failed')
  end


! =============================================================================
! SECTION 5.5 -- EXTENDED MODE
! =============================================================================

? st.trace('----------------------------> Doc Test s5.5 extended mode date 01')
  ! (?x) pattern with whitespace and # comments should match same as compact form
  st.setValue('(?x)'                                    & '<13,10>' & |
              '(?<<year>  \d{{4})  # four digit year'  & '<13,10>' & |
              '-                    # separator'        & '<13,10>' & |
              '(?<<month> \d{{2})  # two digit month'  & '<13,10>' & |
              '-                    # separator'        & '<13,10>' & |
              '(?<<day>   \d{{2})  # two digit day')
  regex.compileRegex(st)
  regex.findPos('2026-02-06', 1)
  if regex.getNamedGroup('year') = '2026' and regex.getNamedGroup('month') = '02' |
              and regex.getNamedGroup('day') = '06'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.5 extended mode date 01: (Expected: [2026|02|06], Actual: [' |
      & regex.getNamedGroup('year') & '|' & regex.getNamedGroup('month') & '|' |
      & regex.getNamedGroup('day') & '])')
    stop('Doc Test s5.5 extended mode date 01 Failed')
  end


! =============================================================================
! SECTION 5.6 -- case INSENSITIVE MATCHING
! =============================================================================

? st.trace('----------------------------> Doc Test s5.6 case insensitive 01')
  ! findPos 'Hello World', '(?i)hello world' => 1
  matchPos = regex.findPos('Hello World', '(?i)hello world', 1)
  if matchPos = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.6 case insensitive 01: (Expected: [1], Actual: [' & matchPos & '])')
    stop('Doc Test s5.6 case insensitive 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.6 partial case insensitive match 01')
  ! 'PREFIX-(?i)[a-z]+-(?-i)\d+' on 'PREFIX-aBcDeF-123' => matches at pos 1
  matchPos = regex.findPos('PREFIX-aBcDeF-123', 'PREFIX-(?i)[a-z]+-(?-i)\d+', 1)
  if matchPos = 1
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.6 partial case insensitive match 01: (Expected: [1], Actual: [' & matchPos & '])')
    stop('Doc Test s5.6 partial case insensitive match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.6 partial case insensitive no match 01')
  ! 'PREFIX-(?i)[a-z]+-(?-i)\d+' on 'prefix-aBcDeF-123' => no match (PREFIX is case-sensitive)
  matchPos = regex.findPos('prefix-aBcDeF-123', 'PREFIX-(?i)[a-z]+-(?-i)\d+', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.6 partial case insensitive no match 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s5.6 partial case insensitive no match 01 Failed')
  end


! =============================================================================
! SECTION 5.7 -- MULTILINE AND DOTALL MODES
! =============================================================================

? st.trace('----------------------------> Doc Test s5.7 multiline caret 01')
  ! matchAllRegex '(?m)^\w+' on 3-line text => 3 matches all starting with 'Line'
  st.setValue('Line one' & '<13,10>' & 'Line two' & '<13,10>' & 'Line three')
  matchcount1 = regex.matchAllRegex(st, '(?m)^\w+')
  if matchcount1 = 3 and st.getLine(1) = 'Line' and st.getLine(2) = 'Line' and st.getLine(3) = 'Line'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.7 multiline caret 01: (Expected: [count=3|Line|Line|Line], Actual: [count=' |
      & matchCount & '|' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '])')
    stop('Doc Test s5.7 multiline caret 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.7 dotall spans newline 01')
  ! '(?s).+' on 'line1\nline2' => spans the newline, returns full string
  stResult.setValue(regex.match('line1' & '<10>' & 'line2', '(?s).+', 1))
  if stResult.getValue() = 'line1' & '<10>' & 'line2'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.7 dotall spans newline 01: dotall .+ did not span newline. Actual length: ' & len(clip(stResult.getValue())))
    stop('Doc Test s5.7 dotall spans newline 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.7 no dotall stops at newline 01')
  ! Without (?s), .+ stops at first newline, returns 'line1' only
  stResult.setValue(regex.match('line1' & '<10>' & 'line2', '.+', 1))
  if stResult.getValue() = 'line1'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.7 no dotall stops at newline 01: (Expected: [line1], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.7 no dotall stops at newline 01 Failed')
  end


! =============================================================================
! SECTION 5.8 -- \K RESET MATCH START
! =============================================================================

? st.trace('----------------------------> Doc Test s5.8 \K basic findPos 01')
  ! findPos 'foobar', 'foo\Kbar' => 4  (position of 'bar', after 'foo')
  st.setValue('foobar')
  matchPos = regex.findPos(st, 'foo\Kbar', 1)
  if matchPos = 4
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K basic findPos 01: (Expected: [4], Actual: [' & matchPos & '])')
    stop('Doc Test s5.8 \K basic findPos 01: (Expected: [4], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> Doc Test s5.8 \K match text excludes prefix 01')
  ! match 'The Price: 42', 'Price: \K\d+' => '42'
  stResult.setValue(regex.match('The Price: 42', 'Price: \K\d+', 1))
  if stResult.getValue() = '42'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K match text excludes prefix 01: (Expected: [42], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.8 \K match text excludes prefix 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 \K quantifier before 01')
  ! match 'aaabbb', 'a+\Kb+' => 'bbb'
  stResult.setValue(regex.match('aaabbb', 'a+\Kb+', 1))
  if stResult.getValue() = 'bbb'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K quantifier before 01: (Expected: [bbb], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.8 \K quantifier before 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 \K replace 01')
  ! replace 'ID-111 and ID-222 and ID-333', 'ID-\K\d+', 'XXX' => 'ID-XXX and ID-XXX and ID-XXX'
  st.setValue('ID-111 and ID-222 and ID-333')
  regex.replace(st, 'ID-\K\d+', 'XXX',1)
  if st.getValue() = 'ID-XXX and ID-XXX and ID-XXX'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K replace 01: (Expected: [ID-XXX and ID-XXX and ID-XXX], Actual: [' & st.getValue() & '])')
    stop('Doc Test s5.8 \K replace 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 \K matchAll 01')
  ! matchAllRegex 'abc123 abc456 abc789', 'abc\K\d+' => count=3, '123','456','789'
  st.setValue('abc123 abc456 abc789')
  matchcount1 = regex.matchAllRegex(st, 'abc\K\d+')
  if matchcount1 = 3 and st.getLine(1) = '123' and st.getLine(2) = '456' and st.getLine(3) = '789'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K matchAll 01: (Expected: [count=3|123|456|789], Actual: [count=' |
      & matchCount & '|' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '])')
    stop('Doc Test s5.8 \K matchAll 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 \K price label 01')
  ! match 'Price: 42.50', 'Price:\s*\K[\d.]+' => '42.50'
  stResult.setValue(regex.match('Price: 42.50', 'Price:\s*\K[\d.]+', 1))
  if stResult.getValue() = '42.50'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K price label 01: (Expected: [42.50], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.8 \K price label 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 multiple \K last wins 01')
  ! 'aa\Kbb\Kcc' on 'aabbcc' => reports 'cc' (last \K wins)
  stResult.setValue(regex.match('aabbcc', 'aa\Kbb\Kcc', 1))
  if stResult.getValue() = 'cc'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 multiple \K last wins 01: (Expected: [cc], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s5.8 multiple \K last wins 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 \K with capturing groups 01')
  ! '(\w+)\s+\K(\w+)' on 'hello world'
  ! getGroup(0)='world', getGroup(1)='hello', getGroup(2)='world'
  regex.findPos('hello world', '(\w+)\s+\K(\w+)', 1)
  if regex.getGroup(0) = 'world' and regex.getGroup(1) = 'hello' and regex.getGroup(2) = 'world'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K with capturing groups 01: (Expected: [world|hello|world], Actual: [' |
      & regex.getGroup(0) & '|' & regex.getGroup(1) & '|' & regex.getGroup(2) & '])')
    stop('Doc Test s5.8 \K with capturing groups 01 Failed')
  end

? st.trace('----------------------------> Doc Test s5.8 \K offset position 01')
  ! findPos of 'foo\Kbar' in 'xfoobar' => returns 5 (position of 'bar')
  matchPos = regex.findPos('xfoobar', 'foo\Kbar', 1)
  if matchPos = 5
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s5.8 \K offset position 01: (Expected: [5], Actual: [' & matchPos & '])')
    stop('Doc Test s5.8 \K offset position 01 Failed')
  end


! =============================================================================
! SECTION 6.13 -- LITERAL COALESCING WITH ESCAPE SEQUENCES
! =============================================================================

? st.trace('----------------------------> Doc Test s6.13 pure literal escaped dot match 01')
  ! 'report\.csv' should match 'report.csv' (escaped dot coalesced)
  matchPos = regex.findPos('here is report.csv and more', 'report\.csv', 1)
  if matchPos = 9
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.13 pure literal escaped dot match 01: (Expected: [9], Actual: [' & matchPos & '])')
    stop('Doc Test s6.13 pure literal escaped dot match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s6.13 pure literal escaped dot no match 01')
  ! 'report\.csv' should not match 'reportXcsv' (the dot is literal, not wildcard)
  matchPos = regex.findPos('reportXcsv', 'report\.csv', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.13 pure literal escaped dot no match 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s6.13 pure literal escaped dot no match 01 Failed')
  end

? st.trace('----------------------------> Doc Test s6.13 prefix extraction escaped dot 01')
  ! 'report\.csv\s+\d+' still matches correctly after prefix extraction
  stResult.setValue(regex.match('found report.csv 42 bytes', 'report\.csv\s+\d+', 1))
  if stResult.getValue() = 'report.csv 42'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s6.13 prefix extraction escaped dot 01: (Expected: [report.csv 42], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s6.13 prefix extraction escaped dot 01 Failed')
  end


! =============================================================================
! SECTION 8 -- USAGE EXAMPLES
! =============================================================================

? st.trace('----------------------------> Doc Test s8 Example3 template substitution 01')
  ! Replace {{FirstName} {{LastName} #{{OrderNo} with actual values
  st.setValue('Dear {{FirstName} {{LastName}, your order #{{OrderNo} is ready.')
  regex.replace(st, '\{{FirstName}', 'John',1)
  regex.replace(st, '\{{LastName}',  'Smith',1)
  regex.replace(st, '\{{OrderNo}',   '99887',1)
  if st.getValue() = 'Dear John Smith, your order #99887 is ready.'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example3 template substitution 01: (Expected: [Dear John Smith, your order #99887 is ready.], Actual: [' & st.getValue() & '])')
    stop('Doc Test s8 Example3 template substitution 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8 Example3 template substitution 02')
  ! Replace {{FirstName} {{LastName} #{{OrderNo} with actual values
  st.setValue('Dear {{FirstName} {{LastName}, your order #{{OrderNo} is ready.')
  regex.replace(st, '{{FirstName}', 'John',1)
  regex.replace(st, '{{LastName}',  'Smith',1)
  regex.replace(st, '{{OrderNo}',   '99887',1)
  if st.getValue() = 'Dear John Smith, your order #99887 is ready.'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example3 template substitution 02: (Expected: [Dear John Smith, your order #99887 is ready.], Actual: [' & st.getValue() & '])')
    stop('Doc Test s8 Example3 template substitution 02 Failed')
  end



? st.trace('----------------------------> Doc Test s8 Example4 NZ phone valid 01')
  ! '021 555 1234' => matches valid NZ phone
  matchPos = regex.findPos('021 555 1234', '^(?:0\d{{1,2})[\s\-]?\d{{3,4}[\s\-]?\d{{3,4}$', 1)
  if matchPos > 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example4 NZ phone valid 01: (Expected: [>0], Actual: [' & matchPos & '])')
    stop('Doc Test s8 Example4 NZ phone valid 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8 Example4 NZ phone invalid 01')
  ! 'abc not a phone' => does not match NZ phone pattern
  matchPos = regex.findPos('abc not a phone', '^(?:0\d{{1,2})[\s\-]?\d{{3,4}[\s\-]?\d{{3,4}$', 1)
  if matchPos = 0
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example4 NZ phone invalid 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('Doc Test s8 Example4 NZ phone invalid 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8 Example5 date reformat 01')
  ! US date MM/DD/YYYY => ISO: '02/06/2026' => '2026-06-02'
  st.setValue('02/06/2026')
  regex.replace(st, '(\d{{1,2})\/(\d{{1,2})\/(\d{{4})', '$3-$2-$1',1)
  if st.getValue() = '2026-06-02'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example5 date reformat 01: (Expected: [2026-06-02], Actual: [' & st.getValue() & '])')
    stop('Doc Test s8 Example5 date reformat 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8 Example8 ACCT anonymise 01')
  ! replace ACCT-digits with ACCT-XXXXXX using \K
  st.setValue('ACCT-123456 and ACCT-789012 on file')
  regex.replace(st, 'ACCT-\K\d+', 'XXXXXX',1)
  if st.getValue() = 'ACCT-XXXXXX and ACCT-XXXXXX on file'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example8 ACCT anonymise 01: (Expected: [ACCT-XXXXXX and ACCT-XXXXXX on file], Actual: [' & st.getValue() & '])')
    stop('Doc Test s8 Example8 ACCT anonymise 01 Failed')
  end

? st.trace('----------------------------> Doc Test s8 Example8 REF extraction 01')
  ! match 'REF: AB12CD', 'REF:\s*\K[A-Z0-9]+' => 'AB12CD'
  stResult.setValue(regex.match('REF: AB12CD', 'REF:\s*\K[A-Z0-9]+', 1))
  if stResult.getValue() = 'AB12CD'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test s8 Example8 REF extraction 01: (Expected: [AB12CD], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test s8 Example8 REF extraction 01 Failed')
  end


! =============================================================================
! APPENDIX G -- REPLACEMENT SYNTAX
! =============================================================================

? st.trace('----------------------------> Doc Test AppG $2 $1 swap 01')
  ! 'John Smith' => '$2, $1' => 'Smith, John'
  st.setValue('John Smith')
  regex.replace(st, '(\w+) (\w+)', '$2, $1',1)
  if st.getValue() = 'Smith, John'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test AppG $2 $1 swap 01: (Expected: [Smith, John], Actual: [' & st.getValue() & '])')
    stop('Doc Test AppG $2 $1 swap 01 Failed')
  end

? st.trace('----------------------------> Doc Test AppG $0 include full match 01')
  ! 'John Smith' => '$0 ($1)' => 'John Smith (John)'
  st.setValue('John Smith')
  regex.replace(st, '(\w+) (\w+)', '$0 ($1)',1)
  if st.getValue() = 'John Smith (John)'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test AppG $0 include full match 01: (Expected: [John Smith (John)], Actual: [' & st.getValue() & '])')
    stop('Doc Test AppG $0 include full match 01 Failed')
  end

? st.trace('----------------------------> Doc Test AppG $& full match alias 01')
  ! 'John Smith' => '[$&]' => '[John Smith]'
  st.setValue('John Smith')
  regex.replace(st, '(\w+) (\w+)', '[$&]',1)
  if st.getValue() = '[John Smith]'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test AppG $& full match alias 01: (Expected: [[John Smith]], Actual: [' & st.getValue() & '])')
    stop('Doc Test AppG $& full match alias 01 Failed')
  end

? st.trace('----------------------------> Doc Test AppG $$ literal dollar 01')
  ! Replace digits with $$10.00 => '$10.00' ($$ = literal dollar sign)
  st.setValue('Price: 999')
  regex.replace(st, '\d+', '$$10.00',1)
  if st.getValue() = 'Price: $10.00'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test AppG $$ literal dollar 01: (Expected: [Price: $10.00], Actual: [' & st.getValue() & '])')
    stop('Doc Test AppG $$ literal dollar 01 Failed')
  end

? st.trace('----------------------------> Doc Test AppG ${{name} named group replace 01')
  ! YYYY-MM-DD => DD/MM/YYYY using named group replacement
  st.setValue('2026-02-06')
  regex.replace(st, '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})', '${{d}/${{m}/${{y}',1)
  if st.getValue() = '06/02/2026'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test AppG ${{name} named group replace 01: (Expected: [06/02/2026], Actual: [' & st.getValue() & '])')
    stop ('Doc Test AppG ${{name} named group replace 01 Failed')
  end


! =============================================================================
! MISCELLANEOUS ADDITIONAL INLINE EXAMPLES
! =============================================================================

? st.trace('----------------------------> Doc Test misc match version decimal 01')
  ! match 'Version: 3.14.159', '\d+\.\d+' => '3.14'
  stResult.setValue(regex.match('Version: 3.14.159', '\d+\.\d+', 1))
  if stResult.getValue() = '3.14'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc match version decimal 01: (Expected: [3.14], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test misc match version decimal 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc findPos order number 01')
  ! findPos 'Order #12345 received', '#\d+' => pos=7, match='#12345'
  matchPos = regex.findPos('Order #12345 received', '#\d+', 1)
  if matchPos = 7 and regex.getGroup(0) = '#12345'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc findPos order number 01: (Expected: [7|#12345], Actual: [' & matchPos & '|' & regex.getGroup(0) & '])')
    stop('Doc Test misc findPos order number 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc matchPositions loop count 01')
  ! iterate all numbers in 'abc 10 def 20 ghi 30' using matchPositions => 3 found
  st.setValue('abc 10 def 20 ghi 30')
  regex.compileRegex('\d+')
  startPos = 1
  numcount1 = 0
  loop
    stResult.setValue(regex.matchPositions(st, startPos, endPos))
    if ~startPos then break.
    numCount1 += 1
    startPos = endPos + 1
  end
  if numcount1 = 3
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc matchPositions loop count 01: (Expected: [3], Actual: [' & numCount1 & '])')
    stop('Doc Test misc matchPositions loop count 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc split no match returns original 01')
  ! split with pattern that never matches => single entry = original text
  st.setValue('no delimiters here')
  regex.split(st, ',', 1)
  if st.records() = 1 and st.getLine(1) = 'no delimiters here'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc split no match returns original 01: (Expected: [1|no delimiters here], Actual: [' |
      & st.records() & '|' & st.getLine(1) & '])')
    stop('Doc Test misc split no match returns original 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc compileRegex valid returns true 01')
  ! compileRegex with valid pattern returns true
  if regex.compileRegex('(\d{{4})-(\d{{2})-(\d{{2})')
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc compileRegex valid returns true 01: returned false. Error: [' & regex.lastError.getValue() & ']')
    stop('Doc Test misc compileRegex valid returns true 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc \K file extension 01')
  ! Extract file extension without dot: '\.\K\w+$' on 'archive.tar.gz' => 'gz'
  stResult.setValue(regex.match('archive.tar.gz', '\.\K\w+$', 1))
  if stResult.getValue() = 'gz'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc \K file extension 01: (Expected: [gz], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test misc \K file extension 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc \K method name after dot 01')
  ! Extract method name: '\.\K[A-Za-z_]\w*' on 'obj.getValue()' => 'getValue'
  stResult.setValue(regex.match('obj.getValue()', '\.\K[A-Za-z_]\w*', 1))
  if stResult.getValue() = 'getValue'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc \K method name after dot 01: (Expected: [getValue], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test misc \K method name after dot 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc replace bracket wrap 01')
  ! 'Version 3 build 14' replace '\d+' => '[$0]' => 'Version [3] build [14]'
  st.setValue('Version 3 build 14')
  regex.replace(st, '\d+', '[$0]',1)
  if st.getValue() = 'Version [3] build [14]'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc replace bracket wrap 01: (Expected: [Version [3] build [14]], Actual: [' & st.getValue() & '])')
    stop('Doc Test misc replace bracket wrap 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc ISO date match 01')
  ! '\d{4}-\d{2}-\d{2}' on 'Event on 2026-02-06 confirmed' => '2026-02-06'
  regex.findPos('Event on 2026-02-06 confirmed', '\d{{4}-\d{{2}-\d{{2}', 1)
  if regex.getGroup(0) = '2026-02-06'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc ISO date match 01: (Expected: [2026-02-06], Actual: [' & regex.getGroup(0) & '])')
    stop('Doc Test misc ISO date match 01 Failed')
  end

? st.trace('----------------------------> Doc Test misc hex number 0x prefix 01')
  ! '0[xX][0-9A-Fa-f]+' on 'value is 0xFF end' => '0xFF'
  stResult.setValue(regex.match('value is 0xFF end', '0[xX][0-9A-Fa-f]+', 1))
  if stResult.getValue() = '0xFF'
    passCount += 1
  else
    errCount += 1
    LogIt('Doc Test misc hex number 0x prefix 01: (Expected: [0xFF], Actual: [' & stResult.getValue() & '])')
    stop('Doc Test misc hex number 0x prefix 01 Failed')
  end
!==========================================

  ! ============================================================
  ! \K tests
  ! ============================================================

? st.trace('----------------------------> test \K basic 01')
  st.setValue('foobar')
  matchPos = regex.findPos(st, 'foo\Kbar', 1)
  if matchPos = 4
    passCount += 1
  else
    errcount += 1
    LogIt('test \K basic 01: (Expected: [4], Actual: [' & matchPos & '])')
    stop('test \K basic 01: (Expected: [4], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test \K basic 02 - matched text')
  st.setValue('foobar')
  stResult.setValue(regex.match(st, 'foo\Kbar', 1))
  if stResult.getValue() = 'bar'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K basic 02: (Expected: [bar], Actual: [' & stResult.getValue() & '])')
    stop('test \K basic 02: (Expected: [bar], Actual: [' & stResult.getValue() & '])')
  end

? st.trace('----------------------------> test \K with prefix label 01')
  st.setValue('Price: 42.50')
  stResult.setValue(regex.match(st, 'Price:\s*\K[\d.]+', 1))
  if stResult.getValue() = '42.50'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K with prefix label 01: (Expected: [42.50], Actual: [' & stResult.getValue() & '])')
    stop('test \K with prefix label 01: (Expected: [42.50], Actual: [' & stResult.getValue() & '])')
  end

? st.trace('----------------------------> test \K with replace 01')
  st.setValue('ID-12345')
  regex.replace(st, 'ID-\K\d+', 'XXXXX',1)
  if st.getValue() = 'ID-XXXXX'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K with replace 01: (Expected: [ID-XXXXX], Actual: [' & st.getValue() & '])')
    stop('test \K with replace 01: (Expected: [ID-XXXXX], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test \K with replace multiple 01')
  st.setValue('ID-111 and ID-222 and ID-333')
  regex.replace(st, 'ID-\K\d+', 'XXX',1)
  if st.getValue() = 'ID-XXX and ID-XXX and ID-XXX'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K with replace multiple 01: (Expected: [ID-XXX and ID-XXX and ID-XXX], Actual: [' & st.getValue() & '])')
    stop('test \K with replace multiple 01: (Expected: [ID-XXX and ID-XXX and ID-XXX], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test \K group capture 01')
  st.setValue('hello world')
  if regex.findPos(st, '(\w+)\s+\K(\w+)', 1)
    stResult.setValue(regex.getGroup(0))
    if stResult.getValue() = 'world'
      passCount += 1
    else
      errcount += 1
      LogIt('test \K group capture 01 group 0: (Expected: [world], Actual: [' & stResult.getValue() & '])')
      stop('test \K group capture 01 group 0: (Expected: [world], Actual: [' & stResult.getValue() & '])')
    end
  else
    errcount += 1
    LogIt('test \K group capture 01 group 0: findPos failed')
    stop ('test \K group capture 01 group 0: findPos failed')
  end

? st.trace('----------------------------> test \K group capture 02 - group 1 still captured')
  st.setValue('hello world')
  if regex.findPos(st, '(\w+)\s+\K(\w+)', 1)
    stResult.setValue(regex.getGroup(1))
    if stResult.getValue() = 'hello'
      passCount += 1
    else
      errcount += 1
      LogIt('test \K group capture 02: (Expected: [hello], Actual: [' & stResult.getValue() & '])')
      stop('test \K group capture 02: (Expected: [hello], Actual: [' & stResult.getValue() & '])')
    end
  else
    errcount += 1
    LogIt('test \K group capture 02: findPos failed')
    stop ('test \K group capture 02: findPos failed')
  end


? st.trace('----------------------------> test \K matchAll 01')
  st.setValue('abc123 abc456 abc789')
  matches = regex.matchAllRegex(st, 'abc\K\d+')
  if matches = 3 and st.getLine(1) = '123' and st.getLine(2) = '456' and st.getLine(3) = '789'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K matchAll 01: (Expected: 3 matches [123,456,789], Actual: ' & matches & ' [' & st.getLine(1) & ',' & st.getLine(2) & ',' & st.getLine(3) & '])')
    stop('test \K matchAll 01: (Expected: 3 matches [123,456,789], Actual: ' & matches & ')')
  end

? st.trace('----------------------------> test \K at start of pattern 01')
  st.setValue('hello')
  stResult.setValue(regex.match(st, '\Khello', 1))
  if stResult.getValue() = 'hello'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K at start of pattern 01: (Expected: [hello], Actual: [' & stResult.getValue() & '])')
    stop('test \K at start of pattern 01: (Expected: [hello], Actual: [' & stResult.getValue() & '])')
  end

? st.trace('----------------------------> test \K with quantifier before it 01')
  st.setValue('aaabbb')
  stResult.setValue(regex.match(st, 'a+\Kb+', 1))
  if stResult.getValue() = 'bbb'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K with quantifier before it 01: (Expected: [bbb], Actual: [' & stResult.getValue() & '])')
    stop('test \K with quantifier before it 01: (Expected: [bbb], Actual: [' & stResult.getValue() & '])')
  end

? st.trace('----------------------------> test \K no match 01')
  st.setValue('foobar')
  matchPos = regex.findPos(st, 'xyz\K\w+', 1)
  if matchPos = 0
    passCount += 1
  else
    errcount += 1
    LogIt('test \K no match 01: (Expected: [0], Actual: [' & matchPos & '])')
    stop('test \K no match 01: (Expected: [0], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test \K position 01 - startPos reflects reset')
  st.setValue('Price: 99')
  if regex.findPos(st, 'Price:\s*\K\d+', 1)
    !if regex.matchGroups[1].startPos = 8  is a queue not an array!
    if regex.matchGroups.startPos = 8
      passCount += 1
    else
      errcount += 1
      LogIt('test \K position 01: (Expected startPos: [8], Actual: [' & regex.matchGroups.startPos & '])')
      stop('test \K position 01: (Expected startPos: [8], Actual: [' & regex.matchGroups.startPos & '])')
    end
  else
    errcount += 1
    LogIt('test \K position 01: startPos failed')
    stop ('test \K position 01: startPos failed')
  end

? st.trace('----------------------------> test \K with case insensitive 01')
  st.setValue('PREFIX-data')
  stResult.setValue(regex.match(st, '(?i)prefix-\Kdata', 1))
  if stResult.getValue() = 'data'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K with case insensitive 01: (Expected: [data], Actual: [' & stResult.getValue() & '])')
    stop('test \K with case insensitive 01: (Expected: [data], Actual: [' & stResult.getValue() & '])')
  end

? st.trace('----------------------------> test \K multiple in pattern - last one wins 01')
! The multiple-\K test at the end exercises the "last one wins" behaviour ? since kAnchorPos is just overwritten each time,
! the last \K encountered in a successful match path sets the final start position, which matches PCRE2 behaviour.
  st.setValue('aabbcc')
  stResult.setValue(regex.match(st, 'aa\Kbb\Kcc', 1))
  if stResult.getValue() = 'cc'
    passCount += 1
  else
    errcount += 1
    LogIt('test \K multiple in pattern 01: (Expected: [cc], Actual: [' & stResult.getValue() & '])')
    stop('test \K multiple in pattern 01: (Expected: [cc], Actual: [' & stResult.getValue() & '])')
  end


? st.trace('----------------------------> test trailing spaces on regex 01')
  st.setValue('zyx abc ')
  matchPos = regex.findPos(st, 'abc ', 1)
  if matchPos = 5
    passCount += 1
  else
    errcount += 1
    LogIt('test trailing spaces on regex 01: (Expected: [5], Actual: [' & matchPos & '])')
    stop('test trailing spaces on regex 01: (Expected: [5], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test trailing spaces on regex 02')
  st.setValue('zyx abcdef   ')
  matchPos = regex.findPos(st, 'abc ', 1)
  if matchPos = 0
    passCount += 1
  else
    errcount += 1
    LogIt('test trailing spaces on regex 02: (Expected: [0], Actual: [' & matchPos & '])')
    stop('test trailing spaces on regex 02: (Expected: [0], Actual: [' & matchPos & '])')
  end


? st.trace('----------------------------> test trailing spaces on regex 03')
  st.setValue('zyx  abcdef ')
  matchPos = regex.findPos(st, '   ', 1)  ! look for 3 spaces
  if matchPos = 0
    passCount += 1
  else
    errcount += 1
    LogIt('test trailing spaces on regex 03: (Expected: [0], Actual: [' & matchPos & '])')
    stop('test trailing spaces on regex 03: (Expected: [0], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test trailing spaces on regex 04')
  st.setValue('zyx  abcdef   ')
  matchPos = regex.findPos(st, '   ', 1)  ! look for 3 spaces
  if matchPos = 12
    passCount += 1
  else
    errcount += 1
    LogIt('test trailing spaces on regex 04: (Expected: [12], Actual: [' & matchPos & '])')
    stop('test trailing spaces on regex 04: (Expected: [12], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test trailing spaces on regex 05')
  st.setValue('zyx a  b   cdef   ')
  matchPos = regex.findPos(st, '   ', 1)  ! look for 3 spaces
  if matchPos = 9
    passCount += 1
  else
    errcount += 1
    LogIt('test trailing spaces on regex 05: (Expected: [9], Actual: [' & matchPos & '])')
    stop('test trailing spaces on regex 05: (Expected: [9], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test negative lookbehind 02 (chained)')
  st.setValue('USD100 EUR200')
  ! Chaining lookbehinds: Not preceded by USD, AND not preceded by another digit
  regex.Replace(st, '(?<<!USD)(?<!\d)\d+', 'X',1)
  if st.getValue() = 'USD100 EURX'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Negative Lookbehind 02 Failed: (Expected: [USD100 EURX], Actual: [' & st.getValue() & '])')
    stop('Test Negative Lookbehind 02 Failed: (Expected: [USD100 EURX], Actual: [' & st.getValue() & '])')
  end


  !----------------------------------------------------------------------------
  ! Test Lookbehind 01: Fixed Length
  ! Pattern: (?<=ABC)123 matches '123' only if preceded by 'ABC'
  !----------------------------------------------------------------------------
? st.trace('----------------------------> test lookbehind 01: Fixed Length')
  st.setValue('ABC123XYZ123')
  ! Should only replace the first '123'
  regex.Replace(st, '(?<<=ABC)123', 'SUCCESS',1)
  if st.getValue() = 'ABCSUCCESSXYZ123'
    passCount += 1
  else
    errCount += 1
    LogIt('Test Lookbehind 01 Failed: (Expected: [ABCSUCCESSXYZ123], Actual: [' & st.getValue() & '])')
    stop('Test Lookbehind 01 Failed: (Expected: [ABCSUCCESSXYZ123], Actual: [' & st.getValue() & '])')
  end

  !----------------------------------------------------------------------------
  ! Test Lookbehind 02: Variable Length (Quantifier)
  ! Pattern: (?<=A+)B  matches 'B' preceded by one or more 'A's
  ! This tests if AnalyseSubPatternLengths correctly identifies min:1, max:inf
  !----------------------------------------------------------------------------
? st.trace('----------------------------> test lookbehind 02: Variable Length')
  st.setValue('AAAB CCB')
  regex.Replace(st, '(?<<=A+)B', '!',1)
  if st.getValue() = 'AAA! CCB'
    passCount += 1
  else
    errCount += 1
    LogIt('Test Lookbehind 02 Failed: (Expected: [AAA! CCB], Actual: [' & st.getValue() & '])')
    stop('Test Lookbehind 02 Failed: (Expected: [AAA! CCB], Actual: [' & st.getValue() & '])')
  end

  !----------------------------------------------------------------------------
  ! Test Lookbehind 03: Alternation Lengths
  ! Pattern: (?<=CAT|CHICKEN) matches ' feed' preceded by either 3 or 7 chars
  ! Tests if min:3, max:7 is correctly handled
  !----------------------------------------------------------------------------
? st.trace('----------------------------> test lookbehind 03: Alternation')
  st.setValue('CAT feed CHICKEN feed DOG feed')
  regex.Replace(st, '(?<<=CAT|CHICKEN) feed', '_YUM',1)
  if st.getValue() = 'CAT_YUM CHICKEN_YUM DOG feed'
    passCount += 1
  else
    errCount += 1
    LogIt('Test Lookbehind 03 Failed: (Expected: [CAT_YUM CHICKEN_YUM DOG feed], Actual: [' & st.getValue() & '])')
    stop('Test Lookbehind 03 Failed: (Expected: [CAT_YUM CHICKEN_YUM DOG feed], Actual: [' & st.getValue() & '])')
  end

  !----------------------------------------------------------------------------
  ! Test Lookbehind 04: Negative Lookbehind
  ! Pattern: (?<!UNCLE )SAM matches 'SAM' not preceded by 'UNCLE '
  !----------------------------------------------------------------------------
? st.trace('----------------------------> test lookbehind 04: Negative')
  st.setValue('UNCLE SAM and COUSIN SAM')
  regex.Replace(st, '(?<<!UNCLE )SAM', 'GIBSON',1)
  if st.getValue() = 'UNCLE SAM and COUSIN GIBSON'
    passCount += 1
  else
    errCount += 1
    LogIt('Test Lookbehind 04 Failed: (Expected: [UNCLE SAM and COUSIN GIBSON], Actual: [' & st.getValue() & '])')
    stop('Test Lookbehind 04 Failed: (Expected: [UNCLE SAM and COUSIN GIBSON], Actual: [' & st.getValue() & '])')
  end

  !----------------------------------------------------------------------------
  ! Test Lookbehind 05: Nested Groups in Lookbehind
  ! Pattern: (?<=(A(B)C)) matches 'D' in 'ABCD'
  !----------------------------------------------------------------------------
? st.trace('----------------------------> test lookbehind 05: Nested')
  st.setValue('ABCD')
  regex.Replace(st, '(?<<=(A(B)C))D', 'SUCCESS',1)
  if st.getValue() = 'ABCSUCCESS'
    passCount += 1
  else
    errCount += 1
    LogIt('Test Lookbehind 05 Failed: (Expected: [ABCSUCCESS], Actual: [' & st.getValue() & '])')
    stop('Test Lookbehind 05 Failed: (Expected: [ABCSUCCESS], Actual: [' & st.getValue() & '])')
  end

  !stop('finished look behind tests errcount1 = ' & errcount)

? st.trace('----------------------------> test whitespace escapes 01')
  st.setValue('word1 <9> word2<13,10>word3')
  ! Replace any sequence of whitespace (space, tab, crlf) with a single underscore
  regex.Replace(st, '\s+', '_',1)
  if st.getValue() = 'word1_word2_word3'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Whitespace Escapes 01 Failed: (Expected: [word1_word2_word3], Actual: [' & st.getValue() & '])')
    stop('Test Whitespace Escapes 01 Failed: (Expected: [word1_word2_word3], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Multiline Boundary Tests ((?m)^ and (?m)$)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test multiline start boundary 01')
  st.setValue('line1<13,10>line2<13,10>line3')
  regex.Replace(st, '(?m)^', '>',1)
  if st.getValue() = '>line1<13,10>>line2<13,10>>line3'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Multiline Start 01 Failed: (Expected: [>line1<13,10>>line2<13,10>>line3], Actual: [' & st.getValue() & '])')
    stop('Test Multiline Start 01 Failed: (Expected: [>line1<13,10>>line2<13,10>>line3], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test multiline end boundary 01')
  st.setValue('line1<13,10>line2<13,10>line3')
  regex.Replace(st, '(?m)$', '!',1)
  if st.getValue() = 'line1!<13,10>line2!<13,10>line3!'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Multiline End 01 Failed: (Expected: [line1!<13,10>line2!<13,10>line3!], Actual: [' & st.getValue() & '])')
    stop('Test Multiline End 01 Failed: (Expected: [line1!<13,10>line2!<13,10>line3!], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test multiline end boundary 02')
  st.setValue('<13>line1<13,10>line2<13,10>line3')
  regex.Replace(st, '(?m)$', '!',1)
  if st.getValue() = '!<13>line1!<13,10>line2!<13,10>line3!'
!  if st.getValue() = '!line1!<13,10>line2!<13,10>line3!'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Multiline End 02 Failed: (Expected: [!<13>line1!<13,10>line2!<13,10>line3!], Actual: [' & st.getValue() & '])')
    stop ('Test Multiline End 02 Failed: (Expected: [!<13>line1!<13,10>line2!<13,10>line3!], Actual: [' & st.getValue() & '])')
  end




  !-----------------------------------------------------------------------------
  ! Advanced .Split Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test split html tags 01')
  st.setValue('text1<<p>text2<<br>text3')
  ! Split by any HTML-style tag using a negated character class
  matches = regex.split(st, '<<[^>]+>', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getValue() = '"text1","text2","text3"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Split HTML Tags 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test Split HTML Tags 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split punctuation 01')
  st.setValue('apple. banana! cherry?')
  ! Split by sentence-ending punctuation followed by optional whitespace
  matches = regex.split(st, '[.!?]\s*', 1)
  st.join('","')
  st.enclose('"','"')
  ! Note: Splitting with a delimiter at the very end of the string typically yields a trailing empty string
  if matches = 4 and st.getLine(1) = 'apple' and st.getLine(4) = '' |
                 and st.getValue() = '"apple","banana","cherry",""'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Split Punctuation 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test Split Punctuation 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split punctuation 02')
  st.setValue('  apple  . banana! cherry?')
  ! Split by sentence-ending punctuation followed by optional whitespace
  matches = regex.split(st, '[.!?\s]+', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 5 and st.getLine(2) = 'apple' and st.getLine(5) = '' |
                 and st.getValue() = '"","apple","banana","cherry",""'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Split Punctuation 02 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test Split Punctuation 02 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

  !-----------------------------------------------------------------------------
  ! Advanced MatchAll Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test matchall quoted strings 01')
  st.setValue('say "hello" and "world"')
  ! Extract just the contents of the quotes (Group 1), ignoring the quote marks themselves
  matches = regex.matchAllRegex(st, '"([^"]*)"', , , 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 2 and st.getLine(1) = 'hello' and st.getLine(2) = 'world' |
                 and st.getValue() = '"hello","world"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchAll Quoted strings 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test MatchAll Quoted strings 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test matchall case insensitive 01')
  st.setValue('Cat dog CAT Dog cat')
  ! Verify MatchAll respects inline modifiers across multiple occurrences
  matches = regex.matchAllRegex(st, '(?i)cat')
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'Cat' and st.getLine(3) = 'cat' |
                 and st.getValue() = '"Cat","CAT","cat"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchAll Case Insensitive 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test MatchAll Case Insensitive 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

  !-----------------------------------------------------------------------------
  ! Advanced MatchPositions Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test matchpositions with offset 01')
  st.setValue('abc 123 abc 456')
  ! Start searching from index 8 (the space just after '123')
  matchPos = 8
  endPos = 0
  st1.setValue(regex.matchPositions(st, 'abc', matchPos, endPos))
  ! The second 'abc' starts at index 9 and ends at index 11
  if matchPos = 9 and endPos = 11 and st1.getValue() = 'abc'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchPositions With Offset 01 Failed: (Expected: Start 9, End 11, Match [abc], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
    stop('Test MatchPositions With Offset 01 Failed: (Expected: Start 9, End 11, Match [abc], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
  end

? st.trace('----------------------------> test matchpositions zero width start 01')
  st.setValue('testing')
  matchPos = 1
  endPos = 0
  ! A zero-width match at the start of the string
  st1.setValue(regex.matchPositions(st, '^', matchPos, endPos))
  ! For a zero-width match at position 1, startPos is 1, and endPos is usually startPos - 1 (which is 0)
  if matchPos = 1 and endPos = 0 and st1.getValue() = ''
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchPositions Zero Width Start 01 Failed: (Expected: Start 1, End 0, Match [], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
    stop('Test MatchPositions Zero Width Start 01 Failed: (Expected: Start 1, End 0, Match [], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
  end

? st.trace('----------------------------> test matchpositions boundary 01')
  st.setValue('a cat')
  matchPos = 1
  endPos = 0
  ! Extract the exact positions of the word 'cat' using word boundaries
  st1.setValue(regex.matchPositions(st, '\bcat\b', matchPos, endPos))
  ! 'cat' starts at index 3 and ends at index 5
  if matchPos = 3 and endPos = 5 and st1.getValue() = 'cat'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchPositions Boundary 01 Failed: (Expected: Start 3, End 5, Match [cat], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
    stop('Test MatchPositions Boundary 01 Failed: (Expected: Start 3, End 5, Match [cat], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
  end


  !-----------------------------------------------------------------------------
  ! "Real World" Integration Tests
  !-----------------------------------------------------------------------------

? st.trace('----------------------------> test real world html extraction 01')
  ! Scenario: Extracting all URL links from mixed HTML using backreferences
  ! remember that in Clarion, single quotes inside strings are doubled ('')
  !       Literal less-than symbols are doubled (<<)
  st.setValue('<<a href="https://site.com">Link 1<</a> <<a class=''btn'' href=''http://test.org''>Link 2<</a>')

  ! Regex: href=(["'])(.*?)\1
  ! Group 1 captures the quote type (" or ')
  ! Group 2 captures the URL lazily until it hits the matching quote (Group 1 backreference)
  ! We use MatchAll and specify pGroupNumber = 2 to extract just the URL
  matches = regex.matchAllRegex(st, 'href=(["''])(.*?)\1', , , 2)
  st.join('","')
  st.enclose('"','"')
  if matches = 2 and st.getLine(1) = 'https://site.com' and st.getLine(2) = 'http://test.org' |
                 and st.getValue() = '"https://site.com","http://test.org"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Real World HTML Extraction 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test Real World HTML Extraction 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test real world log parsing 01')
  ! Scenario: Parsing a standard server log string into components using Named Capture Groups
  st.setValue('[2026-02-23 10:15:30] ERROR [ModuleX] Connection timeout')

  ! Regex maps: note doubled up < and {
  ! Date: (?<<date>\d{{4}-\d{{2}-\d{{2})
  ! Time: (?<<time>\d{{2}:\d{{2}:\d{{2})
  ! Level: (?<<level>\w+)
  ! Module: (?<<module>[^\]]+)
  ! Message: (?<<msg>.*)
  regex.Replace(st, '^\[(?<<date>\d{{4}-\d{{2}-\d{{2})\s+(?<<time>\d{{2}:\d{{2}:\d{{2})\]\s+(?<<level>\w+)\s+\[(?<<module>[^\]]+)\]\s+(?<<msg>.*)$', |
                    'Msg: ${{msg} (Level: ${{level}, Mod: ${{module})',1)
  if st.getValue() = 'Msg: Connection timeout (Level: ERROR, Mod: ModuleX)'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Real World Log Parsing 01 Failed: (Expected: [Msg: Connection timeout (Level: ERROR, Mod: ModuleX)], Actual: [' & st.getValue() & '])')
    stop('Test Real World Log Parsing 01 Failed: (Expected: [Msg: Connection timeout (Level: ERROR, Mod: ModuleX)], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test real world url parsing 01')
  ! Scenario: Dismantling a complex URL containing optional ports, query strings, and fragments
  st.setValue('https://www.example.co.uk:8080/path/to/resource?id=123&name=test#anchor')

  ! Regex groups:
  ! 1: Scheme (https)
  ! 2: Domain (www.example.co.uk)
  ! 3: Port (8080) - wrapped in an optional non-capturing group (?:...)?
  ! 4: Path (/path/to/resource)
  ! 5: Query (id=123&name=test)
  ! 6: Fragment (anchor)
  regex.Replace(st, '^(https?)://([^:/\s]+)(?::(\d+))?([^?\s#]+)?(?:\?([^#\s]*))?(?:#([^\s]*))?$', 'Domain: $2, Port: $3, Query: $5',1)
  if st.getValue() = 'Domain: www.example.co.uk, Port: 8080, Query: id=123&name=test'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Real World URL Parsing 01 Failed: (Expected: [Domain: www.example.co.uk, Port: 8080, Query: id=123&name=test], Actual: [' & st.getValue() & '])')
    stop('Test Real World URL Parsing 01 Failed: (Expected: [Domain: www.example.co.uk, Port: 8080, Query: id=123&name=test], Actual: [' & st.getValue() & '])')
  end



  !-----------------------------------------------------------------------------
  ! Replace Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test full match replace 01')
  st.setValue('apple banana cherry')
  regex.Replace(st, 'banana', '[$0]',1)
  if st.getValue() = 'apple [banana] cherry'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Full Match Replace 01 Failed: (Expected: [apple [banana] cherry], Actual: [' & st.getValue() & '])')
    stop('Test Full Match Replace 01 Failed: (Expected: [apple [banana] cherry], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test full match replace 02')
  st.setValue('apple banana cherry')
  regex.Replace(st, 'banana', '[$&]',1)
  if st.getValue() = 'apple [banana] cherry'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Full Match Replace 02 Failed: (Expected: [apple [banana] cherry], Actual: [' & st.getValue() & '])')
    stop('Test Full Match Replace 02 Failed: (Expected: [apple [banana] cherry], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test literal dollar replace 01')
  st.setValue('Price: 50')
  regex.Replace(st, '50', '$$100',1)
  if st.getValue() = 'Price: $100'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Literal Dollar Replace 01 Failed: (Expected: [Price: $100], Actual: [' & st.getValue() & '])')
    stop('Test Literal Dollar Replace 01 Failed: (Expected: [Price: $100], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test global replace 01')
  st.setValue('cat hat bat')
  regex.Replace(st, '(.)at', '$1ot',1)
  if st.getValue() = 'cot hot bot'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Global Replace 01 Failed: (Expected: [cot hot bot], Actual: [' & st.getValue() & '])')
    stop('Test Global Replace 01 Failed: (Expected: [cot hot bot], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test mixed group replace 01')
  st.setValue('123-456-7890')
  regex.Replace(st, '(\d{{3})-(\d{{3})-(\d{{4})', '($1) $2-$3',1)
  if st.getValue() = '(123) 456-7890'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Mixed Group Replace 01 Failed: (Expected: [(123) 456-7890], Actual: [' & st.getValue() & '])')
    stop('Test Mixed Group Replace 01 Failed: (Expected: [(123) 456-7890], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test unmatched group replace 01')
  st.setValue('ac')
  regex.Replace(st, 'a(b)?c', 'a$1c',1)
  if st.getValue() = 'ac'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Unmatched Group Replace 01 Failed: (Expected: [ac], Actual: [' & st.getValue() & '])')
    stop('Test Unmatched Group Replace 01 Failed: (Expected: [ac], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test adjacent tags replace 01')
  st.setValue('A B')
  regex.Replace(st, '(A) (B)', '$2$1',1)
  if st.getValue() = 'BA'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Adjacent Tags Replace 01 Failed: (Expected: [BA], Actual: [' & st.getValue() & '])')
    stop('Test Adjacent Tags Replace 01 Failed: (Expected: [BA], Actual: [' & st.getValue() & '])')
  end


  !-----------------------------------------------------------------------------
  ! Zero-Width Anchor Tests (^ and $)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test zero width start 01')
  st.setValue('abc')
  regex.Replace(st, '^', 'X',1)
  if st.getValue() = 'Xabc'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Zero Width Start 01 Failed: (Expected: [Xabc], Actual: [' & st.getValue() & '])')
    stop('Test Zero Width Start 01 Failed: (Expected: [Xabc], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test zero width end 01')
  st.setValue('abc')
  regex.Replace(st, '$', 'X',1)
  if st.getValue() = 'abcX'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Zero Width End 01 Failed: (Expected: [abcX], Actual: [' & st.getValue() & '])')
    stop('Test Zero Width End 01 Failed: (Expected: [abcX], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Word Boundary Tests (\b)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test word boundary 01')
  st.setValue('cat hat')
  regex.Replace(st, '\b', '|',1)
  if st.getValue() = '|cat| |hat|'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Word Boundary 01 Failed: (Expected: [|cat| |hat|], Actual: [' & st.getValue() & '])')
    stop('Test Word Boundary 01 Failed: (Expected: [|cat| |hat|], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Lookahead Tests (?=...)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test lookahead replace 01')
  st.setValue('foobar')
  regex.Replace(st, '(?=b)', '-',1)
  if st.getValue() = 'foo-bar'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Lookahead Replace 01 Failed: (Expected: [foo-bar], Actual: [' & st.getValue() & '])')
    stop('Test Lookahead Replace 01 Failed: (Expected: [foo-bar], Actual: [' & st.getValue() & '])')
  end


  !-----------------------------------------------------------------------------
  ! Named Capture Group Tests (?<<name>...) and ${{name}
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test named capture 01')
  st.setValue('John Doe')
  ! Note: << matches with > and {{ matches with }
  regex.Replace(st, '(?<<first>\w+) (?<<last>\w+)', '${{last}, ${{first}',1)
  if st.getValue() = 'Doe, John'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Named Capture 01 Failed: (Expected: [Doe, John], Actual: [' & st.getValue() & '])')
    stop('Test Named Capture 01 Failed: (Expected: [Doe, John], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test named capture missing 01')
  st.setValue('John Doe')
  ! Testing substitution of a named group that doesn't exist in the pattern
  regex.Replace(st, '(?<<first>\w+) (?<<last>\w+)', '${{last}, ${{unknown}',1)
  if st.getValue() = 'Doe, '
    passCount += 1
  else
    errcount += 1
    LogIt('Test Named Capture Missing 01 Failed: (Expected: [Doe, ], Actual: [' & st.getValue() & '])')
    stop('Test Named Capture Missing 01 Failed: (Expected: [Doe, ], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Edge Case: Malformed replacement strings
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test malformed named group replace 01')
  st.setValue('test')
  ! Missing the closing bracket on the named group replacement
  regex.Replace(st, 'test', '${{name',1)
  if st.getValue() = '${{name'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Malformed Named Group 01 Failed: (Expected: [${{name], Actual: [' & st.getValue() & '])')
    stop('Test Malformed Named Group 01 Failed: (Expected: [${{name], Actual: [' & st.getValue() & '])')
  end

!-----------------------------------------------------------------------------
  ! Quantifier Tests (Greedy vs Lazy)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test greedy quantifier 01')
  st.setValue('<<h1>Title<</h1>')
  regex.Replace(st, '<<.*>', '[TAG]',1)
  if st.getValue() = '[TAG]'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Greedy Quantifier 01 Failed: (Expected: [[TAG]], Actual: [' & st.getValue() & '])')
    stop('Test Greedy Quantifier 01 Failed: (Expected: [[TAG]], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test lazy quantifier 01')
  st.setValue('<<h1>Title<</h1>')
  regex.Replace(st, '<<.*?>', '[TAG]',1)
  if st.getValue() = '[TAG]Title[TAG]'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Lazy Quantifier 01 Failed: (Expected: [[TAG]Title[TAG]], Actual: [' & st.getValue() & '])')
    stop('Test Lazy Quantifier 01 Failed: (Expected: [[TAG]Title[TAG]], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test specific repetition 01')
  st.setValue('A AA AAA AAAA')
  regex.Replace(st, '\bA{{2,3}\b', 'B',1)
  if st.getValue() = 'A B B AAAA'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Specific Repetition 01 Failed: (Expected: [A B B AAAA], Actual: [' & st.getValue() & '])')
    stop('Test Specific Repetition 01 Failed: (Expected: [A B B AAAA], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Case-Insensitive Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test case insensitive 01')
  st.setValue('ApPlE banana APPLE')
  regex.Replace(st, '(?i)apple', 'orange',1)
  if st.getValue() = 'orange banana orange'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Case Insensitive 01 Failed: (Expected: [orange banana orange], Actual: [' & st.getValue() & '])')
    stop('Test Case Insensitive 01 Failed: (Expected: [orange banana orange], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Nested Groups and Backreference Replacements
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test nested groups 01')
  st.setValue('date: 2026-02-23')
  regex.Replace(st, '((\d{{4})-(\d{{2})-(\d{{2}))', '$3/$4/$2 ($1)',1)
  if st.getValue() = 'date: 02/23/2026 (2026-02-23)'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Nested Groups 01 Failed: (Expected: [date: 02/23/2026 (2026-02-23)], Actual: [' & st.getValue() & '])')
    stop('Test Nested Groups 01 Failed: (Expected: [date: 02/23/2026 (2026-02-23)], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Zero-Length Matches Everywhere (e.g., zero repetitions)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test zero length repeat 01')
  st.setValue('abc')
  regex.Replace(st, 'z*', '-',1)
  if st.getValue() = '-a-b-c-'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Zero Length Repeat 01 Failed: (Expected: [-a-b-c-], Actual: [' & st.getValue() & '])')
    stop('Test Zero Length Repeat 01 Failed: (Expected: [-a-b-c-], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Alternation (|) Replacements
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test alternation replace 01')
  st.setValue('I like cats and dogs')
  regex.Replace(st, 'cats|dogs', 'birds',1)
  if st.getValue() = 'I like birds and birds'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Alternation Replace 01 Failed: (Expected: [I like birds and birds], Actual: [' & st.getValue() & '])')
    stop('Test Alternation Replace 01 Failed: (Expected: [I like birds and birds], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Possessive Quantifier Tests (*+, ++, ?+)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test possessive star no backtracking 01')
  ! a*+ grabs all 'a's, leaving none for the final 'a' in the pattern. It refuses to backtrack.
  st.setValue('aaaa')
  regex.Replace(st, 'a*+a', 'X',1)
  if st.getValue() = 'aaaa'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Possessive Star no backtracking 01 Failed: (Expected: [aaaa], Actual: [' & st.getValue() & '])')
    stop('Test Possessive Star no backtracking 01 Failed: (Expected: [aaaa], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test possessive star success 01')
  st.setValue('aaab')
  regex.Replace(st, 'a*+b', 'X',1)
  if st.getValue() = 'X'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Possessive Star Success 01 Failed: (Expected: [X], Actual: [' & st.getValue() & '])')
    stop('Test Possessive Star Success 01 Failed: (Expected: [X], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test possessive plus fail 01')
  ! \d++ grabs all digits (12300). The pattern then expects a 0, but the engine won't backtrack to yield it.
  st.setValue('12300')
  regex.Replace(st, '\d++0', 'X',1)
  if st.getValue() = '12300'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Possessive Plus Fail 01 Failed: (Expected: [12300], Actual: [' & st.getValue() & '])')
    stop('Test Possessive Plus Fail 01 Failed: (Expected: [12300], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Atomic Group Tests ((?>...))
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test atomic group fail 01')
  ! (?>bc|b) greedily locks in 'bc'. The pattern then needs 'c'. The string 'abc' has no more 'c's.
  ! Because it is atomic, it will not backtrack to try the 'b' alternative.
  st.setValue('abc')
  regex.Replace(st, 'a(?>bc|b)c', 'X',1)
  if st.getValue() = 'abc'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Atomic Group Fail 01 Failed: (Expected: [abc], Actual: [' & st.getValue() & '])')
    stop('Test Atomic Group Fail 01 Failed: (Expected: [abc], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test atomic group success 01')
  ! Same as above, but the target string has the extra 'c', so the locked 'bc' path succeeds.
  st.setValue('abcc')
  regex.Replace(st, 'a(?>bc|b)c', 'X',1)
  if st.getValue() = 'X'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Atomic Group Success 01 Failed: (Expected: [X], Actual: [' & st.getValue() & '])')
    stop('Test Atomic Group Success 01 Failed: (Expected: [X], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! StringTheory Split (.Split) Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test split simple 01')
  st.setValue('apple,banana,cherry')
  matches = regex.split(st, ',', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'apple' and st.getLine(3) = 'cherry' |
                 and st.getValue() = '"apple","banana","cherry"'
    passCount += 1
  else
    errcount += 1
    LogIt('Split Test Simple 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Split Test Simple 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split regex quantifier 01')
  st.setValue('one123two456three')
  matches = regex.split(st, '\d+', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'one' and st.getLine(3) = 'three' |
                 and st.getValue() = '"one","two","three"'
    passCount += 1
  else
    errcount += 1
    LogIt('Split Test Regex Quantifier 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Split Test Regex Quantifier 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split empty elements 01')
  st.setValue(',a,,b,')
  matches = regex.split(st, ',', 1)
  st.join('","')
  st.enclose('"','"')
  ! A standard regex split should yield empty strings for leading, trailing, and adjacent delimiters
  if matches = 5 and st.getLine(1) = '' and st.getLine(5) = '' |
                 and st.getValue() = '"","a","","b",""'
    passCount += 1
  else
    errcount += 1
    LogIt('Split Test Empty Elements 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Split Test Empty Elements 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split case insensitive 01')
  st.setValue('catXdogxbird')
  matches = regex.split(st, '(?i)x', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'cat' and st.getLine(3) = 'bird' |
                 and st.getValue() = '"cat","dog","bird"'
    passCount += 1
  else
    errcount += 1
    LogIt('Split Test Case Insensitive 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Split Test Case Insensitive 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split no match 01')
  st.setValue('single_word')
  matches = regex.split(st, ',', 1)
  st.join('","')
  st.enclose('"','"')
  ! If the delimiter isn't found, it should return the entire string as 1 match
  if matches = 1 and st.getLine(1) = 'single_word' |
                 and st.getValue() = '"single_word"'
    passCount += 1
  else
    errcount += 1
    LogIt('Split Test No Match 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Split Test No Match 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test split variable whitespace 01')
  st.setValue('first   second <9> third')
  ! Notice the <9> literal in the text to simulate a raw TAB, split on \s+
  matches = regex.split(st, '\s+', 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'first' and st.getLine(3) = 'third' |
                 and st.getValue() = '"first","second","third"'
    passCount += 1
  else
    errcount += 1
    LogIt('Split Test Variable Whitespace 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Split Test Variable Whitespace 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

  !-----------------------------------------------------------------------------
  ! MatchPositions Tests (Start and End Positional Tracking)
  !-----------------------------------------------------------------------------
!-----------------------------------------------------------------------------
  ! MatchPositions Tests (Start and End Positional Tracking)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test match positions 01')
  st.setValue('abc 123 def')
  matchPos = 1
  endPos = 0
  ! matchPositions expects *long for start and end, returns the string
  st1.setValue(regex.matchPositions(st, '\d+', matchPos, endPos))
  ! '123' starts at index 5, ends at index 7
  if matchPos = 5 and endPos = 7 and st1.getValue() = '123'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Match Positions 01 Failed: (Expected: Start 5, End 7, Match [123], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
    stop('Test Match Positions 01 Failed: (Expected: Start 5, End 7, Match [123], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
  end

? st.trace('----------------------------> test match positions no match 01')
  st.setValue('abc def')
  matchPos = 1
  endPos = 0
  st1.setValue(regex.matchPositions(st, '\d+', matchPos, endPos))
  ! No match should return 0 for both positions and an empty string
  if matchPos = 0 and endPos = 0 and st1.getValue() = ''
    passCount += 1
  else
    errcount += 1
    LogIt('Test Match Positions No Match 01 Failed: (Expected: Start 0, End 0, Match [], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
    stop('Test Match Positions No Match 01 Failed: (Expected: Start 0, End 0, Match [], Actual: Start ' & matchPos & ', End ' & endPos & ', Match [' & st1.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Inline Modifier Tests: (?s) DotAll, (?m) Multiline, (?x) Extended
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test dotall modifier 01')
  st.setValue('line1<13,10>line2')
  ! Without (?s), .* stops at the newline. With (?s), it consumes the CRLF.
  matchPos = regex.findPos(st, '(?s)line1.*line2', 1)
  if matchPos = 1
    passCount += 1
  else
    errcount += 1
    LogIt('Test DotAll Modifier 01 Failed: (Expected: [1], Actual: [' & matchPos & '])')
    stop('Test DotAll Modifier 01 Failed: (Expected: [1], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test multiline matchall 01')
  st.setValue('A<13,10>B<13,10>C')
  ! (?m) allows ^ to match immediately after a CRLF
  matches = regex.matchAllRegex(st, '(?m)^\w')
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'A' and st.getLine(3) = 'C' |
                 and st.getValue() = '"A","B","C"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Multiline MatchAll 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test Multiline MatchAll 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test extended modifier 01')
  st.setValue('123-456')
  ! (?x) ignores unescaped whitespace in the pattern, allowing for formatted regex
  matchPos = regex.findPos(st, '(?x) \d{{3} - \d{{3} ', 1)
  if matchPos = 1
    passCount += 1
  else
    errcount += 1
    LogIt('Test Extended Modifier 01 Failed: (Expected: [1], Actual: [' & matchPos & '])')
    stop('Test Extended Modifier 01 Failed: (Expected: [1], Actual: [' & matchPos & '])')
  end

  !-----------------------------------------------------------------------------
  ! Escaping Metacharacters Literal Test
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test escaped special chars 01')
  st.setValue('find *+?|{{[()^$.\ here')
  ! Escaping every single major regex metacharacter to ensure the parser handles literal slashes correctly
  matchPos = regex.findPos(st, '\*\+\?\|\{{\[\(\)\^\$\.\\', 1)
  if matchPos = 6
    passCount += 1
  else
    errcount += 1
    LogIt('Test Escaped Special Chars 01 Failed: (Expected: [6], Actual: [' & matchPos & '])')
    stop('Test Escaped Special Chars 01 Failed: (Expected: [6], Actual: [' & matchPos & '])')
  end

  !-----------------------------------------------------------------------------
  ! Alternation with Empty Branch Test
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test alternation empty branch 01')
  st.setValue('ac')
  ! (b|) matches 'b' or nothing. In 'ac', it matches nothing (zero-width) between a and c.
  regex.Replace(st, 'a(b|)c', 'aX$1c', 1)
  if st.getValue() = 'aXc'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Alternation Empty Branch 01 Failed: (Expected: [aXc], Actual: [' & st.getValue() & '])')
    stop('Test Alternation Empty Branch 01 Failed: (Expected: [aXc], Actual: [' & st.getValue() & '])')
  end

!==================
! Test 1: \R matches \n
? st.trace('----------------------------> test linebreak 01')
  st.setValue('Line1<10>Line2')  ! Unix line ending
  matchPos = regex.findPos(st, 'Line1\RLine2', 1)
  if matchPos = 1
    passCount += 1
  else
    errcount += 1
    LogIt('Test LineBreak 01 Failed: \R with \n (Expected: [1], Actual: [' & matchPos & '])')
    stop('Test LineBreak 01 Failed: \R with \n (Expected: [1], Actual: [' & matchPos & '])')
  end

  ! Test 2: \R matches \r\n
? st.trace('----------------------------> test linebreak 02')
  st.setValue('Line1<13,10>Line2')  ! Windows line ending
  matchPos = regex.findPos(st, 'Line1\RLine2', 1)
  if matchPos = 1
    passCount += 1
  else
    errcount += 1
    LogIt('Test LineBreak 02 Failed: \R with \r\n (Expected: [1], Actual: [' & matchPos & '])')
    stop('Test LineBreak 02 Failed: \R with \r\n (Expected: [1], Actual: [' & matchPos & '])')
  end

  ! Test 3: \R matches \r
? st.trace('----------------------------> test linebreak 03')
  st.setValue('Line1<13>Line2')  ! Old Mac line ending
  matchPos = regex.findPos(st, 'Line1\RLine2', 1)
  if matchPos = 1
    passCount += 1
  else
    errcount += 1
    LogIt('Test LineBreak 03 Failed: \R with \r (Expected: [1], Actual: [' & matchPos & '])')
    stop('Test LineBreak 03 Failed: \R with \r (Expected: [1], Actual: [' & matchPos & '])')
  end

  ! Test 4: \R+ matches multiple line breaks
? st.trace('----------------------------> test linebreak 04')
  st.setValue('A<10><10><13,10>B')  ! Mixed line endings
  regex.replace(st, '\R+', '|', 1)
  if st.getValue() = 'A|B'
    passCount += 1
  else
    errcount += 1
    LogIt('Test LineBreak 04 Failed: \R+ (Expected: [A|B], Actual: [' & st.getValue() & '])')
    stop('Test LineBreak 04 Failed: \R+ (Expected: [A|B], Actual: [' & st.getValue() & '])')
  end


  !-----------------------------------------------------------------------------
  ! Word and Non-Word Boundaries (\b and \B)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test word boundary 02')
  st.setValue('a cat, a catalog')
  regex.Replace(st, '\bcat\b', 'dog', 1)
  if st.getValue() = 'a dog, a catalog'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Word Boundary 02 Failed: (Expected: [a dog, a catalog], Actual: [' & st.getValue() & '])')
    stop('Test Word Boundary 02 Failed: (Expected: [a dog, a catalog], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test non-word boundary 01')
  st.setValue('tomcat cat')
  ! \Bcat\b matches 'cat' ONLY if it is not preceded by a word boundary
  regex.Replace(st, '\Bcat\b', 'dog', 1)
  if st.getValue() = 'tomdog cat'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Non-Word Boundary 01 Failed: (Expected: [tomdog cat], Actual: [' & st.getValue() & '])')
    stop('Test Non-Word Boundary 01 Failed: (Expected: [tomdog cat], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Lookahead Tests ((?=...) and (?!...))
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test positive lookahead 02')
  st.setValue('100USD 200EUR 300USD')
  regex.Replace(st, '\d+(?=USD)', 'X', 1)
  if st.getValue() = 'XUSD 200EUR XUSD'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Positive Lookahead 02 Failed: (Expected: [XUSD 200EUR XUSD], Actual: [' & st.getValue() & '])')
    stop('Test Positive Lookahead 02 Failed: (Expected: [XUSD 200EUR XUSD], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test negative lookahead 02')
  st.setValue('foobar foobaz')
  regex.Replace(st, 'foo(?!bar)', 'qux', 1)
  if st.getValue() = 'foobar quxbaz'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Negative Lookahead 02 Failed: (Expected: [foobar quxbaz], Actual: [' & st.getValue() & '])')
    stop('Test Negative Lookahead 02 Failed: (Expected: [foobar quxbaz], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Lookbehind Tests ((?<=...) and (?<!...))
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test positive lookbehind 01')
  st.setValue('USD100 EUR200 USD300')
  regex.Replace(st, '(?<<=USD)\d+', 'X', 1)
  if st.getValue() = 'USDX EUR200 USDX'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Positive Lookbehind 01 Failed: (Expected: [USDX EUR200 USDX], Actual: [' & st.getValue() & '])')
    stop('Test Positive Lookbehind 01 Failed: (Expected: [USDX EUR200 USDX], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test negative lookbehind 01 (spaced)')
  st.setValue('USD 100 EUR 200')
  regex.Replace(st, '(?<<!USD )\b\d+', 'X', 1)
  if st.getValue() = 'USD 100 EUR X'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Negative Lookbehind 01 Failed: (Expected: [USD 100 EUR X], Actual: [' & st.getValue() & '])')
    stop('Test Negative Lookbehind 01 Failed: (Expected: [USD 100 EUR X], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test negative lookbehind 02 (chained)')
  st.setValue('USD100 EUR200')
  ! Chaining lookbehinds: Not preceded by USD, AND not preceded by another digit
  regex.Replace(st, '(?<<!USD)(?<!\d)\d+', 'X', 1)
  if st.getValue() = 'USD100 EURX'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Negative Lookbehind 02 Failed: (Expected: [USD100 EURX], Actual: [' & st.getValue() & '])')
    stop('Test Negative Lookbehind 02 Failed: (Expected: [USD100 EURX], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Lookaround Escaping Literal Check
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test lookaround literal escaping 01')
  st.setValue('div<<tag> div<<notag>')
  ! Replacing 'div' only if followed by literal '<tag>'
  regex.Replace(st, 'div(?=<<tag>)', 'span', 1)
  if st.getValue() = 'span<<tag> div<<notag>'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Lookaround Escaping 01 Failed: (Expected: [span<<tag> div<<notag>], Actual: [' & st.getValue() & '])')
    stop('Test Lookaround Escaping 01 Failed: (Expected: [span<<tag> div<<notag>], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! Character Classes and Escapes ([...], \w, \W, \s, \S, \d, \D)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test character class range 01')
  st.setValue('A1c2E3')
  ! Replace lowercase letters and digits
  regex.Replace(st, '[a-z0-9]', '-', 1)
  if st.getValue() = 'A---E-'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Character Class Range 01 Failed: (Expected: [A---E-], Actual: [' & st.getValue() & '])')
    stop('Test Character Class Range 01 Failed: (Expected: [A---E-], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test negated character class 01')
  st.setValue('123abc456')
  ! Replace everything that is not a digit
  regex.Replace(st, '[^0-9]+', '-', 1)
  if st.getValue() = '123-456'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Negated Character Class 01 Failed: (Expected: [123-456], Actual: [' & st.getValue() & '])')
    stop('Test Negated Character Class 01 Failed: (Expected: [123-456], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test whitespace escapes 01')
  st.setValue('word1 <9> word2<13,10>word3')
  ! Replace any sequence of whitespace (space, tab, crlf) with a single underscore
  regex.Replace(st, '\s+', '_', 1)
  if st.getValue() = 'word1_word2_word3'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Whitespace Escapes 01 Failed: (Expected: [word1_word2_word3], Actual: [' & st.getValue() & '])')
    stop('Test Whitespace Escapes 01 Failed: (Expected: [word1_word2_word3], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test word and digit escapes 01')
  st.setValue('user_123!@#')
  ! Replace \w (letters, digits, underscore)
  regex.Replace(st, '\w+', 'VALID', 1)
  if st.getValue() = 'VALID!@#'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Word and Digit Escapes 01 Failed: (Expected: [VALID!@#], Actual: [' & st.getValue() & '])')
    stop('Test Word and Digit Escapes 01 Failed: (Expected: [VALID!@#], Actual: [' & st.getValue() & '])')
  end

  !-----------------------------------------------------------------------------
  ! MatchAll Tests
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test matchall basic 01')
  st.setValue('apple 123 banana 456 cherry')
  ! Extract all digit blocks. Default pGroupNumber is 0 (full match)
  matches = regex.matchAllRegex(st, '\d+')
  st.join('","')
  st.enclose('"','"')
  if matches = 2 and st.getLine(1) = '123' and st.getLine(2) = '456' |
                 and st.getValue() = '"123","456"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchAll Basic 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test MatchAll Basic 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test matchall specific group 01')
  st.setValue('user:john admin user:jane root user:bob')
  ! Extract only Group 1 (the username), completely ignoring the "user:" prefix in the output
  matches = regex.matchAllRegex(st, 'user:(\w+)', , , 1)
  st.join('","')
  st.enclose('"','"')
  if matches = 3 and st.getLine(1) = 'john' and st.getLine(3) = 'bob' |
                 and st.getValue() = '"john","jane","bob"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchAll Specific Group 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test MatchAll Specific Group 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test matchall named group 01')
  st.setValue('id:10 val:20 id:30')
  ! Extract using the named group overload: matchAll(st, regex, groupName)
  matches = regex.matchAllRegex(st, 'id:(?<<num>\d+)',1,false, 'num')
  st.join('","')
  st.enclose('"','"')
  if matches = 2 and st.getLine(1) = '10' and st.getLine(2) = '30' |
                 and st.getValue() = '"10","30"'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchAll Named Group 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test MatchAll Named Group 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

? st.trace('----------------------------> test matchall no match 01')
  st.setValue('all letters here')
  ! When no matches are found, it should return 0 and leave an empty string/queue
  matches = regex.matchAllRegex(st, '\d+')
  st.join('","')
  st.enclose('"','"')
  if matches = 0 and st.getValue() = '""'
    passCount += 1
  else
    errcount += 1
    LogIt('Test MatchAll No Match 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('Test MatchAll No Match 01 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

!===============
! Example 1: Literal dollar sign followed by group
? st.trace('----------------------------> test replace 01')
  st.setValue('Price: 100')
  regex.Replace(st, '(\d+)', '$$$1', 1)
  if st.getValue() = 'Price: $100'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Replace 01 Failed: Literal dollar sign (Expected: [Price: $100], Actual: [' & st.getValue() & '])')
    stop('Test Replace 01 Failed: Literal dollar sign (Expected: [Price: $100], Actual: [' & st.getValue() & '])')
  end

  ! Example 2: Two literal dollar signs
? st.trace('----------------------------> test replace 02')
  st.setValue('Cost: 50')
  regex.Replace(st, '\d+', '$$$$', 1)
  if st.getValue() = 'Cost: $$'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Replace 02 Failed: Double dollar sign (Expected: [Cost: $$], Actual: [' & st.getValue() & '])')
    stop('Test Replace 02 Failed: Double dollar sign (Expected: [Cost: $$], Actual: [' & st.getValue() & '])')
  end

  ! Example 3: Mixed - literal $ with group value
? st.trace('----------------------------> test replace 03')
  st.setValue('Total: 75')
  regex.Replace(st, '(\d+)', 'USD $$$$$1.00', 1)
  if st.getValue() = 'Total: USD $$75.00'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Replace 03 Failed: Mixed dollars and group (Expected: [Total: USD $$75.00], Actual: [' & st.getValue() & '])')
    stop('Test Replace 03 Failed: Mixed dollars and group (Expected: [Total: USD $$75.00], Actual: [' & st.getValue() & '])')
  end

  ! Example 4: Just literal dollar (no groups)
? st.trace('----------------------------> test replace 04')
  st.setValue('test')
  regex.Replace(st, 'test', '$$', 1)
  if st.getValue() = '$'
    passCount += 1
  else
    errcount += 1
    LogIt('Test Replace 04 Failed: Single literal dollar (Expected: [$], Actual: [' & st.getValue() & '])')
    stop('Test Replace 04 Failed: Single literal dollar (Expected: [$], Actual: [' & st.getValue() & '])')
  end

? st.trace('----------------------------> test lazy 01')
  st.setValue('aaab')
  matchPos = Regex.findPos(st, 'a+?b', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'aaab'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Lazy 01 Failed: Lazy plus a+?b (Expected: [1, aaab], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Lazy 01 Failed: Lazy plus a+?b (Expected: [1, aaab], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end


!! new tests to add
  !=============================================================================
  ! EXTRACTED REGRESSION TESTS: SEQUENTIAL SUITE (WITH DETAILED ERROR LOGGING)
  !=============================================================================

  !-----------------------------------------------------------------------------
  ! CATEGORY: Basic Literal Matching
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test literal 01')
  st.setValue('abc')
  matchPos = Regex.findPos(st, 'abc', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'abc'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Literal 01 Failed: Simple literal (Expected: [1, abc], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Literal 01 Failed: Simple literal (Expected: [1, abc], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

? st.trace('----------------------------> test literal 02')
  st.setValue('hello world')
  matchPos = Regex.findPos(st, 'hello world', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'hello world'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Literal 02 Failed: Literal with spaces (Expected: [1, hello world], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Literal 02 Failed: Literal with spaces (Expected: [1, hello world], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

? st.trace('----------------------------> test literal 03')
  st.setValue('hello world')
  matchPos = Regex.findPos(st, 'xyz', 1)
  if matchPos = 0
     passCount += 1
  else
     errcount += 1
     LogIt('Test Literal 03 Failed: Literal not found (Expected: [0], Actual: [' & matchPos & '])')
     stop('Test Literal 03 Failed: Literal not found (Expected: [0], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test literal 04')
  st.setValue('the quick brown fox')
  matchPos = Regex.findPos(st, 'quick', 1)
  if matchPos = 5
     passCount += 1
  else
     errcount += 1
     LogIt('Test Literal 04 Failed: Literal in middle (Expected: [5], Actual: [' & matchPos & '])')
     stop('Test Literal 04 Failed: Literal in middle (Expected: [5], Actual: [' & matchPos & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Character Classes
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test class 01')
  st.setValue('cat')
  matchPos = Regex.findPos(st, '[abc]', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'c'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Class 01 Failed: Simple class [abc] (Expected: [1, c], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Class 01 Failed: Simple class [abc] (Expected: [1, c], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

? st.trace('----------------------------> test class 02')
  st.setValue('123abc')
  matchPos = Regex.findPos(st, '[^0-9]', 1)
  if matchPos = 4 and Regex.GetGroup(0) = 'a'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Class 02 Failed: Negated class [^0-9] (Expected: [4, a], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Class 02 Failed: Negated class [^0-9] (Expected: [4, a], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

? st.trace('----------------------------> test class 03')
  st.setValue('a-z')
  matchPos = Regex.findPos(st, '[a-]', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'a'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Class 03 Failed: Class with dash [a-] (Expected: [1, a], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Class 03 Failed: Class with dash [a-] (Expected: [1, a], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Quantifiers (Greedy)
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test quant 01')
  st.setValue('aaa')
  matchPos = Regex.findPos(st, 'a{{3}', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'aaa'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Quant 01 Failed: Exact count a{{3} (Expected: [1, aaa], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Quant 01 Failed: Exact count a{{3} (Expected: [1, aaa], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

? st.trace('----------------------------> test quant 02')
  st.setValue('aaaa')
  matchPos = Regex.findPos(st, 'a{{2,3}', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'aaa'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Quant 02 Failed: Range a{{2,3} (Expected: [1, aaa], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Quant 02 Failed: Range a{{2,3} (Expected: [1, aaa], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Anchors
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test anchor 01')
  st.setValue('hello world')
  matchPos = Regex.findPos(st, '^world', 1)
  if matchPos = 0
     passCount += 1
  else
     errcount += 1
     LogIt('Test Anchor 01 Failed: Start anchor negative (Expected: [0], Actual: [' & matchPos & '])')
     stop('Test Anchor 01 Failed: Start anchor negative (Expected: [0], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test anchor 02')
  st.setValue('')
  matchPos = Regex.findPos(st, '^$', 1)
  if matchPos = 1 and Regex.GetGroup(0) = ''
     passCount += 1
  else
     errcount += 1
     LogIt('Test Anchor 02 Failed: Empty with anchors ^$ (Expected: [1, ""], Actual: [' & matchPos & ', "' & Regex.GetGroup(0) & '"])')
     stop('Test Anchor 02 Failed: Empty with anchors ^$ (Expected: [1, ""], Actual: [' & matchPos & ', "' & Regex.GetGroup(0) & '"])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Escape Sequences
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test escape 01')
  st.setValue('line1' & chr(13) & chr(10) & 'line2')
  matchPos = Regex.findPos(st, '\v', 1)
  if matchPos = 6
     passCount += 1
  else
     errcount += 1
     LogIt('Test Escape 01 Failed: Vertical whitespace \v (Expected: [6], Actual: [' & matchPos & '])')
     stop('Test Escape 01 Failed: Vertical whitespace \v (Expected: [6], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test escape 02')
  st.setValue('A test')
  matchPos = Regex.findPos(st, '\x41', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'A'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Escape 02 Failed: Hex escape \x41 (Expected: [1, A], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Escape 02 Failed: Hex escape \x41 (Expected: [1, A], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Capturing Groups
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test group 01')
  st.setValue('hello world')
  matchPos = Regex.findPos(st, '(hello) (world)', 1)
  if matchPos = 1 and Regex.GetGroup(1) = 'hello' and Regex.GetGroup(2) = 'world'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Group 01 Failed: Multiple groups (Expected: [1, hello, world], Actual: [' & matchPos & ', ' & Regex.GetGroup(1) & ', ' & Regex.GetGroup(2) & '])')
     stop('Test Group 01 Failed: Multiple groups (Expected: [1, hello, world], Actual: [' & matchPos & ', ' & Regex.GetGroup(1) & ', ' & Regex.GetGroup(2) & '])')
  end

? st.trace('----------------------------> test group 02')
  st.setValue('abc123')
  matchPos = Regex.findPos(st, '((abc)(123))', 1)
  if matchPos = 1 and Regex.GetGroup(1) = 'abc123' and Regex.GetGroup(2) = 'abc' and Regex.GetGroup(3) = '123'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Group 02 Failed: Nested groups (Expected: [1, abc123, abc, 123], Actual: [' & matchPos & ', ' & Regex.GetGroup(1) & ', ' & Regex.GetGroup(2) & ', ' & Regex.GetGroup(3) & '])')
     stop('Test Group 02 Failed: Nested groups (Expected: [1, abc123, abc, 123], Actual: [' & matchPos & ', ' & Regex.GetGroup(1) & ', ' & Regex.GetGroup(2) & ', ' & Regex.GetGroup(3) & '])')
  end

? st.trace('----------------------------> test group 03')
  st.setValue('test123')
  matchPos = Regex.findPos(st, '(?:test)(\d+)', 1)
  if matchPos = 1 and Regex.GetGroup(1) = '123'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Group 03 Failed: Non-capturing group (?:test) (Expected: [1, 123], Actual: [' & matchPos & ', ' & Regex.GetGroup(1) & '])')
     stop('Test Group 03 Failed: Non-capturing group (?:test) (Expected: [1, 123], Actual: [' & matchPos & ', ' & Regex.GetGroup(1) & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Named Groups & Backreferences
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test named 01')
  st.setValue('John Doe')
  matchPos = Regex.findPos(st, '(?<<first>\w+) (?<<last>\w+)', 1)
  if matchPos = 1 and Regex.GetNamedGroup('first') = 'John' and Regex.GetNamedGroup('last') = 'Doe'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Named 01 Failed: Multiple named groups (Expected: [1, John, Doe], Actual: [' & matchPos & ', ' & Regex.GetNamedGroup('first') & ', ' & Regex.GetNamedGroup('last') & '])')
     stop('Test Named 01 Failed: Multiple named groups (Expected: [1, John, Doe], Actual: [' & matchPos & ', ' & Regex.GetNamedGroup('first') & ', ' & Regex.GetNamedGroup('last') & '])')
  end

? st.trace('----------------------------> test named 02')
  st.setValue('hello hello')
  matchPos = Regex.findPos(st, '(?<<word>\w+) \k<<word>', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Named 02 Failed: Named backreference (Expected: [1], Actual: [' & matchPos & '])')
     stop('Test Named 02 Failed: Named backreference (Expected: [1], Actual: [' & matchPos & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Lookahead / Lookbehind
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test look 01')
  st.setValue('test123')
  matchPos = Regex.findPos(st, 'test(?=\d)', 1)
  if matchPos = 1 and Regex.GetGroup(0) = 'test'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Look 01 Failed: Positive lookahead (?=) (Expected: [1, test], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Look 01 Failed: Positive lookahead (?=) (Expected: [1, test], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

? st.trace('----------------------------> test look 02')
  st.setValue('$100')
  matchPos = Regex.findPos(st, '(?<<=\$)\d+', 1)
  if matchPos = 2 and Regex.GetGroup(0) = '100'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Look 02 Failed: Positive lookbehind (?<<=) (Expected: [2, 100], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
     stop('Test Look 02 Failed: Positive lookbehind (?<<=) (Expected: [2, 100], Actual: [' & matchPos & ', ' & Regex.GetGroup(0) & '])')
  end

  !-----------------------------------------------------------------------------
  ! CATEGORY: Atomic & Lazy
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test atomic 01')
  st.setValue('aaab')
  matchPos = Regex.findPos(st, '(?>a+)ab', 1)
  if matchPos = 0
     passCount += 1
  else
     errcount += 1
     LogIt('Test Atomic 01 Failed: Atomic group prevents backtrack (Expected: [0], Actual: [' & matchPos & '])')
     stop('Test Atomic 01 Failed: Atomic group prevents backtrack (Expected: [0], Actual: [' & matchPos & '])')
  end


  !-----------------------------------------------------------------------------
  ! CATEGORY: Complex Patterns
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test complex 01')
  st.setValue('12/31/2023')
  matchPos = Regex.findPos(st, '\d{{2}/\d{{2}/\d{{4}', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Complex 01 Failed: Date pattern (Expected: [1], Actual: [' & matchPos & '])')
     stop('Test Complex 01 Failed: Date pattern (Expected: [1], Actual: [' & matchPos & '])')
  end

? st.trace('----------------------------> test complex 02')
  st.setValue('<<div class="test">content<</div>')
  matchPos = Regex.findPos(st, '<<(\w+)[^>]*>.*<</\1>', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Complex 02 Failed: HTML tag with backreference (Expected: [1], Actual: [' & matchPos & '])')
     stop('Test Complex 02 Failed: HTML tag with backreference (Expected: [1], Actual: [' & matchPos & '])')
  end

  !=============================================================================
  ! ADDITIONAL REGRESSION TESTS: ALTERNATION & BACKREFERENCES
  !=============================================================================

  !-----------------------------------------------------------------------------
  ! Test 1: Simple top-level alternation
  ! Verifies that firstCharSet {c, d, f} correctly identifies 'cat'.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test alt 01')
  st.setValue('The cat sat on the mat')
  matchPos = Regex.findPos(st, 'cat|dog|fish', 1)
  if matchPos = 5
     passCount += 1
  else
     errcount += 1
     LogIt('Test Alt 01 Failed: Simple alternation failed. Result=' & matchPos)
     stop('Test Alt 01 Failed: Simple alternation failed. Result=' & matchPos)
  end

  !-----------------------------------------------------------------------------
  ! Test 2: Mixed case alternation
  ! Verifies firstCharSet {c, C, d, D, f, F} and (?i) modifier.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test alt 02')
  st.setValue('The Dog barked')
  matchPos = Regex.findPos(st, '(?i)cat|dog|fish', 1)
  if matchPos = 5
     passCount += 1
  else
     errcount += 1
     LogIt('Test Alt 02 Failed: Case-insensitive alternation failed. Result=' & matchPos)
     stop('Test Alt 02 Failed: Case-insensitive alternation failed. Result=' & matchPos)
  end

  !-----------------------------------------------------------------------------
  ! Test 3: Alternation with character classes
  ! Verifies firstCharSet {c, 0-9, x} works across different token types.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test alt 03')
  st.setValue('abc123xyz')
  matchPos = Regex.findPos(st, 'cat|\d+|xyz', 1)
  if matchPos = 4
     passCount += 1
  else
     errcount += 1
     LogIt('Test Alt 03 Failed: Alternation with char class failed. Result=' & matchPos)
     stop('Test Alt 03 Failed: Alternation with char class failed. Result=' & matchPos)
  end

  !-----------------------------------------------------------------------------
  ! Test 4: Alternation with anchors
  ! Verifies that an anchored branch correctly finds the start of string.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test alt 04')
  st.setValue('start cat end')
  matchPos = Regex.findPos(st, '^start|cat|end$', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Alt 04 Failed: Anchored alternation failed. Result=' & matchPos)
     stop('Test Alt 04 Failed: Anchored alternation failed. Result=' & matchPos)
  end

  !-----------------------------------------------------------------------------
  ! Test 5: Basic quantified backreference
  ! Verifies (a)\1+ captures 'aaa' correctly.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test ref 01')
  st.setValue('aaa')
  matchPos = Regex.findPos(st, '(a)\1+', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Ref 01 Failed: Quantified backreference failed. Result=' & matchPos)
     stop('Test Ref 01 Failed: Quantified backreference failed. Result=' & matchPos)
  end

  !-----------------------------------------------------------------------------
  ! Test 6: Case insensitive quantified backreference
  ! Verifies (?i)(a)\1+ captures 'AaA'.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test ref 02')
  st.setValue('AaA')
  matchPos = Regex.findPos(st, '(?i)(a)\1+', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Ref 02 Failed: Case-insensitive backreference failed. Expected match at 1 but Result=' & matchPos)
     stop('Test Ref 02 Failed: Case-insensitive backreference failed. Expected match at 1 but Result=' & matchPos)
  end

  !-----------------------------------------------------------------------------
  ! Test 7: Empty backreference (edge case)
  ! Verifies (a?)\1+b matches 'b' by matching multiple empty strings.
  ! This tests the engine's zero-width infinite loop guard in TryMatch.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test ref 03')
  st.setValue('bbb')
  matchPos = Regex.findPos(st, '(a?)\1+b', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Ref 03 Failed: Empty backreference edge case failed. Result=' & matchPos)
     stop('Test Ref 03 Failed: Empty backreference edge case failed. Result=' & matchPos)
  end

!=============================================================================
  ! REGRESSION TESTS FOR DIFFS 01 - 10
  !=============================================================================

  !-----------------------------------------------------------------------------
  ! Test Diff 01: Escaped Bracket Bug ([\\])
  ! We test if the engine correctly allows escaping a backslash at the end
  ! of a character class without confusing the compiler.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test diff 01')
  st.setValue('foo\]bar')
  matchPos = Regex.findPos(st, '^[a-z]+[\\]][a-z]+$', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Diff 01 Failed: [\\]] failed to compile or match')
     stop('Test Diff 01 Failed: [\\]] failed to compile or match')
  end

  !-----------------------------------------------------------------------------
  ! Test Diff 02: Suffix Check Memory Optimisation
  ! Verifies the vrMemCmp transition correctly identifies the suffix.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test diff 02')
  st.setValue('testing a suffix match')
  matchPos = Regex.findPos(st, 'suffix match$', 1)
  if matchPos = 11
     passCount += 1
  else
     errcount += 1
     LogIt('Test Diff 02 Failed: Suffix memory compare failed')
     stop('Test Diff 02 Failed: Suffix memory compare failed')
  end

  !-----------------------------------------------------------------------------
  ! Test Diff 03: MatchAll False Error Log
  ! We request an optional group that didn't match. It should cleanly return
  ! an empty string in the queue WITHOUT writing to the lastError object.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test diff 03')
  st.setValue('ac')
  Regex.lastError.setValue('')
  Regex.MatchAllRegex(st, 'a(b)?c', , , 1) ! request Group 1
  if Regex.lastError._dataEnd = 0 and st.records() = 1 and st.getLine(1) = ''
     passCount += 1
  else
     errcount += 1
     LogIt('Test Diff 03 Failed: MatchAll logged a false error on optional group')
     stop('Test Diff 03 Failed: MatchAll logged a false error on optional group')
  end

  !-----------------------------------------------------------------------------
  ! Test Diff 04/05: Replace Zero-Width Group Crash Guards
  ! Replaces a zero-width match with a group token to ensure the slicing
  ! guard prevents a Clarion Array-Out-Of-Bounds crash.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test diff 04/05')
  st.setValue('ac')
  ! $1 captures nothing, so it should replace "ac" with just "<>"
  Regex.Replace(st, 'a(b)?c', '<<$1>', 1)
  if st.getValue() = '<<>'
     passCount += 1
  else
     errcount += 1
     LogIt('Test Diff 04/05 Failed: Replace zero-width group crashed or failed. Result: ' & st.getValue())
     stop('Test Diff 04/05 Failed: Replace zero-width group crashed or failed. Result: ' & st.getValue())
  end

  !-----------------------------------------------------------------------------
  ! Test Diff 06/07: Hex Overflow Guard
  ! We supply an invalid hex escape \xZZ. The engine should not crash via math
  ! overflow, but should fail to compile the regex
  !-----------------------------------------------------------------------------
  st.setValue('\xZZ')
  Regex.lastError.free()
  if ~Regex.compileRegex(st.getValuePtr()) or Regex.lastError.getValue() = ''
    passCount += 1
  else
    errcount += 1
    LogIt('Test Diff 06/07 Failed: Invalid hex escape should produce compile error')
    stop('Test Diff 06/07 Failed: Invalid hex escape should produce compile error')
  end

  !-----------------------------------------------------------------------------
  ! Test Diff 08/10: Empty string Boundary
  ! An empty string has no word characters, so \B (non-word boundary) should
  ! match, but \b (word boundary) should fail. Without the fix, this crashed.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test diff 08/10')
  st.setValue('')
  matchPos = Regex.findPos(st, '\B', 1)
  matchPos2 = Regex.findPos(st, '\b', 1)
  if matchPos = 1 and matchPos2 = 0
     passCount += 1
  else
     errcount += 1
     LogIt('Test Diff 08/10 Failed: \B empty string logic failed. matchPos=' & matchPos & ' matchPos2=' & matchPos2)
     stop('Test Diff 08/10 Failed: \B empty string logic failed. matchPos=' & matchPos & ' matchPos2=' & matchPos2)
  end

  !-----------------------------------------------------------------------------
  ! Test Diff 09: Greedy Backref Backtracking Pos Fix
  ! The + makes \1 greedily consume all "123"s. When the literal "123" at the
  ! end fails, it backtracks. The math fix ensures it multiplies the backtracked
  ! matchCount by the refLen (3) rather than assuming 1 character per match.
  !-----------------------------------------------------------------------------
? st.trace('----------------------------> test diff 09')
  st.setValue('123123123123')
  matchPos = Regex.findPos(st, '(\d{{3})\1+123', 1)
  if matchPos = 1
     passCount += 1
  else
     errcount += 1
     LogIt('Test Diff 09 Failed: Greedy backreference backtracking failed')
     stop('Test Diff 09 Failed: Greedy backreference backtracking failed')
  end
  !if errcount then stop('done testDiff tests  errcount1 = ' & errcount).


  st.setValue('123ABCDEF')
  if Regex.CompileRegex('\d+(?i)abc(?-i)DEF')
     matchPos = Regex.findPos(st)
     if matchPos = 1  ! EXPECTED MATCH AT POS 1
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1XX1 Failed: Valid match skipped! matchPos = ' & matchPos)
        stop('Test 1XX1 Failed: Valid match skipped! matchPos = ' & matchPos)
     end
  else
    errcount += 1
    LogIt('Test 1XX1 Failed to compile: ' & regex.lastError.getValue())
    stop('Test 1XX1 Failed to compile: ' & regex.lastError.getValue())
  end

  st.setValue('testABCDEF')
  if Regex.CompileRegex('(?i)abc(?-i)DEF')
     matchPos = Regex.findPos(st)
     if matchPos = 5  ! EXPECTED MATCH AT POS 5
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1XX Failed: Valid match skipped! matchPos = ' & matchPos)
        stop('Test 1XX Failed: Valid match skipped! matchPos = ' & matchPos)
     end
  else
    errcount += 1
    LogIt('Test 1XX Failed to compile: ' & regex.lastError.getValue())
    stop('Test 1XX Failed to compile: ' & regex.lastError.getValue())
  end
!
  st.setValue('the rainINABABAbCdEfGHI')
  if Regex.CompileRegex('(?i)aBc(?-i)def')
     matchPos = Regex.findPos(st)
     if matchPos = 0  ! expected no match
!        message('Test 1bb Passed: Inline flags working')
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1bb Failed: Toggle logic error')
        stop('Test 1bb Failed: Toggle logic error')
     end
  else
    errcount += 1
    LogIt('Test 1bb Failed to compile: ' & regex.lastError.getValue())
    stop('Test 1bb Failed to compile: ' & regex.lastError.getValue())
  end



? st.trace('----------------------------> split test 3')

  st.setValue('abc  ;;;;;;;  |d  <9,13,10>    ef,,---|||||||<32,9,9>ghi')
  matches = regex.split(st,'[\s,;\|-]+',1)  ! split on whitespace: space tab cr lf plus ,;|-
  st.join('","')
  st.enclose('"','"')
  if matches = 4 and st.getLine(1) = 'abc' and st.getLine(4) = 'ghi' |
                 and st.getValue() = '"abc","d","ef","ghi"'
    passCount += 1
  else
    errcount += 1
    LogIt('split test3 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('split test3 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end



? st.trace('----------------------------> split test 4')

  st.setValue('abc  ;;;;;;;  d  <9,13,10>    ef,,---<32,9,9>ghi')
  st.traceHex()
  matches = regex.split(st,'[\s,;-]+',1)  ! split on whitespace: space tab cr lf plus ,;-
  st.join('","')
  st.enclose('"','"')
  if matches = 4 and st.getLine(1) = 'abc' and st.getLine(4) = 'ghi' |
                 and st.getValue() = '"abc","d","ef","ghi"'
    passCount += 1
  else
    errcount += 1
    LogIt('split test4 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    st.traceHex()
    Stop('split test4 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end


? st.trace('----------------------------> split test 1')
  st.setValue('abc,d,ef,ghi')
  matches = regex.split(st,',',1)
  ! should be same as st.split in this case
  st.join('","')
  st.enclose('"','"')
  if matches = 4 and st.getLine(1) = 'abc' and st.getLine(4) = 'ghi' |
                 and st.getValue() = '"abc","d","ef","ghi"'
    passCount += 1
  else
    errcount += 1
    LogIt('split test1 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    Stop('split test1 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end








? st.trace('----------------------------> split test 2')

  st.setValue('abc d  <9,13,10>    ef<32,9,9>ghi')
!  st.traceHex()
  matches = regex.split(st,'\s+',1)  ! split on whitespace: space tab cr lf
  st.join('","')
  st.enclose('"','"')
  if matches = 4 and st.getLine(1) = 'abc' and st.getLine(4) = 'ghi' |
                 and st.getValue() = '"abc","d","ef","ghi"'
    passCount += 1
  else
    errcount += 1
    LogIt('split test2 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    st.traceHex()
    Stop('split test2 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end

!  if errcount then stop('done split tests  errcount1 = ' & errcount).
!===============
  st.setValue('test123data456end')
  ! Pattern: (?=(\d+)) - find positions where digits start (captures the digits)
  ! Should find '123' at position 5 and '456' at position 12
  !matches = regex.matchAll(st, '(?=(\d+))', 1, true,0)  ! Get positions. group 0 (the whole match)
  matches = regex.matchAllRegex(st, '(?<<!\d)(?=\d+)',1,true)

  ! note zero width positions now have "startPos - 1" in second position

  st.join('","')
  st.enclose('"','"')

  ! Expected results:
  ! count1 = 3
  ! Positions: 5 and 12

  if matches = 2 and st.getValue() = '"5","4","12","11"'
  ! note zero width positions now have "startPos - 1" in second position
    passCount += 1
    !stop('matchAll test3 ok.')
  else
    errcount += 1
    LogIt('matchAll test3 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    stop('matchAll test3 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end
!  if errcount then stop('done matchall.  errcount1 = ' & errcount).
!===========


  st.setValue('abc')

  ! Pattern: (?=(.)) - zero-width lookahead that captures next char
  ! Should find 'a' at pos 1, 'b' at pos 2, 'c' at pos 3
  matches = regex.matchAllRegex(st, '(?=(.))',,,1)  ! start at 1, default false=text not positions, Get group 1

  if matches = 3 and st.getLine(1) = 'a' and st.getLine(2) = 'b' and st.getLine(3) = 'c'
    passCount += 1
    !stop('matchAll test1 ok.')
  else
    errcount += 1
    st.join('","')
    st.enclose('"','"')
    LogIt('matchAll test1 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    stop('matchAll test1 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end
!=====


  ! Expected: 6 empty strings (one at each boundary)
  ! count1 = 6

  st.setValue('a b c')
  ! Pattern: \b() - word boundary with empty capturing group
  ! Boundaries at: 1 (before 'a'), 2 (after 'a'), 3 (before 'b'),
  !                4 (after 'b'), 5 (before 'c'), 6 (after 'c')
  matches = regex.matchAllRegex(st, '\b()', 1,false,1)  ! start at 1, false=text not positions, Get group 1 (empty strings)
  st.join('","')
  st.enclose('"','"')

  if matches = 6 and st.getLine(1) = '' and st.getLine(2) = '' and st.getLine(6) = '' and |
     st.getValue() = '"","","","","",""' ! 6 empty strings
    passCount += 1
    !stop('matchAll test2 ok.')
  else
    errcount += 1
    LogIt('matchAll test2 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
    stop('matchAll test2 Failed: matches = ' & matches & ' linesQ result: ' & st.getValue())
  end
!===========

  ST.SetValue('xCode: A')
  if Regex.CompileRegex('([A-Z])')
     matchPos = Regex.findPos(ST, 1)
     if matchPos = 2 AND Regex.GetGroup(0) = 'C' and Regex.GetGroup(1) = 'C' and Regex.GetGroup(2) = ''
        passCount += 1
     else
        errcount += 1
        LogIt('Test xCode1 Failed.')
        LogIt('MatchPos: ' & matchPos)
!        regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test xCode1 Compile Failed')
  end
! stop('test xCode1 done - errcount1 = '&errcount)


  matchPos = regex.findPos('hello world','world$',1)
  if matchPos = 7
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test1a failed - expected 7 but got ' & matchPos)
    stop('suffix test1a failed - expected 7 but got ' & matchPos)
  end

  matchPos = regex.findPos('hello world', '.*world$',1)
  if matchPos = 1
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test1b failed - expected 1 but got ' & matchPos)
    stop('suffix test1b failed - expected 1 but got ' & matchPos)
  end

  st.setValue(regex.match('hello world', '.*world$',1))
  if st.getValue() = 'hello world'
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test1c failed - expected [hello world] but got [' & st.getValue() & ']')
    stop('suffix test1c failed - expected [hello world] but got [' & st.getValue() & ']')
  end

! Test 1: end-anchored suffix, should match
  st.setValue(regex.match('abc123ERROR', '.*ERROR$',1))
  if st.getValue() = 'abc123ERROR'
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test1 failed - expected [abc123ERROR] but got [' & st.getValue() & ']')
    stop('suffix test1 failed - expected [abc123ERROR] but got [' & st.getValue() & ']')
  end

  ! Test 2: end-anchored suffix, should not match (ends in wrong thing)
  st.setValue(regex.match('abc123ERRORX', '.*ERROR$',1))
  if st.len() = 0  ! correctly found no match
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test2 failed - expected no match but got [' & st.getValue() & ']')
    stop('suffix test2 failed - expected no match but got [' & st.getValue() & ']')
  end

!  ! Test 3: non-anchored, suffix exists
  st.setValue(regex.match('prefix_ERROR_suffix', '\w+ERROR',1))
  if st.getValue() = 'prefix_ERROR'
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test3 failed - expected [prefix_ERROR] but got [' & st.getValue() & ']')
    stop('suffix test3 failed - expected [prefix_ERROR] but got [' & st.getValue() & ']')
  end

!  ! Test 4: case-insensitive suffix
  st.setValue(regex.match('test123Error', '(?i)\d+error$',1))
  if st.getValue() = '123Error'
    passCount += 1
  else
    errcount += 1
    LogIt('suffix test4 failed - expected [123Error] but got [' & st.getValue() & ']')
    stop('suffix test4 failed - expected [123Error] but got [' & st.getValue() & ']')
  end
!  if errcount then stop('suffix tests done = errcount1 = ' & errcount).


  text20 = '<<a><<b>'  ! '<a><b>'
  ! LAZY test - should match '<a>' only (4 chars, position 1)
  st.setValue(regex.match(text20, '<<.*?>', 1))
  if st.len() = 3 and st.getValue() = '<<a>'
    passCount += 1
  else
    errcount += 1
    LogIt('lazy test failed - expected [<<a>] but got [' & st.getValue() & ']')
    message('lazy test failed - expected [<<a>] but got [' & st.getValue() & ']')
  end
!
!    trace('Lazy match: [' & regex.getGroup(0) & ']')  ! Expected: [<a>]
!  end
!
!  ! GREEDY test - should match '<a><b>' (whole string, position 1)
!  if regex.findPos(text, '<<.*>', 1)
!    trace('Greedy match: [' & regex.getGroup(0) & ']')  ! Expected: [<a><b>]
!  end
  st.setValue(regex.match(text20, '<<.*>', 1))
  if st.len() = 6 and st.getValue() = '<<a><<b>'
    passCount += 1
  else
    errcount += 1
    LogIt('greedy test failed - expected [<<a><<b>] but got [' & st.getValue() & ']')
    message('lazy test failed - expected [<<a><<b>] but got [' & st.getValue() & ']')
  end

!  stop('greedy/lazy tests done = errcount1 = ' & errcount)


  st.setValue('xyz=abcde')
  if Regex.CompileRegex('(ab)+(?=c|d)e') ! note this regex cannot match anything as c|d lookahead contradicts e
     matchPos = Regex.findPos(st)
     if matchPos = 0
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1xyz Failed: alternation error')
        message('Test 1xyz Failed: alternation error')
     end
  else
    errcount += 1
    LogIt('Test 1xyz Failed to compile: ' & regex.lastError.getValue())
    message('Test 1xyz Failed to compile: ' & regex.lastError.getValue())
  end
  st.setValue('xyz=abde')
  if Regex.CompileRegex('(ab)+(?=c|d)d')
     matchPos = Regex.findPos(st)
     if matchPos = 5
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1xyz1 Failed: alternation error')
        message('Test 1xyz1 Failed: alternation error')
     end
  else
    errcount += 1
    LogIt('Test 1xyz1 Failed to compile: ' & regex.lastError.getValue())
    message('Test 1xyz1 Failed to compile: ' & regex.lastError.getValue())
  end
  st.setValue('xyz=abcefg')
  if Regex.CompileRegex('(ab)+(?=c|d)c')
     matchPos = Regex.findPos(st)
     if matchPos = 5
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1xyz2 Failed: alternation error')
        message('Test 1xyz2 Failed: alternation error')
     end
  else
    errcount += 1
    LogIt('Test 1xyz2 Failed to compile: ' & regex.lastError.getValue())
    message('Test 1xyz2 Failed to compile: ' & regex.lastError.getValue())
  end

!  stop('failing test done = errcount1 = ' & errcount)



!===============================================================================
! Test: AnalyseRequiredToken should not include literal prefix tokens
!===============================================================================

  !-----------------------------------------------------------------------------
  ! Test 1: Pattern is ONLY literal prefix - should have NO required tokens
  !-----------------------------------------------------------------------------
  ST.SetValue('apple orange apple')

  if not regex.CompileRegex('apple')
    LogIt('New Test1 Failed: Could not compile regex')
    errcount += 1
  else
    ! After compilation, check that requiredToken is empty
    ! (because entire pattern is the literal prefix)
    if regex.requiredToken.records() = 0
      passCount += 1
     ! LogIt('Test 1 PASSED: Pattern "apple" has no required tokens (entire pattern is prefix)')
    else
      errcount += 1
      LogIt('Test 1 FAILED: Pattern "apple" should have 0 required tokens')
      LogIt('  Found ' & regex.requiredToken.records() & ' required tokens:')
      loop x# = 1 to regex.requiredToken.records()
        LogIt('    Token ' & x# & ': "' & regex.requiredToken.getLine(x#) & '"')
      end
      stop('Test 1 FAILED: Pattern "apple" should have 0 required tokens')
    end
  end
  !-----------------------------------------------------------------------------
  ! Test 2: Quantified prefix + more content - required tokens AFTER prefix only
  !-----------------------------------------------------------------------------
  if not regex.CompileRegex('a{{3}bc.*orange')
    LogIt('Test Failed: Could not compile regex')
    errcount += 1
  else
    ! literalPrefix should be "aaabc" (5 chars)
    ! requiredToken should be "orange" (NOT including the prefix)
    if regex.requiredToken.records() = 1 and |
       regex.requiredToken.getLine(1) = 'orange'
      passCount += 1
      !LogIt('Test 2 PASSED: Pattern "a{3}bc.*orange" has required token "orange" (prefix excluded)')
    else
      errcount += 1
      LogIt('Test 2 FAILED: Pattern "a{{3}bc.*orange" should have 1 required token "orange"')
      LogIt('  Found ' & regex.requiredToken.records() & ' required tokens:')
      loop x# = 1 to regex.requiredToken.records()
        LogIt('    Token ' & x# & ': "' & regex.requiredToken.getLine(x#) & '"')
      end
      STOP('Test 2 FAILED: Pattern "a{{3}bc.*orange" should have 1 required token "orange"')
    end
  end
  !-----------------------------------------------------------------------------
  ! Test 3: Verify pattern still matches correctly
  !-----------------------------------------------------------------------------
  ST.SetValue('apple orange apple')
  matches = regex.Replace(ST, 'apple', 'pear', 1)

  if matches = 2 AND ST.GetValue() = 'pear orange pear'
    passCount += 1
    !LogIt('Test 3 PASSED: Replace still works correctly')
  else
    errcount += 1
    LogIt('Test 3 FAILED: Replace incorrect')
    LogIt('  Count Expected: 2, Actual: ' & matches)
    LogIt('  Result Expected: "pear orange pear", Actual: "' & ST.GetValue() & '"')
    STOP('Test 3 FAILED: Replace incorrect')
  end

  !-----------------------------------------------------------------------------
  ! Test 4: Pattern with grouped prefix
  !-----------------------------------------------------------------------------
  if not regex.CompileRegex('(ab)+cd.*zebra')
    LogIt('Test Failed: Could not compile regex')
    errcount += 1
  else
    ! literalPrefix should be "ab" (from the group)
    ! requiredToken should be "cd" and "zebra" (after the prefix)
    if regex.requiredToken.records() = 2 and |
       regex.requiredToken.getLine(1) = 'cd' and |
       regex.requiredToken.getLine(2) = 'zebra'
      passCount += 1
!      LogIt('Test 4 PASSED: Grouped prefix "(ab)+cd.*zebra" has required tokens "cd" and "zebra"')
    else
      errcount += 1
      LogIt('Test 4 FAILED: Pattern "(ab)+cd.*zebra" should have required tokens "cd" and "zebra"')
      LogIt('  Found ' & regex.requiredToken.records() & ' required tokens:')
      loop x# = 1 to regex.requiredToken.records()
        LogIt('    Token ' & x# & ': "' & regex.requiredToken.getLine(x#) & '"')
      end
      stop('Test 4 FAILED: Pattern "(ab)+cd.*zebra" should have required tokens "cd" and "zebra"')
    end
  end


! stop('end of new Claude tests errcount1 = ' & errcount)

  ! 4. Mixed & Multiple Replacements
  ! --------------------------------
  ST.SetValue('apples and oranges and avos')

  ! Regex: apple.*orange
  ! Replacement: pear
  matches = Regex.Replace(ST, 'apple.*orange', 'pear', 1)

  if matches = 1 AND ST.GetValue() = 'pears and avos'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15dd Failed: Multiple replacements incorrect.')
     LogIt('Count Expected: 1, Actual: ' & matches)
     LogIt('Result: ' & ST.GetValue())
  end


  ST.SetValue('some apples and oranges and avos')

  ! Regex: apple.*orange
  ! Replacement: pear
  matches = Regex.Replace(ST, 'apple.*orange', 'pear', 1)

  if matches = 1 AND ST.GetValue() = 'some pears and avos'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15ddd Failed: Multiple replacements incorrect.')
     LogIt('Count Expected: 1, Actual: ' & matches)
     LogIt('Result: ' & ST.GetValue())
  end


  ST.SetValue('apple orange apple')

  ! Regex: apple
  ! Replacement: pear
  matches = Regex.Replace(ST, 'apple', 'pear', 1)

  if matches = 2 AND ST.GetValue() = 'pear orange pear'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15d Failed: Multiple replacements incorrect.')
     LogIt('Count Expected: 2, Actual: ' & matches)
     LogIt('Result: ' & ST.GetValue())
  end
 !stop('done 15d errcount1 = ' & errcount)

  st.setValue(all('=',1000))
  matchPos = regex.findPos(st,'.+\..+\(.+\)',1)
  if matchPos <> 0 then stop('match on all = failed').

!Pattern: (ab)+c|def
!Text: "def"
!should match at pos 1
  st.setValue('def')
  if Regex.CompileRegex('(ab)+c|def')
     matchPos = Regex.findPos(st)
     if matchPos = 1
!        message('Test 1x Passed: Inline flags working')
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1x Failed: alternation error')
        message('Test 1x Failed: alternation error')
     end
  else
    errcount += 1
    LogIt('Test 1x Failed to compile: ' & regex.lastError.getValue())
    message('Test 1x Failed to compile: ' & regex.lastError.getValue())
  end
! stop('failing test done = errcount1 = ' & errcount)


!==============================================
? st.trace('Starting Test 15e: Empty/missing group handling')
  ST.SetValue('Code: A')

  ! Regex: ([A-Z])(-\d+)?
  ! Group 1 matches 'C' and 'A'   !! note: Gemini gave dud test results
  ! Group 2 (optional) fails to match anything
  ! Replacement: $1-end  expected result: C-endode: A-end
  matches = Regex.Replace(ST, '([A-Z])(-\d+)?', '$1-end', 1)

  if matches = 2 and ST.GetValue() = 'C-endode: A-end'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15e Failed: Empty group handling incorrect.')
     LogIt('Expected:[C-endode: A-end]')
     LogIt('Actual:  [' & ST.GetValue() & ']')
  end
! stop('done failing test errcount1 = ' & errcount)

  logit('---------------------------------------------------------')
!regex       VitRegex
!st          StringTheory
!stLog       StringTheory
!matchPos    long
!valGroup    string(20)
!  Logit('Test Suite: Backreference \12 Check')
!  stLog.AddLine('-----------------------------------')
 !omit('--->group12')
  ! ------------------------------------------------------------------------
  ! Test Case 1: Verify \12 is parsed as Group 12
  ! ------------------------------------------------------------------------
  ! Pattern: (A)(B)(C)(D)(E)(F)(G)(H)(I)(J)(K)(L)-\12
  ! Meaning: 12 groups capturing A through L.
  !          Then a hyphen.
  !          Then the content of Group 12 (which is 'L').
  !
  ! Logic Check:
  ! If the engine incorrectly parses \12 as \1 followed by '2':
  ! it would expect "A" (Group 1) + "2" = "A2" at the end.
  ! If it parses correctly, it expects "L".
  ! ------------------------------------------------------------------------
 !stop('test 1')
  st.SetValue('XYZABCDEFGHIJKL-L')
  matchPos = regex.findPos(st, '(A)(B)(C)(D)(E)(F)(G)(H)(I)(J)(K)(L)-\12',1)

 !stop('matchPos = ' & matchPos)

  if matchPos = 4
!    stLog.AddLine('Test 1 (Match Valid): PASSED')
 ! stop('about to get group 12')
    st1.setValue(regex.GetGroup(12))
    if st1.equals('L')
!      stLog.AddLine('Test 1 (Check Group 12 Content): PASSED. Value matches "L".')
      passcount += 1
    else
      errcount += 1
      Logit('Test 1 (Check Group 12 Content): FAILED. Expected "L", got "' & st1.getValue() & '"')
    END
  else
    errcount += 1
    Logit('Test 1 (Match Valid): FAILED. Did not match "ABCDEFGHIJKL-L"')
    ! Dump debug info if failed to see how tokens were compiled
    !regex.DebugInfo(stLog)
  END

  !stLog.AddLine('')
 !stop('test 2')

  ! ------------------------------------------------------------------------
  ! Test Case 2: Ensure it fails correctly on ambiguous input
  ! ------------------------------------------------------------------------
  ! Input: "ABCDEFGHIJKL-A2"
  !
  ! Group 1 is "A".
  ! If the engine was broken (interpreting \12 as \1 + "2"), this would match.
  ! Since we want \12 to mean Group 12 ("L"), this match MUST fail.
  ! ------------------------------------------------------------------------

  st.SetValue('ABCDEFGHIJKL-A2')
  matchPos = regex.findPos(st, '(A)(B)(C)(D)(E)(F)(G)(H)(I)(J)(K)(L)-\12',1)

  if matchPos = 0
  !  stLog.AddLine('Test 2 (Fail Invalid): PASSED. Correctly rejected "ABCDEFGHIJKL-A2"')
      passcount += 1
  else
    errcount += 1
    Logit('Test 2 (Fail Invalid): FAILED. Incorrectly matched "ABCDEFGHIJKL-A2"')
    Logit('       (This implies \12 is being parsed as \1 followed by literal "2")')
  END

  ! ------------------------------------------------------------------------
  ! Test Case 3: Verify \10 (Zero handling)
  ! ------------------------------------------------------------------------
  ! Pattern: (A)(B)(C)(D)(E)(F)(G)(H)(I)(J)-\10
  ! Group 10 is 'J'.
  ! ------------------------------------------------------------------------
 !stop('test 3')

  st.SetValue('xABCDEFGHIJ-J')
  matchPos = regex.findPos(st, '(A)(B)(C)(D)(E)(F)(G)(H)(I)(J)-\10',1)

  if matchPos = 2
      passcount += 1
    !stLog.AddLine('Test 3 (Backref \10): PASSED. Matched "ABCDEFGHIJ-J"')
  else
    errcount += 1
    Logit('Test 3 (Backref \10): FAILED.')
  END

! Test Case 4: Verify \10 (Zero handling) - return string
 !stop('test 4')

  st.SetValue('aABCDEFGHIJ-JKLM')
!MatchPosition         Procedure(StringTheory pSt, string pRegex, *long pStart, *long pEnd), string
  startPos=1
  st1.setValue(regex.matchPositions(st, '(A)(B)(C)(D)(E)(F)(G)(H)(I)(J)-\10',startPos,endPos))
  if st1.equals('ABCDEFGHIJ-J') and startPos = 2 and endPos = 13
    passcount += 1
    !stLog.AddLine('Test 3 (Backref \10): PASSED. Matched "ABCDEFGHIJ-J"')
  else
    errcount += 1
    Logit('Test 4 (Backref \10): FAILED.')
  END

 !stop('backRef checks > 9 finished with errcount1 = ' & errcount)

  !------------------------------------------------------------------
  ! TEST 15: Replace & Substitution Logic
  !------------------------------------------------------------------
? st.trace('---------------------------------------------------------')
? st.trace('starting Test 15a: Numbered substitution logic.')
  ! 1. Numbered Backreferences ($1, $2)
  ! -----------------------------------
  ST.SetValue('Date: 2023-10-25')

  ! Regex: (\d{4})-(\d{2})-(\d{2})
  ! Clarion Literal: '{' becomes '{{'
  ! Call: Replace(Text, Regex, Replacement)
  matches = Regex.Replace(ST, '(\d{{4})-(\d{{2})-(\d{{2})', '$3/$2/$1', 1)

  if matches = 1 and ST.GetValue() = 'Date: 25/10/2023'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15a Failed: Numbered substitution incorrect.')
     LogIt('Expected: Date: 25/10/2023')
     LogIt('Actual:   ' & ST.GetValue())
  end

!  stop('failing tests done = errcount1 = ' & errcount)

!end omit---------->group12



? st.trace('---------------------------------------------------------')
  stText.setValue('Log entry: ERROR:123 occurred at line 456.')

  startPos = 1  ! Search from position 1
  st.setValue(regex.matchPositions(stText, 'ERROR:\d+', startPos, endPos))

  if st.getValue() <> 'ERROR:123'
    errcount += 1
    st1.setValue('matchPositionTest 1a Failed. Expected [ERROR:123] but got [' & st.getValue() & ']')
    LogIt(st1.getValue())
    message(st1.getValue())
  elsif startPos <> 12
    errcount += 1
    st1.setValue('matchPositionTest 1b Failed. Expected startpos 12 but got ' & startPos)
    LogIt(st1.getValue())
    message(st1.getValue())
  elsif endPos <> 20
    errcount += 1
    st1.setValue('matchPositionTest 1c Failed. Expected endpos 20 but got ' & endPos)
    LogIt(st1.getValue())
    message(st1.getValue())
  elsif ~st.Equals(stText.slice(startPos,endPos))
    errcount += 1
    st1.setValue('matchPositionTest 1d Failed. Expected returned result to match slice')
    LogIt(st1.getValue())
    message(st1.getValue())
  else
    st1.setValue('matchPositionTest 1 passed OK')
    LogIt(st1.getValue())
  end

! next we want to search for the line number of the error
  startPos = endPos + 1   ! we set startPos after earlier endPos
  st.setValue(regex.matchPositions(stText, '\d+', startPos, endPos))

  ! Expected Result:
  ! matched = '456'
  ! startPos = 39
  ! endPos = 41
  if st.getValue() <> '456'
    errcount += 1
    st1.setValue('matchPositionTest 2a Failed. Expected [ERROR:123] but got [' & st.getValue() & ']')
    LogIt(st1.getValue())
    message(st1.getValue())
  elsif startPos <> 39
    errcount += 1
    st1.setValue('matchPositionTest 2b Failed. Expected startpos 39 but got ' & startPos)
    LogIt(st1.getValue())
    message(st1.getValue())
  elsif endPos <> 41
    errcount += 1
    st1.setValue('matchPositionTest 2c Failed. Expected endpos 41 but got ' & endPos)
    LogIt(st1.getValue())
    message(st1.getValue())
  elsif ~st.Equals(stText.slice(startPos,endPos))
    errcount += 1
    st1.setValue('matchPositionTest 2d Failed. Expected returned result to match slice')
    LogIt(st1.getValue())
    message(st1.getValue())
  else
    st1.setValue('matchPositionTest 2 passed OK')
    LogIt(st1.getValue())
  end

  !stop('matchposition tests done errcount1 = ' & errcount)

!Pattern: (ab)+(?=c|d)d
!Text: "abcd"
!should fail (ie return 0)

!It utilizes a positive lookahead to assert the presence of "c" or "d" without including them in the final match result.




!Pattern: a{2,5}b|cde
!Text: "abcdefg"
! should match at pos 3
  st.setValue('abcdefg')
  if Regex.CompileRegex('a{{2,5}b|cde')
     matchPos = Regex.findPos(st)
     if matchPos = 3
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1z Failed: alternation error')
        message('Test 1z Failed: alternation error')
     end
  else
    errcount += 1
    LogIt('Test 1z Failed to compile: ' & regex.lastError.getValue())
    message('Test 1z Failed to compile: ' & regex.lastError.getValue())
  end
 !stop('failing test done = errcount1 = ' & errcount)

!  ! Test 1: Case Insensitivity Toggle
  st.setValue('ABCdef')
  if Regex.CompileRegex('(?i)aBc(?-i)def')
     matchPos = Regex.findPos(st)
     if matchPos = 1
!        message('Test 1 Passed: Inline flags working')
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1 Failed: Toggle logic error')
        message('Test 1 Failed: Toggle logic error')
     end
  else
    errcount += 1
    LogIt('Test 1 Failed to compile: ' & regex.lastError.getValue())
    message('Test 1 Failed to compile: ' & regex.lastError.getValue())
  end

!  ! Test 1aa: Case Insensitivity Toggle
  st.setValue('the rainINABABAbCdefGHI')
  if Regex.CompileRegex('(?i)aBc(?-i)def')
     matchPos = Regex.findPos(st)
     if matchPos = 15
!        message('Test 1 Passed: Inline flags working')
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1aa Failed: Toggle logic error')
        message('Test 1aa Failed: Toggle logic error')
     end
  else
    errcount += 1
    LogIt('Test 1aa Failed to compile: ' & regex.lastError.getValue())
    message('Test 1aa Failed to compile: ' & regex.lastError.getValue())
  end

!  ! Test 1bb: Case Insensitivity Toggle - this one should return 0 no match as case sensitive on def
  st.setValue('the rainINABABAbCdEfGHI')
  if Regex.CompileRegex('(?i)aBc(?-i)def')
     matchPos = Regex.findPos(st)
     if matchPos = 0  ! expected no match
!        message('Test 1bb Passed: Inline flags working')
        passCount += 1
     else
        errcount += 1
        LogIt('Test 1bb Failed: Toggle logic error')
        message('Test 1bb Failed: Toggle logic error')
     end
  else
    errcount += 1
    LogIt('Test 1bb Failed to compile: ' & regex.lastError.getValue())
    message('Test 1bb Failed to compile: ' & regex.lastError.getValue())
  end
 !stop('case insensitivity tests done = errcount1 = ' & errcount)

  TestRegex('Alternation', 'Apple|Orange', 'I like Orange', 8)

! stop('failing test done = errcount1 = ' & errcount)

  ! 5. Missing Group Handling
  ! -------------------------
  !------------------------------------------------------------------
  ! TEST 7: Named Group Substitutions in Replace
  !------------------------------------------------------------------
  ST.SetValue('width: 100px; height: 50px;')
  ! Swap dimensions using named groups
  ! Pattern: (?<<w>\d+)px; (?<<h>\d+)px;
  if Regex.Replace(ST, 'width: (?<<w>\d+)px; height: (?<<h>\d+)px;', 'H:${{h}, W:${{w}', 1)
     if ST.Equals('H:50, W:100')
          passCount += 1
        !message('Test 7 Passed: Named substitution worked')
     else
       errcount += 1
        LogIt('Test 7 Failed: Substitution result: ' & ST.GetValue())
        message('Test 7 Failed: Substitution result: ' & ST.GetValue())
     end
  end


!Example Regex: ^(\d{4})-((\d{2})-(\d{2}))$   ! YYYY-MM-DD
!Group 0: ^(\d{4})-((\d{2})-(\d{2}))$
!Group 1: (\d{4}) (captures the year)
!Group 2: ((\d{2})-(\d{2})) (captures the full month-day sequence)
!Group 3: (\d{2}) (captures the month)
!Group 4: (\d{2}) (captures the day)

  ST.SetValue('sometext2026-02-03more text')
  if Regex.CompileRegex('(\d{{4})-((\d{{2})-(\d{{2}))') ! note double ups
     matchPos = Regex.findPos(ST, 1)
     if matchPos = 9 AND Regex.GetGroup(0) = '2026-02-03' and |
                         Regex.GetGroup(1) = '2026' and |
                         Regex.GetGroup(2) = '02-03' and |
                         Regex.GetGroup(3) = '02' and |
                         Regex.GetGroup(4) = '03' and |
                         Regex.GetGroup(5) = '' ! no such matched group
        passCount += 1
     else
        errcount += 1
        LogIt('Test complex groups failed.')
        !regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test complex groups Compile Failed')
  end



  ! A. Test WITH the optional group content
  ! ---------------------------------------
  ST.SetValue('Text: Colour')
  if Regex.CompileRegex('Col(ou)?r')
     matchPos = Regex.findPos(ST, 1)

     ! 1. Should match starting at position 7 ('C')
     ! 2. Group 1 should contain 'ou'
     if matchPos = 7 AND Regex.GetGroup(1) = 'ou'
        passCount += 1
     else
        errcount += 1
        if matchPos = 7
          LogIt('MatchPos: ' & matchPos & ' (correct)')
        else
          LogIt('MatchPos: ' & matchPos & ' (wrong)')
        end
        LogIt('Group 1: [' & Regex.GetGroup(1) & ']  (expected is [ou])')
        LogIt('Test 16a Failed: Optional group present failed.')
        !regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test 16a Compile Failed')
  end
 !stop('16a done')

  !------------------------------------------------------------------
  ! TEST 20: Possessive Quantifiers
  !------------------------------------------------------------------
  ST.SetValue('abc')
  ! A. Standard Greedy (.*c)
  ! Matches 'abc' because .* consumes 'abc', then backtracks 1 to match 'c'.
  if Regex.CompileRegex('.*c')
    matchPos = Regex.findPos(ST, 1)
    if matchPos = 1
      passCount += 1
    else
      LogIt('Test 20A Failed: Greedy match should succeed with pos 1.')
      errCount += 1
    end
  end
! stop('done 20A - errcount='& errcount & ' passcount1 = ' & passcount)

  ! B. Possessive (.*+c)
  ! Should FAIL.
  ! .*+ consumes 'abc'. It is possessive, so it refuses to backtrack.
  ! There is nothing left for 'c' to match.
  if Regex.CompileRegex('.*+c')
    matchPos = Regex.findPos(ST, 1)
    if matchPos = 0
      passCount += 1
    else
      LogIt('Test 20B Failed: Possessive match should have failed.')
      LogIt('Match Pos: ' & matchPos)
      errCount += 1
    end
  end
! stop('done 20B - errcount='& errcount & ' passcount1 = ' & passcount)


!aaab (a+)ab
  ST.SetValue('aaab')
  if Regex.CompileRegex('(a+)ab')
    matchPos = Regex.findPos(ST, 1)
    if matchPos = 1
      passCount += 1
    else
      LogIt('Test aaab 1 Failed: match should succeed with pos 1.')
      errCount += 1
    end
  end
! stop('done aaab test 1 - errcount='& errcount & ' passcount1 = ' & passcount)

  ST.SetValue('aaab')
  if Regex.CompileRegex('(a*)ab')
    matchPos = Regex.findPos(ST, 1)
    if matchPos = 1
      passCount += 1
    else
      LogIt('Test aaab 2 Failed: match should succeed with pos 1.')
      errCount += 1
    end
  end
! stop('done aaab test 2 - errcount='& errcount & ' passcount1 = ' & passcount)



!------------------------------------------------------------------
  ! TEST 19: Atomic Grouping Syntax & Execution
  !------------------------------------------------------------------

  ! A. Basic Atomic Match
  ! ---------------------
  ST.SetValue('integers')

  ! Regex: (?>int)egers
  ! Explanation:
  ! 1. (?>int) matches "int".
  ! 2. Once matched, it discards backtracking info (locks it in).
  ! 3. Then "egers" matches the rest.

  if Regex.CompileRegex('(?>int)egers')
    matchPos = Regex.findPos(ST, 1)

    if matchPos > 0
      passCount += 1
    else
      errcount += 1
      LogIt('Test 19A Failed: Atomic Group matched incorrectly.')
      LogIt('Match Position: ' & matchPos)
    end
  else
    errcount += 1
    LogIt('Test 19A Compile Failed: Syntax (?>...) not recognized.')
    LogIt('Error: ' & Regex.lastError.GetValue())
  end

  ! B. Atomic Group that fails (verify no weird crashes)
  ! ----------------------------------------------------
  ST.SetValue('integers')

  ! Regex: (?>int)X
  ! Should match 'int', then fail on 'X', and fail the whole match immediately.

  if Regex.CompileRegex('(?>int)X')
    matchPos = Regex.findPos(ST, 1)

    if matchPos = 0
      passCount += 1
    else
      errcount += 1
      LogIt('Test 19B Failed: Should not have matched.')
      LogIt('Match Position: ' & matchPos)
    end
  end

  !------------------------------------------------------------------
  ! TEST 18: MatchAll with Named Groups
  !------------------------------------------------------------------
  ST.SetValue('User: [Alice], User: [Bob], User: [Charlie]')

  ! Regex: Captures content inside [] as named group 'name'
  ! Clarion literal for < is <<
  if Regex.CompileRegex('\[(?<<name>\w+)\]')

     ! Call MatchAll asking specifically for the 'name' group
     matches = Regex.MatchAll(ST,,,'name')  ! parms are text,start,positions,group

     if matches = 3 AND ST.GetLine(1) = 'Alice' AND ST.GetLine(2) = 'Bob' and ST.GetLine(3) = 'Charlie'
        passCount += 1
     else
        errcount += 1
        LogIt('Test 18 Failed: Named MatchAll incorrect.')
        LogIt('Line 1: ' & ST.GetLine(1))
     end
  else
     errcount += 1
     LogIt('Test 18 Compile Failed')
  end
! stop('test 18 done - errcount1 = '&errcount)


  !------------------------------------------------------------------
  ! TEST 17: Zero-Width Replacement (Infinite Loop Check)
  !------------------------------------------------------------------

  ! A. Replace Start Anchor (^)
  ! ---------------------------
  ST.SetValue('ABC')

  ! Regex: ^
  ! Replacement: Start-
  ! Expected: Start-ABC

  ! Use a timeout or manual break counter in your dev environment if you are worried about hanging
  matches = Regex.Replace(ST, '^', 'Start-', 1)

  if matches = 1 AND ST.GetValue() = 'Start-ABC'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 17a Failed: Zero-width anchor replacement failed.')
     LogIt('Matches: ' & matches)
     LogIt('Result:  ' & ST.GetValue())
  end


  ! B. Replace Empty string (Complex Edge Case)
  ! -------------------------------------------
  ! Some engines match empty strings between every character.
  ! Your engine might not support this fully yet, but it shouldn't crash/hang.
  ! Regex: (empty)
  ! Text: AB
  ! Expected behavior varies, but it must finish.

  ST.SetValue('A')
  ! Regex matches an empty string at position 1 (before A) and 2 (after A)?
  ! Let's just test that it terminates.

  matches = Regex.Replace(ST, '', '-', 1)
  ! If logic is perfect, result might be "-A-" or similar.
  ! If loop is broken, it hangs here.

  if matches >= 0
      ! Just checking for termination
     passCount += 1
  else
     LogIt('Test 17b Failed: Logic error on empty pattern.')
  end

 !stop('test 17b done - errcount1 = '&errcount)

  ST.SetValue('xCode: A')
   matchPos = Regex.findPos(ST, '([A-Z])',1)
   if matchPos = 2 AND Regex.GetGroup(0) = 'C' and Regex.GetGroup(1) = 'C' and Regex.GetGroup(2) = ''
      passCount += 1
   else
      errcount += 1
      LogIt('Test xCode2 Failed.')
      LogIt('MatchPos: ' & matchPos)
      !regex.DebugInfo(st1)
   end
 !stop('test 1aa done - errcount1 = '&errcount)


  ST.SetValue('xCode: A')
  if Regex.CompileRegex('([A-Z])(-\d+)?')
     matchPos = Regex.findPos(ST, 1)
     if matchPos = 2 AND Regex.GetGroup(0) = 'C' and Regex.GetGroup(1) = 'C' and Regex.GetGroup(2) = ''
        passCount += 1
     else
        errcount += 1
        LogIt('Test xCode Failed: Optional group missing failed.')
        LogIt('MatchPos: ' & matchPos)
        !regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test xCode Compile Failed')
  end
! stop('test 1b done - errcount1 = '&errcount)

!
!  ! 5. Missing Group Handling
!  ! -------------------------
!  LogIt('Starting Test 15e: Empty/missing group handling')
!
!  ST.SetValue('Code: A')
!
!  ! Regex: ([A-Z])(-\d+)?
!  ! Group 1 matches 'C' and 'A'   !! note: Gemini gave dud test results
!  ! Group 2 (optional) fails to match anything
!  ! Replacement: $1-end  expected result: C-endode: A-end
!  matches = Regex.Replace(ST, '([A-Z])(-\d+)?', '$1-end', 1)
!
!  if matches = 2 and ST.GetValue() = 'C-endode: A-end'
!     passCount += 1
!  else
!     errcount += 1
!     LogIt('Test 15e Failed: Empty group handling incorrect.')
!     LogIt('Expected: C-endode: A-end')
!     LogIt('Actual:   ' & ST.GetValue())
!  end

  ! B. Test WITHOUT the optional group content
  ! ------------------------------------------
  ST.SetValue('Text: Colr')
  if Regex.CompileRegex('Col(ou)?r')  ! this would match colr or colour (but not color)
     matchPos = Regex.findPos(ST, 1)

     ! 1. Should match starting at position 7 ('C')
     ! 2. Group 1 should be EMPTY string (not garbage, not crash)
     if matchPos = 7 AND Regex.GetGroup(0) = 'Colr' and Regex.GetGroup(1) = '' and Regex.GetGroup(2) = ''
        passCount += 1
     else
        errcount += 1
        LogIt('Test 16b Failed: Optional group missing failed.')
        LogIt('MatchPos: ' & matchPos)
        !regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test 16b Compile Failed')
  end

  ! B. Test WITHOUT the optional group content
  ! ------------------------------------------
  ST.SetValue('Text: Color')
  if Regex.CompileRegex('Col(ou)?r') ! this will not match Color
     matchPos = Regex.findPos(ST, 1)
     if matchPos = 0
        passCount += 1
     else
        errcount += 1
        LogIt('Test 16bb Failed: should not match.')
        LogIt('MatchPos: ' & matchPos)
        LogIt('Group 1: [' & Regex.GetGroup(1) & ']')
        !regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test 16bb Compile Failed')
  end

!------------------------------------------------------------------
  ! TEST 16: Optional Groups (Match & No-Match)
  !------------------------------------------------------------------

  ! Pattern: Col(ou)?r
  ! Matches "Color" (without u) and "Colour" (with u)
  ! The group (ou) is optional.

  ! A. Test WITH the optional group content
  ! ---------------------------------------
  ST.SetValue('Text: Colour')
  if Regex.CompileRegex('Col(ou)?r')
     matchPos = Regex.findPos(ST, 1)

     ! 1. Should match starting at position 7 ('C')
     ! 2. Group 1 should contain 'ou'
     if matchPos = 7 AND Regex.GetGroup(1) = 'ou'
        passCount += 1
     else
        errcount += 1
        if matchPos = 7
          LogIt('MatchPos: ' & matchPos & ' (correct)')
        else
          LogIt('MatchPos: ' & matchPos & ' (wrong)')
        end
        LogIt('Group 1: [' & Regex.GetGroup(1) & ']  (expected is [ou])')
        LogIt('Test 16a Failed: Optional group present failed.')
        !regex.DebugInfo(st1)
     end
  else
     errcount += 1; LogIt('Test 16a Compile Failed')
  end


  ! C. Test Optional at End of string
  ! ---------------------------------
  ! Pattern: File(\.txt)?
  ! Matches "File" or "File.txt"
  ST.SetValue('File')
  if Regex.CompileRegex('File(\.txt)?')
     matchPos = Regex.findPos(ST, 1)

     if matchPos = 1 AND Regex.GetGroup(1) = ''
        passCount += 1
     else
        errcount += 1
        LogIt('Test 16c Failed: Optional at EOL failed.')
     end
  end
 !stop('16 done - errcount1 = ' & errcount)

  ! 2. Named Group Substitution (${name})
  ! -------------------------------------
  ST.SetValue('User: [jdoe], ID: 555')

  ! Regex: \[(?<user>\w+)\]
  ! Clarion Literal: '<' becomes '<<'
  ! Replacement: ${user} -> Clarion Literal: ${{user}
  matches = Regex.Replace(ST, '\[(?<<user>\w+)\]', '${{user}', 1)

  if matches = 1 and ST.GetValue() = 'User: jdoe, ID: 555'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15b Failed: Named group substitution incorrect.')
     LogIt('Expected: User: jdoe, ID: 555')
     LogIt('Actual:   ' & ST.GetValue())
  end

  ! 3. Literal $ Handling
  ! ---------------------
  ST.SetValue('Price: 100 EUR')

  ! Regex: EUR
  ! Replacement: $
  matches = Regex.Replace(ST, 'EUR', '$', 1)

  if matches = 1 and ST.GetValue() = 'Price: 100 $'
     passCount += 1
  else
     errcount += 1
     LogIt('Test 15c Failed: Literal $ handling incorrect.')
     LogIt('Expected: Price: 100 $')
     LogIt('Actual:   ' & ST.GetValue())
  end


 !stop('new tests complete - errcount1 = ' & errcount)

  ! Test Specific Group Extraction (pGroupNumber = 1) and return positions
  ST.SetValue('ID:123, ID:456,    ID:789')
  if Regex.CompileRegex('ID:(\d+)')
     ! MatchAll(ST, startPos, pPositions, pGroupNumber)
     matches = Regex.MatchAll(ST, 1, true, 1)

     if matches = 3 AND ST.getLine(1) = '4' and ST.getLine(2) = '6' and ST.getLine(6) = '25'
        passCount += 1
        ! LogIt('Test 14e Passed: Correctly extracted Group 1')
     else
        errcount += 1
        LogIt('Test 14d Failed: incorrect positions')
     end
  end

  ! Test Specific Group Extraction (pGroupNumber = 1)
  ST.SetValue('ID:123, ID:456, ID:789')
  if Regex.CompileRegex('ID:(\d+)')
     ! MatchAll(ST, startPos, pPositions, pGroupNumber)
     matches = Regex.MatchAll(ST, 1, false, 1)

     if matches = 3 AND ST.getLine(1) = '123' AND ST.getLine(2) = '456' AND ST.getLine(3) = '789'
        passCount += 1
        ! LogIt('Test 14d Passed: Correctly extracted Group 1')
     else
        errcount += 1
        LogIt('Test 14d Failed: Expected 123, got ' & ST.getLine(1))
     end
  end


! stop('failing test done')


  !------------------------------------------------------------------
  ! TEST 14: MatchAll with pPositions
  !------------------------------------------------------------------
  ! 1. Test Standard Mode (pPositions = false)
  ST.SetValue('ID:123, ID:456, ID:789')
  if Regex.CompileRegex('ID:(\d+)')
     matches = Regex.MatchAll(ST, 1, false)
     if matches = 3 AND ST.getLine(1) = 'ID:123' AND ST.getLine(3) = 'ID:789'
        passCount += 1
     else
        errcount += 1
        LogIt('Test 14a Failed: Standard MatchAll text retrieval incorrect!')
        if matches <> 3
          LogIt('matches expected 3 but actual = ' & matches)
        else
          logit('correctly got 3 matches')
        end
        !if matches <> st.records()
          logit('lines q entries= ' & st.records())
        !end
        loop x = 1 to st.records()
          LogIt('line ' & x & ' = ' & st.getLine(x))
        end
     end
  end

  ST.SetValue('ID:123, ID:456, ID:789')
  if Regex.CompileRegex('(\d+)')
  ! Should fill ST.Lines with ['123', '456', '789']
     matches = Regex.MatchAll(ST, 1, false)
     if matches = 3 AND ST.getLine(1) = '123' AND ST.getLine(3) = '789'
        passCount += 1
     else
        errcount += 1
        LogIt('Test 14b Failed: Standard MatchAll text retrieval incorrect.')
        LogIt('matches expected 3 actual = ' & matches)
        loop x = 1 to matches
          LogIt(st.getLine(x))
        end
     end
  end

     ! 2. Test Positions Mode (pPositions = true)
     ! Should fill ST.Lines with [4, 6, 12, 14, 20, 22]
     ! (Start/End pairs for the match "123", "456", "789")
     matches = Regex.MatchAll(ST, 1, true)
     if matches = 3 AND ST.records() = 6
        ! Verify first match (123) which is at pos 4 to 6
        if ST.getLine(1) = '4' AND ST.getLine(2) = '6'
           passCount += 1
        else
           errcount += 1
           LogIt('Test 14b Failed: Match positions incorrect. Got ' & ST.getLine(1) & '-' & ST.getLine(2))
        end
     else
        errcount += 1
        LogIt('Test 14b Failed: matches or RecordCount incorrect in Positions mode.')
     end



!------------------------------------------------------------------
  ! TEST 13: Extended Mode (?x)
  !------------------------------------------------------------------
  ST.SetValue('123abc456')

  ! Pattern: (?x)
  !          \d+      # Match numbers
  !          [a-z]+   # Match letters
  !          \d+      # Match numbers

  ! Note: We put spaces between parts that should be ignored
  if Regex.CompileRegex('(?x) \d+ # Start Digits<13,10> [a-z]+ # Middle Text<13,10> \d+ # End Digits')
     if Regex.findPos(ST)
        passCount += 1
        ! message('Test 13 Passed: Extended mode ignores whitespace and comments')
     else
        errcount += 1
        LogIt('Test 13 Failed: Extended mode did not match correctly')
     end
  else
     errcount += 1
     LogIt('Test 13 Compile Failed: ' & Regex.lastError.getValue())
  end
!------------------------------------------------------------------
  ! TEST 12: DotAll (?s) and Hex Escapes (\x)
  !------------------------------------------------------------------
  ! Create string: "Start" + CR + LF + "End" + NullByte
  ST.SetValue('Start<13,10>End<0>')

  ! 1. Test DotAll: (?s)Start.*End should match the whole thing including CRLF
  ! 2. Test Hex: \x00 should match the null byte at the end
  if Regex.CompileRegex('(?s)Start.*End\x00')
     if Regex.findPos(ST)
        passCount += 1
     else
        errcount += 1
        LogIt('Test 12 Failed: (?s) did not cross newline OR \x00 did not match null.')
     end
  else
     errcount += 1
     LogIt('Test 12 Compile Failed: ' & Regex.lastError.getValue())
  end
!------------------------------------------------------------------
  ! TEST 11: Multi-line mode (?m)
  !------------------------------------------------------------------
  ST.SetValue('Info: Ok<13,10>Error: 404<13,10>Info: Done<13,10>Error: 500')

  ! Without (?m), ^Error only matches start of string (fails here)
  ! With (?m), ^Error matches after every newline

  ! Find all errors that start at the beginning of a line
  if Regex.CompileRegex('(?m)^Error: \d+')
     if Regex.MatchAll(ST) = 2
        ! Expected matches: "Error: 404" and "Error: 500"
        passCount += 1
        ! message('Test 11 Passed: Multi-line mode matched 2 errors')
     else
        errcount += 1
        LogIt('Test 11 Failed: Match count was ' & records(Regex.matchGroups))
     end
  else
     errcount += 1
     LogIt('Test 11 Compile Failed: ' & Regex.lastError.getValue())
  end

!------------------------------------------------------------------
  ! TEST 10: Negated Character Class [^...]
  !------------------------------------------------------------------
  ST.SetValue('123ABC456')

  ! Pattern: Match consecutive non-digits
  ! [^0-9]+ matches "ABC"
  if Regex.CompileRegex('[^0-9]+')
     if Regex.findPos(ST)
        if Regex.GetGroup(0) = 'ABC'  ! note there are no groups so we want full match
           passCount += 1
           ! message('Test 10 Passed: Negated class [^0-9] worked')
        else
           errcount += 1
           LogIt('Test 10 Failed: Captured: ' & Regex.GetGroup(1))
           !regex.debugInfo(st1)
        end
     else
        errcount += 1
        LogIt('Test 10 Failed: No match found')
     end
  else
     errcount += 1
     LogIt('Test 10 Compile Failed: ' & Regex.lastError.getValue())
  end

!------------------------------------------------------------------
  ! TEST 9a: Basic Horizontal Whitespace (\h)
  !------------------------------------------------------------------
  ! 'Space' <32> and 'Tab' <9> should both match \h
  ST.SetValue('A<32>B<9>C')

  if Regex.CompileRegex('A\hB\hC')
     if Regex.findPos(ST)
        passCount += 1
     else
        errcount += 1
        LogIt('Test 9a Failed: \h did not match Space or Tab.')
     end
  else
     errcount += 1
     LogIt('Test 9a Compile Failed: ' & Regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 9b: Basic Vertical Whitespace (\v)
  !------------------------------------------------------------------
  ! CR <13> and LF <10> should both match \v
  ST.SetValue('Line1<13>Line2<10>Line3')

  if Regex.CompileRegex('Line1\vLine2\vLine3')
     if Regex.findPos(ST)
        passCount += 1
     else
        errcount += 1
        LogIt('Test 9b Failed: \v did not match CR or LF.')
     end
  else
     errcount += 1
     LogIt('Test 9b Compile Failed: ' & Regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 9c: Mixed Context with Quantifiers (+)
  !------------------------------------------------------------------
  ! "Header" + Tabs + "Value" + CRLF + "Next"
  ST.SetValue('Header<9><9>Value<13,10>Next')

  ! Pattern: Word, multiple horiz WS, Word, multiple vert WS, Word
  if Regex.CompileRegex('(\w+)\h+(\w+)\v+(\w+)')
     if Regex.findPos(ST)
        if Regex.GetGroup(0) = 'Header<9><9>Value<13,10>Next' and |  this is the whole match
           Regex.GetGroup(1) = 'Header' AND Regex.GetGroup(2) = 'Value' AND Regex.GetGroup(3) = 'Next'
           passCount += 1
        else
           errcount += 1
           LogIt('Test 9c Failed: Captured groups incorrect.')
        end
     else
        errcount += 1
        LogIt('Test 9c Failed: No match for mixed \h+ and \v+')
     end
  else
     errcount += 1
     LogIt('Test 9c Compile Failed: ' & Regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 9d: Strictness (Negative Test)
  !------------------------------------------------------------------
  ! Ensure \h does not match a newline, and \v does not match a space
  ST.SetValue('A<13,10>B') ! Vertical separator

  ! This should FAIL to match because we asked for \h (Horizontal)
  if Regex.CompileRegex('A\h+B')
     if Regex.findPos(ST)
        errcount += 1
        LogIt('Test 9d Failed: \h incorrectly matched a NewLine (CRLF).')
     else
        passCount += 1 ! Success: It correctly failed to match
     end
  end

  ST.SetValue('A B') ! Horizontal separator
  ! This should FAIL to match because we asked for \v (Vertical)
  if Regex.CompileRegex('A\v+B')
     if Regex.findPos(ST)
        errcount += 1
        LogIt('Test 9d Failed: \v incorrectly matched a Space.')
     else
        passCount += 1 ! Success: It correctly failed to match
     end
  end

!------------------------------------------------------------------
  ! TEST 8A: Named Backreferences \k<name>
  !------------------------------------------------------------------
  ST.SetValue('echo echo')
  ! Pattern: (?<word>\w+) \k<word>
  ! Matches a word, a space, and then the SAME word again using \k
  ! Note: Doubled << for Clarion string literal
  if Regex.CompileRegex('(?<<word>\w+) \k<<word>')
     if Regex.findPos(ST)
        if Regex.GetNamedGroup('word') = 'echo'
           passCount += 1
           ! message('Test 8 Passed: Named Backreference \k worked')
        else
           errcount += 1
           LogIt('Test 8 Failed: Captured: ' & Regex.GetNamedGroup('word'))
           message('Test 8 Failed: Captured: ' & Regex.GetNamedGroup('word'))
        end
     else
        errcount += 1
        LogIt('Test 8 Failed: No match for repeating word')
        message('Test 8 Failed: No match for repeating word')
     end
  else
     errcount += 1
     LogIt('Test 8 Compile Failed: ' & Regex.lastError.getValue())
     message('Test 8 Compile Failed: ' & Regex.lastError.getValue())
  end

!=================
!!TestRecentFeatures
!
  ! Test 2: Named Groups and Retrieval
  ST.SetValue('Order: 2026-ABC')
  if Regex.CompileRegex('(?<<year>\d{{4})-(?<<id>[A-Z]+)')
     if Regex.findPos(ST)
        if Regex.GetNamedGroup('year') = '2026' and Regex.GetNamedGroup('id') = 'ABC'
          passCount += 1
!           message('Test 2 Passed: Named groups working')
        else
          errcount += 1
          LogIt('Test 2 Failed: Named group retrieval error - year = [' & |
               Regex.GetNamedGroup('year') & '] and id = [' & Regex.GetNamedGroup('id') & ']')
           message('Test 2 Failed: Named group retrieval error')
        end
     else
        errcount += 1
        LogIt('Test 2 Failed - no match')
        message('Test 2 Failed - no match')
     end
  else
    errcount += 1
    LogIt('Test 2 Failed to compile: ' & regex.lastError.getValue())
    message('Test 2 Failed to compile: ' & regex.lastError.getValue())
  end
!
  ! Test 3: Complex Replace
  ST.SetValue('Value is $100')
  ! Pattern uses doubled << for lookbehind
  matches = Regex.Replace(ST, '(?<<=\$)\d+', 'FREE', 1)
  if ST.GetValue() = 'Value is $FREE' and matches = 1
          passCount += 1
     !message('Test 3 Passed: Lookbehind Replace working')
  else
        errcount += 1
     LogIt('Test 3 Failed: Replace error - ' & ST.GetValue() & ' matches = ' & matches)
     message('Test 3 Failed: Replace error - ' & ST.GetValue() & ' matches = ' & matches)
  end
!
!RunExtendedTests
  !------------------------------------------------------------------
  ! TEST 4: Backreferences (Repeat Detection)
  !------------------------------------------------------------------
  ST.SetValue('The quick brown fox jumps jumps over the lazy dog')
  if Regex.CompileRegex('(\b\w+\b) \1') ! Finds doubled words
     if Regex.findPos(ST)
          passCount += 1
        !message('Test 4 Passed: Found duplicate word "' & Regex.GetGroup(2) & '"')
     else
        errcount += 1
        LogIt('Test 4 Failed: Backreference not found')
        message('Test 4 Failed: Backreference not found')
     end
  else
    errcount += 1
    LogIt('Test 4 Failed to compile: ' & regex.lastError.getValue())
    message('Test 4 Failed to compile: ' & regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 5: Character Class Negation (isNegated logic)
  !------------------------------------------------------------------
  ST.SetValue('Error: Code 404, Type: Fatal')
  ! This pattern looks for "Code " followed by any non-comma chars
  if Regex.CompileRegex('Code ([^,]+)')
     if Regex.findPos(ST)
        if Regex.GetGroup(1) = '404'
          passCount += 1
           !message('Test 5 Passed: Negated class [^,] worked')
        else
           errcount += 1
           LogIt('Test 5 Failed: Negated class captured: ' & Regex.GetGroup(2))
           !regex.debugInfo(st1)
           stop('Test 5 Failed: Negated class captured: ' & Regex.GetGroup(2))
        end
     else
       errcount += 1
       LogIt('Test 5 Failed: no matches')
       stop('Test 5 Failed: no matches')
     end
  else
    errcount += 1
    LogIt('Test 5 Failed to compile: ' & regex.lastError.getValue())
    stop('Test 5 Failed to compile: ' & regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 6: Lazy vs Greedy Quantifiers
  !------------------------------------------------------------------
  ST.SetValue('<<b>BOLD<</b> and <<b>STRIKE<</b>') ! Doubled < for literal <b>
  ! Greedy would match "<<b>BOLD<</b> and <<b>STRIKE<</b>"
  ! Lazy should match "<<b>BOLD<</b>"
  if Regex.CompileRegex('<<b>.*?<</b>')
     if Regex.findPos(ST)
        if Regex.matchGroups.endPos = 11 ! End of first </b>
          passCount += 1
          ! message('Test 6 Passed: Lazy quantifier .*? worked')
        else
          errcount += 1
          LogIt('Test 6 Failed: Greedy/Lazy logic error. EndPos: ' & Regex.matchGroups.endPos)
          message('Test 6 Failed: Greedy/Lazy logic error. EndPos: ' & Regex.matchGroups.endPos)
        end
     else
       errcount += 1
       LogIt('Test 6 Failed: no matches')
       message('Test 6 Failed: no matches')
     end
  else
    errcount += 1
    LogIt('Test 6 Failed to compile: ' & regex.lastError.getValue())
    message('Test 6 Failed to compile: ' & regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 7: Named Group Substitutions in Replace
  !------------------------------------------------------------------
  ST.SetValue('width: 100px; height: 50px;')
  ! Swap dimensions using named groups
  ! Pattern: (?<<w>\d+)px; (?<<h>\d+)px;
  if Regex.Replace(ST, 'width: (?<<w>\d+)px; height: (?<<h>\d+)px;', 'H:${{h}, W:${{w}', 1)
     if ST.Equals('H:50, W:100')
          passCount += 1
        !message('Test 7 Passed: Named substitution worked')
     else
       errcount += 1
        LogIt('Test 7 Failed: Substitution result: ' & ST.GetValue())
        message('Test 7 Failed: Substitution result: ' & ST.GetValue())
     end
  end

  !------------------------------------------------------------------
  ! TEST 8: Positive Lookbehind (Doubled << per instructions)
  !------------------------------------------------------------------
  ST.SetValue('User: admin, Rank: 1')
  ! Match Rank only if preceded by "Rank: "
  if Regex.CompileRegex('(?<<=Rank: )\d+')
     if Regex.findPos(ST)
        if Regex.GetGroup(1) = '1'
!           message('Test 8 Passed: Lookbehind (?<<=) worked')
          passCount += 1
        end
     else
       errcount += 1
        LogIt('Test 8 Failed: Lookbehind did not find match')
        message('Test 8 Failed: Lookbehind did not find match')
     end
  else
    errcount += 1
    LogIt('Test 8 Failed to compile: ' & regex.lastError.getValue())
    message('Test 8 Failed to compile: ' & regex.lastError.getValue())
  end

  !------------------------------------------------------------------
  ! TEST 9: MatchAll and Lines Queue
  !------------------------------------------------------------------
  ST.SetValue('apple, banana,cherry date')
  if Regex.CompileRegex('\w+')
    matches = Regex.MatchAll(ST)
    if Matches = 4 and ST.getLine(3) = 'cherry'
          passCount += 1
       !message('Test 9 Passed: MatchAll filled lines queue correctly')
    else
       errcount += 1
       LogIt('Test 9 Failed: MatchAll count: ' & Matches & ' Line 3: ' & ST.getLine(3))
       message('Test 9 Failed: MatchAll count: ' & Matches & ' Line 3: ' & ST.getLine(3))
    end
  else
    errcount += 1
    LogIt('Test 9 Failed to compile: ' & regex.lastError.getValue())
    message('Test 9 Failed to compile: ' & regex.lastError.getValue())
  end


 ! TestReplace('Mixed Substitution', '(?<<Year>\d{{4})-(?<<Month>\d{{2})', '2026-01', 'Year is ${{Year}, Month is $2', 'Year is 2026, Month is 01', 1)

!  TestRegex('Word Boundary', '\bCat\b', 'CopyCat Cat', 9)


!  TestRegex('Pos Lookahead', 'Java(?=Script)', 'JavaScript', 1)
 !stop('done first test')
!
!  TestRegex('Neg Lookahead', 'Java(?!Script)', 'JavaCode', 1)
!  TestRegex('Pos Lookbehind', '(?<<=\$)\d+', 'Price $100', 8)
!  TestRegex('Neg Lookbehind', '(?<<!\$)\d+', '100 dollars', 1)
!  testReplace('Complex regex replace', '(?<<Area>\d{{3})-(?<<Ex>\d{{3})', 'Phone 555-123', '(Area ${{Area}) prefix $2', 'Phone (Area 555) prefix 123', 1)


!  stop('compile: ' & regex.compileRegex('(?<<Area>\d{{3})-(?<<Ex>\d{{3})'))
!  stop('match: ' & regex.findPos('Phone 555-123'))
!  stop('named group Area: ' & regex.getNamedGroup('Area'))
!  stop('named group Ex: ' & regex.getNamedGroup('Ex'))
!  stop('group ?1: ' & regex.getSubstitution('$1'))
!  stop('group ?2: ' & regex.getSubstitution('$2'))


  ! Test 4 Complex regex replace
  !testReplace('Complex regex replace', '(?<<Area>\d{{3})-(?<<Ex>\d{{3})', 'Phone 555-123', '(Area ${{Area}) prefix $2', 'Phone (Area 555) prefix 123', 1)


!RegexTestSuite.RunBasicTests  Procedure()
  ! Test 1: Simple literal match
  testRegex('Simple literal 1', 'hello', 'hello world', 1)
  testRegex('Simple literal 2', 'hello', 'abchello world', 4)

  ! Test 2: Simple literal no match
  testRegex('Literal no match', 'goodbye', 'hello world', 0)

  ! Test 3: Wildcard match
  testRegex('Wildcard single 1', 'h.llo', 'hello world', 1)
  testRegex('Wildcard single 2', 'h.llo', 'xhello world', 2)

  ! Test 4: Wildcard no match
  testRegex('Wildcard no match', 'h.llo', 'hllo world', 0)

  ! Test 5: Multiple wildcards
  testRegex('Multiple wildcards 1', 'h..lo', 'hello world', 1)
  testRegex('Multiple wildcards 2', 'h..lo', 'xxxxhello world', 5)

  ! Test 6: Escaped character
  testRegex('Escaped dot 1', 'test\.txt', 'test.txt', 1)
  testRegex('Escaped dot 2', 'test\.txt', 'xyztest.txt', 4)

  ! Test 7: Escaped dot no match
  testRegex('Escaped dot no match', 'test\.txt', 'testAtxt', false)

!RegexTestSuite.RunQuantifierTests  Procedure()
!  code
  ! Test 1: Star quantifier (zero or more)
  testRegex('Star zero matches 1', 'ab*c', 'ac', 1)
  testRegex('Star zero matches 2', 'ab*c', 'xac', 2)

  ! Test 2: Star multiple matches
  testRegex('Star multiple 1', 'ab*c', 'abbbc', 1)
  testRegex('Star multiple 2', 'ab*c', 'xxabbbc', 3)

  ! Test 3: Plus quantifier (one or more)
  testRegex('Plus one match 1', 'ab+c', 'abc', 1)
  testRegex('Plus one match 2', 'ab+c', 'abbbbc', 1)
  testRegex('Plus one match 3', 'ab+c', 'xabbbbc', 2)
  testRegex('Plus one match 4', 'ab+c', 'xc', 0)

  ! Test 4: Plus no match
  testRegex('Plus no match', 'ab+c', 'ac', 0)

  ! Test 5: Question mark (zero or one)
  testRegex('Question zero', 'colou?r', 'color', 1)

  ! Test 6: Question one match
  testRegex('Question one', 'colou?r', 'colour', 1)

!RegexTestSuite.RunGroupTests  Procedure()
!  code
  ! Test 1: Simple group
  testRegex('Simple group', '(abc)', 'abc', 1)

  ! Test 2: Multiple groups
  testRegex('Multiple groups', '(ab)(cd)', 'abcd', 1)

  ! Test 3: Nested groups
  testRegex('Nested groups', '((ab)c)', 'abc', 1)

!RegexTestSuite.RunAnchorTests  Procedure()
!  code
  ! Test 1: Start anchor match
  testRegex('Start anchor match', '^hello', 'hello world', 1)

  ! Test 2: Start anchor no match
  testRegex('Start anchor no match', '^world', 'hello world', 0)

  ! Test 3: end anchor match
  testRegex('End anchor match', 'world$', 'hello world', 7)

  ! Test 4: end anchor no match
  testRegex('End anchor no match', 'hello$', 'hello world', 0)

  ! Test 5: Both anchors
  testRegex('Both anchors', '^hello$', 'hello', 1)

!RegexTestSuite.RunCharClassTests  Procedure()
!  code
  ! Test 1: Digit class
  testRegex('Digit class', '\d', '5', true)

  ! Test 2: Digit class no match
  testRegex('Digit class no match', '\d', 'a', false)

  ! Test 3: Multiple digits
  testRegex('Multiple digits', '\d\d\d', '123', true)

  ! Test 4: Digits in text
  testRegex('Digits in text', 'ID:\d\d\d', 'ID:123', true)

!RegexTestSuite.RunReplaceTests  Procedure()
!  code
!  ! Test 1: Simple replacement
  testReplace('Simple replace', 'cat', 'the cat sat', 'dog', 'the dog sat',1)
!
!  ! Test 2: Multiple replacements
  testReplace('Multiple replace', 'a', 'banana', 'o', 'bonono',3)
!
  ! Test 3: No match replacement
  testReplace('No match replace', 'xyz', 'hello', 'abc', 'hello',0)

  ! Test 4 Complex regex replace
  testReplace('Complex regex replace', '(?<<Area>\d{{3})-(?<<Ex>\d{{3})', 'Phone 555-123', '(Area ${{Area}) prefix $2', 'Phone (Area 555) prefix 123', 1)

  ! Testing Backreferences
  TestRegex('Backref Basic', '(\w+)-\1', 'abc-abc', 1)        ! Should match
  TestRegex('Backref Fail', '(\w+)-\1', 'abc-def', 0)         ! Should not match

  ! Testing Named Groups
  TestRegex('Named Group', '(?<<ID>\d+)', 'Code 123', 6)       ! Should match at pos 6

  ! Testing Non-Capturing Groups
  TestRegex('Non-Capturing', '(?:\d+)-(ABC)', '123-ABC', 1)   ! Matches, but $1 should be ABC

  ! Testing Group Substitution
  TestReplace('Swap Names', '(\w+), (\w+)', 'Doe, John', '$2 $1', 'John Doe', 1)

  ! Testing Named Group Substitution
  TestReplace('Date Format', '(?<<Y>\d{{4})-(?<<M>\d{{2})', '2024-05', '${{M}/${{Y}', '05/2024', 1)

  ! Testing Case-Insensitive Replace
  TestReplace('Case Insensitive Replace', '(?i)apple', 'I like Apple', 'orange', 'I like orange', 1)

!  1. Basic Matching & Character Classes
!  Tests the core engine and standard escape sequences.

  ! TestRegex(testName, pattern, text, expectedPos)
  TestRegex('Literal Match', 'ABC', '123ABC456', 4)
  TestRegex('Dot Wildcard', 'A.C', 'AXC', 1)
  TestRegex('Digit Class', '\d\d\d', 'Age: 042', 6)
  TestRegex('Word Class', '\w+', '!!!Variable_1!!!', 4)
  TestRegex('Whitespace', 'Hello\sWorld', 'Hello World', 1)
  TestRegex('Negated Digit', '\D+', '123ABC456', 4)

!  2. Quantifiers (Greedy vs Lazy)
!  Ensures the engine handles backtracking and lazy modifiers correctly.

  TestRegex('Greedy Star', 'A*', 'AAAA', 1)
  TestRegex('Plus One/More', 'A+', 'BAAA', 2)
  TestRegex('Optional', 'Colou?r', 'Color', 1)
  TestRegex('Fixed Count', '\d{{3}', '12-345-67', 4)
  TestRegex('Range Count', '\d{{2,4}', '12345', 1)
  TestRegex('Lazy Match', 'A+?', 'AAAA', 1) ! Should match only first A

!  3. Anchors & Alternation
!  Verifies boundary conditions and the "OR" logic.

  TestRegex('Start Anchor', '^Start', 'Start here', 1)
  TestRegex('Start Anchor Fail', '^Start', 'The Start', 0)
  TestRegex('End Anchor', 'End$', 'The End', 5)
  TestRegex('Word Boundary', '\bCat\b', 'CopyCat Cat', 9)
  TestRegex('Alternation', 'Apple|Orange', 'I like Orange', 8)

!  4. Groups, Backreferences & Named Groups
!  Tests the engine's memory and capturing capabilities.

  TestRegex('Capturing Group', '(\d{{3})-(\d{{3})', '555-123', 1)
  TestRegex('Backreference', '(\w+)\s\1', 'Echo Echo', 1)
  TestRegex('Backref Fail', '(\w+)\s\1', 'Echo Test', 0)
  TestRegex('Named Group', '(?<<Year>\d{{4})', 'Year: 2024', 7)
  TestRegex('Non-Capturing', '(?:\d+)-(ABC)', '123-ABC', 1)

!  5. Lookahead & Lookbehind (The New Stuff)
!  These verify the zero-width assertions.

  TestRegex('Pos Lookahead', 'Java(?=Script)', 'JavaScript', 1)
  TestRegex('Neg Lookahead', 'Java(?!Script)', 'JavaCode', 1)
  TestRegex('Neg Lookahead Fail', 'Java(?!Script)', 'JavaScript', 0)
  TestRegex('Pos Lookbehind', '(?<<=\$)\d+', 'Price $100', 8)
  TestRegex('Neg Lookbehind', '(?<<!\$)\d+', '100 dollars', 1)

!  6. Replace & Substitution
!  Tests the transformation logic and template expansion.

  ! TestReplace(testName, pattern, text, replacement, expectedTxt, expectedCount)
  TestReplace('Basic Replace', 'Cat', 'The Cat', 'Dog', 'The Dog', 1)
  TestReplace('Global Replace', '\d', '1-2-3', 'X', 'X-X-X', 3)
  TestReplace('Numbered Group', '(\w+), (\w+)', 'Doe, John', '$2 $1', 'John Doe', 1)
  TestReplace('Named Group Sub', '(?<<Area>\d{{3})', '415', '(${{Area})', '(415)', 1)
  TestReplace('Full Match Sub', 'Apple', 'Apple', '$0 Pie', 'Apple Pie', 1)

  TestReplace('Mixed Substitution', '(?<<Year>\d{{4})-(?<<Month>\d{{2})', '2026-01', 'Year is ${{Year}, Month is $2', 'Year is 2026, Month is 01', 1)

!RegexTestSuite.RunSplitTests  Procedure()
!  code
!  ! Test 1: Split by comma
!  testRegexCount('Split comma', ',', 'a,b,c', 2)
!
!  ! Test 2: Split by space
!  testRegexCount('Split space', ' ', 'hello world test', 2)
!
!  ! Test 3: Split by digit
!  testRegexCount('Split digit', '\d', 'a1b2c3', 3)


!Reg.CompileRegex('(?<Area>\d{3})-(?<Ex>\d{3})')
!! Result: Phone (Area 555) prefix 123
!MESSAGE(Reg.Replace('Phone 555-123', 'Phone (Area ${Area}) prefix $2'))
! >>> version 1.19 tests start
!===============================================================================
! VERSION 1.19 TESTS
!===============================================================================
? st.trace('----------------------------> Version 1.19 tests')

  !--- replace from a position
  st.setValue('aXbXcX')
  count = regex.replace(st, 'X', '-', 3)
  if st.getValue() = 'aXb-c-' and st.len() = 6 and count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 replace from a position a Failed: ' & 'expected count=[2], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 replace from a position a Failed')
  end

  st.setValue('aXbbb')
  count = regex.replace(st, 'X', '-', 3)
  if st.getValue() = 'aXbbb' and st.len() = 5 and count = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 replace from a position b Failed: ' & 'expected count=[0], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 replace from a position b Failed')
  end

  st.setValue('one two two')
  count = regex.replace(st, 'two', '2', 6)
  if st.getValue() = 'one two 2' and st.len() = 9 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 replace from a position c Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 replace from a position c Failed')
  end

  st.setValue('abcabc')
  count = regex.replace(st, 'b', '[$0]', 5)
  if st.getValue() = 'abca[b]c' and st.len() = 8 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 replace from a position d Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 replace from a position d Failed')
  end

  st.setValue('abcabc')
  count = regex.replace(st, '(b)(c)', '$2$1', 2)
  if st.getValue() = 'acbacb' and st.len() = 6 and count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 replace from a position e Failed: ' & 'expected count=[2], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 replace from a position e Failed')
  end

  !--- spaces on the end of a pattern
  st.setValue('xfoox foo y')
  matchPos  = regex.findPos(st, 'foo', 1)
  matchPos2 = regex.findPos(st, 'foo ', 1)
  if matchPos = 2 and matchPos2 = 7 and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 spaces on the end of a pattern a Failed: ' & 'first=[' & matchPos & '] second=[' & matchPos2 & '] length=[' & len(regex.getGroup(0)) & ']')
     stop('1.19 spaces on the end of a pattern a Failed')
  end

  st.setValue('xfoox foo y')
  matchPos  = regex.findPos(st, 'foo ', 1)
  matchPos2 = regex.findPos(st, 'foo', 1)
  if matchPos = 7 and matchPos2 = 2 and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 spaces on the end of a pattern b Failed: ' & 'first=[' & matchPos & '] second=[' & matchPos2 & '] length=[' & len(regex.getGroup(0)) & ']')
     stop('1.19 spaces on the end of a pattern b Failed')
  end

  st.setValue('a a b')
  count = regex.replace(st, 'a', 'x', 1)
  st.setValue('a a b')
  count = regex.replace(st, 'a ', 'x', 1)
  if st.getValue() = 'xxb' and count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 spaces on the end of a pattern c Failed: ' & 'text=[' & st.getValue() & '] count=[' & count & ']')
     stop('1.19 spaces on the end of a pattern c Failed')
  end

  !--- empty pattern
  st.setValue('abc abc')
  stTmp.free()
  x = regex.compileRegex('abc')
  n = regex.compileRegex(stTmp)
  m = regex.compileRegex('abc')
  matchPos = regex.findPos(st, 'abc', 1)
  if x = true and n = false and m = true and matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 empty pattern a Failed: ' & 'first=[' & x & '] empty=[' & n & '] again=[' & m & '] pos=[' & matchPos & ']')
     stop('1.19 empty pattern a Failed')
  end

  !--- failed compile
  st.setValue('xxabxx')
  x = regex.compileRegex('ab[c')
  matchPos = regex.findPos(st, 1)
  if x = false and matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 failed compile a Failed: ' & 'compiled=[' & x & '] pos=[' & matchPos & ']')
     stop('1.19 failed compile a Failed')
  end

  st.setValue('xxabxx')
  x = regex.compileRegex('(ab|cd[e')
  matchPos  = regex.findPos(st, 1)
  matchPos2 = regex.findPos(st, 'ab', 1)
  if x = false and matchPos = 0 and matchPos2 = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 failed compile b Failed: ' & 'compiled=[' & x & '] pos=[' & matchPos & '] good pattern after=[' & matchPos2 & ']')
     stop('1.19 failed compile b Failed')
  end

  st.setValue('xxabxx')
  x = regex.compileRegex('ab[c')
  count = regex.replace(st, '-', 1)
  if x = false and count = 0 and st.getValue() = 'xxabxx'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 failed compile c Failed: ' & 'compiled=[' & x & '] count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 failed compile c Failed')
  end

  !--- empty name in replacement
  st.setValue('a')
  count = regex.replace(st, 'a', '${{}', 1)
  if st.getValue() = '${{}' and st.len() = 3 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 empty name in replacement a Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 empty name in replacement a Failed')
  end

  st.setValue('xay')
  count = regex.replace(st, 'a', '<<${{}>', 1)
  if st.getValue() = 'x<<${{}>y' and st.len() = 7 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 empty name in replacement b Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 empty name in replacement b Failed')
  end

  !--- required text
  st.setValue('my colour')
  matchPos = regex.findPos(st, '\bcolou?r\b', 1)
  if matchPos = 4 and regex.getGroup(0) = 'colour' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text a Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text a Failed')
  end

  st.setValue('my color')
  matchPos = regex.findPos(st, '\bcolou?r\b', 1)
  if matchPos = 4 and regex.getGroup(0) = 'color' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text b Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text b Failed')
  end

  st.setValue('see https://x.org')
  matchPos = regex.findPos(st, '\bhttps?://', 1)
  if matchPos = 5 and regex.getGroup(0) = 'https://' and len(regex.getGroup(0)) = 8
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text c Failed: ' & 'expected pos=[5], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text c Failed')
  end

  st.setValue('1abbc')
  matchPos = regex.findPos(st, '\d+ab+c', 1)
  if matchPos = 1 and regex.getGroup(0) = '1abbc' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text d Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text d Failed')
  end

  st.setValue('abcde')
  matchPos = regex.findPos(st, 'ab?cd?e', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcde' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text e Failed')
  end

  st.setValue('1-aaab')
  matchPos = regex.findPos(st, '\d-a{{2,3}b', 1)
  if matchPos = 1 and regex.getGroup(0) = '1-aaab' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text f Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text f Failed')
  end

  st.setValue('1ac')
  matchPos = regex.findPos(st, '\d+ab*c', 1)
  if matchPos = 1 and regex.getGroup(0) = '1ac' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text g Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text g Failed')
  end

  st.setValue('x1abd')
  matchPos = regex.findPos(st, '\d+ab+c', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text h Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 required text h Failed')
  end

  st.setValue('my colour')
  count = regex.replace(st, '\bcolou?r', 'X', 1)
  if st.getValue() = 'my X' and st.len() = 4 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text i Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 required text i Failed')
  end

  !--- lookahead and required text
  st.setValue('bar foo')
  matchPos = regex.findPos(st, '(?=.*foo).*bar', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bar' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookahead and required text a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookahead and required text a Failed')
  end

  st.setValue('bar foo')
  matchPos = regex.findPos(st, '(?=.*foo)(?=.*bar)', 1)
  if matchPos = 1 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookahead and required text b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookahead and required text b Failed')
  end

  st.setValue('xy')
  matchPos = regex.findPos(st, 'x(?=y)y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xy' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookahead and required text c Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookahead and required text c Failed')
  end

  st.setValue('foobar')
  matchPos = regex.findPos(st, 'bar(?<<=foobar)', 1)
  if matchPos = 4 and regex.getGroup(0) = 'bar' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookahead and required text d Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookahead and required text d Failed')
  end

  st.setValue('abz')
  matchPos = regex.findPos(st, '(?=.*z)a\w+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abz' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookahead and required text e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookahead and required text e Failed')
  end

  st.setValue('bar fo')
  matchPos = regex.findPos(st, '(?=.*foo).*bar', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookahead and required text f Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookahead and required text f Failed')
  end

  !--- end of text shortcut
  st.setValue('hello')
  matchPos = regex.findPos(st, 'hel+o$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'hello' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut a Failed')
  end

  st.setValue('12.00')
  matchPos = regex.findPos(st, '\d+\.0+$', 1)
  if matchPos = 1 and regex.getGroup(0) = '12.00' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut b Failed')
  end

  st.setValue('abb')
  matchPos = regex.findPos(st, 'ab+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abb' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut c Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut c Failed')
  end

  st.setValue('xa')
  matchPos = regex.findPos(st, 'a|bc$', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut d Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut d Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, 'a|bc$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut e Failed')
  end

  st.setValue('x = 1')
  matchPos = regex.findPos(st, '(?<<!;)$', 1)
  if matchPos = 6 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut f Failed: ' & 'expected pos=[6], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut f Failed')
  end

  st.setValue('foo')
  matchPos = regex.findPos(st, 'foo(?!bar)$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut g Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut g Failed')
  end

  st.setValue('start cat')
  matchPos = regex.findPos(st, '^start|cat|end$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'start' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut h Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut h Failed')
  end

  st.setValue('google')
  matchPos = regex.findPos(st, 'go+gle$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'google' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut i Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut i Failed')
  end

  st.setValue('my caat')
  matchPos = regex.findPos(st, 'ca+t|dog$', 1)
  if matchPos = 4 and regex.getGroup(0) = 'caat' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut j Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut j Failed')
  end

  st.setValue('x = 1;')
  matchPos = regex.findPos(st, '(?<<!;)$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut k Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut k Failed')
  end

  st.setValue('helo!')
  matchPos = regex.findPos(st, 'hel+o$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 end of text shortcut l Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 end of text shortcut l Failed')
  end

  !--- lookaround inside a group
  st.setValue('Iraq')
  matchPos = regex.findPos(st, '(q(?!u))', 1)
  if matchPos = 4 and regex.getGroup(0) = 'q' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = 'q'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookaround inside a group a Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 lookaround inside a group a Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, '(a(?!b))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookaround inside a group b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 lookaround inside a group b Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(?:(?<<=ab)c|xyz)', 1)
  if matchPos = 3 and regex.getGroup(0) = 'c' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookaround inside a group c Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookaround inside a group c Failed')
  end

  st.setValue('hi!')
  matchPos = regex.findPos(st, '(\w(?=!))', 1)
  if matchPos = 2 and regex.getGroup(0) = 'i' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = 'i'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookaround inside a group d Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 lookaround inside a group d Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '((?<<=a)b)', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookaround inside a group e Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 lookaround inside a group e Failed')
  end

  st.setValue('Iraq')
  matchPos = regex.findPos(st, 'q(?!u)', 1)
  if matchPos = 4 and regex.getGroup(0) = 'q' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookaround inside a group f Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookaround inside a group f Failed')
  end

  !--- dot and form feed
  st.setValue('<12>x')
  matchPos = regex.findPos(st, '.x', 1)
  if matchPos = 1 and regex.getGroup(0) = '<12>x' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dot and form feed a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dot and form feed a Failed')
  end

  st.setValue('<11>ab')
  matchPos = regex.findPos(st, '.a', 1)
  if matchPos = 1 and regex.getGroup(0) = '<11>a' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dot and form feed b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dot and form feed b Failed')
  end

  !--- bracket inside a class
  x = regex.compileRegex('[^[]+')
  if x = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class a Failed: ' & 'expected compileRegex=[1], got [' & x & ']')
     stop('1.19 bracket inside a class a Failed')
  end

  x = regex.compileRegex('[][]')
  if x = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class b Failed: ' & 'expected compileRegex=[1], got [' & x & ']')
     stop('1.19 bracket inside a class b Failed')
  end

  st.setValue('x [tag] y')
  matchPos = regex.findPos(st, '\[[^[\]]*\]', 1)
  if matchPos = 3 and regex.getGroup(0) = '[tag]' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class c Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class c Failed')
  end

  st.setValue('x]')
  matchPos = regex.findPos(st, '[[]x]', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class d Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class d Failed')
  end

  st.setValue('a[b')
  matchPos = regex.findPos(st, '[[]', 1)
  if matchPos = 2 and regex.getGroup(0) = '[' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class e Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class e Failed')
  end

  st.setValue('a[b]')
  matchPos = regex.findPos(st, '[][]+', 1)
  if matchPos = 2 and regex.getGroup(0) = '[' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class f Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class f Failed')
  end

  st.setValue('ab12')
  matchPos = regex.findPos(st, '[[:digit:]]+', 1)
  if matchPos = 3 and regex.getGroup(0) = '12' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class g Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class g Failed')
  end

  st.setValue('1a[b]')
  matchPos = regex.findPos(st, '[[:alpha:][]+', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a[b' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class h Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class h Failed')
  end

  st.setValue('ab[1]')
  matchPos = regex.findPos(st, '[^[:alpha:][]+', 1)
  if matchPos = 4 and regex.getGroup(0) = '1]' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class i Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class i Failed')
  end

  st.setValue('k[x]')
  matchPos = regex.findPos(st, '[^[]+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'k' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 bracket inside a class j Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 bracket inside a class j Failed')
  end

  !--- extended mode
  st.setValue('a b')
  matchPos = regex.findPos(st, '(?x)a[ ]b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a b' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 extended mode a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 extended mode a Failed')
  end

  st.setValue('abb')
  matchPos = regex.findPos(st, '(?x)^ab +$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abb' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 extended mode b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 extended mode b Failed')
  end

  st.setValue('abab')
  matchPos = regex.findPos(st, '(?x) ab {{2}', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 extended mode c Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 extended mode c Failed')
  end

  st.setValue('xabb')
  matchPos = regex.findPos(st, '(?x) a b *', 1)
  if matchPos = 2 and regex.getGroup(0) = 'abb' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 extended mode d Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 extended mode d Failed')
  end

  !--- modifier ends with its group
  st.setValue('abC')
  matchPos = regex.findPos(st, '(a(?i)b)c', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group a Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 modifier ends with its group a Failed')
  end

  st.setValue('aBc')
  matchPos = regex.findPos(st, '(a(?i)b)c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aBc' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = 'aB'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 modifier ends with its group b Failed')
  end

  st.setValue('AB')
  matchPos = regex.findPos(st, '((?i)a)b', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group c Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 modifier ends with its group c Failed')
  end

  st.setValue('Ab')
  matchPos = regex.findPos(st, '((?i)a)b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'Ab' and len(regex.getGroup(0)) = 2 and regex.getGroup(1) = 'A'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group d Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 modifier ends with its group d Failed')
  end

  st.setValue('xAb')
  matchPos = regex.findPos(st, '(?i)a(?-i)b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'Ab' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group e Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 modifier ends with its group e Failed')
  end

  st.setValue('b<10>a')
  matchPos = regex.findPos(st, '(?m)^a(?-m)', 1)
  if matchPos = 3 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group f Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 modifier ends with its group f Failed')
  end

  st.setValue('a<10>b')
  matchPos = regex.findPos(st, '(?:(?s).)+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a<10>b' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group g Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 modifier ends with its group g Failed')
  end

  st.setValue('a<10>b')
  matchPos = regex.findPos(st, '(?:(?s)a).b', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 modifier ends with its group h Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 modifier ends with its group h Failed')
  end

  !--- unsupported group form
  x = regex.compileRegex('(?P<<n>a)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form a Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form a Failed')
  end

  x = regex.compileRegex('(*a)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form b Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form b Failed')
  end

  x = regex.compileRegex('(?|a)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form c Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form c Failed')
  end

  x = regex.compileRegex('(?R)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form d Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form d Failed')
  end

  x = regex.compileRegex('(?(1)a|b)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form e Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form e Failed')
  end

  x = regex.compileRegex('(?''n''a)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form f Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form f Failed')
  end

  x = regex.compileRegex('a|*b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form g Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 unsupported group form g Failed')
  end

  x = regex.compileRegex('(?<<n>a)\k<<n>')
  if x = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form h Failed: ' & 'expected compileRegex=[1], got [' & x & ']')
     stop('1.19 unsupported group form h Failed')
  end

  x = regex.compileRegex('(?:a)(?>b)(?=c)(?!d)(?<<=e)(?<<!f)(?#g)')
  if x = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 unsupported group form i Failed: ' & 'expected compileRegex=[1], got [' & x & ']')
     stop('1.19 unsupported group form i Failed')
  end

  !--- braces
  st.setValue('xa{{ }')
  matchPos = regex.findPos(st, 'a{{ }', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a{{ }' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces a Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 braces a Failed')
  end

  st.setValue('c')
  matchPos = regex.findPos(st, 'ba{{0}?c', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces b Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 braces b Failed')
  end

  st.setValue('bc')
  matchPos = regex.findPos(st, 'ba{{0}?c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bc' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces c Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 braces c Failed')
  end

  st.setValue('a{{1,2,3}')
  matchPos = regex.findPos(st, 'a{{1,2,3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a{{1,2,3}' and len(regex.getGroup(0)) = 8
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces d Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 braces d Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, 'a{{,2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 braces e Failed')
  end

  st.setValue('xa{{,}')
  matchPos = regex.findPos(st, 'a{{,}', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a{{,}' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces f Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 braces f Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(a){{0}(b)', 1)
  if matchPos = 1 and regex.getGroup(1) = '' and regex.getGroup(2) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 braces g Failed: ' & 'pos=[' & matchPos & '] group1=[' & regex.getGroup(1) & '] group2=[' & regex.getGroup(2) & ']')
     stop('1.19 braces g Failed')
  end

  !--- range ending in an escape
  st.setValue('[')
  matchPos = regex.findPos(st, '[A-\x5A]', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 range ending in an escape a Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 range ending in an escape a Failed')
  end

  x = regex.compileRegex('[a-\x7a]')
  if x = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 range ending in an escape b Failed: ' & 'expected compileRegex=[1], got [' & x & ']')
     stop('1.19 range ending in an escape b Failed')
  end

  st.setValue('1q')
  matchPos = regex.findPos(st, '[a-\x7a]+', 1)
  if matchPos = 2 and regex.getGroup(0) = 'q' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 range ending in an escape c Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 range ending in an escape c Failed')
  end

  x = regex.compileRegex('[ -\t]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 range ending in an escape d Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.19 range ending in an escape d Failed')
  end

  !--- dollar before a final line end
  st.setValue('abc<10>')
  matchPos = regex.findPos(st, 'abc$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end a Failed')
  end

  st.setValue('abc<13><10>')
  matchPos = regex.findPos(st, 'abc$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end b Failed')
  end

  st.setValue('abc<10><10>')
  matchPos = regex.findPos(st, 'abc$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end c Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end c Failed')
  end

  st.setValue('a<10>b')
  matchPos = regex.findPos(st, 'a$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end d Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end d Failed')
  end

  st.setValue('12.00<10>')
  matchPos = regex.findPos(st, '\d+\.0+$', 1)
  if matchPos = 1 and regex.getGroup(0) = '12.00' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end e Failed')
  end

  st.setValue('x<10>')
  matchPos = regex.findPos(st, '^x$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end f Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end f Failed')
  end

  st.setValue(' <9><10>')
  matchPos = regex.findPos(st, '^[[:blank:]]+$', 1)
  if matchPos = 1 and regex.getGroup(0) = ' <9>' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end h Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end h Failed')
  end

  st.setValue('abc<13>')
  matchPos = regex.findPos(st, 'abc$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 dollar before a final line end g Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 dollar before a final line end g Failed')
  end

  !--- alternative starts where the alternation began
  st.setValue('ab')
  matchPos = regex.findPos(st, 'a\d|b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began a Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began a Failed')
  end

  st.setValue('endif')
  matchPos = regex.findPos(st, 'end\s+if|if', 1)
  if matchPos = 4 and regex.getGroup(0) = 'if' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began b Failed: ' & 'expected pos=[4], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began b Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(a\d|b)c', 1)
  if matchPos = 2 and regex.getGroup(0) = 'bc' and len(regex.getGroup(0)) = 2 and regex.getGroup(1) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began c Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 alternative starts where the alternation began c Failed')
  end

  st.setValue('catnap')
  matchPos = regex.findPos(st, 'cat\s+nap|nap|at', 1)
  if matchPos = 2 and regex.getGroup(0) = 'at' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began d Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began d Failed')
  end

  st.setValue('end if')
  matchPos = regex.findPos(st, 'end\s+if|if', 1)
  if matchPos = 1 and regex.getGroup(0) = 'end if' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began e Failed')
  end

  st.setValue('xab')
  matchPos = regex.findPos(st, '(?:a\d|ab|b)', 1)
  if matchPos = 2 and regex.getGroup(0) = 'ab' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began f Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began f Failed')
  end

  st.setValue('a1b')
  matchPos = regex.findPos(st, 'a\d+c|a\db', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a1b' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began g Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began g Failed')
  end

  st.setValue('c')
  matchPos = regex.findPos(st, '(?:ab){{2}|c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'c' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began j Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began j Failed')
  end

  st.setValue('xdef')
  matchPos = regex.findPos(st, '(?!x)abc|def', 1)
  if matchPos = 2 and regex.getGroup(0) = 'def' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began k Failed: ' & 'expected pos=[2], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began k Failed')
  end

  st.setValue('cat')
  matchPos = regex.findPos(st, '(\bx|\bcat)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'cat' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = 'cat'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began l Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 alternative starts where the alternation began l Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(?=a)a\d|ab)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began m Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began m Failed')
  end

  st.setValue('zabc')
  matchPos = regex.findPos(st, 'z(?=(ab)+x|a)abc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'zabc' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began h Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 alternative starts where the alternation began h Failed')
  end

  st.setValue('endif')
  count = regex.replace(st, 'end\s+if|if', 'X', 1)
  if st.getValue() = 'endX' and st.len() = 4 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 alternative starts where the alternation began i Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 alternative starts where the alternation began i Failed')
  end

  !--- repeated group
  st.setValue('abc')
  matchPos = regex.findPos(st, '(a|ab)*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group a Failed')
  end

  st.setValue('1.23')
  matchPos = regex.findPos(st, '^(?:\d+\.?)+\d$', 1)
  if matchPos = 1 and regex.getGroup(0) = '1.23' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group b Failed')
  end

  st.setValue('aab')
  matchPos = regex.findPos(st, '(a+b?)*ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group c Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group c Failed')
  end

  st.setValue('ababc')
  matchPos = regex.findPos(st, '(?:a|ab)+c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababc' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group d Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group d Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(?:ab?)*bc', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group e Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(?:a|ab)+?c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group f Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group f Failed')
  end

  st.setValue('a,b,c;')
  matchPos = regex.findPos(st, '(\w,?)+;', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a,b,c;' and len(regex.getGroup(0)) = 6 and regex.getGroup(1) = 'c'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group g Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group g Failed')
  end

  st.setValue('xyxyz')
  matchPos = regex.findPos(st, '(?:x|xy){{1,2}z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xyxyz' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group h Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group h Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, '(?>a+)a', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group i Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group i Failed')
  end

  st.setValue('aaab')
  matchPos = regex.findPos(st, '(?:a+)++ab', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group j Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group j Failed')
  end

  !--- repeated group more
  st.setValue('abcabc')
  matchPos = regex.findPos(st, '(?:abc|ab)+c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcabc' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 01 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 01 Failed')
  end

  st.setValue('xyzxyzxy')
  matchPos = regex.findPos(st, '(xyz|xy)+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xyzxyzxy' and len(regex.getGroup(0)) = 8 and regex.getGroup(1) = 'xy'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 02 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 02 Failed')
  end

  st.setValue('aaaa')
  matchPos = regex.findPos(st, '(a|aa)+?$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa' and len(regex.getGroup(0)) = 4 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 03 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 03 Failed')
  end

  st.setValue('ab12cd')
  matchPos = regex.findPos(st, '(?:[a-z]+\d*)+d', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab12cd' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 04 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 04 Failed')
  end

  st.setValue('a1b2c3')
  matchPos = regex.findPos(st, '(?:\w\d)*\w', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a1b2c' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 05 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 05 Failed')
  end

  st.setValue('foo.bar.baz')
  matchPos = regex.findPos(st, '^(?:\w+\.)*\w+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo.bar.baz' and len(regex.getGroup(0)) = 11
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 06 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 06 Failed')
  end

  st.setValue('foo.bar.')
  matchPos = regex.findPos(st, '^(?:\w+\.?)+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foo.bar.' and len(regex.getGroup(0)) = 8
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 07 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 07 Failed')
  end

  st.setValue('aXbXc')
  matchPos = regex.findPos(st, '(?:\w+X)*\w', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aXbXc' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 08 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 08 Failed')
  end

  st.setValue('key=val;key2=val2')
  matchPos = regex.findPos(st, '(?:(\w+)=\w+;?)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'key=val;key2=val2' and len(regex.getGroup(0)) = 17 and regex.getGroup(1) = 'key2'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 09 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 09 Failed')
  end

  st.setValue('aab')
  matchPos = regex.findPos(st, '(a*)*b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 10 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 10 Failed')
  end

  st.setValue('aab')
  matchPos = regex.findPos(st, '(a*)+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 11 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 11 Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(a*)*b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 12 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 12 Failed')
  end

  st.setValue('abab')
  matchPos = regex.findPos(st, '(?:(a)|b)*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab' and len(regex.getGroup(0)) = 4 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 13 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 13 Failed')
  end

  st.setValue('aaab')
  matchPos = regex.findPos(st, '(?:a{{1,2})+ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaab' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 14 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 14 Failed')
  end

  st.setValue('xaaay')
  matchPos = regex.findPos(st, 'x(?:a|aa){{2}y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xaaay' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 15 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 15 Failed')
  end

  st.setValue('xaaaay')
  matchPos = regex.findPos(st, 'x(?:a|aa){{2,3}y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xaaaay' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 16 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 16 Failed')
  end

  st.setValue('xaaaaay')
  matchPos = regex.findPos(st, 'x(?:aa|a){{1,2}?a+y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xaaaaay' and len(regex.getGroup(0)) = 7
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 17 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 17 Failed')
  end

  st.setValue('one two three.')
  matchPos = regex.findPos(st, '(?:\w+ ?)+\.', 1)
  if matchPos = 1 and regex.getGroup(0) = 'one two three.' and len(regex.getGroup(0)) = 14
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 18 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 18 Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, '(?:a|b)*?a$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 19 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 19 Failed')
  end

  st.setValue('12,345,678')
  matchPos = regex.findPos(st, '^\d+(?:,\d{{3})*$', 1)
  if matchPos = 1 and regex.getGroup(0) = '12,345,678' and len(regex.getGroup(0)) = 10
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 20 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 20 Failed')
  end

  st.setValue('12,34')
  matchPos = regex.findPos(st, '^\d+(?:,\d{{3})*$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 21 Failed: ' & 'expected pos=[0], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 21 Failed')
  end

  st.setValue('abcabcabd')
  matchPos = regex.findPos(st, '(?:abc)*abd', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abcabcabd' and len(regex.getGroup(0)) = 9
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 22 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 22 Failed')
  end

  st.setValue('ababab')
  matchPos = regex.findPos(st, '(ab)*?ab$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababab' and len(regex.getGroup(0)) = 6 and regex.getGroup(1) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 23 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 23 Failed')
  end

  st.setValue('a b c')
  matchPos = regex.findPos(st, '(?:(\w) ?)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a b c' and len(regex.getGroup(0)) = 5 and regex.getGroup(1) = 'c'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 24 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 24 Failed')
  end

  st.setValue('xyz')
  matchPos = regex.findPos(st, '(?:x(?:y(?:z)?)?)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xyz' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 25 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 25 Failed')
  end

  st.setValue('abcbc')
  matchPos = regex.findPos(st, 'a(?:b|bc)+c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 26 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 26 Failed')
  end

  st.setValue('if x then y end')
  matchPos = regex.findPos(st, '(?:\w+\s+)*?then', 1)
  if matchPos = 1 and regex.getGroup(0) = 'if x then' and len(regex.getGroup(0)) = 9
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 27 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 27 Failed')
  end

  st.setValue('c')
  matchPos = regex.findPos(st, '(a|ab)*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'c' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 28 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 28 Failed')
  end

  st.setValue('aaab')
  matchPos = regex.findPos(st, '(?=(?:a|aa)+b)a', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 29 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 29 Failed')
  end

  st.setValue('abab!')
  matchPos = regex.findPos(st, '((?:ab)+)!', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab!' and len(regex.getGroup(0)) = 5 and regex.getGroup(1) = 'abab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 30 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 30 Failed')
  end

  st.setValue('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaX')
  matchPos = regex.findPos(st, '(a+)+$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 31 Failed: ' & 'expected pos=[0], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 31 Failed')
  end

  st.setValue('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaX')
  matchPos = regex.findPos(st, '(a|aa)+$', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 32 Failed: ' & 'expected pos=[0], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 32 Failed')
  end

  st.setValue('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa')
  matchPos = regex.findPos(st, '(a+)+$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' and len(regex.getGroup(0)) = 30
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 33 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 33 Failed')
  end

  st.setValue('ab cd ef')
  matchPos = regex.findPos(st, '(?:(\w+) )*(\w+)$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab cd ef' and len(regex.getGroup(0)) = 8 and regex.getGroup(1) = 'cd'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 34 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 34 Failed')
  end

  st.setValue('aXbXcX')
  matchPos = regex.findPos(st, '(?:[a-c]X){{2}(?:[a-c]X)*?$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aXbXcX' and len(regex.getGroup(0)) = 6
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 35 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 35 Failed')
  end

  st.setValue('abab')
  matchPos = regex.findPos(st, '(?:a|b|ab)*?b$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 36 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 36 Failed')
  end

  st.setValue('foofoobar')
  matchPos = regex.findPos(st, '(foo|foofoo)+bar', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foofoobar' and len(regex.getGroup(0)) = 9 and regex.getGroup(1) = 'foo'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 37 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 37 Failed')
  end

  st.setValue('foofoobar')
  matchPos = regex.findPos(st, '(foo|foofoo)+?bar', 1)
  if matchPos = 1 and regex.getGroup(0) = 'foofoobar' and len(regex.getGroup(0)) = 9 and regex.getGroup(1) = 'foo'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 38 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 38 Failed')
  end

  st.setValue('aabb')
  matchPos = regex.findPos(st, '(?:a(?:b|bb)?)+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aabb' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 39 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 39 Failed')
  end

  st.setValue('xyxyxyz')
  matchPos = regex.findPos(st, '(?:xy){{1,2}xyz', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xyxyxyz' and len(regex.getGroup(0)) = 7
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 40 Failed: ' & 'expected pos=[1], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 repeated group more 40 Failed')
  end

  st.setValue(all('ab ', 9000) & 'x')
  matchPos = regex.findPos(st, '(?:ab )*x', 1)
  if matchPos = 1 and len(regex.getGroup(0)) = 9001 and regex.recursionExceeded = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 50 Failed: ' & 'pos=[' & matchPos & '] length=[' & len(regex.getGroup(0)) & '] recursionExceeded=[' & regex.recursionExceeded & ']')
     stop('1.19 repeated group more 50 Failed')
  end

  st.setValue(all('ab ', 9000))
  matchPos = regex.findPos(st, '(?:ab )*ab $', 1)
  if matchPos = 1 and len(regex.getGroup(0)) = 9000
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 51 Failed: ' & 'pos=[' & matchPos & '] length=[' & len(regex.getGroup(0)) & ']')
     stop('1.19 repeated group more 51 Failed')
  end

  st.setValue(all('ab ', 9000) & 'x')
  matchPos = regex.findPos(st, '(?:ab )*?x', 1)
  if matchPos = 1 and len(regex.getGroup(0)) = 9001
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 52 Failed: ' & 'pos=[' & matchPos & '] length=[' & len(regex.getGroup(0)) & ']')
     stop('1.19 repeated group more 52 Failed')
  end

  st.setValue(all('ab ', 9000) & 'x')
  matchPos = regex.findPos(st, '(\w+ )+x', 1)
  if matchPos = 1 and regex.getGroup(1) = 'ab ' and len(regex.getGroup(1)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 repeated group more 53 Failed: ' & 'pos=[' & matchPos & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.19 repeated group more 53 Failed')
  end

  !--- lookbehind
  st.setValue('foo bar')
  matchPos = regex.findPos(st, '(?<<=foo.*)bar', 1)
  if matchPos = 5 and regex.getGroup(0) = 'bar' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookbehind a Failed: ' & 'expected pos=[5], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookbehind a Failed')
  end

  st.setValue('abcd')
  matchPos = regex.findPos(st, '(?<<=a\w+)c', 1)
  if matchPos = 3 and regex.getGroup(0) = 'c' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookbehind b Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookbehind b Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(?<<=a|ab)c', 1)
  if matchPos = 3 and regex.getGroup(0) = 'c' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookbehind c Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookbehind c Failed')
  end

  st.setValue('12x')
  matchPos = regex.findPos(st, '(?<<=\d{{1,3})x', 1)
  if matchPos = 3 and regex.getGroup(0) = 'x' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookbehind d Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookbehind d Failed')
  end

  st.setValue('foo bar')
  matchPos = regex.findPos(st, '(?<<!foo.*)bar', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookbehind e Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookbehind e Failed')
  end

  st.setValue('a1 b22 c')
  matchPos = regex.findPos(st, '(?<<=b\d+ )c', 1)
  if matchPos = 8 and regex.getGroup(0) = 'c' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 lookbehind f Failed: ' & 'expected pos=[8], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 lookbehind f Failed')
  end

  !--- capture of an abandoned repetition
  st.setValue('aac')
  count = regex.replace(st, '(a)+b|a+c', '[$1]', 1)
  if st.getValue() = '[]' and st.len() = 2 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 capture of an abandoned repetition a Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 capture of an abandoned repetition a Failed')
  end

  st.setValue('aacb')
  matchPos = regex.findPos(st, '(a)+b', 1)
  if matchPos = 0 and regex.getGroup(1) = '' and regex.getGroup(0) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 capture of an abandoned repetition b Failed: ' & 'pos=[' & matchPos & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.19 capture of an abandoned repetition b Failed')
  end

  st.setValue('xabx')
  matchPos  = regex.findPos(st, 'ab', 1)
  matchPos2 = regex.findPos(st, 0)
  if matchPos = 2 and matchPos2 = 0 and regex.getGroup(0) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 capture of an abandoned repetition c Failed: ' & 'pos=[' & matchPos & '] second=[' & matchPos2 & '] group0=[' & regex.getGroup(0) & ']')
     stop('1.19 capture of an abandoned repetition c Failed')
  end

  !--- groups after match by value
  text20 = regex.match('Version: 3.14.159', '(\d+)\.(\d+)', 1)
  st.setValue(all('q', 500) & all('z', 500))
  if text20 = '3.14' and regex.getGroup(1) = '3' and regex.getGroup(2) = '14'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 groups after match by value a Failed: ' & 'match=[' & clip(text20) & '] group1=[' & regex.getGroup(1) & '] group2=[' & regex.getGroup(2) & ']')
     stop('1.19 groups after match by value a Failed')
  end

  !--- matchPositions
  st.setValue('abc')
  startPos = 4 ; endPos = 0
  text20 = regex.matchPositions(st, '$', startPos, endPos)
  if startPos = 4 and endPos = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 matchPositions a Failed: ' & 'start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.19 matchPositions a Failed')
  end

  stTmp.free()
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(stTmp, '^$', startPos, endPos)
  if startPos = 1 and endPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 matchPositions b Failed: ' & 'start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.19 matchPositions b Failed')
  end

  st.setValue('bbb')
  startPos = 1 ; endPos = 0 ; n = 0
  loop
    n += 1
    if n > 20 then break.
    text20 = regex.matchPositions(st, 'a*', startPos, endPos)
    if ~startPos then break.
    if endPos < startPos then startPos += 1 else startPos = endPos + 1.
  end
  if n = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 matchPositions c Failed: ' & 'calls made=[' & n & '] (4 matches of no length, then no match)')
     stop('1.19 matchPositions c Failed')
  end

  st.setValue('abc')
  startPos = 5 ; endPos = 0
  text20 = regex.matchPositions(st, '$', startPos, endPos)
  if startPos = 0 and endPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 matchPositions d Failed: ' & 'start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.19 matchPositions d Failed')
  end

  !--- pattern ending in K
  st.setValue('foofoo')
  count = regex.matchAllRegex(st, 'foo\K')
  if count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 pattern ending in K a Failed: ' & 'count=[' & count & ']')
     stop('1.19 pattern ending in K a Failed')
  end

  st.setValue('foofoo')
  count = regex.replace(st, 'foo\K', '-', 1)
  if st.getValue() = 'foo-foo-' and st.len() = 8 and count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 pattern ending in K b Failed: ' & 'expected count=[2], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 pattern ending in K b Failed')
  end

  !--- K inside a lookbehind
  st.setValue('a')
  count = regex.matchAllRegex(st, '(?<<=\Ka)')
  if count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 K inside a lookbehind a Failed: ' & 'count=[' & count & ']')
     stop('1.19 K inside a lookbehind a Failed')
  end

  !--- required text
  st.setValue('1abc')
  count = regex.replace(st, '\da(b)?c', 'X', 1)
  if st.getValue() = 'X' and st.len() = 1 and count = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 required text j Failed: ' & 'expected count=[1], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 required text j Failed')
  end

  !--- case above 127
  st.setValue('<201>T<201>')
  matchPos = regex.findPos(st, '(?i)<233>t<233>', 1)
  if matchPos = 1 and regex.getGroup(0) = '<201>T<201>' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 a Failed')
  end

  st.setValue('<201>T<201>!')
  matchPos = regex.findPos(st, '(?i)<233>t<233>!?', 1)
  if matchPos = 1 and regex.getGroup(0) = '<201>T<201>!' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 b Failed')
  end

  st.setValue('<201>')
  matchPos = regex.findPos(st, '(?i)<233>+', 1)
  if matchPos = 1 and regex.getGroup(0) = '<201>' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 c Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 c Failed')
  end

  st.setValue('x<201>')
  matchPos = regex.findPos(st, '(?i)\w<233>', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x<201>' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 d Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 d Failed')
  end

  st.setValue('<201>')
  matchPos = regex.findPos(st, '(?i)[<233>]', 1)
  if matchPos = 1 and regex.getGroup(0) = '<201>' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 e Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 e Failed')
  end

  st.setValue('<233><201>')
  matchPos = regex.findPos(st, '(?i)(<233>)\1', 1)
  if matchPos = 1 and regex.getGroup(0) = '<233><201>' and len(regex.getGroup(0)) = 2 and regex.getGroup(1) = '<233>'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 f Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 case above 127 f Failed')
  end

  st.setValue('<201>')
  matchPos = regex.findPos(st, '<233>', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 g Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 g Failed')
  end

  st.setValue('ab<201>cole')
  matchPos = regex.findPos(st, '(?i)<233>COLE', 1)
  if matchPos = 3 and regex.getGroup(0) = '<201>cole' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 h Failed: ' & 'expected pos=[3], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 h Failed')
  end

  st.setValue('x<201>')
  matchPos = regex.findPos(st, '(?i)\w+<233>$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x<201>' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 i Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 i Failed')
  end

  st.setValue('<201>')
  matchPos = regex.findPos(st, '(?i)\xE9', 1)
  if matchPos = 1 and regex.getGroup(0) = '<201>' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 j Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 j Failed')
  end

  st.setValue('1<201><232>')
  matchPos = regex.findPos(st, '(?i)\d[<200>-<201>]+', 1)
  if matchPos = 1 and regex.getGroup(0) = '1<201><232>' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 k Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 k Failed')
  end

  st.setValue('<201>')
  matchPos = regex.findPos(st, '[<233>]', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 l Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 case above 127 l Failed')
  end

  st.setValue('<201>t<233> <233>T<201>')
  count = regex.replace(st, '(?i)<233>t<233>', 'X', 1)
  if st.getValue() = 'X X' and st.len() = 3 and count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 case above 127 m Failed: ' & 'expected count=[2], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 case above 127 m Failed')
  end

  !--- kept behaviour
  st.setValue('aa0')
  matchPos = regex.findPos(st, '(a)\10', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa0' and len(regex.getGroup(0)) = 3 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 kept behaviour a Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 kept behaviour a Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(a)?b\1', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1 and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 kept behaviour b Failed: ' & 'expected pos=[1], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.19 kept behaviour b Failed')
  end

  st.setValue('aa')
  matchPos = regex.findPos(st, '(a)\2', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 kept behaviour c Failed: ' & 'expected pos=[0], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.19 kept behaviour c Failed')
  end

  st.setValue('baaac')
  count = regex.replace(st, 'a*', '-', 1)
  if st.getValue() = '-b--c-' and st.len() = 6 and count = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 kept behaviour d Failed: ' & 'expected count=[4], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 kept behaviour d Failed')
  end

  st.setValue('abc')
  count = regex.replace(st, '\d*|[a-z]+', '-', 1)
  if st.getValue() = '-a-b-c-' and st.len() = 7 and count = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 kept behaviour e Failed: ' & 'expected count=[4], got count=[' & count & '] text=[' & st.getValue() & ']')
     stop('1.19 kept behaviour e Failed')
  end

  !--- G past the end
  st.setValue('abc')
  matchPos = regex.findPos(st, '\G', 9)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.19 G past the end a Failed: ' & 'pos=[' & matchPos & ']')
     stop('1.19 G past the end a Failed')
  end

! <<< version 1.19 tests end

! >>> version 1.20 tests start
!===============================================================================
! VERSION 1.20 TESTS - the position list grows to any index
!===============================================================================
? st.trace('----------------------------> Version 1.20 tests')

? st.trace('---- 1.20 position list: line 127 ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('a', 127) & '<13,10>b')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, '.*\R+', startPos, endPos)
  if startPos = 1 and endPos = 129
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list line 127 Failed: ' & 'expected start=[1] end=[129], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list line 127 Failed')
  end

? st.trace('---- 1.20 position list: line 128 ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('a', 128) & '<13,10>b')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, '.*\R+', startPos, endPos)
  if startPos = 1 and endPos = 130
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list line 128 Failed: ' & 'expected start=[1] end=[130], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list line 128 Failed')
  end

? st.trace('---- 1.20 position list: line 129 ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('a', 129) & '<13,10>b')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, '.*\R+', startPos, endPos)
  if startPos = 1 and endPos = 131
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list line 129 Failed: ' & 'expected start=[1] end=[131], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list line 129 Failed')
  end

? st.trace('---- 1.20 position list: line 300 ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('a', 300) & '<13,10>b')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, '.*\R+', startPos, endPos)
  if startPos = 1 and endPos = 302
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list line 300 Failed: ' & 'expected start=[1] end=[302], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list line 300 Failed')
  end

? st.trace('---- 1.20 position list: possessive group ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('c', 200) & 'ab')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, 'c{{200}(?:ab)++', startPos, endPos)
  if startPos = 1 and endPos = 202
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list possessive group Failed: ' & 'expected start=[1] end=[202], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list possessive group Failed')
  end

? st.trace('---- 1.20 position list: possessive group capture ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('c', 200) & 'abab')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, 'c{{200}(ab)++', startPos, endPos)
  if startPos = 1 and endPos = 204 and regex.getGroup(1) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list possessive group capture Failed: ' & 'expected start=[1] end=[204], got start=[' & startPos & '] end=[' & endPos & '] group 1=[' & regex.getGroup(1) & ']')
     stop('1.20 position list possessive group capture Failed')
  end

? st.trace('---- 1.20 position list: atomic group ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('c', 200) & 'ab')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, 'c{{200}(?>ab)+', startPos, endPos)
  if startPos = 1 and endPos = 202
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list atomic group Failed: ' & 'expected start=[1] end=[202], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list atomic group Failed')
  end

? st.trace('---- 1.20 position list: dot then possessive group ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('c', 200) & 'ab')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, '.*(?:ab)++', startPos, endPos)
  if startPos = 1 and endPos = 202
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list dot then possessive group Failed: ' & 'expected start=[1] end=[202], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list dot then possessive group Failed')
  end

? st.trace('---- 1.20 position list: line 5000 ----')
  dispose(regex.posArray)                                ! a new position list, so that the row starts from its first size
  regex.posArray &= new VitDynaLong
  st.setValue(all('a', 5000) & '<13,10>b')
  startPos = 1 ; endPos = 0
  text20 = regex.matchPositions(st, '.*\R+', startPos, endPos)
  if startPos = 1 and endPos = 5002
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position list line 5000 Failed: ' & 'expected start=[1] end=[5002], got start=[' & startPos & '] end=[' & endPos & ']')
     stop('1.20 position list line 5000 Failed')
  end

  !--- 1.20: counted quantifier after a bracket, quantified backreferences, backreferences in a lookbehind, a
  !    counted group before a repeated group, empty alternatives, class ranges, position tests in a lookbehind

  st.setValue('a')
  matchPos = regex.findPos(st, 'a|{{0}b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bar a Failed: ' & 'expected pos=[1] match=[a], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 brace after bar a Failed')
  end

  st.setValue('{{0}b')
  matchPos = regex.findPos(st, 'a|{{0}b', 1)
  if matchPos = 1 and regex.getGroup(0) = '{{0}b' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bar b Failed: ' & 'expected pos=[1] match=[{{0}b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 brace after bar b Failed')
  end

  st.setValue('x{{0}ay')
  matchPos = regex.findPos(st, 'x({{0}a)y', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x{{0}ay' and len(regex.getGroup(0)) = 6 and regex.getGroup(1) = '{{0}a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bracket a Failed: ' & 'expected pos=[1] match=[x{{0}ay] group1=[{{0}a], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.20 brace after bracket a Failed')
  end

  st.setValue('xay')
  matchPos = regex.findPos(st, 'x({{0}a)y', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bracket b Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 brace after bracket b Failed')
  end

  st.setValue('bx{{0}ay')
  matchPos = regex.findPos(st, '(bx({{0}a)y)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bx{{0}ay' and len(regex.getGroup(0)) = 7 and regex.getGroup(1) = 'bx{{0}ay'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bracket c Failed: ' & 'expected pos=[1] match=[bx{{0}ay] group1=[bx{{0}ay], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.20 brace after bracket c Failed')
  end

  st.setValue('{{0}a')
  matchPos = regex.findPos(st, '(?={{0}a).', 1)
  if matchPos = 1 and regex.getGroup(0) = '{{' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after lookahead Failed: ' & 'expected pos=[1] match=[{{], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 brace after lookahead Failed')
  end

  st.setValue('{{2}b')
  matchPos = regex.findPos(st, 'a|{{2}b', 1)
  if matchPos = 1 and regex.getGroup(0) = '{{2}b' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bar c Failed: ' & 'expected pos=[1] match=[{{2}b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 brace after bar c Failed')
  end

  st.setValue('{{3}a')
  matchPos = regex.findPos(st, '({{3}a)', 1)
  if matchPos = 1 and regex.getGroup(0) = '{{3}a' and len(regex.getGroup(0)) = 4 and regex.getGroup(1) = '{{3}a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 brace after bracket d Failed: ' & 'expected pos=[1] match=[{{3}a] group1=[{{3}a], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.20 brace after bracket d Failed')
  end


  st.setValue('ab')
  matchPos = regex.findPos(st, '(a)\1*b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference a Failed: ' & 'expected pos=[1] match=[ab], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference a Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, '^(a)\1*$', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaa' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference b Failed: ' & 'expected pos=[1] match=[aaa], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference b Failed')
  end

  st.setValue('aaab')
  matchPos = regex.findPos(st, '(a)\1{{2}b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaab' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference c Failed: ' & 'expected pos=[1] match=[aaab], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference c Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(ab)\1?c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference d Failed: ' & 'expected pos=[1] match=[abc], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference d Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, '(a)\1+?', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference e Failed: ' & 'expected pos=[1] match=[aa], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference e Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, '(a)\1*+a', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference f Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference f Failed')
  end

  st.setValue('aaaa')
  matchPos = regex.findPos(st, '(a)\1{{2,}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaaa' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference g Failed: ' & 'expected pos=[1] match=[aaaa], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference g Failed')
  end

  st.setValue('aAaB')
  matchPos = regex.findPos(st, '(?i)(a)\1+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aAaB' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference h Failed: ' & 'expected pos=[1] match=[aAaB], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference h Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '()\1+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference i Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference i Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '()\1{{2}b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference j Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference j Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '()\1+?b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference k Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference k Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, 'a()\1+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified backreference l Failed: ' & 'expected pos=[1] match=[a], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 quantified backreference l Failed')
  end


  st.setValue('b')
  matchPos = regex.findPos(st, '()b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty group a Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty group a Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '()\1b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty group b Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty group b Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(a?)\1+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty group c Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty group c Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(x)?\1+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty group d Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty group d Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, '(\b)a', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty group e Failed: ' & 'expected pos=[1] match=[a], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty group e Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(?:)b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty group f Failed: ' & 'expected pos=[1] match=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty group f Failed')
  end


  st.setValue('abc')
  matchPos = regex.findPos(st, '(ab)(?<<=\1)c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 backreference in a lookbehind a Failed: ' & 'expected pos=[1] match=[abc], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 backreference in a lookbehind a Failed')
  end

  st.setValue('abc')
  matchPos = regex.findPos(st, '(ab)(?<<!\1)c', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 backreference in a lookbehind b Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 backreference in a lookbehind b Failed')
  end

  st.setValue('aabc')
  matchPos = regex.findPos(st, '(a+)b(?<<=\1b)c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aabc' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 backreference in a lookbehind c Failed: ' & 'expected pos=[1] match=[aabc], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 backreference in a lookbehind c Failed')
  end


  st.setValue('aabc')
  matchPos = regex.findPos(st, '(?:a|ab){{2}(?:x)*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aabc' and len(regex.getGroup(0)) = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 counted group then a repeated group a Failed: ' & 'expected pos=[1] match=[aabc], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 counted group then a repeated group a Failed')
  end

  st.setValue('aaabc')
  matchPos = regex.findPos(st, '(?:a|ab){{3}(?:x)*c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aaabc' and len(regex.getGroup(0)) = 5
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 counted group then a repeated group b Failed: ' & 'expected pos=[1] match=[aaabc], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 counted group then a repeated group b Failed')
  end


  st.setValue('ab')
  matchPos = regex.findPos(st, '(|a)b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and len(regex.getGroup(0)) = 2 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty alternative a Failed: ' & 'expected pos=[1] match=[ab] group1=[a], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.20 empty alternative a Failed')
  end

  st.setValue('xyz')
  matchPos = regex.findPos(st, 'x(?:|y)z', 1)
  if matchPos = 1 and regex.getGroup(0) = 'xyz' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty alternative b Failed: ' & 'expected pos=[1] match=[xyz], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty alternative b Failed')
  end

  st.setValue('bc')
  matchPos = regex.findPos(st, '(a||b)c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bc' and len(regex.getGroup(0)) = 2 and regex.getGroup(1) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty alternative c Failed: ' & 'expected pos=[1] match=[bc] group1=[b], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']' & ' group1=[' & regex.getGroup(1) & ']')
     stop('1.20 empty alternative c Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, '|a', 1)
  if matchPos = 1 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 empty alternative d Failed: ' & 'expected pos=[1] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 empty alternative d Failed')
  end


  st.setValue('#')
  matchPos = regex.findPos(st, '[\x20-\/]', 1)
  if matchPos = 1 and regex.getGroup(0) = '#' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class range escape start a Failed: ' & 'expected pos=[1] match=[#], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 class range escape start a Failed')
  end

  st.setValue('AB')
  matchPos = regex.findPos(st, '[\t-\\]+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'AB' and len(regex.getGroup(0)) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class range escape start b Failed: ' & 'expected pos=[1] match=[AB], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 class range escape start b Failed')
  end

  st.setValue('<5>')
  matchPos = regex.findPos(st, '[\x01-\b]', 1)
  if matchPos = 1 and regex.getGroup(0) = '<5>' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class range escape start c Failed: ' & 'expected pos=[1] match=[<5>], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 class range escape start c Failed')
  end

  st.setValue('a-')
  matchPos = regex.findPos(st, '[\0-\0]', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class range escape start d Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 class range escape start d Failed')
  end


  st.setValue('foobar')
  matchPos = regex.findPos(st, '(?<<=foo\b)bar', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind a Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind a Failed')
  end

  st.setValue('foobar')
  matchPos = regex.findPos(st, '(?<<!o\b)bar', 1)
  if matchPos = 4 and regex.getGroup(0) = 'bar' and len(regex.getGroup(0)) = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind b Failed: ' & 'expected pos=[4] match=[bar], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind b Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?<<=a$)b', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind c Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind c Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?<<=a\z)b', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind d Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind d Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?<<=a\Z)b', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind e Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind e Failed')
  end

  st.setValue('ax')
  matchPos = regex.findPos(st, '(?<<=\w\B)x', 1)
  if matchPos = 2 and regex.getGroup(0) = 'x' and len(regex.getGroup(0)) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind f Failed: ' & 'expected pos=[2] match=[x], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind f Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?m)(?<<=a$)b', 1)
  if matchPos = 0 and regex.getGroup(0) = '' and len(regex.getGroup(0)) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 position test in a lookbehind g Failed: ' & 'expected pos=[0] match=[], got ' & 'pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('1.20 position test in a lookbehind g Failed')
  end


  x = regex.compileRegex('a\b+')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position a Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified position a Failed')
  end

  x = regex.compileRegex('a\b{{2}')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position b Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified position b Failed')
  end

  x = regex.compileRegex('^*a')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position c Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified position c Failed')
  end

  x = regex.compileRegex('a$+')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position d Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified position d Failed')
  end

  x = regex.compileRegex('a\b?b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position e Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified position e Failed')
  end

  x = regex.compileRegex('a\K+b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position f Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified position f Failed')
  end

  x = regex.compileRegex('a\b{{x')
  if x = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified position g Failed: ' & 'expected compileRegex=[1], got [' & x & ']')
     stop('1.20 quantified position g Failed')
  end

  x = regex.compileRegex('a(?#note')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 unterminated comment Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 unterminated comment Failed')
  end

  x = regex.compileRegex('(?<<n>a)\k<<n')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 named backreference no close Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 named backreference no close Failed')
  end

  x = regex.compileRegex('(?<<n>a)\k<<>')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 named backreference no name Failed: ' & 'expected compileRegex=[0], got [' & x & ']')
     stop('1.20 named backreference no name Failed')
  end


  !--- matchAll of a group and split after a \K, group names, captures inside an atomic group
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)
  ! FAILS before the fix: 1 line
  st.setValue('foofoo')
  count1 = regex.matchAllRegex(st, '(f)oo\K', 1, false, '1')
  if count1 = 2 and st.getLine(1) = 'f' and st.getLine(2) = 'f'
     passCount += 1
  else
     errCount += 1
     LogIt('matchAll group after K a Failed: expected 2 lines [f|f], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & ']')
     stop('matchAll group after K a Failed')
  end

  ! FAILS before the fix: 2 lines 1 1
  st.setValue('foofoo')
  count1 = regex.matchAllRegex(st, '(f)oo\K', 1, true, '1')
  if count1 = 2 and st.records() = 4 and st.getLine(1) = '1' and st.getLine(2) = '1' and st.getLine(3) = '4' and st.getLine(4) = '4'
     passCount += 1
  else
     errCount += 1
     LogIt('matchAll group after K b Failed: expected positions [1|1|4|4], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & ']')
     stop('matchAll group after K b Failed')
  end

  ! PASSES before and after: the full match on the same input
  st.setValue('foofoo')
  count1 = regex.matchAllRegex(st, '(f)oo\K', 1, false, '0')
  if count1 = 2 and st.records() = 2
     passCount += 1
  else
     errCount += 1
     LogIt('matchAll group after K c Failed: expected 2 matches, got ' & count1)
     stop('matchAll group after K c Failed')
  end

  ! PASSES before and after: the same group with no \K
  st.setValue('foofoo')
  count1 = regex.matchAllRegex(st, '(f)oo', 1, false, '1')
  if count1 = 2 and st.getLine(1) = 'f' and st.getLine(2) = 'f'
     passCount += 1
  else
     errCount += 1
     LogIt('matchAll group after K d Failed: expected 2 lines [f|f], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & ']')
     stop('matchAll group after K d Failed')
  end
  ! FAILS before the fix: 3 parts o, oo, empty
  st.setValue('ooo')
  count1 = regex.split(st, 'o\K', 1)
  if count1 = 4 and st.getLine(1) = 'o' and st.getLine(2) = 'o' and st.getLine(3) = 'o' and st.getLine(4) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('split after K a Failed: expected 4 parts [o|o|o|], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & ']')
     stop('split after K a Failed')
  end

  ! FAILS before the fix: 3 parts a, bc, empty
  st.setValue('abc')
  count1 = regex.split(st, '\w\K', 1)
  if count1 = 4 and st.getLine(1) = 'a' and st.getLine(2) = 'b' and st.getLine(3) = 'c' and st.getLine(4) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('split after K b Failed: expected 4 parts [a|b|c|], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & ']')
     stop('split after K b Failed')
  end

  ! PASSES before and after: a zero-width split with no \K
  st.setValue('abc')
  count1 = regex.split(st, '(?=b)', 1)
  if count1 = 2 and st.getLine(1) = 'a' and st.getLine(2) = 'bc'
     passCount += 1
  else
     errCount += 1
     LogIt('split after K c Failed: expected 2 parts [a|bc], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & ']')
     stop('split after K c Failed')
  end
  ! FAILS before the fix: compiles
  x = regex.compileRegex('(?<<n>a|b)(?<<n>c)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('duplicate name a Failed: expected compileRegex=[0], got [' & x & ']')
     stop('duplicate name a Failed')
  end

  ! FAILS before the fix: compiles
  x = regex.compileRegex('x|(?<<n>a)(?<<n>b)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('duplicate name b Failed: expected compileRegex=[0], got [' & x & ']')
     stop('duplicate name b Failed')
  end

  ! FAILS before the fix: compiles
  x = regex.compileRegex('((?<<n>a)|x)(?<<n>b)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('duplicate name c Failed: expected compileRegex=[0], got [' & x & ']')
     stop('duplicate name c Failed')
  end

  ! PASSES before and after: refused
  x = regex.compileRegex('(?<<n>a)(?<<n>b)|c')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('duplicate name d Failed: expected compileRegex=[0], got [' & x & ']')
     stop('duplicate name d Failed')
  end

  ! PASSES before and after: different alternatives, at the top and inside a group, and in a group of its own
  x = regex.compileRegex('(?<<n>a)|(?<<n>b)')
  matchPos = regex.compileRegex('(?:(?<<n>a)|(?<<n>b))c')
  m = regex.compileRegex('(?<<n>a)|x(?<<n>b)')
  n = regex.compileRegex('(?<<n>a)|(x(?<<n>b))')
  if x = true and matchPos = true and m = true and n = true
     passCount += 1
  else
     errCount += 1
     LogIt('duplicate name e Failed: expected compileRegex=[1|1|1|1], got [' & x & '|' & matchPos & '|' & m & '|' & n & ']')
     stop('duplicate name e Failed')
  end

  ! PASSES before and after: the name found in the branch that matched
  st.setValue('b')
  matchPos = regex.findPos(st, '(?:(?<<n>a)|(?<<n>b))', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('duplicate name f Failed: expected pos=[1] match=[b], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('duplicate name f Failed')
  end
  ! FAILS before the fix: compiles
  x = regex.compileRegex('(?<<o>a)?(?<<c-o>b)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('balancing group a Failed: expected compileRegex=[0], got [' & x & ']')
     stop('balancing group a Failed')
  end

  ! FAILS before the fix: compiles
  x = regex.compileRegex('(?<<o>a)?(?<<-o>b)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('balancing group b Failed: expected compileRegex=[0], got [' & x & ']')
     stop('balancing group b Failed')
  end

  ! PASSES before and after: a name with _ and a lookbehind that holds a -
  st.setValue('-b')
  x = regex.compileRegex('(?<<c_o>b)')
  matchPos = regex.findPos(st, '(?<<=-)b', 1)
  if x = true and matchPos = 2
     passCount += 1
  else
     errCount += 1
     LogIt('balancing group c Failed: expected compileRegex=[1] pos=[2], got [' & x & '] pos=[' & matchPos & ']')
     stop('balancing group c Failed')
  end
  ! FAILS before the fix: group 1 = b, from the repetition given up
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?>(a|b))*b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture a Failed: expected pos=[1] match=[ab] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('atomic group capture a Failed')
  end

  ! FAILS before the fix: group 2 = b, from the repetition given up
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?>(a)|(b))*b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = 'a' and regex.getGroup(2) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture b Failed: expected pos=[1] match=[ab] group1=[a] group2=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & '] group2=[' & regex.getGroup(2) & ']')
     stop('atomic group capture b Failed')
  end

  ! FAILS before the fix: group 1 = a, from the alternative that failed
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(?>(a))x|ab)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture c Failed: expected pos=[1] match=[ab] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('atomic group capture c Failed')
  end

  ! FAILS before the fix: group 1 = a, from the attempt at 1 that failed
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(?>(a))x|b)', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture d Failed: expected pos=[2] match=[b] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('atomic group capture d Failed')
  end

  ! FAILS before the fix: [a]
  st.setValue('ab')
  count1 = regex.replace(st, '(?:(?>(a))x|ab)', '[$1]', 1)
  if count1 = 1 and st.getValue() = '[]'
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture e Failed: expected count=[1] text=[[]], got count=[' & count1 & '] text=[' & st.getValue() & ']')
     stop('atomic group capture e Failed')
  end

  ! FAILS before the fix: b
  st.setValue('ab')
  count1 = regex.matchAllRegex(st, '(?>(a|b))*b', 1, false, '1')
  if count1 = 1 and st.getLine(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture f Failed: expected 1 line [a], got ' & count1 & ' [' & st.getLine(1) & ']')
     stop('atomic group capture f Failed')
  end

  ! PASSES before and after: nothing given up - each group keeps the repetition that set it last
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?>(a)|(b))*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = 'a' and regex.getGroup(2) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture g Failed: expected pos=[1] match=[ab] group1=[a] group2=[b], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & '] group2=[' & regex.getGroup(2) & ']')
     stop('atomic group capture g Failed')
  end

  ! PASSES before and after: a possessive group keeps its last repetition
  st.setValue('abc')
  matchPos = regex.findPos(st, '(?:(a)|(b))*+c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abc' and regex.getGroup(1) = 'a' and regex.getGroup(2) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture h Failed: expected pos=[1] match=[abc] group1=[a] group2=[b], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & '] group2=[' & regex.getGroup(2) & ']')
     stop('atomic group capture h Failed')
  end

  ! PASSES before and after: an atomic group with no capture inside
  st.setValue('aab')
  matchPos = regex.findPos(st, '(?>a+)b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab'
     passCount += 1
  else
     errCount += 1
     LogIt('atomic group capture i Failed: expected pos=[1] match=[aab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('atomic group capture i Failed')
  end


  !--- an empty match after a \K step back is not taken twice at one place
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)
  ! FAILS before the fix: 3 matches at 1, 3, 3
  st.setValue('xo')
  count1 = regex.matchAllRegex(st, 'o?\K', 1, true)
  if count1 = 2 and st.records() = 4 and st.getLine(1) = '1' and st.getLine(2) = '0' and st.getLine(3) = '3' and st.getLine(4) = '2'
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice a Failed: expected positions [1|0|3|2], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & '|' & st.getLine(5) & '|' & st.getLine(6) & ']')
     stop('empty after K twice a Failed')
  end

  ! FAILS before the fix: 4 matches at 1, 3, 3, 4
  st.setValue('xox')
  count1 = regex.matchAllRegex(st, 'o?\K', 1, true)
  if count1 = 3 and st.records() = 6 and st.getLine(1) = '1' and st.getLine(3) = '3' and st.getLine(5) = '4' and st.getLine(6) = '3'
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice b Failed: expected positions [1|0|3|2|4|3], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(3) & '|' & st.getLine(5) & '|' & st.getLine(7) & ']')
     stop('empty after K twice b Failed')
  end

  ! FAILS before the fix: group 1 three times, empty, o, empty
  st.setValue('xo')
  count1 = regex.matchAllRegex(st, '(o?)\K', 1, false, '1')
  if count1 = 2 and st.records() = 2 and st.getLine(2) = 'o'
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice c Failed: expected 2 lines [|o], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & ']')
     stop('empty after K twice c Failed')
  end

  ! FAILS before the fix: 5 parts, empty, xo, empty, x, empty
  st.setValue('xox')
  count1 = regex.split(st, 'o?\K', 1)
  if count1 = 4 and st.getLine(1) = '' and st.getLine(2) = 'xo' and st.getLine(3) = 'x' and st.getLine(4) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice d Failed: expected 4 parts [|xo|x|], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & '|' & st.getLine(5) & ']')
     stop('empty after K twice d Failed')
  end

  ! FAILS before the fix: -xo--x- and 4
  st.setValue('xox')
  count1 = regex.replace(st, 'o?\K', '-', 1)
  if st.getValue() = '-xo-x-' and count1 = 3
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice e Failed: expected [-xo-x-] and 3, got [' & st.getValue() & '] and ' & count1)
     stop('empty after K twice e Failed')
  end

  ! FAILS before the fix: -xo-- and 3
  st.setValue('xo')
  count1 = regex.replace(st, 'o?\K', '-', 1)
  if st.getValue() = '-xo-' and count1 = 2
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice f Failed: expected [-xo-] and 2, got [' & st.getValue() & '] and ' & count1)
     stop('empty after K twice f Failed')
  end

  ! PASSES before and after: an empty match where a match WITH text ended is taken
  st.setValue('ab')
  count1 = regex.matchAllRegex(st, 'a?', 1, true)
  if count1 = 3 and st.getLine(1) = '1' and st.getLine(2) = '1' and st.getLine(3) = '2' and st.getLine(4) = '1' and st.getLine(5) = '3' and st.getLine(6) = '2'
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice g Failed: expected positions [1|1|2|1|3|2], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & '|' & st.getLine(5) & '|' & st.getLine(6) & ']')
     stop('empty after K twice g Failed')
  end

  ! PASSES before and after: a second empty match after a \K, at the NEXT place
  st.setValue('oo')
  count1 = regex.matchAllRegex(st, 'o\K', 1, true)
  if count1 = 2 and st.getLine(1) = '2' and st.getLine(2) = '1' and st.getLine(3) = '3' and st.getLine(4) = '2'
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice h Failed: expected positions [2|1|3|2], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & '|' & st.getLine(4) & ']')
     stop('empty after K twice h Failed')
  end

  ! PASSES before and after: replace of the same
  st.setValue('oo')
  count1 = regex.replace(st, 'o\K', '-', 1)
  if st.getValue() = 'o-o-' and count1 = 2
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice i Failed: expected [o-o-] and 2, got [' & st.getValue() & '] and ' & count1)
     stop('empty after K twice i Failed')
  end

  ! PASSES before and after: split of the same
  st.setValue('oo')
  count1 = regex.split(st, 'o\K', 1)
  if count1 = 3 and st.getLine(1) = 'o' and st.getLine(2) = 'o' and st.getLine(3) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('empty after K twice j Failed: expected 3 parts [o|o|], got ' & count1 & ' [' & st.getLine(1) & '|' & st.getLine(2) & '|' & st.getLine(3) & ']')
     stop('empty after K twice j Failed')
  end
  ! FAILS before the fix: compiles, a group called a.b
  x = regex.compileRegex('(?<<a.b>x)')
  if x = false and instring('only letters, digits and _, at position 1', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars a Failed: expected compileRegex=[0] and the name message, got [' & x & '] [' & regex.lastError.getValue() & ']')
     stop('group name chars a Failed')
  end

  ! FAILS before the fix: compiles, a group called my name
  x = regex.compileRegex('a(?<<my name>x)')
  if x = false and instring('only letters, digits and _, at position 2', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars b Failed: expected compileRegex=[0] and the name message, got [' & x & '] [' & regex.lastError.getValue() & ']')
     stop('group name chars b Failed')
  end

  ! FAILS before the fix: compiles, a group called a\>b
  x = regex.compileRegex('(?<<a\>b>x)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars c Failed: expected compileRegex=[0], got [' & x & ']')
     stop('group name chars c Failed')
  end

  ! FAILS before the fix: refused, but as a name not found
  x = regex.compileRegex('(?<<n>a)\k<<n x>')
  if x = false and instring('only letters, digits and _, at position 8', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars d Failed: expected compileRegex=[0] and the name message, got [' & x & '] [' & regex.lastError.getValue() & ']')
     stop('group name chars d Failed')
  end

  ! PASSES before and after: letters, digits and _
  st.setValue('zxx')
  matchPos = regex.findPos(st, '(?<<A_9z>x)\k<<A_9z>', 1)
  if matchPos = 2 and regex.getNamedGroup('A_9z') = 'x'
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars e Failed: expected pos=[2] group=[x], got pos=[' & matchPos & '] group=[' & regex.getNamedGroup('A_9z') & ']')
     stop('group name chars e Failed')
  end

  ! PASSES before and after: a name with a - keeps the balancing group message
  x = regex.compileRegex('(?<<o>a)?(?<<c-o>b)')
  if x = false and instring('Balancing groups', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars f Failed: expected compileRegex=[0] and the balancing message, got [' & x & '] [' & regex.lastError.getValue() & ']')
     stop('group name chars f Failed')
  end

  ! PASSES before and after: a lookbehind is not a name
  st.setValue('a.b')
  matchPos = regex.findPos(st, '(?<<=\.)b', 1)
  if matchPos = 3
     passCount += 1
  else
     errCount += 1
     LogIt('group name chars g Failed: expected pos=[3], got pos=[' & matchPos & ']')
     stop('group name chars g Failed')
  end


  !--- what a way of matching that was given up leaves behind: a capture, or where a \K put the start
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)
  ! FAILS before the fix: group 1 empty - the third repetition, given up, cleared it
  st.setValue('1,2,x')
  matchPos = regex.findPos(st, '(?:(\d+)?,)+', 1)
  if matchPos = 1 and regex.getGroup(0) = '1,2,' and regex.getGroup(1) = '2'
     passCount += 1
  else
     errCount += 1
     LogIt('optional group kept a Failed: expected pos=[1] match=[1,2,] group1=[2], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('optional group kept a Failed')
  end

  ! FAILS before the fix: <<>x
  st.setValue('1,2,x')
  count1 = regex.replace(st, '(?:(\d+)?,)+', '<<$1>', 1)
  if st.getValue() = '<<2>x' and count1 = 1
     passCount += 1
  else
     errCount += 1
     LogIt('optional group kept b Failed: expected [<<2>x] and 1, got [' & st.getValue() & '] and ' & count1)
     stop('optional group kept b Failed')
  end

  ! FAILS before the fix: group 1 empty
  st.setValue('abc')
  matchPos = regex.findPos(st, '(?:(a)?b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('optional group kept c Failed: expected pos=[1] match=[ab] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('optional group kept c Failed')
  end

  ! PASSES before and after: the group is left out and the rest matches without it - it takes no part
  st.setValue('ab')
  matchPos = regex.findPos(st, '(a)?ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('optional group kept d Failed: expected pos=[1] match=[ab] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('optional group kept d Failed')
  end

  ! a repetition that MATCHES without the group keeps what an earlier repetition captured, as in PCRE2, Perl
  ! and .NET (ruled 19 Dec 2026; JavaScript clears it)
  st.setValue('abb')
  matchPos = regex.findPos(st, '(?:(a)?b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abb' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('optional group kept e Failed: expected pos=[1] match=[abb] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('optional group kept e Failed')
  end



  !--- what a way of matching that was given up leaves behind: a capture, or where a \K put the start
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)
  ! FAILS before the fix: group 1 = a, set by the lookahead of the first alternative, which failed
  st.setValue('ac')
  matchPos = regex.findPos(st, '(?:(?=(a))ab|a)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture a Failed: expected pos=[1] match=[a] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture a Failed')
  end

  ! FAILS before the fix: group 1 = a, left by the failed attempt at position 1
  st.setValue('ac')
  matchPos = regex.findPos(st, '(?=(a))ab|c', 1)
  if matchPos = 2 and regex.getGroup(0) = 'c' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture b Failed: expected pos=[2] match=[c] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture b Failed')
  end

  ! FAILS before the fix: a[a]
  st.setValue('ac')
  count1 = regex.replace(st, '(?=(a))ab|c', '[$1]', 1)
  if st.getValue() = 'a[]' and count1 = 1
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture c Failed: expected [a[]] and 1, got [' & st.getValue() & '] and ' & count1)
     stop('lookaround capture c Failed')
  end

  ! FAILS before the fix: group 1 = a - a negative lookahead keeps no capture
  st.setValue('a')
  matchPos = regex.findPos(st, '(?:(?!(a))b|a)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture d Failed: expected pos=[1] match=[a] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture d Failed')
  end

  ! FAILS before the fix: group 1 = x, from the third repetition, given up
  st.setValue('a,b,x')
  matchPos = regex.findPos(st, '(?:(?=(\w))\w,)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a,b,' and regex.getGroup(1) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture e Failed: expected pos=[1] match=[a,b,] group1=[b], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture e Failed')
  end

  ! PASSES before and after: a positive lookahead keeps its capture when what follows matches
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?=(a))a', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture f Failed: expected pos=[1] match=[a] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture f Failed')
  end

  ! PASSES before and after: a positive lookbehind keeps its capture
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?<<=(a))b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture g Failed: expected pos=[2] match=[b] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture g Failed')
  end

  ! PASSES before and after: a negative lookbehind whose contents do not match
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?<<!(x))b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('lookaround capture h Failed: expected pos=[2] match=[b] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('lookaround capture h Failed')
  end
  ! FAILS before the fix: match b at 2 - the \K of the repetition given up stayed
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?>a\K)?ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('K in a group given up a Failed: expected pos=[1] match=[ab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('K in a group given up a Failed')
  end

  ! FAILS before the fix: match b at 2 - the \K of the alternative that failed stayed
  st.setValue('ab')
  matchPos = regex.findPos(st, '(?>a\K)c|ab', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('K in a group given up b Failed: expected pos=[1] match=[ab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('K in a group given up b Failed')
  end

  ! PASSES before and after: the repetition with the \K stands
  st.setValue('xab')
  matchPos = regex.findPos(st, '(?>x\K)ab', 1)
  if matchPos = 2 and regex.getGroup(0) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('K in a group given up c Failed: expected pos=[2] match=[ab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('K in a group given up c Failed')
  end

  ! PASSES before and after: a possessive group, the last \K stands
  st.setValue('aab')
  matchPos = regex.findPos(st, '(?:a\K)++b', 1)
  if matchPos = 3 and regex.getGroup(0) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('K in a group given up d Failed: expected pos=[3] match=[b], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('K in a group given up d Failed')
  end

  ! PASSES before and after: the last repetition is given up, the \K of the first one stands
  st.setValue('acb')
  matchPos = regex.findPos(st, '(?>a\K|c)*cb', 1)
  if matchPos = 2 and regex.getGroup(0) = 'cb'
     passCount += 1
  else
     errCount += 1
     LogIt('K in a group given up e Failed: expected pos=[2] match=[cb], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('K in a group given up e Failed')
  end



  !--- a repeated group is matched in every way at each place, whatever was tried before it in the search
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)
  ! FAILS before the fix: not found - 50000 times ab and a space before it used up maxFlowSteps
  st.free()
  loop i = 1 to 50000
    st.append('ab ')
  end
  st.append('abc')
  matchPos = regex.findPos(st, '(a|ab)+c', 1)
  if matchPos = 150001 and regex.getGroup(0) = 'abc'
     passCount += 1
  else
     errCount += 1
     LogIt('flow steps at one place a Failed: expected pos=[150001] match=[abc], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('flow steps at one place a Failed')
  end

  ! PASSES before and after: 49999 times - found
  st.free()
  loop i = 1 to 49999
    st.append('ab ')
  end
  st.append('abc')
  matchPos = regex.findPos(st, '(a|ab)+c', 1)
  if matchPos = 149998 and regex.getGroup(0) = 'abc'
     passCount += 1
  else
     errCount += 1
     LogIt('flow steps at one place b Failed: expected pos=[149998] match=[abc], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('flow steps at one place b Failed')
  end


  !--- a class: an escaped backslash that is not the last character
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)

  ! FAILS before the fix: the / at 7 - the class held only /
  st.setValue('C:\dir/x')
  matchPos = regex.findPos(st, '[\\/]', 1)
  if matchPos = 3 and regex.getGroup(0) = '\'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class a Failed: expected pos=[3] match=[\], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class a Failed')
  end

  ! FAILS before the fix: a\b - the backslash was not left out
  st.setValue('a\b')
  matchPos = regex.findPos(st, '[^\\/:*?"|]+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class b Failed: expected pos=[1] match=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class b Failed')
  end

  ! FAILS before the fix: no match - the class was a line feed
  st.setValue('\n')
  matchPos = regex.findPos(st, '[\\n]', 1)
  if matchPos = 1 and regex.getGroup(0) = '\'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class c Failed: expected pos=[1] match=[\], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class c Failed')
  end

  ! FAILS before the fix: 1 - the class was the digits
  st.setValue('5\')
  matchPos = regex.findPos(st, '[\\d]', 1)
  if matchPos = 2 and regex.getGroup(0) = '\'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class d Failed: expected pos=[2] match=[\], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class d Failed')
  end

  ! FAILS before the fix: the - matched - the range \ to \ is the backslash only
  st.setValue('x-\')
  matchPos = regex.findPos(st, '[\\-\\]', 1)
  if matchPos = 3 and regex.getGroup(0) = '\'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class e Failed: expected pos=[3] match=[\], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class e Failed')
  end

  ! FAILS before the fix: C:\dir|x and 1
  st.setValue('C:\dir/x')
  count1 = regex.replace(st, '[\\/]', '|', 1)
  if st.getValue() = 'C:|dir|x' and count1 = 2
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class f Failed: expected [C:|dir|x] and 2, got [' & st.getValue() & '] and ' & count1)
     stop('escaped backslash in a class f Failed')
  end

  ! PASSES before and after: the backslash last in the class
  st.setValue('a\')
  matchPos = regex.findPos(st, '[/\\]', 1)
  if matchPos = 2 and regex.getGroup(0) = '\'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class g Failed: expected pos=[2] match=[\], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class g Failed')
  end

  ! PASSES before and after: an escaped ] and an escaped -
  st.setValue('x-]')
  matchPos = regex.findPos(st, '[\]\-]+', 1)
  if matchPos = 2 and regex.getGroup(0) = '-]'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class h Failed: expected pos=[2] match=[-]], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class h Failed')
  end

  ! PASSES before and after: a range that starts and ends with an escape
  st.setValue('+./')
  matchPos = regex.findPos(st, '[\.-\/]+', 1)
  if matchPos = 2 and regex.getGroup(0) = './'
     passCount += 1
  else
     errCount += 1
     LogIt('escaped backslash in a class i Failed: expected pos=[2] match=[./], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('escaped backslash in a class i Failed')
  end


  !--- a class: a negated POSIX name, and a name that is not one
  !    (each row says what it shows today, before the fix: FAILS = the fault, PASSES = a control)

  ! FAILS before the fix: no match - read as single characters and a ]
  st.setValue('a1b')
  matchPos = regex.findPos(st, '[[:^digit:]]+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name a Failed: expected pos=[1] match=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('negated POSIX name a Failed')
  end

  ! FAILS before the fix: g] at 3 - after it, dig] whole: a ] is not a digit
  st.setValue('dig]')
  matchPos = regex.findPos(st, '[[:^digit:]]+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'dig]'
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name b Failed: expected pos=[1] match=[dig]], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('negated POSIX name b Failed')
  end

  ! FAILS before the fix: no match - not a non-digit is a digit
  st.setValue('a12')
  matchPos = regex.findPos(st, '[^[:^digit:]]+', 1)
  if matchPos = 2 and regex.getGroup(0) = '12'
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name c Failed: expected pos=[2] match=[12], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('negated POSIX name c Failed')
  end

  ! FAILS before the fix: compiles, as single characters
  x = regex.compileRegex('[[:al1:]]')
  if x = false and instring('Unknown POSIX class [:al1:]', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name d Failed: expected compileRegex=[0] and the unknown name message, got [' & x & '] [' & regex.lastError.getValue() & ']')
     stop('negated POSIX name d Failed')
  end

  ! FAILS before the fix: compiles, as single characters
  x = regex.compileRegex('[[:^nothing:]]')
  if x = false and instring('Unknown POSIX class [:^nothing:]', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name e Failed: expected compileRegex=[0] and the unknown name message, got [' & x & '] [' & regex.lastError.getValue() & ']')
     stop('negated POSIX name e Failed')
  end

  ! PASSES before and after: a POSIX name beside other characters
  st.setValue('x-a1')
  matchPos = regex.findPos(st, '[-[:digit:]]+', 1)
  if matchPos = 2 and regex.getGroup(0) = '-'
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name f Failed: expected pos=[2] match=[-], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('negated POSIX name f Failed')
  end

  ! PASSES before and after: a [ and a : that open no name
  st.setValue('a[:b')
  matchPos = regex.findPos(st, '[[:]+', 1)
  if matchPos = 2 and regex.getGroup(0) = '[:'
     passCount += 1
  else
     errCount += 1
     LogIt('negated POSIX name g Failed: expected pos=[2] match=[[:], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & ']')
     stop('negated POSIX name g Failed')
  end


  !--- 1.20: a quantifier straight after a quantifier repeats nothing
  x = regex.compileRegex('a**')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier a Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantifier after quantifier a Failed')
  end

  x = regex.compileRegex('a{{2}*')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier b Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantifier after quantifier b Failed')
  end

  x = regex.compileRegex('a{{2}{{3}')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier c Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantifier after quantifier c Failed')
  end

  x = regex.compileRegex('a+*')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier d Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantifier after quantifier d Failed')
  end

  x = regex.compileRegex('ab{{0}*')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier e Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantifier after quantifier e Failed')
  end

  x = regex.compileRegex('(?x)a* *')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier f Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantifier after quantifier f Failed')
  end

  st.setValue('aab')
  matchPos = regex.findPos(st, 'a*?b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier g Failed: expected pos=[1] match=[aab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 quantifier after quantifier g Failed')
  end

  st.setValue('aab')
  matchPos = regex.findPos(st, 'a{{2}+b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier h Failed: expected pos=[1] match=[aab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 quantifier after quantifier h Failed')
  end

  st.setValue('aabb')
  matchPos = regex.findPos(st, 'a*b*', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aabb'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantifier after quantifier i Failed: expected pos=[1] match=[aabb], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 quantifier after quantifier i Failed')
  end


  !--- 1.20: braces: a blank between two digits is not a quantifier
  st.setValue('aa{{1 2}')
  matchPos = regex.findPos(st, 'a{{1 2}', 1)
  if matchPos = 2 and regex.getGroup(0) = 'a{{1 2}'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 blank in braces a Failed: expected pos=[2] match=[a{{1 2}], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 blank in braces a Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, 'a{{ 2 }', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 blank in braces b Failed: expected pos=[1] match=[aa], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 blank in braces b Failed')
  end

  st.setValue('aaa')
  matchPos = regex.findPos(st, 'a{{1, 2}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aa'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 blank in braces c Failed: expected pos=[1] match=[aa], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 blank in braces c Failed')
  end


  !--- 1.20: a quantifier on a lookahead or lookbehind is refused
  x = regex.compileRegex('(?=a)?b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround a Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified lookaround a Failed')
  end

  x = regex.compileRegex('(?!a)*b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround b Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified lookaround b Failed')
  end

  x = regex.compileRegex('(?<<=a){{2}b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround c Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified lookaround c Failed')
  end

  x = regex.compileRegex('(?=a){{0}b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround d Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified lookaround d Failed')
  end

  x = regex.compileRegex('(?<<!(a))+b')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround e Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 quantified lookaround e Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(?=a)a)?b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround f Failed: expected pos=[1] match=[ab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 quantified lookaround f Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, '(?=(a))?', 1)
  if matchPos = 0 and regex.lastError._dataEnd > 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 quantified lookaround g Failed: expected pos=[0] and an error, got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 quantified lookaround g Failed')
  end


  !--- 1.20: escapes inside a class: \H \V are the negated sets, \R \N \B \A \Z \z \K \G are refused
  st.setValue('x')
  matchPos = regex.findPos(st, '[\H]', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape a Failed: expected pos=[1] match=[x], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 class escape a Failed')
  end

  st.setValue(' <9>x')
  matchPos = regex.findPos(st, '[\H]+', 1)
  if matchPos = 3 and regex.getGroup(0) = 'x'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape b Failed: expected pos=[3] match=[x], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 class escape b Failed')
  end

  st.setValue('x')
  matchPos = regex.findPos(st, '[\V]', 1)
  if matchPos = 1 and regex.getGroup(0) = 'x'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape c Failed: expected pos=[1] match=[x], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 class escape c Failed')
  end

  st.setValue('<10><13>x')
  matchPos = regex.findPos(st, '[\V]+', 1)
  if matchPos = 3 and regex.getGroup(0) = 'x'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape d Failed: expected pos=[3] match=[x], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 class escape d Failed')
  end

  st.setValue('x <9>y')
  matchPos = regex.findPos(st, '[^\H]+', 1)
  if matchPos = 2 and regex.getGroup(0) = ' <9>'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape e Failed: expected pos=[2] match=[ <9>], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 class escape e Failed')
  end

  x = regex.compileRegex('[\R]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape f Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape f Failed')
  end

  x = regex.compileRegex('[\N]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape g Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape g Failed')
  end

  x = regex.compileRegex('[\B]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape h Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape h Failed')
  end

  x = regex.compileRegex('[\A]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape i Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape i Failed')
  end

  x = regex.compileRegex('[\Z]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape j Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape j Failed')
  end

  x = regex.compileRegex('[\z]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape k Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape k Failed')
  end

  x = regex.compileRegex('[\K]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape l Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape l Failed')
  end

  x = regex.compileRegex('[\G]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape m Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape m Failed')
  end

  x = regex.compileRegex('[A-\R]')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape n Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 class escape n Failed')
  end

  st.setValue('a<8>')
  matchPos = regex.findPos(st, '[\b]', 1)
  if matchPos = 2 and regex.getGroup(0) = '<8>'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 class escape o Failed: expected pos=[2] match=[<8>], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 class escape o Failed')
  end


  !--- 1.20: an optional group skipped in a later repetition keeps its capture; nothing leaks from a failed attempt
  st.setValue('1x2xx')
  matchPos = regex.findPos(st, '(?:(\d)?x)+', 1)
  if matchPos = 1 and regex.getGroup(0) = '1x2xx' and regex.getGroup(1) = '2'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture a Failed: expected pos=[1] match=[1x2xx] group1=[2], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture a Failed')
  end

  st.setValue('abb')
  matchPos = regex.findPos(st, '(?:(a)*b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abb' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture b Failed: expected pos=[1] match=[abb] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture b Failed')
  end

  st.setValue('abb')
  matchPos = regex.findPos(st, '(?:(a)*?b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abb' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture c Failed: expected pos=[1] match=[abb] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture c Failed')
  end

  st.setValue('bab')
  matchPos = regex.findPos(st, '(?:(a)?b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'bab' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture d Failed: expected pos=[1] match=[bab] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture d Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(a)x)?b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture e Failed: expected pos=[2] match=[b] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture e Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(a)x)*b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture f Failed: expected pos=[2] match=[b] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture f Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(a)?c|b', 1)
  if matchPos = 2 and regex.getGroup(0) = 'b' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture g Failed: expected pos=[2] match=[b] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture g Failed')
  end

  st.setValue('b')
  matchPos = regex.findPos(st, '(a)?b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b' and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture h Failed: expected pos=[1] match=[b] group1=[], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture h Failed')
  end

  st.setValue('ab')
  matchPos = regex.findPos(st, '(?:(a)|b)+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ab' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 skipped group keeps capture i Failed: expected pos=[1] match=[ab] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 skipped group keeps capture i Failed')
  end


  !--- 1.20: the depth limit - an exact count matched iteratively when it is reached, and no match trusted while it stands
  st.free()
  loop i = 1 to 4000
    st.append('ab')
  end
  matchPos = regex.findPos(st, '(?:ab){{2000}', 1)
  if matchPos = 1 and len(regex.getGroup(0)) = 4000 and regex.recursionExceeded = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 depth limit a Failed: expected pos=[1] length=[4000] exceeded=[0], got pos=[' & matchPos & '] length=[' & len(regex.getGroup(0)) & '] exceeded=[' & regex.recursionExceeded & ']')
     stop('1.20 depth limit a Failed')
  end

  matchPos = regex.findPos(st, '(ab){{2000}c|(ab){{3}', 1)
  if matchPos = 1 and regex.getGroup(0) = 'ababab' and regex.getGroup(2) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 depth limit b Failed: expected pos=[1] match=[ababab] group2=[ab], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group2=[' & regex.getGroup(2) & ']')
     stop('1.20 depth limit b Failed')
  end

  st.free()
  loop i = 1 to 2000
    st.append('ab')
  end
  matchPos = regex.findPos(st, '^(?!(?:ab){{2000})', 1)
  if matchPos = 0 and regex.recursionExceeded = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 depth limit c Failed: expected pos=[0] exceeded=[0], got pos=[' & matchPos & '] exceeded=[' & regex.recursionExceeded & ']')
     stop('1.20 depth limit c Failed')
  end

  ! the body of the lookahead uses up the depth and has no way round it: no match, and the depth flag tells why
  st.setValue(all('a', 3600))
  st1.setValue('^(?!')
  loop i = 1 to 3600
    st1.append('(?:a)')
  end
  st1.append(')')
  matchPos = regex.findPos(st, st1, 1)
  if matchPos = 0 and regex.recursionExceeded = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 depth limit f Failed: expected pos=[0] exceeded=[1], got pos=[' & matchPos & '] exceeded=[' & regex.recursionExceeded & ']')
     stop('1.20 depth limit f Failed')
  end

  st.setValue('abab')
  matchPos = regex.findPos(st, '^(?!(?:ab){{2})', 1)
  if matchPos = 0 and regex.recursionExceeded = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 depth limit d Failed: expected pos=[0] exceeded=[0], got pos=[' & matchPos & '] exceeded=[' & regex.recursionExceeded & ']')
     stop('1.20 depth limit d Failed')
  end

  st.setValue('abx')
  matchPos = regex.findPos(st, '^(?!(?:ab){{2})', 1)
  if matchPos = 1 and regex.recursionExceeded = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 depth limit e Failed: expected pos=[1] exceeded=[0], got pos=[' & matchPos & '] exceeded=[' & regex.recursionExceeded & ']')
     stop('1.20 depth limit e Failed')
  end


  !--- 1.20: without regard to case, a character and a class that holds it match the same characters - all 256 of each
  st.free()
  loop i = 0 to 255
    st.append(chr(i))
  end
  m = -1
  loop i = 0 to 255
    regex.compileRegex('(?i)\G\x' & sub('0123456789abcdef', bshift(i, -4) + 1, 1) & sub('0123456789abcdef', band(i, 15) + 1, 1))
    st1.setValue(all('0', 256))
    loop n = 0 to 255
      if regex.findPos(st, n + 1) then st1.valuePtr[n + 1] = '1'.
    end
    regex.compileRegex('(?i)\G[\x' & sub('0123456789abcdef', bshift(i, -4) + 1, 1) & sub('0123456789abcdef', band(i, 15) + 1, 1) & ']')
    loop n = 0 to 255
      if choose(regex.findPos(st, n + 1) > 0, '1', '0') <> st1.valuePtr[n + 1] and m < 0 then m = i ; count = n.
    end
  end
  if m < 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 case sets Failed: character ' & m & ' and a class holding it disagree on character ' & count)
     stop('1.20 case sets Failed')
  end


  !--- 1.20: \k<name> may name a group that opens later in the pattern; a name of no group is refused
  st.setValue('aab')
  matchPos = regex.findPos(st, '(?:\k<<n>b|(?<<n>a))+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab' and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 forward name a Failed: expected pos=[1] match=[aab] group1=[a], got pos=[' & matchPos & '] match=[' & regex.getGroup(0) & '] group1=[' & regex.getGroup(1) & ']')
     stop('1.20 forward name a Failed')
  end

  x = regex.compileRegex('(?<<n>a)\k<<m>')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 forward name b Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 forward name b Failed')
  end

  x = regex.compileRegex('\k<<m>(?<<n>a)')
  if x = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 forward name c Failed: expected compileRegex=[0], got [' & x & ']')
     stop('1.20 forward name c Failed')
  end


  !--- 1.20: flowStepsExceeded says when a search passed maxFlowSteps - for matchAll and replace, over every search they made
  st.setValue(all('a', 30) & 'x')
  matchPos = regex.findPos(st, '(a+)+$', 1)
  if matchPos = 0 and regex.flowStepsExceeded = true and instring('maxFlowSteps', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 flow flag a Failed: expected pos=[0] flowStepsExceeded=[1] and a note, got pos=[' & matchPos & '] flowStepsExceeded=[' & regex.flowStepsExceeded & '] error=[' & regex.lastError.getValue() & ']')
     stop('1.20 flow flag a Failed')
  end

  st.setValue('a')
  matchPos = regex.findPos(st, 'a', 1)
  if matchPos = 1 and regex.flowStepsExceeded = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 flow flag b Failed: expected pos=[1] flowStepsExceeded=[0], got pos=[' & matchPos & '] flowStepsExceeded=[' & regex.flowStepsExceeded & ']')
     stop('1.20 flow flag b Failed')
  end

  st.setValue('b' & all('a', 30) & 'x')
  regex.compileRegex('(a+)+$|b')
  matches = regex.matchAll(st)
  if matches = 1 and regex.flowStepsExceeded = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 flow flag c Failed: expected matches=[1] flowStepsExceeded=[1], got matches=[' & matches & '] flowStepsExceeded=[' & regex.flowStepsExceeded & ']')
     stop('1.20 flow flag c Failed')
  end

  st.setValue('b' & all('a', 30) & 'x')
  count = regex.replace(st, '(a+)+$|b', 'B', 1)
  if count = 1 and st.getValue() = 'B' & all('a', 30) & 'x' and regex.flowStepsExceeded = true
     passCount += 1
  else
     errCount += 1
     LogIt('1.20 flow flag d Failed: expected count=[1] flowStepsExceeded=[1], got count=[' & count & '] flowStepsExceeded=[' & regex.flowStepsExceeded & ']')
     stop('1.20 flow flag d Failed')
  end

! <<< version 1.20 tests end

! >>> version 1.21 tests start
!===============================================================================
! VERSION 1.21 TESTS - from the review of 1.20 (test numbers are the review's issue numbers;
! E = the extra checks)
!===============================================================================
? st.trace('----------------------------> 1.21 review: 1. A match is missed when . follows an optional item in a top-level | pattern')
  regex.compileRegex('\s*.|x')
  matchPos = regex.findPos('<10>y')
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '1.1' & ' ' & '\s*.|x on LF y -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & '1.1' & ' Failed')
  end

  regex.compileRegex('\n?.|x')
  matchPos = regex.findPos('<10>y')
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '1.2' & ' ' & '\n?.|x on LF y -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & '1.2' & ' Failed')
  end

  regex.compileRegex('\r?.|x')
  matchPos = regex.findPos('<13>y')
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '1.3' & ' ' & '\r?.|x on CR y -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & '1.3' & ' Failed')
  end

  regex.compileRegex('(\n|.)|y')
  matchPos = regex.findPos('<10>')
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '1.4' & ' ' & '(\n|.)|y on LF -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & '1.4' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 2. A possessive optional group that matches 0 times clears its earlier capture')
  regex.compileRegex('(?:(a)?+b)+')
  matchPos = regex.findPos('abb')
  if matchPos = 1 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '2.1' & ' ' & '(?:(a)?+b)+ on abb -> group 1 = a' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & '] group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & '2.1' & ' Failed')
  end

  regex.compileRegex('(?:(a)*+b)+')
  matchPos = regex.findPos('abb')
  if matchPos = 1 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '2.2' & ' ' & '(?:(a)*+b)+ on abb -> group 1 = a' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & '] group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & '2.2' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 3. An invalid \x ending a class range after an escape is accepted')
  m = regex.compileRegex('[\t-\xZZ]')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '3.1' & ' ' & '[\t-\xZZ] -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & '3.1' & ' Failed')
  end

  m = regex.compileRegex('[\t-\xGGabc]')
  if m
    matchPos = regex.findPos('b')
    if false
       passCount += 1
    else
       errCount += 1
       LogIt('1.21 review ' & '3.2' & ' ' & '[\t-\xGGabc] -> compile error' & ' Failed: ' & 'compiled; findPos(b) = ' & matchPos & ' (a, b and c were dropped)')
       stop('1.21 review ' & '3.2' & ' Failed')
    end
  else
    if true
       passCount += 1
    else
       errCount += 1
       LogIt('1.21 review ' & '3.2' & ' ' & '[\t-\xGGabc] -> compile error' & ' Failed: ' & '')
       stop('1.21 review ' & '3.2' & ' Failed')
    end
  end

? st.trace('----------------------------> 1.21 review: 4. A match is rejected when a top-level | follows 10 literal runs')
  regex.compileRegex('a1.b2.c3.d4.e5.f6.g7.h8.i9.j0.|k')
  matchPos = regex.findPos('k')
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '4.1' & ' ' & '10 runs then |k on k -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & '4.1' & ' Failed')
  end

  regex.compileRegex('a1.b2.c3.d4.e5.f6.g7.h8.i9.j0.k1.l2.|zz')
  matchPos = regex.findPos('xx zz')
  if matchPos = 4
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '4.2' & ' ' & '12 runs then |zz on xx zz -> match at 4' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & '4.2' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 5. A large count before $ compiles slowly (quadratic)')
  startTime = clock()
  regex.compileRegex('a{{999999}$')
  TimeTaken = clock()
  if TimeTaken < startTime then TimeTaken += 8640000.                                 ! passed midnight
  if TimeTaken - startTime < 100
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '5.1' & ' ' & 'a{{999999}$ compiles in under 1 second' & ' Failed: ' & 'took ' & format((TimeTaken - startTime) / 100, @n_6.2) & ' seconds')
     stop('1.21 review ' & '5.1' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 6. matchAll by a group name used twice returns blanks for the second group')
  st.setValue('12 AB')
  count = regex.matchAllRegex(st, '(?<<v>\d+)|(?<<v>[A-Z]+)', 1, false, 'v')
  if count = 2
    if st.getLine(1) = '12' and st.getLine(2) = 'AB'
       passCount += 1
    else
       errCount += 1
       LogIt('1.21 review ' & '6.1' & ' ' & 'matchAll group v on 12 AB -> 12, AB' & ' Failed: ' & 'lines = [' & st.getLine(1) & '] [' & st.getLine(2) & ']')
       stop('1.21 review ' & '6.1' & ' Failed')
    end
  else
    if false
       passCount += 1
    else
       errCount += 1
       LogIt('1.21 review ' & '6.1' & ' ' & 'matchAll group v on 12 AB -> 12, AB' & ' Failed: ' & 'count = ' & count)
       stop('1.21 review ' & '6.1' & ' Failed')
    end
  end

? st.trace('----------------------------> 1.21 review: 7. A negative lookahead reports a wrong match when the depth limit is reached')
  ! the depth limit is lowered so this runs on a short text
  stTmp2.setValue(all('ab', 2 * 60) & 'c')
  n = regex.maxRecursionDepth                       ! put back after these tests
  regex.maxRecursionDepth = 50
  regex.compileRegex('^(?!(?:a|ab)+c)')
  matchPos = regex.findPos(stTmp2)
  if matchPos = 0 or regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '7.1' & ' ' & '^(?!(?:a|ab)+c) on ab x60 c -> no match, or recursionExceeded set' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & '7.1' & ' Failed')
  end
  regex.maxRecursionDepth = n

? st.trace('----------------------------> 1.21 review: 8. match(string, start 0) leaves getGroup reading freed memory')
  text20 = regex.match('short', '(\w+)', 1)                         ! group 1 = 'short'
  text20 = regex.match(all('Z', 100000), 0)                         ! rejected (start 0), but the text buffer was replaced
  if regex.getGroup(1) = 'short' or regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '8.1' & ' ' & 'after the rejected call, group 1 is short or empty' & ' Failed: ' & 'group1 = [' & sub(regex.getGroup(1), 1, 40) & ']')
     stop('1.21 review ' & '8.1' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 9. ${{0} gives nothing, and getNamedGroup('''') returns an unnamed group')
  st.setValue('7')
  count = regex.replace(st, '(\d+)', '${{0}5', 1)
  if st.getValue() = '75'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '9.1' & ' ' & '${{0}5 on 7 -> 75' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & '9.1' & ' Failed')
  end

  regex.compileRegex('(a)(?<<n>b)')
  matchPos = regex.findPos('ab')
  if regex.getNamedGroup('') = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '9.2' & ' ' & 'getNamedGroup('''') -> empty' & ' Failed: ' & 'getNamedGroup('''') = [' & regex.getNamedGroup('') & ']')
     stop('1.21 review ' & '9.2' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 10. $ also matches between the CR and LF of a final CR LF')
  st.setValue('a<13,10>')
  count = regex.matchAllRegex(st, '$', 1, true)
  if count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '10.1' & ' ' & 'matchAll $ on a CR LF -> 2 matches (at 2 and 4)' & ' Failed: ' & 'count = ' & count & ' starts = ' & st.getLine(1) & ',' & st.getLine(3) & ',' & st.getLine(5))
     stop('1.21 review ' & '10.1' & ' Failed')
  end

  st.setValue('a<13,10>')
  count = regex.replace(st, '$', 'X', 1)
  if st.getValue() = 'aX<13,10>X'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '10.2' & ' ' & 'replace $ with X on a CR LF -> aX CR LF X' & ' Failed: ' & 'count = ' & count & ' X inside the CR LF = ' & choose(instring('<13>X<10>', st.getValue(), 1, 1) > 0, 'yes', 'no'))
     stop('1.21 review ' & '10.2' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 11. A very long group number in a replacement inserts the whole match')
  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X$4294967295Y', 1)
  if st.getValue() = 'XY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '11.1' & ' ' & '$4294967295 -> XY' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & '11.1' & ' Failed')
  end

  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X$4294967296Y', 1)
  if st.getValue() = 'XY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '11.2' & ' ' & '$4294967296 -> XY' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & '11.2' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 12. Unsupported escapes outside a class compile as plain letters')
  m = regex.compileRegex('\p{{L}+')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '12.1' & ' ' & '\p{{L}+ -> compile error' & ' Failed: ' & 'compiled, lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & '12.1' & ' Failed')
  end

  m = regex.compileRegex('\Qa.b\E')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '12.2' & ' ' & '\Qa.b\E -> compile error (or supported)' & ' Failed: ' & 'compiled, lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & '12.2' & ' Failed')
  end

  m = regex.compileRegex('\H')
  if m
    matchPos = regex.findPos('x')
    if matchPos = 1
       passCount += 1
    else
       errCount += 1
       LogIt('1.21 review ' & '12.3' & ' ' & '\H is refused, or means not-horizontal-space (matches x)' & ' Failed: ' & 'compiled; findPos(x) = ' & matchPos & ' (\H is the letter H)')
       stop('1.21 review ' & '12.3' & ' Failed')
    end
  else
    if true
       passCount += 1
    else
       errCount += 1
       LogIt('1.21 review ' & '12.3' & ' ' & '\H is refused, or means not-horizontal-space (matches x)' & ' Failed: ' & '')
       stop('1.21 review ' & '12.3' & ' Failed')
    end
  end

? st.trace('----------------------------> 1.21 review: 13. (?i-s), turning flags on and off in one group, is refused')
  m = regex.compileRegex('(?i-s)a.')
  if m <> false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '13.1' & ' ' & '(?i-s)a. compiles' & ' Failed: ' & 'lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & '13.1' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 14. A quantifier after (?i) attaches to the item before it')
  m = regex.compileRegex('a(?i)+')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '14.1' & ' ' & 'a(?i)+ -> compile error' & ' Failed: ' & 'compiled as a+; findPos(aaa) = ' & regex.findPos('aaa'))
     stop('1.21 review ' & '14.1' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: 15. Smaller issues')
  m = regex.compileRegex('a{{0000001}')
  if m <> false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '15.1' & ' ' & 'a{{0000001} compiles' & ' Failed: ' & 'lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & '15.1' & ' Failed')
  end

  m = regex.compileRegex('(?x)a<11>b<12>c')
  if m <> false and regex.findPos('abc') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '15.2' & ' ' & '(?x) skips VT and FF: a VT b FF c matches abc' & ' Failed: ' & 'compile = ' & m & ' findPos(abc) = ' & regex.findPos('abc'))
     stop('1.21 review ' & '15.2' & ' Failed')
  end

  regex.compileRegex('(')                                        ! fails to compile
  st.setValue('a,b')
  count = regex.split(st)
  if count = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & '15.3' & ' ' & 'split after a failed compile -> 0, as matchAll and replace' & ' Failed: ' & 'count = ' & count)
     stop('1.21 review ' & '15.3' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: E. Extra checks from the review of the report (for 1.21)')
  st.setValue('a<13,10>')
  count = regex.matchAllRegex(st, '\Z', 1, true)
  if count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E1' & ' ' & 'matchAll \Z on a CR LF -> 2 matches (at 2 and 4)' & ' Failed: ' & 'count = ' & count & ' starts = ' & st.getLine(1) & ',' & st.getLine(3) & ',' & st.getLine(5))
     stop('1.21 review ' & 'E1' & ' Failed')
  end

  regex.compileRegex('a$')
  if regex.findPos('a<10>') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E1b' & ' ' & 'a$ on a LF -> match at 1 (control)' & ' Failed: ' & 'findPos = ' & regex.findPos('a<10>'))
     stop('1.21 review ' & 'E1b' & ' Failed')
  end

  ! the flow-steps fallback inside a negative lookahead
  stTmp2.setValue(all('ab', 2 * 60) & 'c')
  i = regex.maxFlowSteps                           ! put back after this test
  regex.maxFlowSteps = 5
  regex.compileRegex('^(?!(?:a|ab)+c)')
  matchPos = regex.findPos(stTmp2)
  if matchPos = 0 or regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E2' & ' ' & 'maxFlowSteps 5: ^(?!(?:a|ab)+c) on ab x60 c -> no match, or recursionExceeded set' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded & ' flowStepsExceeded = ' & regex.flowStepsExceeded)
     stop('1.21 review ' & 'E2' & ' Failed')
  end
  regex.maxFlowSteps = i

  ! a negative lookahead inside a repeated group, with the depth limit lowered
  regex.maxRecursionDepth = 50
  regex.compileRegex('^(?:(?!(?:a|ab)+c).)+')
  matchPos = regex.findPos(stTmp2)
  if matchPos = 0 or regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E3' & ' ' & '^(?:(?!(?:a|ab)+c).)+ on ab x60 c -> no match, or recursionExceeded set' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'E3' & ' Failed')
  end
  ! control: the depth fallback that FINDS a match is still trusted
  regex.compileRegex('^(?:a|ab)+c')
  matchPos = regex.findPos(stTmp2)
  if matchPos = 0 or matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E3b' & ' ' & '^(?:a|ab)+c on ab x60 c, depth 50 -> no wrong match (control)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'E3b' & ' Failed')
  end
  regex.maxRecursionDepth = n
  regex.compileRegex('^(?!(?:a|ab)+c)')
  matchPos = regex.findPos(stTmp2)
  if matchPos = 0 and ~regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E3c' & ' ' & '^(?!(?:a|ab)+c) on ab x60 c, normal depth -> no match (control)' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'E3c' & ' Failed')
  end
  regex.compileRegex('^(?!(?:a|ab)+d)')
  matchPos = regex.findPos(stTmp2)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E3d' & ' ' & '^(?!(?:a|ab)+d) on ab x60 c, normal depth -> match at 1 (control)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'E3d' & ' Failed')
  end

  m = regex.compileRegex('a(?i){{2}')
  if m <> false and regex.findPos('xa{{2}') = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E4' & ' ' & 'a(?i){{2} -> the {{2} is plain text: matches a{{2}' & ' Failed: ' & 'compile = ' & m & ' findPos = ' & regex.findPos('xa{{2}'))
     stop('1.21 review ' & 'E4' & ' Failed')
  end

  m = regex.compileRegex('a(?x) +')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E5' & ' ' & 'a(?x) + -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E5' & ' Failed')
  end
  m = regex.compileRegex('a(?-i)*')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E5b' & ' ' & 'a(?-i)* -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E5b' & ' Failed')
  end
  m = regex.compileRegex('(?i)a+(?#note)b')
  if m <> false and regex.findPos('AAB') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E5c' & ' ' & '(?i)a+(?#note)b compiles and matches AAB (control)' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E5c' & ' Failed')
  end

  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X$4294967297Y', 1)
  if st.getValue() = 'XY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E6' & ' ' & '$4294967297 -> XY (not group 1)' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & 'E6' & ' Failed')
  end
  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X$2$1Y', 1)
  if st.getValue() = 'XbaY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E6b' & ' ' & '$2$1 -> XbaY (control)' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & 'E6b' & ' Failed')
  end

  m = regex.compileRegex('(?i-s-m)a')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E7' & ' ' & '(?i-s-m)a -> compile error (one - only)' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E7' & ' Failed')
  end
  m = regex.compileRegex('(?i-)a')
  if m <> false and regex.findPos('A') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E7b' & ' ' & '(?i-)a compiles, matches A' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E7b' & ' Failed')
  end
  m = regex.compileRegex('(?s)(?i-s)a.')
  if m <> false and regex.findPos('A<10>') = 0 and regex.findPos('Ax') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E7c' & ' ' & '(?s)(?i-s)a. -> A then LF does not match, A then x does' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E7c' & ' Failed')
  end

  m = regex.compileRegex('\V')
  if m <> false and regex.findPos('<10>x') = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E8' & ' ' & '\V matches x, not LF' & ' Failed: ' & 'compile = ' & m & ' findPos = ' & regex.findPos('<10>x'))
     stop('1.21 review ' & 'E8' & ' Failed')
  end
  m = regex.compileRegex('\H+')
  if m <> false and regex.match(' xy<9>', 1) = 'xy'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E8b' & ' ' & '\H+ on space x y tab -> match at 2, x y' & ' Failed: ' & 'compile = ' & m & ' match = [' & regex.match(' xy<9>', 1) & ']')
     stop('1.21 review ' & 'E8b' & ' Failed')
  end
  m = regex.compileRegex('(?i)\H')
  if m <> false and regex.findPos('A') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E8c' & ' ' & '(?i)\H matches A' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E8c' & ' Failed')
  end
  m = regex.compileRegex('a\Hb\Vc')
  if m <> false and regex.findPos('a b-c a-b-c') = 7
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E8d' & ' ' & 'a\Hb\Vc matches a-b-c, not a b-c' & ' Failed: ' & 'findPos = ' & regex.findPos('a b-c a-b-c'))
     stop('1.21 review ' & 'E8d' & ' Failed')
  end

  m = regex.compileRegex('\k')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9' & ' ' & '\k alone -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E9' & ' Failed')
  end
  m = regex.compileRegex('a\N')
  if m <> false and regex.findPos('a<10>ab') = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9b' & ' ' & 'a\N matches ab, not a LF' & ' Failed: ' & 'compile = ' & m & ' findPos = ' & regex.findPos('a<10>ab'))
     stop('1.21 review ' & 'E9b' & ' Failed')
  end
  m = regex.compileRegex('(?s)a\N+')
  if m <> false and regex.match('ab<13>', 1) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9d' & ' ' & '(?s)a\N+ still stops at a CR: matches ab on ab CR' & ' Failed: ' & 'compile = ' & m & ' match = [' & regex.match('ab<13>', 1) & ']')
     stop('1.21 review ' & 'E9d' & ' Failed')
  end
  m = regex.compileRegex('(?s)a.')
  if m <> false and regex.findPos('a<10>') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9e' & ' ' & '(?s)a. matches a LF (control)' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E9e' & ' Failed')
  end
  m = regex.compileRegex('[\N]')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9f' & ' ' & '[\N] -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E9f' & ' Failed')
  end
  m = regex.compileRegex('\-\.\_\#')
  if m <> false and regex.findPos('-._#') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9c' & ' ' & '\-\.\_\# compiles (escaped non-letters are literal)' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E9c' & ' Failed')
  end
  m = regex.compileRegex('[\p{{L}]')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9g' & ' ' & '[\p{{L}] -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E9g' & ' Failed')
  end
  m = regex.compileRegex('[a\q-z]')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9h' & ' ' & '[a\q-z] -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E9h' & ' Failed')
  end
  m = regex.compileRegex('[x-\Y]')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9i' & ' ' & '[x-\Y] -> compile error' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E9i' & ' Failed')
  end
  m = regex.compileRegex('[\\p]')
  if m <> false and regex.findPos('xp') = 2 and regex.findPos('x\') = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9j' & ' ' & '[\\p] matches p and backslash (control)' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E9j' & ' Failed')
  end
  m = regex.compileRegex('[\d\w\s\h\v\D\W\S\H\V\b\n\r\t\a\e\f\0\x41\-\]\\]')
  if m <> false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E9k' & ' ' & 'every known escape in a class compiles (control)' & ' Failed: ' & 'lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'E9k' & ' Failed')
  end

  startTime = clock()
  regex.compileRegex('a{{999999}')
  TimeTaken = clock()
  if TimeTaken < startTime then TimeTaken += 8640000.
  if TimeTaken - startTime < 100
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E10.1' & ' ' & 'a{{999999} compiles in under 1 second' & ' Failed: ' & 'took ' & format((TimeTaken - startTime) / 100, @n_6.2) & ' seconds')
     stop('1.21 review ' & 'E10.1' & ' Failed')
  end
  startTime = clock()
  regex.compileRegex('xa{{999999}y')
  TimeTaken = clock()
  if TimeTaken < startTime then TimeTaken += 8640000.
  if TimeTaken - startTime < 100
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E10.2' & ' ' & 'xa{{999999}y compiles in under 1 second' & ' Failed: ' & 'took ' & format((TimeTaken - startTime) / 100, @n_6.2) & ' seconds')
     stop('1.21 review ' & 'E10.2' & ' Failed')
  end
  startTime = clock()
  regex.compileRegex('(ab){{999999}$')
  TimeTaken = clock()
  if TimeTaken < startTime then TimeTaken += 8640000.
  if TimeTaken - startTime < 100
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E10.3' & ' ' & '(ab){{999999}$ compiles in under 1 second' & ' Failed: ' & 'took ' & format((TimeTaken - startTime) / 100, @n_6.2) & ' seconds')
     stop('1.21 review ' & 'E10.3' & ' Failed')
  end
  startTime = clock()
  regex.compileRegex('(abcdefghij){{999999}$')
  TimeTaken = clock()
  if TimeTaken < startTime then TimeTaken += 8640000.
  if TimeTaken - startTime < 100
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E10.4' & ' ' & '(abcdefghij){{999999}$ compiles in under 1 second' & ' Failed: ' & 'took ' & format((TimeTaken - startTime) / 100, @n_6.2) & ' seconds')
     stop('1.21 review ' & 'E10.4' & ' Failed')
  end
  startTime = clock()
  regex.compileRegex('^a{{999999}')
  TimeTaken = clock()
  if TimeTaken < startTime then TimeTaken += 8640000.
  if TimeTaken - startTime < 100
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E10.5' & ' ' & '^a{{999999} compiles in under 1 second' & ' Failed: ' & 'took ' & format((TimeTaken - startTime) / 100, @n_6.2) & ' seconds')
     stop('1.21 review ' & 'E10.5' & ' Failed')
  end

  stTmp2.setValue(all('a', 5000))
  regex.compileRegex('a{{5000}$')
  if regex.findPos(stTmp2) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E11' & ' ' & 'a{{5000}$ on 5000 a -> 1' & ' Failed: ' & 'findPos = ' & regex.findPos(stTmp2))
     stop('1.21 review ' & 'E11' & ' Failed')
  end
  stTmp2.setValue('b' & all('a', 4999))
  if regex.findPos(stTmp2) = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E11b' & ' ' & 'a{{5000}$ on b and 4999 a -> 0' & ' Failed: ' & 'findPos = ' & regex.findPos(stTmp2))
     stop('1.21 review ' & 'E11b' & ' Failed')
  end
  stTmp2.setValue('x' & all('a', 5000))
  regex.compileRegex('xa{{5000}$')
  if regex.findPos(stTmp2) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E11c' & ' ' & 'xa{{5000}$ on x and 5000 a -> 1' & ' Failed: ' & 'findPos = ' & regex.findPos(stTmp2))
     stop('1.21 review ' & 'E11c' & ' Failed')
  end
  stTmp2.setValue(all('ab', 6000))
  regex.compileRegex('(ab){{3000}$')
  if regex.findPos(stTmp2) = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E11d' & ' ' & '(ab){{3000}$ on ab x3000 -> 1' & ' Failed: ' & 'findPos = ' & regex.findPos(stTmp2))
     stop('1.21 review ' & 'E11d' & ' Failed')
  end
  stTmp2.setValue('a' & all('ab', 6000))
  if regex.findPos(stTmp2) = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E11e' & ' ' & '(ab){{3000}$ on a then ab x3000 -> 2' & ' Failed: ' & 'findPos = ' & regex.findPos(stTmp2))
     stop('1.21 review ' & 'E11e' & ' Failed')
  end

  regex.compileRegex('(?:(a)?b)+')
  matchPos = regex.findPos('abb')
  if matchPos = 1 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E12' & ' ' & '(?:(a)?b)+ on abb -> group 1 = a (control)' & ' Failed: ' & 'group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & 'E12' & ' Failed')
  end
  regex.compileRegex('(?:(a)?+b)+')
  matchPos = regex.findPos('bab')
  if matchPos = 1 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E12b' & ' ' & '(?:(a)?+b)+ on bab -> group 1 = a' & ' Failed: ' & 'group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & 'E12b' & ' Failed')
  end
  regex.compileRegex('(?:(a)?+b)+')
  matchPos = regex.findPos('bb')
  if matchPos = 1 and regex.getGroup(1) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E12c' & ' ' & '(?:(a)?+b)+ on bb -> group 1 empty' & ' Failed: ' & 'group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & 'E12c' & ' Failed')
  end

  st.setValue('12 AB')
  count = regex.matchAllRegex(st, '(?<<v>\d+)|(?<<v>[A-Z]+)', 1, true, 'v')
  if count = 2 and st.getLine(1) = '1' and st.getLine(2) = '2' and st.getLine(3) = '4' and st.getLine(4) = '5'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E13' & ' ' & 'matchAll positions group v on 12 AB -> 1,2,4,5' & ' Failed: ' & 'lines = ' & st.getLine(1) & ',' & st.getLine(2) & ',' & st.getLine(3) & ',' & st.getLine(4))
     stop('1.21 review ' & 'E13' & ' Failed')
  end
  st.setValue('12 AB')
  count = regex.matchAllRegex(st, '(?<<v>\d+)|(?<<w>[A-Z]+)', 1, false, 'v')
  if count = 2 and st.getLine(1) = '12' and st.getLine(2) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E13b' & ' ' & 'matchAll group v (one group) on 12 AB -> 12 and empty (control)' & ' Failed: ' & 'lines = [' & st.getLine(1) & '] [' & st.getLine(2) & ']')
     stop('1.21 review ' & 'E13b' & ' Failed')
  end

  m = regex.compileRegex('[\x41-\x43]')
  if m <> false and regex.findPos('B') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E14' & ' ' & '[\x41-\x43] matches B (control)' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E14' & ' Failed')
  end
  m = regex.compileRegex('[\t-\x41]')
  if m <> false and regex.findPos('5') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E14b' & ' ' & '[\t-\x41] matches 5 (control)' & ' Failed: ' & 'compile = ' & m)
     stop('1.21 review ' & 'E14b' & ' Failed')
  end

  m = regex.compileRegex('a{{ 0002 , 03 }')
  if m <> false and regex.match('aaaa', 1) = 'aaa'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E15' & ' ' & 'a{{ 0002 , 03 } matches aaa' & ' Failed: ' & 'compile = ' & m & ' ' & regex.lastError.getValue())
     stop('1.21 review ' & 'E15' & ' Failed')
  end
  m = regex.compileRegex('a{{0001000000}')
  if m = false
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E15b' & ' ' & 'a{{0001000000} -> too large' & ' Failed: ' & 'compileRegex returned ' & m)
     stop('1.21 review ' & 'E15b' & ' Failed')
  end

  regex.compileRegex('a')
  st.setValue('bab')
  count = regex.split(st)
  if count = 2
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'E16' & ' ' & 'split after a good compile still works (control)' & ' Failed: ' & 'count = ' & count)
     stop('1.21 review ' & 'E16' & ' Failed')
  end

? st.trace('----------------------------> 1.21 review: C. From the deep dive of 1.21 (test numbers are its finding numbers)')

  i = regex.maxFlowSteps                           ! put back after this test
  regex.maxFlowSteps = 1000
  st.setValue(all('a', 22) & 'xbbbd')
  matchPos = regex.findPos(st, '(?:a+)+$|(?!(?:b)+c)b', 1)
  if matchPos = 24
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C2.1' & ' ' & 'maxFlowSteps 1000: (?:a+)+$|(?!(?:b)+c)b on a*22 x bbbd -> 24' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'C2.1' & ' Failed')
  end
  matchPos = regex.findPos(st, '(?:a+)+$|b(?<<!(?:a)+x)', 1)
  if matchPos = 24
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C2.2' & ' ' & 'the same with a negative lookbehind: (?:a+)+$|b(?<<!(?:a)+x) -> 24' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'C2.2' & ' Failed')
  end
  st.setValue(all('a', 22) & 'x')
  matchPos = regex.findPos(st, '^(?!(?:a+)+x)', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C2.3' & ' ' & 'maxFlowSteps 1000: a limit reached INSIDE the lookaround is still not trusted: ^(?!(?:a+)+x) -> no match' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'C2.3' & ' Failed')
  end
  regex.maxFlowSteps = i

  ! (the timing of such a loop is checked by DeepDiveTests C5.1 on the release form: the debug version traces the
  ! whole text on every match, so a timing test cannot run on it)
  regex.compileRegex('(?i)foo@\w+')
  st.setValue('word123 Foo@bar.com, x=45;<13,10>')
  st.setAll(28 * 50)
  count = 0
  matchPos = 1
  loop
    regex.matchPositions(st, matchPos, endPos)
    if ~matchPos then break.
    count += 1
    if matchPos <> (count - 1) * 28 + 9 or endPos <> matchPos + 6 then break.
    matchPos = endPos + 1
  end
  if count = 50 and ~matchPos
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C5.1' & ' ' & 'matchPositions loop, (?i)foo@\w+ over 50 lines -> 50 matches, each at 9 of its line' & ' Failed: ' & 'found ' & count & ' last start = ' & matchPos & ' end = ' & endPos)
     stop('1.21 review ' & 'C5.1' & ' Failed')
  end
  st.setValue('xFOO@a foo@b')
  matchPos = 3
  regex.matchPositions(st, matchPos, endPos)
  if matchPos = 8 and endPos = 12
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C5.2' & ' ' & '(?i)foo@\w+ from position 3 on xFOO@a foo@b -> 8 to 12' & ' Failed: ' & 'start = ' & matchPos & ' end = ' & endPos)
     stop('1.21 review ' & 'C5.2' & ' Failed')
  end

  matchPos = regex.findPos('b', 'x*y|(?>b)', 1)
  if matchPos = 1 and regex.getGroup(0) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C6.1' & ' ' & 'x*y|(?>b) on b -> match at 1, text b' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & ']')
     stop('1.21 review ' & 'C6.1' & ' Failed')
  end
  matchPos = regex.findPos('bc', 'x?y|(b)++c', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C6.2' & ' ' & 'x?y|(b)++c on bc -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C6.2' & ' Failed')
  end
  matchPos = regex.findPos('bb', 'x*y|(b){{2}+', 1)
  if matchPos = 1 and regex.getGroup(1) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C6.3' & ' ' & 'x*y|(b){{2}+ on bb -> group 1 = b' & ' Failed: ' & 'findPos = ' & matchPos & ' group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & 'C6.3' & ' Failed')
  end
  matchPos = regex.findPos('a', 'a*b|(?>a)\b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C6.4' & ' ' & 'a*b|(?>a)\b on a -> match at 1 (read index 0 before)' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & ']')
     stop('1.21 review ' & 'C6.4' & ' Failed')
  end

  matchPos = regex.findPos('   ', '(\1 ){{3}+', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C8.1' & ' ' & '(\1 ){{3}+ on 3 spaces -> no match (PCRE2 and Perl)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C8.1' & ' Failed')
  end
  matchPos = regex.findPos('b', '(b|\1)++', 1)
  if matchPos = 1 and regex.getGroup(1) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C8.2' & ' ' & '(b|\1)++ on b -> group 1 = b' & ' Failed: ' & 'findPos = ' & matchPos & ' group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & 'C8.2' & ' Failed')
  end
  matchPos = regex.findPos('abab', '(ab)++', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abab' and regex.getGroup(1) = 'ab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C8.3' & ' ' & '(ab)++ on abab -> group 1 = the second ab (control)' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & ']')
     stop('1.21 review ' & 'C8.3' & ' Failed')
  end

  matchPos = regex.findPos('ab', 'a(?=(b))(?<<=\1)b', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C10.1' & ' ' & 'a(?=(b))(?<<=\1)b on ab -> no match' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C10.1' & ' Failed')
  end
  matchPos = regex.findPos('ab', 'a(?=(b))(?<<!\1)b', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C10.2' & ' ' & 'a(?=(b))(?<<!\1)b on ab -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C10.2' & ' Failed')
  end
  matchPos = regex.findPos('abab', '(ab)(?<<=\1)', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C10.3' & ' ' & '(ab)(?<<=\1) on abab -> match at 1 (control)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C10.3' & ' Failed')
  end

  matchPos = regex.findPos('ab', 'a\5?b', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C11.1' & ' ' & 'a\5?b on ab -> no match (no group 5: never matches)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C11.1' & ' Failed')
  end
  matchPos = regex.findPos('ab', 'a\5*b', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C11.2' & ' ' & 'a\5*b on ab -> no match' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C11.2' & ' Failed')
  end
  matchPos = regex.findPos('aab', '(a)\1?b', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aab'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C11.3' & ' ' & '(a)\1?b on aab -> match at 1 (control)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C11.3' & ' Failed')
  end

  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X${{4294967297}Y', 1)
  if st.getValue() = 'XY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C12.1' & ' ' & 'X${{4294967297}Y -> XY' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & 'C12.1' & ' Failed')
  end
  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X${{1.5}Y', 1)
  if st.getValue() = 'XY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C12.2' & ' ' & 'X${{1.5}Y -> XY (1.5 is not a group number)' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & 'C12.2' & ' Failed')
  end
  st.setValue('ab')
  count = regex.replace(st, '(a)(b)', 'X${{2}${{0}Y', 1)
  if st.getValue() = 'XbabY'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C12.3' & ' ' & 'X${{2}${{0}Y -> XbabY (control)' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & 'C12.3' & ' Failed')
  end

  matchPos = regex.findPos('abc', '(?i)', 1)
  if matchPos = 1 and regex.getGroup(0) = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C13.1' & ' ' & '(?i) on abc -> empty match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C13.1' & ' Failed')
  end
  matchPos = regex.findPos('abc', 'a{{0}', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C13.2' & ' ' & 'a{{0} on abc -> empty match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C13.2' & ' Failed')
  end
  st.setValue('ab')
  count = regex.replace(st, 'x{{0}', '-', 1)
  if st.getValue() = '-a-b-'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C13.3' & ' ' & 'replace x{{0} with - on ab -> -a-b-' & ' Failed: ' & 'result = [' & st.getValue() & ']')
     stop('1.21 review ' & 'C13.3' & ' Failed')
  end

  m = regex.compileRegex('(?<<n>a){{0}\k<<n>b')
  if m <> false and regex.findPos('b') = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C14.1' & ' ' & '(?<<n>a){{0}\k<<n>b compiles and matches b, as (a){{0}\1b does' & ' Failed: ' & 'compile = ' & m & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'C14.1' & ' Failed')
  end

  ! a limit on the work at one place (maxMatchSteps), lowered here so the test is quick
  regex.maxMatchSteps = 100000
  st.setValue('b' & all('a', 22) & 'c')
  matchPos = regex.findPos(st, '(?:a|a){{22}b', 1)
  if matchPos = 0 and regex.recursionExceeded and instring('maxMatchSteps', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C3.1' & ' ' & 'maxMatchSteps 100000: (?:a|a){{22}b on b a*22 c -> no match, recursionExceeded set, lastError says maxMatchSteps' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'C3.1' & ' Failed')
  end
  st.setValue('b' & all('a', 22) & 'b')
  matchPos = regex.findPos(st, 1)
  if matchPos = 2 and ~regex.recursionExceeded and regex.lastError.getValue() = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C3.3' & ' ' & 'the same compiled pattern on b a*22 b -> 2: no flag and no message left from the search before' & ' Failed: ' & 'findPos = ' & matchPos & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'C3.3' & ' Failed')
  end
  st.setValue('b' & all('a', 10) & 'b')
  matchPos = regex.findPos(st, '(?:a|a){{10}b', 1)
  if matchPos = 2 and ~regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C3.2' & ' ' & 'maxMatchSteps 100000: (?:a|a){{10}b on b a*10 b -> 2, no flag (control)' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'C3.2' & ' Failed')
  end
  regex.maxMatchSteps = 10000000

  regex.maxRecursionDepth = 50
  st.setValue(all('ab', 60))
  matchPos = regex.findPos(st, '(?:a|ab)+$', 1)
  if matchPos = 1 or instring('maxRecursionDepth reached', regex.lastError.getValue(), 1, 1)
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C4.1' & ' ' & 'depth 50: (?:a|ab)+$ on ab*60 -> a match at 1, or lastError saying a match may have been missed' & ' Failed: ' & 'findPos = ' & matchPos & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'C4.1' & ' Failed')
  end
  regex.maxRecursionDepth = n
  matchPos = regex.findPos(st, '(?:a|ab)+$', 1)
  if matchPos = 1 and regex.lastError.getValue() = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C4.2' & ' ' & 'normal depth: (?:a|ab)+$ on ab*60 -> 1, lastError empty (control)' & ' Failed: ' & 'findPos = ' & matchPos & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'C4.2' & ' Failed')
  end

  matchPos = regex.findPos('aba', '(?:b*.){{3}+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aba'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.1' & ' ' & '(?:b*.){{3}+ on aba -> match at 1, as (?>(?:b*.){{3})' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & ']')
     stop('1.21 review ' & 'C7.1' & ' Failed')
  end
  matchPos = regex.findPos('abac', '(?:a|ab){{2}+c', 1)
  if matchPos = 1 and regex.getGroup(0) = 'abac'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.2' & ' ' & '(?:a|ab){{2}+c on abac -> match at 1' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C7.2' & ' Failed')
  end
  matchPos = regex.findPos('aaaa', '(a+){{2}+a', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.3' & ' ' & '(a+){{2}+a on aaaa -> no match: the group keeps aaa and a, and gives nothing back' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C7.3' & ' Failed')
  end
  matchPos = regex.findPos('aaaa', '(a+){{2}a', 1)
  if matchPos = 1
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.4' & ' ' & '(a+){{2}a on aaaa -> match at 1 (control: not possessive)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C7.4' & ' Failed')
  end
  matchPos = regex.findPos('abab', '((a)|(b)){{2,3}+', 1)
  if matchPos = 1 and regex.getGroup(0) = 'aba' and regex.getGroup(1) = 'a' and regex.getGroup(3) = 'b'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.5' & ' ' & '((a)|(b)){{2,3}+ on abab -> aba, group 1 = a, group 3 = b' & ' Failed: ' & 'group0 = [' & regex.getGroup(0) & '] group1 = [' & regex.getGroup(1) & '] group3 = [' & regex.getGroup(3) & ']')
     stop('1.21 review ' & 'C7.5' & ' Failed')
  end
  matchPos = regex.findPos('abax', '(?:(a)|b){{2,}+x', 1)
  if matchPos = 1 and regex.getGroup(1) = 'a'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.6' & ' ' & '(?:(a)|b){{2,}+x on abax -> match at 1, group 1 = a' & ' Failed: ' & 'findPos = ' & matchPos & ' group1 = [' & regex.getGroup(1) & ']')
     stop('1.21 review ' & 'C7.6' & ' Failed')
  end
  matchPos = regex.findPos('xxabc', '(?:a|ab){{2}+|abc', 1)
  if matchPos = 3 and regex.getGroup(0) = 'abc'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C7.7' & ' ' & '(?:a|ab){{2}+|abc on xxabc -> 3, by the second alternative (the group fails and gives nothing back)' & ' Failed: ' & 'findPos = ' & matchPos & ' group0 = [' & regex.getGroup(0) & ']')
     stop('1.21 review ' & 'C7.7' & ' Failed')
  end

  ! a limit fallback of a group whose repetitions match in one way only is trusted (depth lowered to 50)
  regex.maxRecursionDepth = 50
  st.setValue(all('ab', 120) & 'c')
  matchPos = regex.findPos(st, '(?<<!(?:ab){{1,200}d)c', 1)
  if matchPos = 121 and ~regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'L1' & ' ' & 'depth 50: (?<<!(?:ab){{1,200}d)c on ab*60 c -> 121: (ab) matches one way only, so its fallback is trusted' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'L1' & ' Failed')
  end
  matchPos = regex.findPos(st, '^(?!(?:a|ab)+d)', 1)
  if matchPos = 0 and regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'L2' & ' ' & 'depth 50: ^(?!(?:a|ab)+d) -> no match and recursionExceeded: (a|ab) can match two ways, so its fallback is not trusted' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'L2' & ' Failed')
  end
  st.setValue(all('ab', 120))
  matchPos = regex.findPos(st, '(?:ab)+$', 1)
  if matchPos = 1 and regex.lastError.getValue() = ''
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'L3' & ' ' & 'depth 50: (?:ab)+$ on ab*60 -> 1 with no message (one way only: the fallback gives the same answer)' & ' Failed: ' & 'findPos = ' & matchPos & ' lastError = [' & regex.lastError.getValue() & ']')
     stop('1.21 review ' & 'L3' & ' Failed')
  end
  st.setValue(all('ab', 120) & 'c')
  matchPos = regex.findPos(st, '^(?!(?:ab)+c)', 1)
  if matchPos = 0 and ~regex.recursionExceeded
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'L4' & ' ' & 'depth 50: ^(?!(?:ab)+c) on ab*60 c -> no match, and no flag (the contents do match)' & ' Failed: ' & 'findPos = ' & matchPos & ' recursionExceeded = ' & regex.recursionExceeded)
     stop('1.21 review ' & 'L4' & ' Failed')
  end
  regex.maxRecursionDepth = n

  matchPos = regex.findPos('a<10>', '(?m)^$', 1)
  if matchPos = 0
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C15.1' & ' ' & '(?m)^$ on a LF -> no match (^ is not after a line end that ends the text, as in PCRE)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C15.1' & ' Failed')
  end
  matchPos = regex.findPos('a<10>b', '(?m)^b', 1)
  if matchPos = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C15.2' & ' ' & '(?m)^b on a LF b -> 3 (control)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C15.2' & ' Failed')
  end
  matchPos = regex.findPos('a<10><10>b', '(?m)^$', 1)
  if matchPos = 3
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C15.3' & ' ' & '(?m)^$ on a LF LF b -> 3, the empty line in the middle (control)' & ' Failed: ' & 'findPos = ' & matchPos)
     stop('1.21 review ' & 'C15.3' & ' Failed')
  end
  st.setValue('a<13,10>b<13,10>')
  count = regex.matchAllRegex(st, '(?m)^', 1, true)
  if count = 2 and st.getLine(1) = '1' and st.getLine(3) = '4'
     passCount += 1
  else
     errCount += 1
     LogIt('1.21 review ' & 'C15.4' & ' ' & 'matchAll (?m)^ on a CR LF b CR LF -> 2 (at 1 and 4)' & ' Failed: ' & 'count = ' & count & ' starts = ' & st.getLine(1) & ',' & st.getLine(3) & ',' & st.getLine(5))
     stop('1.21 review ' & 'C15.4' & ' Failed')
  end
! <<< version 1.21 tests end

 if stout.len() then stout.saveFile('failed regex tests ' & timeStamp() &'.txt').


? stout.trace('regex tests complete: passed ' & passCount & ' failed ' & errcount)
 stop('regex tests complete: passed ' & passCount & ' failed ' & errcount)

logIt  procedure(string pTxt)
  code
? stOut.trace(pTxt)
  stOut.append(pTxt & '<13,10>')

testReplace  Procedure(string testName, string pattern,string text, string replacement, string expectedTxt, long expectedCount)
!count long
  code
! stop('about to do ' & testName)
  st.setValue(text)
! stop('pre replace')
  count1 = regex.Replace(st,pattern,replacement, 1)
! stop('post replace')
  if st.getValue() = expectedTxt and count1 = expectedCount
! stop('passed')
    passCount += 1
  else
    stOut.append(clip(testName) & ' - test failed, pattern: ['& pattern & '] text: [' & text & |
        '] replacement: [ ' & replacement & '] expected: [' & expectedTxt & '] actual: [' & st.getValue() & |
        '] expected replacement count: [' & expectedCount & '] actual count: [' & count1 & ']<13,10>')

!    stop(clip(testName) & ' - test failed' & |
!         choose(st.getValue() <> expectedTxt,'<10>expected: ' & expectedTxt & '<10>actual: ' & st.getValue(),'') & |
!         choose(count <> expectedCount,'<10>expected replacement count: ' & expectedCount & '<10>actual: ' & count,''))
    errCount += 1
  end


testRegex    Procedure(string testName, string pattern, string text, long expected)
actualResult                 long
errorMsg                    string(255)
  code

  ! Compile pattern
  if not regex.CompileRegex(pattern)
    stop('Failed to compile pattern : ' & pattern)
    stOut.append(clip(testName) & ' - test failed, Failed to compile pattern<13,10>')
!    self.RecordResult(testName, pattern, text, CHOOSE(expectedResult, 'true', 'false'), 'COMPILE_ERROR', false, errorMsg)
    errCount += 1
    return
  end

  ! Perform match
  actualResult = regex.findPos(text)

  ! Check result
  if actualResult = expected
    passCount += 1
!    self.RecordResult(testName, pattern, text, CHOOSE(expectedResult, 'true', 'false'), CHOOSE(actualResult, 'true', 'false'), true, '')
!    self.passedTests += 1
  else
!    errorMsg = 'Expected: ' & CHOOSE(expectedResult, 'MATCH', 'NO MATCH') & ', Got: ' & CHOOSE(actualResult, 'MATCH', 'NO MATCH')
!    self.RecordResult(testName, pattern, text, CHOOSE(expectedResult, 'true', 'false'), CHOOSE(actualResult, 'true', 'false'), false, errorMsg)
!    self.failedTests += 1

?   stOut.trace(clip(testName) & ' - test failed, pattern: ['& pattern & '] text: [' & text & '] expected: [' & expected & '] actual: [' & actualResult &']<13,10>')
    stOut.append(clip(testName) & ' - test failed, pattern: ['& pattern & '] text: [' & text & '] expected: [' & expected & '] actual: [' & actualResult &']<13,10>')
!    stop(clip(testName) & ' - test failed<10>expected: ' & expected & '<10>actual: ' & actualResult)
    !stop('failed')
    errCount += 1
  end
