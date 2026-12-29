# 10. Limitations and Best Practices

### Current Limitations

```
Unicode:
  VitRegex operates on byte values (0-255). \p{...} knows
  the characters of the Windows code pages, not UTF-8. UTF-8 text can be processed
  but multi-byte characters will be seen as multiple individual bytes. For
  purely ASCII patterns on UTF-8 text this is generally fine; for patterns
  involving non-ASCII character ranges it may not work as expected.
  See Appendix J for further discussion.

Lookbehind length estimation:
  The compile-time min/max length analysis of lookbehind sub-patterns does
  not handle all constructs. A backreference inside a lookbehind is taken to
  be of any length, so the lookbehind is tried from every earlier start.
  Many other regex engines avoid this "problem" by forbidding
  backreferences, or anything of variable length, inside lookbehinds. VitRegex
  allows them and gets the correct result,
  but such a lookbehind is not bounded at compile time, so it may have more
  work to do at search time, most of all on a long text.

Speed of recursion and conditions:
  A pattern with a call of a group or with a condition is searched without
  the quick ways of section 6. See the notes in section 3.11.

Forms that are not supported:
  (?|...), \X, \N{U+41} and control verbs such as (*SKIP). A pattern that uses
  one of them does not compile: compileRegex() returns false and lastError
  says why.
```

### Best Practices

```
 1. Compile once, match many times.
    If you are testing the same pattern against many strings, compile with
    compileRegex() once and use the no-pattern overloads of findPos() / match()
    in the loop. The caching helps but explicit compilation is clearest.

 2. Use possessive quantifiers on clearly bounded spans.
    Anywhere you write (\d+) or (\w+) and you know the group ends at a
    definite boundary, write (\d++) or (\w++) to prevent backtracking.

 3. Prefer explicit character classes over .*.
    [^,]+ is faster and safer than .*? when the content you want cannot
    contain a comma. Similarly [^\r\n]+ is better than .+ for a single line.

 4. Anchor patterns where the match position is known.
    If you know the match should start at the beginning of the string, use ^.
    If you know it should cover the whole string, use both ^ and $.

 5. Test patterns with regex101.com before coding.
    The PCRE2 flavour is the closest to VitRegex. Confirm the pattern and
    inspect group captures before writing Clarion code.

 6. Use debugInfo() when a pattern behaves unexpectedly.
    The dump of compiled tokens often immediately reveals a miscompiled
    pattern or an unexpected quantifier.

 7. Watch for Clarion escaping pitfalls.
    The most common mistake is forgetting to double { in quantifiers like
    \d{4}. Write '\d{{4}' in Clarion. See Appendix H.

 8. Guard against catastrophic backtracking from user input. ***
    If your application allows users to enter regex patterns, consider
    setting maxSearchTime, which limits the time of a search, lowering
    maxMatchSteps and maxFlowSteps, and validating pattern syntax before using it on
    large texts.

    *** consider this dangerous - analogous to SQL injection!!
        Be careful...

        Catastrophic regex patterns, often called "Evil Regexes" are
        regular expressions that cause exponential backtracking when
        matching fails, consuming excessive CPU, causing system
        slowdowns or application crashes.

        Do a web search on "Regex Denial of Service (ReDoS)"

 9. Use StringTheory overloads for large text.  Lots of VitRegex methods
    have various overloads so use StringTheory where possible to read in
    files using st.loadFile() rather than reading into a fixed string
    variable using DOS or ASCII drivers, and then use that st object
    directly with the relevant VitRegex method.

10. Use named groups in complex patterns.
    Named groups make patterns self-documenting and protect against breakage
    when you add or remove groups, since named access does not rely on
    position numbering.  This is somewhat analogous to omitted() function
    in Clarion that is used within procedures to check if an optional
    parameter (defined in the prototype with angle brackets <>) was passed
    or left blank by the caller.  Early versions of Clarion for Windows
    (as it was called back then) only allowed you to specify a parameter
    number (and you had to be careful with classes as the class name itself
    was an implicit/hidden first parameter in class methods).  My memory is
    probably a little hazy but I think it was C6 that first allowed parameter
    names in omitted statements such that if you added a parameter or
    shuffled them around it did not break your code.  So same deal here with
    using named groups in your regex rather than relying on position number.

11. Use \K for prefix-preserving replacements.
    When you want to replace only part of a match while leaving context
    intact, \K is cleaner than capturing the prefix and re-emitting it in
    the replacement template. Compare:

      With capture:  regex.replace(st, '(ID-)\d+', '$1XXXXX', 1)
      With \K:       regex.replace(st, 'ID-\K\d+', 'XXXXX', 1)

    Both achieve the same result; the \K form is shorter and avoids
    allocating a capture group for the prefix.
```
