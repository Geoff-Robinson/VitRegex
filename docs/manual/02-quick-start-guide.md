# 2. Quick Start Guide

This section gets you up and running with VitRegex as quickly as possible.

Later sections provide complete reference material. If you are already familiar
with regular expressions, section 2.3 may be all you need to begin.

## 2.1 Your First Pattern

If you are new to regular expressions, here is a brief orientation.

A regex pattern describes the shape of text you want to find. Most characters
in a pattern simply match themselves:

```
'hello'                 matches the exact text:  hello
```

Special characters let you describe flexible shapes:

```
'\d+'                   matches one or more digits:  42  999  0
'\w+'                   matches one or more word characters:  Hello  foo_bar
'\d{{4}-\d{{2}-\d{{2}'  matches a date shape:  2026-02-06
```

Parentheses group and capture:

```
'(\d{{4})-(\d{{2})-(\d{{2})'  captures year, month, day separately
```

The pipe character \| means "or":

```
'cat|dog'       matches either:  cat  or  dog
```

Square brackets match a set of characters:

```
'[aeiou]'       matches any single vowel
'[0-9]'         matches any single digit (same as \d)
'[^aeiou]'      matches any character that is NOT a vowel
```

A good resource for learning and testing patterns is https://regex101.com
select the PCRE2 flavour, which is probably the closest to VitRegex.

See section 3 (Pattern Syntax Reference) for the complete syntax guide.

Also there are heaps of online resources - for example this YouTube video gives
you a good start in seven minutes (OK actually 7'25" but who is counting?)

https://www.youtube.com/watch?v=IzBk58Eorr4

## 2.2 Installation and Setup

### Requirements

```
VitRegex requires:
  - Clarion 8 or later - I initially was thinking to specify C6 but realised
    StringTheory is currently supported back to C8 so decided it was probably
    best to go with that. Note that VitRegex was developed and tested with
    Clarion 11 and no testing has been done with other versions. *
  - Capesoft StringTheory (any recent version - I am using version 3.82)

    * Since that was written version 1.22 has also been tested with Clarion 10,
      and an earlier version has been compiled with Clarion 12.

VitRegex is distributed as three files plus this manual/documentation, and a
list of export lines for applications that are split into DLLs (see below).

 two files you will use

  - VitRegex.inc    -- Class declaration and interface definitions
  - VitRegex.clw    -- Class implementation

 and the third is for trouble shooting

  - VitRegex debug version with tracing.clw

 note the debug version adds LOTS of tracing which you can monitor using
 DebugView++ or similar.  The tracing lines start with a ? and Clarion only
 compiles those when your project is built in Debug mode: in a Release
 build the debug version traces nothing.  Each trace line starts with
 [st] and the thread number.  Every compile also traces the table of
 tokens that debugInfo shows, and every search traces the whole text, as
 text and as hex, so try it on a short text, or set traceMaxChars to show
 only the first characters of the text:

   regex.traceMaxChars = 200

 Important note:  the tracing MASSIVELY slows things down (a search can
 take 100 times as long) so only use that for short periods if/when you
 have a problem.
 (Simply rename VitRegex.clw as a backup to return to later and then rename
  the debug version to VitRegex.clw.  Just don't forget to restore things
  back later!)
```

### Adding to Your Project

```
Step 1: Copy VitRegex.inc and VitRegex.clw into your relevant directory.
        Probably best/easiest to just put it where your StringTheory.inc
        and StringTheory.clw files are. I use

           ...accessory\libsrc\win

        but realise some prefer to do things differently.

Step 2: Add the include to your program or module:

          include('VitRegex.inc'), ONCE

        for app users, I use after global includes embed point

Step 3: Declare an instance of the class where needed:

          regex   VitRegex

That is all.

The constructor runs automatically when the variable comes into scope.
```

### If Your Application Is Split Into Dlls

```
If your program is one EXE, you can skip this part.

In an application of several DLLs, StringTheory is normally compiled into one
of them only, and the other parts use it from there. VitRegex has no settings
of its own: it follows the two project settings of StringTheory.

  Part                             StringTheoryLinkMode   StringTheoryDllMode
  ------------------------------   --------------------   -------------------
  The DLL that holds StringTheory           1                      0
  The other DLLs and the EXE                0                      1

1. Put the include of VitRegex.inc in every part that uses VitRegex, and also
   in the DLL that holds StringTheory. VitRegex.clw is compiled into that DLL
   only.

2. That DLL must export VitRegex, so that the other parts can find it. The
   lines to add are in the file "VitRegex exports.txt". Copy all of them into
   the export list of that DLL: the embed "Inside the Export List", or the
   EXPORTS part of the .exp file when you write that file yourself.

3. Compile that DLL first, and then the other parts.

If the linker reports "Unresolved External" with VITREGEX in the name, the DLL
that holds StringTheory does not export VitRegex yet, or it was not compiled
again after the lines were added. When you replace VitRegex by a later
version, replace the export lines too, and compile every part again.

You can pass a VitRegex object from one part to another, and an object made
with NEW in one part can be disposed of in another.
```

### Thread Safety Note

```
Each VitRegex instance is fully self-contained. Both VitRegex and
StringTheory make use of queues and strings which are not intrinsically
thread safe so it is definitely not recommended to share a single
instance across threads - at least without doing some external
synchronisation (and even that is not recommended as a queue pointer
could be moved on a different thread)  In other words do *not* define
a global VitRegex (or StringTheory) object, but declare the objects
locally within the procedure being called on a given thread.
```

## 2.3 Basic Matching

The simplest use case: test whether a pattern occurs in a string and find
where it is.

DOES A PATTERN EXIST?

```
regex   VitRegex
pos     long

  code
  pos = regex.findPos('Hello World', 'W\w+', 1)
  if pos
    message('Found at position ' & pos)   ! => Found at position 7
  else
    message('Not found')
  end
```

findPos() returns the 1-based character position of the match start, or 0 if
no match was found.

### Getting the Matched Text

```
result  string(200)

  result = regex.match('Hello World 123', '\d+', 1)
  message(result)   ! => '123'
```

match() returns the matched text directly, or an empty string if no match.

### Testing with a Fresh Compile Each Time

```
Both findPos() and match() can accept the regex pattern inline -- no
separate compile step is required:

  if regex.findPos(myText, '\d{{3}-\d{{4}', 1)
    message('Found a phone number')
  end

VitRegex caches the last compiled pattern, so if you call the same pattern
repeatedly (e.g. inside a loop), it is only compiled once. See section 6.1
for details.
```

## 2.4 Extracting Groups

Parentheses in the pattern create capturing groups. After a successful match,
use getGroup() to retrieve what each group captured.

```
regex   VitRegex

  code
  regex.findPos('Date: 2026-02-06', '(\d{{4})-(\d{{2})-(\d{{2})', 1)

  message(regex.getGroup(0))   ! => '2026-02-06'  (full match)
  message(regex.getGroup(1))   ! => '2026'         (group 1)
  message(regex.getGroup(2))   ! => '02'           (group 2)
  message(regex.getGroup(3))   ! => '06'           (group 3)
```

getGroup() takes a 0-based index. Group 0 is always the complete match.
Groups 1 and upward correspond to left-to-right opening parentheses in the
pattern. See section 4.6 for full group access documentation, and section 5.1
for named groups.

NOTE ON CLARION STRING LITERALS: The { character must be doubled inside Clarion
string literals, so \\d{4} in a pattern is written '\\d{{4}' in Clarion code.
See Appendix H for the complete escaping rules.

## 2.5 Find and Replace

replace() modifies a StringTheory object in place and returns the number of
substitutions made.

```
st  StringTheory

  code
  st.setValue('Ring 0800-123-456 or 0800-789-012')
  count = regex.replace(st, '0800-\d{{3}-\d{{3}', '0800-XXX-XXX', 1)
  message(st.getValue())   ! => 'Ring 0800-XXX-XXX or 0800-XXX-XXX'
  message('Replacements: ' & count)   ! => 'Replacements: 2'
```

The replacement string can reference captured groups using $1, $2, etc.:

```
  st.setValue('Smith, John')
  regex.replace(st, '(\w+), (\w+)', '$2 $1', 1)
  message(st.getValue())   ! => 'John Smith'
```

See section 4.5 and Appendix G for full replacement syntax details.

## 2.6 Find All Matches

matchAllRegex() finds every non-overlapping match and stores them in a
StringTheory lines queue.

```
st  StringTheory

  code
  st.setValue('Total: $19.99 plus $4.50 tax')
  count = regex.matchAllRegex(st, '\$\d+\.\d{{2}')

  message('Found ' & count & ' prices')   ! => 'Found 2 prices'
  loop x = 1 to st.records()
    message(st.getLine(x))                ! => '$19.99' then '$4.50'
  end
```

To return a specific captured group rather than the full match:

```
  st.setValue('Jan 2024, Feb 2025, Mar 2026')
  count = regex.matchAllRegex(st, '([A-Za-z]+) (\d{{4})', 1, false, '2')
  ! st lines queue entries now contain: '2024', '2025', '2026'
```

See section 4.4 for the complete matchAll / matchAllRegex API.

## 2.7 Splitting Text

split() divides text at each pattern match and stores the pieces in the
StringTheory lines queue.

```
st  StringTheory

  code
  st.setValue('one, two,  three ,four')
  regex.split(st, '\s*,\s*', 1)

  loop x = 1 to st.records()
    message(st.getLine(x))   ! => 'one', 'two', 'three', 'four'
  end
```

Empty matches at the start or end of the string produce empty result entries:

```
  st.setValue(',a,b,')
  regex.split(st, ',', 1)
  ! Results: ''  'a'  'b'  ''    (4 entries)
```

If the pattern does not match anywhere, split() returns the original text as a
single entry.

See section 4.4 for the complete split() API.
