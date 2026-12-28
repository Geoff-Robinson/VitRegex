# VitRegex

A regular expression engine for Clarion, written by Geoff Robinson.

VitRegex is a backtracking regex engine in the PCRE style. It supports:

- greedy, lazy and possessive quantifiers;
- capturing, non-capturing, named and atomic groups;
- lookahead and lookbehind;
- backreferences;
- recursion, calls to a group, and conditions;
- Unicode-style properties such as `\p{L}` and `\p{Greek}`, for the characters of the Windows code page;
- inline modifiers (`(?i)`, `(?m)`, `(?s)`, `(?x)`), and `\K` and `\G`.

It does matching, find-all, replace and split, and it caches compiled patterns.
It also optimises searches with literal prefixes and suffixes, first-character sets and minimum match lengths.

## Requirements

- Clarion 8 or later. VitRegex is developed and tested with Clarion 11.
- [CapeSoft StringTheory](https://www.capesoft.com/accessories/StringTheorysp.htm).

## Files

| File | What it is |
|---|---|
| `VitRegex.inc` | Class declaration |
| `VitRegex.clw` | Class implementation |
| `VitRegex debug version with tracing.clw` | The same class with tracing, which you can watch in DebugView++. Tracing makes it much slower, so use it only to track down a problem: swap it in for `VitRegex.clw`, then swap back. |
| `VitRegex exports.txt` | Export lines for an application split into several DLLs. See [section 2.2 of the manual](docs/manual/02-quick-start-guide.md). |
| `vitRegexTestCode.clw` | The test suite: Geoff's tests for every release, as code to include in a test program |

## Getting started

1. Copy `VitRegex.inc` and `VitRegex.clw` to a folder on your include path. Next to `StringTheory.inc` (for example `accessory\libsrc\win`) works well.
2. Include the class in your program or module:

   ```clarion
     include('VitRegex.inc'), ONCE
   ```

3. Declare an object where you need it. Declare it local to the procedure, not global, because a VitRegex object must not be shared across threads.

   ```clarion
   regex   VitRegex
   pos     long
     code
     pos = regex.findPos('Hello World', 'W\w+', 1)   ! 7
     message(regex.match('Hello World 123', '\d+', 1)) ! 123
   ```

   In Clarion string literals, write `{` as `{{` and `<` as `<<`. For example, `'\d{{3}-\d{{4}'` is the pattern `\d{3}-\d{4}`.

## Documentation

- [The manual](docs/manual/README.md): quick start, pattern syntax, API reference, advanced features, common patterns, troubleshooting and appendices.
- [CHANGELOG.md](CHANGELOG.md): the release notes for every version.
- [docs/source-history.md](docs/source-history.md): Geoff's developer notes that used to sit at the top of `VitRegex.clw`.
- [MAINTAINING.md](MAINTAINING.md): how to publish a new version.

## History

VitRegex was announced on ClarionHub in
[VitRegex: new Regular Expression (regex) engine for Clarion](https://clarionhub.com/t/vitregex-new-regular-expression-regex-engine-for-clarion/8982).

This repository was built from the release zips posted there. Each release is one commit, dated on its release day and tagged:

- `beta1`, for the first beta;
- `v1.00` to `v1.22`;
- `v1.21-beta`, the beta of 1.21 that Geoff sent for review before releasing it.

Up to 1.22 the manual was a single text file, `VitRegex Documentation Version 1xx.txt`. In the history that file has the fixed name `VitRegex Documentation.txt`, so each release's changes show as a diff.

After the release commits, the manual was converted to Markdown and the licence and history comment blocks were moved out of the source. Every release tag up to `v1.22` still holds its files exactly as they were released.

## License

[MIT](LICENSE). Copyright (c) 2026 Geoff Robinson.
