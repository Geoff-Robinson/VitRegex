# 9. Troubleshooting Guide

PROBLEM: Pattern does not match text I expect it to match

```
CHECKS:
  1. Verify the pattern on https://regex101.com using the PCRE2 flavour.
  2. Check for metacharacters in your literal text that need escaping
     (e.g. a dot in '3.14' should be '\.' not '.').
     A fixed STRING is searched with the spaces that fill it: use clip()
     when the pattern ends in $ or \z.
  3. Check pStart -- if you pass 0, the call is logged as an error.
     (often this is caused by the "wrong" overload firing as you forgot
      to add ,1 as the final parameter - watch for error messages
      using debugView++
  4. Are you expecting case-insensitive matching? Add (?i) to your pattern.
  5. Does the text contain CR/LF? Does your pattern need (?m) or (?s)?
     Without (?s) a dot never matches a CR, so '.*\n' finds nothing where
     lines end with CR LF. Write '.*\R' instead: it works for every kind of line end.
  6. Call debugInfo() on the object after a failed match to see the compiled
     token list and confirm the pattern compiled as expected.
```

PROBLEM: Pattern matches more than I expected

```
CHECKS:
  1. Is a greedy quantifier consuming too much? Try lazy (append ?).
  2. Is a dot (.) matching a newline? Use [^\n] or (?-s) if needed.
  3. Are you missing word boundaries? \bword\b vs word.
  4. Is an alternation taking the wrong branch? The leftmost matching branch
     always wins -- reorder branches if necessary.
```

PROBLEM: replace() is modifying text I do not want modified

```
CHECKS:
  1. Anchor the pattern with ^ and/or $ if it should only match at
     specific positions.
  2. Add word boundaries (\b) if the pattern should only match whole words.
  3. Use a lookahead or lookbehind to constrain context without consuming it.
  4. Consider \K if you want to match context before the target but leave
     the context unchanged.
  5. Test with findPos() first to confirm exactly what is being matched.
```

PROBLEM: \\K does not seem to affect the replacement

```
CHECKS:
  1. Confirm \K appears in the correct position -- it must come after the
     prefix you want to preserve and before the part you want to replace.
  2. Check that the prefix before \K actually matches the text. If the
     overall match fails, \K has no effect.
  3. Use findPos() and inspect matchGroups.startPos in the first queue
     entry to confirm \K is setting the anchor to the position you expect.
```

PROBLEM: Performance is slow on a large file

```
CHECKS:
  1. Ensure the same VitRegex object and pattern are reused -- avoid
     creating a new object or recompiling the pattern on every record.
     *** this is less important than you think as the last regex pattern
         is cached and will be re-used.
  2. Does your pattern begin with a required literal? If not, consider
     adding a literal anchor (even a partial one) to enable prefix fast-forward.
     Note: escaped metacharacters (e.g. \.) are included in literal coalescing
     and count as part of an extractable prefix.
  3. Are you using .* or .+ in a way that could match very long spans?
     Consider bounding with a maximum: .{1,200} instead of .*.
  4. Consider possessive quantifiers or atomic groups to prevent backtracking
     on non-matching text.
  5. Use the first-character-set filtering by making your pattern start with
     a character class or specific literal rather than .* or similar.
```

PROBLEM: Match group returns empty string unexpectedly

```
CHECKS:
  1. getGroup() uses 0-based indexing. getGroup(0) = full match,
     getGroup(1) = first capturing group.
  2. Did the group participate in the match? In alternation, only the
     matched branch populates its groups.
  3. Was a quantifier on the group applied zero times? E.g. (\d+)? may
     match zero times, leaving group 1 empty.
  4. Are you calling getGroup() after findPos() on the correct object?
     If you used two VitRegex objects, the result is on the object that
     ran findPos(), not the other one.
  5. If \K is in the pattern, remember that getGroup(0) returns the text
     from the \K position to the end of the match, not from the original
     start of the match.
  6. Did you change the text after the search? Read the groups first: they are
     places in the text, not copies.
```

PROBLEM: Named group not found

```
CHECKS:
  1. Confirm the group name spelling matches exactly (case sensitive).
  2. In Clarion remember string literals, < and { and ' must be doubled.
     '(?<<year>\d{{4})' is the Clarion representation of (?<year>\d{4}).
  3. Call getGroupIndex('name') first to confirm the name is registered
     (it should return > 0 if the name exists).
```

PROBLEM: Getting unexpected results with Clarion string literals

```
CHECKS:
  1. Remember that < { ' must be doubled inside Clarion string literals.
     > } \ are NOT doubled.
  2. A pattern with \d{4} should be written '\d{{4}' in Clarion.
  3. A lookbehind (?<=USD) should be written '(?<<=USD)' in Clarion.
  4. See Appendix H for the full reference.
```

PROBLEM: Stack overflow or recursion limit exceeded

```
  CHECKS:
    1. The pattern may be encountering catastrophic backtracking. Simplify
       the pattern or add possessive quantifiers.
    2. Consider lowering maxRecursionDepth to get a clean error earlier
       rather than a crash, and set maxSearchTime when a search takes too long.
    3. Validate input length before passing very large strings to the engine.

BUG REPORTING
  Hopefully there are no bugs but should you encounter what you believe is a
  definite bug, please first confirm it using regex101.com and regexr.com and
  then send a minimal test showing the bug.  Zip up and send just a few lines
  of actual compilable code with the regex and data you are testing against
  and your expected result versus the actual result.

  Note I am sometimes away travelling without my computer so I may not always
  respond instantly.  Also remember you have all the source code (which is well
  commented) including the separate debug/tracing version as well as this
  documentation so you can always roll up your sleeves and dig into the code,
  but hopefully that will never be necessary.

  My email is Vitessegr at gmail dot com.
```
