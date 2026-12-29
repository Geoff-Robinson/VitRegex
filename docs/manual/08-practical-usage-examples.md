# 8. Practical Usage Examples

This section provides common real-world examples to demonstrate how to combine
different VitRegex features to solve everyday string parsing problems.

## 8.1 Email Address Validation

Validating an email address requires anchoring the pattern to both the start
and end of the string to ensure the entire string is evaluated, rather than
just a matching substring.

```
  st.setValue('test@example.com')

  ! ^       = Start of string
  ! [\w\.\-]+ = One or more word characters, dots, or hyphens
  ! @       = Literal @ symbol
  ! \.      = Literal dot
  ! [\w]{{2,4}$ = 2 to 4 word characters at the end of the string

  ! This is a simple form: it refuses subdomains (user@mail.example.com), a + in
  ! the name, and endings of more than 4 characters.

  if regex.findPos(st, '^[\w\.\-]+@[\w\-]+\.[\w]{{2,4}$', 1) > 0
    LogIt('Valid Email Address')
  else
    LogIt('Invalid Email Address')
  end
```

Earlier in Section 7 (Common Patterns Library) in 7.1 on email validation
we had a more complex pattern that is the official W3C recommendation for
validating email addresses (based on the RFC 5322 specification). It looked
something like this: (\* see the note about it in 7.1)

```
  pattern = |
   '^[a-z0-9!#$%&''*+/=?^_`{{|}~-]+(?:\.[a-z0-9!#$%&''*+/=?^_`{{|}~-]+)*@' & |
   '(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$'

  ! The pattern is joined across two lines for readability.
  ! Remember that ' { and < are doubled up in Clarion strings so here '' is
  ! used for the literal single quote and {{ is used for the literal left
  ! brace.  Do not confuse the backtick (or grave accent) ` with a single
  ! quote '.  According to the official internet standard for email addresses
  ! (RFC 5322), the backtick is a perfectly valid character to use in the
  ! "local part" (the username part before the @ symbol) of an email address.

  st.setValue('user.name+tag@subdomain.example.com')

  if regex.findPos(st, pattern, 1)
    message('Standard pattern matched: ' & regex.getGroup(0))
  else
    message('Standard pattern failed.')
  end

  Aside: As an alternative you could have used regex.match() that returns
         either the matched text or '' if no match.

  Anyway that pattern is fairly complex and hard to read/understand and one
  way to make this more readable (by humans) is to use extended mode.
  (see Section 5.5 for more information on extended mode)

  pattern = '(?x)                                                                        <13,10>' & |
    '^                                       # Start of string                           <13,10>' & |
    '[a-z0-9!#$%&''*+/=?^_`{{|}~-]+          # Local part: valid start chars             <13,10>' & |
    '(?:\.[a-z0-9!#$%&''*+/=?^_`{{|}~-]+)*   # Local part: optional dot-separated blocks <13,10>' & |
    '@                                       # The @ symbol                              <13,10>' & |
    '(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+  # Domain: dot-separated subdomains          <13,10>' & |
    '[a-z0-9](?:[a-z0-9-]*[a-z0-9])?         # Domain: top-level domain                  <13,10>' & |
    '$                                       # End of string'

  st.setValue('user.name+tag@subdomain.example.com')

  if regex.findPos(st, pattern, 1)
    message('Extended pattern matched: ' & regex.getGroup(0))
  else
    message('Extended pattern failed.')
  end

  Of course if you are doing this in Clarion code, you could instead just put
  comments after the continuation character and not worry about extended mode:

  pattern = |
    '^'                                      & | Start of string
    '[a-z0-9!#$%&''*+/=?^_`{{|}~-]+'         & | Local part: valid start chars
    '(?:\.[a-z0-9!#$%&''*+/=?^_`{{|}~-]+)*'  & | Local part: optional dot-separated blocks
    '@'                                      & | The @ symbol
    '(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+' & | Domain: dot-separated subdomains
    '[a-z0-9](?:[a-z0-9-]*[a-z0-9])?'        & | Domain: top-level domain
    '$'                                        ! End of string'
```

## 8.2 Log File Analysis

Extract all ERROR lines from a log file and record their codes:

```
log   StringTheory
regex VitRegex
x     long

  code
  if ~log.loadFile('application.log')
    message('failed to read application.log : ||' & log.lastError)
    <error handling: maybe exit or return etc.>
  end

  count = regex.matchAllRegex(log, 'ERROR\[(\w+)\][^\r\n]*', 1, false, '1')
  message('Error codes found: ' & log.records())
  loop x = 1 to log.records() ! read through lines queue
    message(log.getLine(x))   ! do something with the error code
  end
```

## 8.3 CSV Field Extraction

Split a CSV line, respecting quoted fields:

```
line      cstring(1000)      ! CSTRING: no spaces behind the last field
field     cstring(1000)
startPos  long
endPos    long
regex     VitRegex

  code
  line  = '"Smith, John",42,"New Zealand"'
  regex.compileRegex('"(?:[^"]|"")*"|[^,]*')
  startPos = 1
  loop
    field = regex.matchPositions(line, startPos, endPos)
    if ~startPos then break.
    ! strip surrounding quotes if present
    if field = '""'
      field = ''
    elsif len(field) > 2 and field[1:1] = '"'
      field = field[2 : len(field)-1]
    end
    ! (a quote inside a quoted field is written twice, and is still so here)
    ! process field...
    startPos = endPos + 1
    if startPos > len(line) then break.
    if line[startPos : startPos] = ',' then startPos += 1.
  end
```

## 8.4 Template Substitution

Replace named tokens in a template with values from a queue:

```
result    StringTheory
regex     VitRegex

  code
  result.setValue('Dear {{FirstName} {{LastName}, your order #{{OrderNo} is ready.')
  regex.replace(result, '\{{FirstName\}', 'John', 1)
  regex.replace(result, '\{{LastName\}',  'Smith', 1)
  regex.replace(result, '\{{OrderNo\}',   '99887', 1)

! Note: { and } in the PATTERN are literal metacharacters and theoretically must be
!       escaped with \. Remembering doubling of { to '{{' in a Clarion string literal
!       makes things tricky enough so VitRegex has the smarts to realise that if
!       there is no number after the { then it can't be a quantifier so you don't
!       have to do those backslash escapes.  So instead you could more simply say:

  regex.replace(result, '{{FirstName}', 'John', 1)
  regex.replace(result, '{{LastName}',  'Smith', 1)
  regex.replace(result, '{{OrderNo}',   '99887', 1)
```

## 8.5 Validating User Input

Accept input only if it is a valid NZ phone number:

```
input   string(30)
regex   VitRegex

  code
  input = '021 555 1234'
  ! clip: input is a fixed STRING, and the spaces that fill it would come before the $
  if regex.findPos(clip(input), '^(?:0\d{{1,2})[\s\-]?\d{{3,4}[\s\-]?\d{{3,4}$', 1)
    message('Valid phone number')
  else
    message('Invalid format')
  end
```

## 8.6 Reformatting Dates

Convert all dates in a document from US format (MM/DD/YYYY) to ISO format:

```
st    StringTheory
regex VitRegex

  code
  if ~st.loadFile('document.txt')
    message('failed to read document.txt : ||' & st.lastError)
    <error handling: maybe exit or return etc.>
  end

  regex.replace(st, '\b(\d)/', '0$1/', 1)       ! first 1/5/2024 becomes 01/05/2024
  regex.replace(st, '(\d{{2})\/(\d{{2})\/(\d{{4})', '$3-$1-$2', 1)
  st.saveFile('document_iso.txt')
```

## 8.7 Multi-Pattern Search (Pre-compiled)

To efficiently search for multiple different patterns across many records we
should use separate VitRegex object for each pattern.  This means we only
need to compile each regex just once. Otherwise, the engine needs to
recompile the regex each time its pattern changes.  VitRegex spends a lot of
time (relatively speaking) in the compilation phase checking for numerous
possible optimisations that really speed things up when it does the actual
searching - so it is important to not recompile unnecessarily.

In this example we use three VitRegex objects to search for different
patterns in a log file:

```
regex1      VitRegex
regex2      VitRegex
regex3      VitRegex
log         StringTheory
lne         StringTheory
x           long
errorCount  long
warnCount   long
exCount     long

  code
  if ~log.loadFile('application.log')
    message('failed to read application.log : ||' & log.lastError)
    <error handling: maybe exit or return etc.>
  end

  ! Compile all three patterns just once each
  regex1.compileRegex('\bERROR\b')
  regex2.compileRegex('\bWARN(?:ING)?\b')
  regex3.compileRegex('(?i)exception')

  log.split('<13,10>')             ! split into lines
  loop x = 1 to log.records()
    lne.setValue(log.getLine(x))   ! get next line into lne
    if regex1.findPos(lne, 1)
      errorCount += 1
    elsif regex2.findPos(lne, 1)
      warnCount  += 1
    elsif regex3.findPos(lne, 1)
      exCount    += 1
    end
  end
```

## 8.8 Extracting Structured Data

Parse a structured line format and build a queue of records:

```
DataQ   queue, pre
Code      string(10)
Amount    decimal(15,2)
Date      string(10)
        end

st       StringTheory
regex    VitRegex
startPos long
endPos   long
  code
  if ~st.loadFile('transactions.txt')
    message('failed to read transactions.txt : ||' & st.lastError)
    <error handling: maybe exit or return etc.>
  end

  regex.compileRegex('([A-Z]{{2,4})\s+(\d+\.\d{{2})\s+(\d{{4}-\d{{2}-\d{{2})')
  startPos = 1
  loop
    matched = regex.matchPositions(st, startPos, endPos)
    if ~startPos then break.
    DataQ.Code   = regex.getGroup(1)
    DataQ.Amount = regex.getGroup(2)
    DataQ.Date   = regex.getGroup(3)
    add(DataQ)
    startPos = endPos + 1
  end
```

## 8.9 Using \\K to Replace Suffixes Without Touching Prefixes

Anonymise account numbers while preserving the account type prefix:

```
st    StringTheory
regex VitRegex

  code
  st.setValue('ACCT-123456 and ACCT-789012 on file')
  regex.replace(st, 'ACCT-\K\d+', 'XXXXXX', 1)
  ! Result: 'ACCT-XXXXXX and ACCT-XXXXXX on file'
```

Extract only the numeric part of structured codes:

```
stResult  StringTheory

  stResult.setValue(regex.match(st, 'REF:\s*\K[A-Z0-9]+', 1))
  ! From 'REF: AB12CD' returns 'AB12CD' without 'REF: '
```

## 8.10 Using \\G for Strict Contiguous Tokenising

```
When parsing data sequentially (like building a lexer, reading CSVs, or
extracting a list of numbers), you normally use a loop that updates the
'pStart' position after every match.

However, if there is unexpected "garbage" text in the middle of your string,
a normal regex will silently skip over the garbage to find the next valid
match. Sometimes that is exactly what you want but other times you may have
a strict format, and in this case may want to throw a validation error
rather than simply ignore bad data.

The \G anchor prevents the skipping of bad data by tethering the next match
EXACTLY to the end of the previous match (or the pStart position). If there
is a gap, it immediately fails and breaks the loop.

Example Scenario:
We want to extract all the numbers from a string, but we want to abort the
process if the string contains any invalid formatting.

  st.setValue('123 456 error 789')
  startPos = 1

  ! \G      = Must start exactly at startPos
  ! \d+\s*  = Match digits followed by optional spaces

  loop
    matchPos = regex.findPos(st, '\G\d+\s*', startPos)

    if matchPos = 0
      ! The loop will break here when it reaches 'error',
      ! preventing '789' from being incorrectly parsed.
      break
    end

    ! Process the valid match
    LogIt('Found valid number: ' & regex.getGroup(0))

    ! Advance our starting position to the end of the current match
    startPos = matchPos + len(regex.getGroup(0))
  end

Output:
  Found valid number: 123
  Found valid number: 456

If we had *not* used \G (i.e. just used '\d+\s*'), the engine would have
skipped over the word "error" and successfully matched "789", which is
often actually what you want but dangerous if you require strictly
validated, contiguous data.
```
