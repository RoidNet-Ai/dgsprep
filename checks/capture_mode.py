#!/usr/bin/env python3
"""Refuse a release build that carries the store-capture define.

CAPTURE_MODE makes every first-open modal stay closed, so a store-art capture can
walk the app without a paywall covering the home screen. A release build that
carries it ships an app that never shows its first-open paywall: it would sell
nothing, and nobody would notice until the revenue did not arrive. That is the
same failure the ADMOB_PROOF lock exists for, so it is the same shape of check.

lib/core/first_open_gate.dart already ANDs the define with !kReleaseMode, so the
gate cannot open in a release build even if the define is passed. This is the
second lock, and it is the loud one: the build stops instead of shipping an app
whose paywall has quietly gone missing.

Usage: python3 checks/capture_mode.py <build-kind>   (build-kind: release|debug)
Reads CAPTURE_MODE from the environment the build was given.
"""
import os
import sys

TRUE = ('1', 'true', 'yes', 'on')


def main() -> int:
    kind = (sys.argv[1] if len(sys.argv) > 1 else 'release').lower()
    value = os.environ.get('CAPTURE_MODE', '').strip().lower()
    if kind != 'release':
        print(f'capture_mode: {kind} build, the define is allowed here')
        return 0
    if value in TRUE:
        print('capture_mode: FAIL')
        print('  CAPTURE_MODE is set on a release build: a capture build keeps every '
              'first-open modal closed, so a shipped app would never show its paywall')
        print('  remove --dart-define=CAPTURE_MODE from the release build')
        return 1
    print('capture_mode: ok (no capture define on this release build)')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
