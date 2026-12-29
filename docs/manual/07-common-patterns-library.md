# 7. Common Patterns Library

This section provides regex patterns for common use cases.
Remember to double \< { ' in Clarion string literals (see Appendix H).

As well as the following examples, it is worth having a look at:

"a curated list of useful regular expressions for different programming languages."

https://uibakery.io/regex-library

## 7.1 Email Validation

```
Basic Email:
  pattern = '\w+@\w+\.\w+'

  Matches: 'user@example.com'
  Limitations: Doesn't handle all valid email formats

Standard Email:
  pattern = '[\w.%+-]+@[\w.-]+\.[a-zA-Z]{{2,}'

  Matches: 'user.name+tag@example.co.uk'
  More comprehensive

With Capture Groups:
  pattern = '([\w.%+-]+)@([\w.-]+\.[a-zA-Z]{{2,})'

  Group 1: Local part (before @)
  Group 2: Domain

Named Groups:
  pattern = '(?<<local>[\w.%+-]+)@(?<<domain>[\w.-]+\.[a-zA-Z]{{2,})'

  Extract: regex.getNamedGroup('local')
           regex.getNamedGroup('domain')

Example Usage:
  text.setValue('Contact: john.doe@example.com')
  if regex.match(text, '\w+@\w+\.\w+', 1)
    email = regex.getGroup(0)
    Message('Email: ' & email)
  end

Complex Version:
  pattern = |
   '^[a-z0-9!#$%&''*+/=?^_`{{|}~-]+(?:\.[a-z0-9!#$%&''*+/=?^_`{{|}~-]+)*@' & |
   '(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$'

  Gemini tells me that this pattern is the official W3C recommendation for
  validating email addresses (based on the RFC 5322 specification). It is
  highly robust and correctly handles edge cases like special characters in
  the local part and complex domain structures. *

  * It is a common practical form of RFC 5322, not the W3C's own pattern. It
    knows lower case only: put (?i) in front to accept capitals.

  See "8.1 Email Address Validation" in Section 8 PRACTICAL USAGE EXAMPLES for
  implementation discussion on this.
```

## 7.2 Phone Numbers

```
US Phone - Standard Format:
  pattern = '\d{{3}-\d{{3}-\d{{4}'
  Matches: '555-123-4567'

US Phone - With Parentheses:
  pattern = '\(\d{{3}\)\s?\d{{3}-\d{{4}'
  Matches: '(555) 123-4567' or '(555)123-4567'

US Phone - Optional Country Code:
  pattern = '(\+1\s?)?\(?\d{{3}\)?[\s.-]?\d{{3}[\s.-]?\d{{4}'

  Matches: '555-123-4567'
           '(555) 123-4567'
           '+1 555-123-4567'
           '5551234567'

With Capture Groups:
  pattern = '(?<<area>\d{{3})-(?<<prefix>\d{{3})-(?<<line>\d{{4})'

  Extract parts:
    area   = regex.getNamedGroup('area')
    prefix = regex.getNamedGroup('prefix')
    line   = regex.getNamedGroup('line')

International Format:
  pattern = '\+\d{{1,3}(?:[\s.-]?\(?\d{{1,4}\)?){{2,6}'

  Handles various international formats

International Phone - Rough:
  pattern = '\+?\d[\d\s\-\(\)]{{7,}'

  Matches most international phone numbers loosely

NZ/AU Format:
  pattern = '0800[\s\-]?\d{{3}[\s\-]?\d{{3,4}|04\d{{2}[\s\-]?\d{{3}[\s\-]?\d{{3}|' & |
            '0\d{{1,2}[\s\-]?\d{{3,4}[\s\-]?\d{{3,4}'

  Matches: '09 123 4567', '021-555-1234', '0412 345 678', '0800 123 456'
  (the 0800 alternative comes first: the general one alone would match only
  '00 123 456' of an 0800 number)

Normalization Example:
  text.setValue('My number is (555) 123-4567')
  pattern = '\((\d{{3})\)\s?(\d{{3})-(\d{{4})'

  if regex.match(text, pattern, 1)
    normalized = regex.getGroup(1) & regex.getGroup(2) & regex.getGroup(3)
    ! Result: '5551234567'
  end
```

## 7.3 URLs

```
Basic URL:
  pattern = 'https?://[\w.-]+\.[\w.]+'
  Matches: 'http://example.com'
           'https://www.example.com'

URL with Path:
  pattern = 'https?://[\w.-]+\.[a-z]{{2,}(/[\w./-]*)?'
  Matches: 'https://example.com/path/to/page.html'

Complete URL:
  pattern = '(https?://)?([\w.-]+)(\.[\w.]+)(/[\w./?=&-]*)?'

  Group 1: Protocol (optional)
  Group 2: Domain name
  Group 3: TLD
  Group 4: Path (optional)

Named Groups:
  pattern = '(?<<protocol>https?://)?(?<<domain>[\w.-]+)' & |
            '(?<<tld>\.[\w.]+)(?<<path>/[\w./?=&-]*)?'

Extract URL Components:
  text.setValue('Visit https://www.example.com/page?id=123')
  pattern = '(https?://)?([\w.-]+)(\.[\w.]+)(/[\w./?=&-]*)?'

  if regex.match(text, pattern, 1)
    protocol = regex.getGroup(1)  ! 'https://'
    domain   = regex.getGroup(2)  ! 'www.example'
    tld      = regex.getGroup(3)  ! '.com'
    path     = regex.getGroup(4)  ! '/page?id=123'
  end

Full URL (comprehensive character set):
  pattern = 'https?://[\w\-._~:/?#\[\]@!$&''()*+,;=%]+'

Domain Only:
  pattern = '(?<<=://)([\w.-]+)'

  Extracts just domain name using lookbehind
```

## 7.4 Dates and Times

```
Date - MM/DD/YYYY and DD/MM/YYYY:
  pattern = '\d{{2}/\d{{2}/\d{{4}'
  Matches: '12/25/2024' and '25/12/2024'

Date - YYYY-MM-DD (ISO 8601):
  pattern = '\d{{4}-\d{{2}-\d{{2}'
  Matches: '2024-12-25'
```

Note the above date patterns are useful for selecting potential dates from text
but do not "validate" them in that you could have month \> 12 or day \> 31 etc.
You can add a little validation:

```
Date - With Validation:
  pattern = '(0[1-9]|1[0-2])/(0[1-9]|[12]\d|3[01])/\d{{4}'

  Validates: Month 01-12, Day 01-31

Date - Multiple Formats:
  pattern = '\d{{1,2}[-/]\d{{1,2}[-/]\d{{2,4}'

  Matches: '12/25/2024'
           '12-25-24'
           '1/1/2024'

UK Date (DD/MM/YYYY or DD-MM-YYYY):
  pattern = '\d{{1,2}[\/\-]\d{{1,2}[\/\-]\d{{2,4}'

Date with Named Groups:
  pattern = '(?<<month>\d{{2})/(?<<day>\d{{2})/(?<<year>\d{{4})'

  Extract:
    month = regex.getNamedGroup('month')
    day   = regex.getNamedGroup('day')
    year  = regex.getNamedGroup('year')

Time - 24 Hour:
  pattern = '(?:[01]\d|2[0-3]):[0-5]\d'
  Matches: '14:30', '09:15'

Time - 24 Hour (optional seconds):
  pattern = '\d{{2}:\d{{2}(?::\d{{2})?'
  Matches: '14:30', '14:30:45'

Time - 24 Hour with Named Groups:
  pattern = '(?<<hour>\d{{2}):(?<<minute>\d{{2})(?::(?<<second>\d{{2}))?'

Time - 12 Hour with AM/PM:
  pattern = '\b(0?[1-9]|1[0-2]):[0-5]\d\s?(AM|PM)'
  Matches: '2:30 PM', '11:45 AM'

DateTime - ISO 8601:
  pattern = '\d{{4}-\d{{2}-\d{{2}T\d{{2}:\d{{2}:\d{{2}'
  Matches: '2024-12-25T14:30:00'

Date Conversion Example:
  text.setValue('Date: 2024-12-25')
  pattern = '(?<<y>\d{{4})-(?<<m>\d{{2})-(?<<d>\d{{2})'
  replacement = '${{m}/${{d}/${{y}'
  regex.replace(text, pattern, replacement, 1)
  ! Result: 'Date: 12/25/2024'
```

Jane's date matcher from ClarionHub\
see: https://clarionhub.com/t/stringtheory-regex-help-finding-date-in-text/8689

```
  pattern = '\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?' & |
            '|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|'   & |
            'Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?(?:,\s*)?\s+\d{{4}\b'

  actually this is an interesting example as Jane actually gave two regex patterns:

  '\d{{1,2}\/\d{{1,2}\/\d{{2,4}'

  '\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?(?:,\s*)?\s+\d{{4}\b'
```

we can combine the two into one regex using the alternation operator (\|). It is best
practice to wrap each of the original expressions inside a non-capturing group (?: ... ).
This prevents the \| operator from accidentally evaluating parts of your original regexes
out of order and keeps everything neatly contained as two distinct options...

and then do a test to find all matches:

```
  stPattern.setValue('(?:\d{{1,2}\/\d{{1,2}\/\d{{2,4})|(?:\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|' & |
                     'Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|' &|
                     'Nov(?:ember)?|Dec(?:ember)?)\s+\d{{1,2}(?:st|nd|rd|th)?(?:,\s*)?\s+\d{{4}\b)')

  if ~regex.compileRegex(stPattern) then stop('compile failed : ' & regex.lasterror.getValue()); <error handling>.

  st.setValue('and neither 1/3/2026 extracts the date submitted as either Sep 10, 2025 or October 16th, 2025 or 09/10/2025.')

  matches = regex.matchAll(st) ! uses pre-compiled regex pattern
  st.join('" , "')             ! combine the matched dates from the lines queue into the main string
  st.enclose('"','"')          ! quotes at start and end
  if matches = 4 and st.getValue() = '"1/3/2026" , "Sep 10, 2025" , "October 16th, 2025" , "09/10/2025"'
    stop('happy days')
  else
    stop('test failed')
  end
```

## 7.5 Credit Cards

```
Visa:
  pattern = '4\d{{15}'
  or:      '4\d{{3}-?\d{{4}-?\d{{4}-?\d{{4}'
  Matches: '4111111111111111'
           '4111-1111-1111-1111'

Mastercard:
  pattern = '5[1-5]\d{{14}'
  or:      '5[1-5]\d{{2}-?\d{{4}-?\d{{4}-?\d{{4}'

  actually Mastercard expanded their BIN range a few years ago and they now
  also use the 2221-2720 range.

  Updated Pattern: '5[1-5]\d{{14}|2(?:22[1-9]|2[3-9]\d|[3-6]\d{{2}|7[01]\d|720)\d{{12}'

American Express:
  pattern = '3[47]\d{{13}'
  or:      '3[47]\d{{2}-?\d{{6}-?\d{{5}'

Any 16-digit Card (format only):
  pattern = '\d{{4}[\s-]?\d{{4}[\s-]?\d{{4}[\s-]?\d{{4}'

  Matches format, but doesn't validate Luhn algorithm

Extract Card Number:
  text.setValue('Card: 4111-1111-1111-1111')
  pattern = '(\d{{4})-?(\d{{4})-?(\d{{4})-?(\d{{4})'

  if regex.match(text, pattern, 1)
    ! Normalize: remove separators
    card = regex.getGroup(1) & regex.getGroup(2) & |
           regex.getGroup(3) & regex.getGroup(4)
    ! Result: '4111111111111111'
  end

Mask Card Number:
  text.setValue('4111-1111-1111-1111')
  pattern = '(\d{{4})-?(\d{{4})-?(\d{{4})-?(\d{{4})'
  replacement = 'XXXX-XXXX-XXXX-$4'
  regex.replace(text, pattern, replacement, 1)
  ! Result: 'XXXX-XXXX-XXXX-1111'

Security Note:
  Never log or store full credit card numbers.
  Always use encryption and PCI compliance.
```

## 7.6 IP Addresses

```
IPv4 - Basic:
  pattern = '\d{{1,3}\.\d{{1,3}\.\d{{1,3}\.\d{{1,3}'
  Matches: '192.168.1.1'

IPv4 - With Validation:
  pattern = '(25[0-5]|2[0-4]\d|1\d{{2}|[1-9]?\d)(\.' & |
            '(25[0-5]|2[0-4]\d|1\d{{2}|[1-9]?\d)){{3}'

  Checks that each octet is 0-255. In a longer text it can still match a part
  of a wrong address: 256.1.1.1 gives 56.1.1.1. To prevent that, put (?<![\d.])
  in front of the pattern and (?![\d.]) behind it. In Clarion:

    pattern = '(?<<![\d.])(?:(?:25[0-5]|2[0-4]\d|1\d{{2}|[1-9]?\d)\.){{3}' & |
              '(?:25[0-5]|2[0-4]\d|1\d{{2}|[1-9]?\d)(?![\d.])'

IPv4 - Non-capturing (0-255 per octet, leading zeros allowed):
  pattern = '(?:(?:25[0-5]|2[0-4]\d|[01]?\d\d?)\.)'  & |
            '{{3}(?:25[0-5]|2[0-4]\d|[01]?\d\d?)'

IPv4 - With Groups:
  pattern = '(\d{{1,3})\.(\d{{1,3})\.(\d{{1,3})\.(\d{{1,3})'

  Extract octets:
    octet1 = regex.getGroup(1)
    octet2 = regex.getGroup(2)
    octet3 = regex.getGroup(3)
    octet4 = regex.getGroup(4)

Private IP Ranges:
  pattern = '(10\.\d{{1,3}\.\d{{1,3}\.\d{{1,3})|' & |
            '(172\.(1[6-9]|2\d|3[01])\.\d{{1,3}\.\d{{1,3})|' & |
            '(192\.168\.\d{{1,3}\.\d{{1,3})'

  Matches: 10.x.x.x, 172.16-31.x.x, 192.168.x.x
  (put (?<<![\d.])(?: in front and )(?![\d.]) behind, or 110.1.2.3 gives 10.1.2.3)

IPv6 - Basic:
  pattern = '([0-9a-fA-F]{{1,4}:){{7}[0-9a-fA-F]{{1,4}'
  Matches: '2001:0db8:85a3:0000:0000:8a2e:0370:7334'

IPv6 - Simplified:
  pattern = '[0-9A-Fa-f]{{1,4}(?::[0-9A-Fa-f]{{1,4}){{7}'

IP in URL:
  pattern = '(?<<=://)\d{{1,3}\.\d{{1,3}\.\d{{1,3}\.\d{{1,3}'

  Extract IP from: 'http://192.168.1.1/page'
```

## 7.7 HTML/XML Tags

```
Basic Tag:
  pattern = '<<\w+>'
  Matches: '<div>', '<span>', '<p>'

  Note: In Clarion string literals, << represents a single < character.

Opening Tag (with optional attributes):
  pattern = '<<[A-Za-z][A-Za-z0-9]*(?:\s[^>]*)?>'
  Matches: '<div>', '<div class="test">'

Any Tag (opening or closing):
  pattern = '<</?[A-Za-z][A-Za-z0-9]*(?:\s[^>]*)?>'

Opening and Closing Pair:
  pattern = '<<(\w+)>.*?<</\1>'
  Matches: '<div>content</div>'

  Note: Uses backreference \1 to match same tag name

Tag with Attributes:
  pattern = '<<\w+[^>]*>'
  Matches: '<div class="test" id="main">'

Extract Tag Name:
  pattern = '<<(\w+)[^>]*>'

  Group 1: Tag name

Extract Attribute Value:
  pattern = 'class="([^"]*)"'

  Group 1: Class value

Complete Tag Pattern (Named Groups):
  pattern = '<<(?<<tag>\w+)(?<<attrs>[^>]*)>(?<<content>.*?)<</\k<<tag>>'

  Named Groups:
    tag     = Tag name
    attrs   = Attributes
    content = Content

HTML Comment:
  pattern = '<<!--[\s\S]*?-->'

Remove All Tags:
  text.setValue('<<p>Hello <<b>world<</b><</p>')
  regex.replace(text, '<<[^>]+>', '', 1)
  ! Result: 'Hello world'

Extract All Links:
  pattern = '<<a\s+[^>]*href="([^"]*)"[^>]*>'

  Find all <a> tags and extract href values

Self-Closing Tags:
  pattern = '<<\w+[^>]*/>'
  Matches: '<br/>', '<img src="test.jpg"/>'
```

## 7.8 File Paths

```
Windows Path:
  pattern = '[A-Z]:\\[\w\s\\.-]+'
  Matches: 'C:\Program Files\App\file.txt'

Windows Path - Strict:
  pattern = '[A-Z]:\\(?:[\w\s.-]+\\)*[\w\s.-]+'
  Checks that each folder name is followed by one \

Windows Path - Full (forbids illegal characters):
  pattern = '[A-Za-z]:\\(?:[^\\\/:*?"<<>|\r\n]+\\)*[^\\\/:*?"<<>|\r\n]*'

Unix Path:
  pattern = '/(?:[\w.-]+/)*[\w.-]+'
  Matches: '/home/user/documents/file.txt'

Filename Only:
  pattern = '[\w\s-]+\.[\w]+'
  Matches: 'document.txt', 'my-file.docx'

Filename Without Extension:
  pattern = '[^\\/]+(?=\.[^\\/]*$)'

  Matches the name part before the last extension

File Extension:
  pattern = '\.(\w+)$'

  Group 1: Extension

  Example:
    text.setValue('file.txt')
    if regex.match(text, '\.(\w+)$', 1)
      ext = regex.getGroup(1)  ! 'txt'
    end

File Extension - Using \K (extension only, no dot):
  pattern = '\.\K\w+$'

  Returns 'txt' not '.txt'

Path Components:
  pattern = '(?<<drive>[A-Z]:)?(?<<path>.*\\)?(?<<name>[\w\s.-]+)$'

  Extract:
    drive = regex.getNamedGroup('drive')  ! 'C:'
    path  = regex.getNamedGroup('path')   ! '\folder\subfolder\'
    name  = regex.getNamedGroup('name')   ! 'file.txt'

Change Extension:
  text.setValue('document.doc')
  regex.replace(text, '\.\w+$', '.docx', 1)
  ! Result: 'document.docx'

Extract Directory:
  pattern = '^(.*\\)'

  Group 1: Directory path

  Example: 'C:\Folder\File.txt' -> 'C:\Folder\'
```

## 7.9 Numbers

```
Integer (positive only):
  pattern = '\d+'

Integer (with optional sign):
  pattern = '[+\-]?\d+'

Decimal number:
  pattern = '\d+\.\d+'

Decimal with optional fraction:
  pattern = '\d+(?:\.\d+)?'

Number with thousand separators (e.g. 1,234,567):
  pattern = '\d{{1,3}(?:,\d{{3})+|\d+'
  Matches: '1,234,567' and '1234567'

Currency amount (e.g. $1,234.56):
  pattern = '[$]?(?:\d{{1,3}(?:,\d{{3})+|\d+)(?:\.\d{{2})?'
  Matches: '$1,234.56' and '$1234.56'

Hex number with 0x prefix:
  pattern = '0[xX][0-9A-Fa-f]+'
  Matches: '0xFF', '0x1A2B'

Hex number without prefix:
  pattern = '[0-9A-Fa-f]+'

Clarion LONG constant (integer with optional minus):
  pattern = '-?\d+'
```

## 7.10 Strings and Text

```
Quoted string - double quotes (no embedded quotes):
  pattern = '"[^"]+"'

Quoted string - single quotes (no embedded quotes):
  pattern = '''[^'']+'''

Quoted string - either quote style:
  pattern = '(?:"[^"]*"|''[^'']*'')'

Word (letters only):
  pattern = '[A-Za-z]+'

Word extraction (whole words only):
  pattern = '\b\w+\b'

Identifier (letter/underscore then letters/digits/underscores):
  pattern = '[A-Za-z_]\w*'

Clarion variable name (allows : for qualified names):
  pattern = '[A-Za-z_][A-Za-z0-9_:]*'

Whitespace-only line, in a text of many lines:
  pattern = '(?m)^[ \t]*$'

Non-empty line, in a text of many lines:
  pattern = '(?m)^.+$'

Trailing whitespace on a line:
  pattern = '[ \t]+(?=\r?\n|$)'

Blank line (Windows or Unix):
  pattern = '\r?\n\r?\n'
```

## 7.11 Code and Data

```
C-style single-line comment:
  pattern = '//[^\r\n]*'
  Matches: '// this is a comment'

C-style block comment:
  pattern = '/\*[\s\S]*?\*/'
  Matches: '/* multi-line comment */'

  Note: [\s\S] also matches line ends, so a comment over many lines is found
  whole, without the dot-all mode (?s).

HTML comment:
  pattern = '<<!--[\s\S]*?-->'

Extract content between XML tags:
  pattern = '<<tagname>([^<<]*)<</tagname>'

  Replace tagname with the actual tag name sought.

Trailing whitespace (for cleanup):
  text.setValue(source)
  regex.replace(text, '[ \t]+(?=\r?\n|$)', '', 1)

Strip blank lines:
  regex.replace(text, '(\r?\n){{2,}', '<13,10>', 1)

  ! Removes the empty lines: two or more line ends in a row become one.
  ! (A line that holds only spaces, or an empty first line, stays.)
  ! To keep a single blank line instead:
  !   regex.replace(text, '(\r?\n){{3,}', '<13,10,13,10>', 1)

Extract key=value pairs:
  pattern = '(\w+)\s*=\s*([^\r\n]+)'

  Group 1: Key
  Group 2: Value
```

## 7.12 Using \\k in Patterns

\\K resets the match start. Text before \\K is used to locate the match
but is excluded from the result returned by match() and getGroup(0).
See section 5.8 for full details.

```
Extract value after a label (label not included in result):
  pattern = 'Label:\s*\K.+'

  Example: 'Error: file not found' with pattern 'Error:\s*\K.+'
           Returns: 'file not found'

Extract file extension without the dot:
  pattern = '\.\K\w+$'

  Example: 'archive.tar.gz' -> 'gz'

Extract method name after dot operator:
  pattern = '\.\K[A-Za-z_]\w*'

  Example: 'obj.getValue()' -> 'getValue'

Extract value inside brackets without the brackets:
  pattern = '\(\K[^)]+(?=\))'

  Example: 'func(arg1)' -> 'arg1'

Extract text after last separator:
  pattern = '.*[/\\]\K[^/\\]+'

  Example: 'C:\path\to\file.txt' -> 'file.txt'
```

## 7.13 Validation Patterns

These patterns are designed to match the ENTIRE input string. Use with
findPos() or match() checking that the match covers the whole input, or
anchor with ^ and $ as shown.

$ also matches just before a line end that ends the input. Write \\z in place of
$ when the input must not end with a line end.

A fixed STRING is filled with spaces, and they are part of the text that is
searched. Use clip() when the pattern ends in $ or \\z:

```
  if regex.findPos(clip(myString), '^\d+$', 1)

Integer in range 1-9999:
  pattern = '^[1-9]\d{{0,3}$'

Positive integer (any length):
  pattern = '^\d+$'

Uppercase letters only:
  pattern = '^[A-Z]+$'

Lowercase letters only:
  pattern = '^[a-z]+$'

Alphanumeric only:
  pattern = '^[A-Za-z0-9]+$'

Starts with a letter:
  pattern = '^[A-Za-z]'

No leading or trailing spaces:
  pattern = '^\S.*\S$|^\S$'

  Note: The second alternative handles single-character inputs.

Non-empty (at least one non-space character):
  pattern = '\S'

Fixed-length string (exactly N characters):
  pattern = '^.{{N}$'  ! where N is the required length

  Example for exactly 8 characters: '^.{{8}$'
```
