#!/usr/bin/env python3
"""Refuse a first-open modal that does not go through the capture gate.

A modal that opens itself on a first launch covers the home screen in a store-art
capture, and the capture walk then photographs the modal and dies on the screen
behind it. That is not hypothetical: a first-open paywall landed on 18 December
and broke dgsprep's capture lane for eight days without anyone noticing, because
the lane only runs when someone asks for store art.

The gate is lib/core/first_open_gate.dart: firstOpenAllowed(flag) says no in a
capture build and does exactly what the old per-modal flag check did in every
other build. This check is what makes the gate load-bearing instead of optional.

Usage:
  python3 checks/first_open_gate.py [app-dir]      # default: .
Exit 0 clean, 1 a bypass was found.

What counts as a bypass, deliberately narrow so it cannot misfire on a modal that
is meant to open on every launch:
  - a file that DEFINES the once-per-install helper and reads its flag itself
    instead of asking the gate,
  - a file that reads a first-open flag directly ("...first..." / "...shown...")
    instead of asking the gate, or
  - a file that OPENS a first-open route directly (openOn/open with a firstOpen
    source), which is unconditional by construction.
A file that merely CALLS an already-gated helper is fine and is not flagged: the
gate lives inside the helper, so every caller inherits it.

A new modal that opens itself on a first launch without either shape (a flag this
cannot see, an entry point this cannot name) is a gap in the rule, not a reason to
weaken it: add the shape to the patterns below and the check covers it.
"""
import pathlib
import re
import sys

GATE = 'lib/core/first_open_gate.dart'
GATED = 'firstOpenAllowed('
DEFINES_HELPER = re.compile(r'(?:Future<[^>]*>|void|static)\s+\w*\s*showOnce\s*\(')
FLAG_READ = re.compile(r"""getBool\(\s*(?:'|")[^'"]*(?:first|shown)[^'"]*(?:'|")""", re.I)
# Opening a first-open route directly instead of through the gated once helper.
# dgsprep's onboarding did exactly this: it recorded the flag itself and then opened
# the paywall unconditionally, so every first launch landed on the paywall and the
# capture walk never reached the home screen behind it.
DIRECT_OPEN = re.compile(r'(?:openOn|open)\s*\([^;]{0,200}?Source\.firstOpen')


def strip_comments_and_strings(text: str) -> str:
    """Drop comments but keep string contents: a flag name is a string literal."""
    out = []
    i, n = 0, len(text)
    in_line = in_block = False
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ''
        if in_line:
            if c == '\n':
                in_line = False
                out.append(c)
            i += 1
            continue
        if in_block:
            if c == '*' and nxt == '/':
                in_block = False
                i += 2
                continue
            i += 1
            continue
        if c == '/' and nxt == '/':
            in_line = True
            i += 2
            continue
        if c == '/' and nxt == '*':
            in_block = True
            i += 2
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def main() -> int:
    root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else '.')
    lib = root / 'lib'
    if not lib.is_dir():
        print('first_open_gate: no lib/ directory, nothing to scan')
        return 0
    problems = []
    scanned = 0
    for f in sorted(lib.rglob('*.dart')):
        rel = f.relative_to(root).as_posix()
        if rel == GATE:
            continue
        code = strip_comments_and_strings(f.read_text(encoding='utf-8', errors='replace'))
        scanned += 1
        reasons = []
        if DEFINES_HELPER.search(code):
            reasons.append('defines the once-per-install helper')
        if FLAG_READ.search(code):
            reasons.append('reads a first-open flag itself')
        if DIRECT_OPEN.search(code):
            reasons.append('opens a first-open route directly')
        if not reasons or GATED in code:
            continue
        problems.append((rel, reasons))
    if problems:
        print('first_open_gate: FAIL')
        for rel, reasons in problems:
            print(f'  {rel}: {"; ".join(reasons)} instead of asking the gate')
        print(f'  route it through {GATE}: '
              'if (!await firstOpenAllowed(flag)) return;')
        print('  a first-open modal that opens in a capture build covers the home '
              'screen and the capture walk dies behind it')
        return 1
    print(f'first_open_gate: ok ({scanned} dart file(s) scanned, no ungated first-open modal)')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
