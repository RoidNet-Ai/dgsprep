#!/usr/bin/env python3
"""Release-build emulator proof for contact-by-market (dgsprep).

Drives the installed release APK through uiautomator dumps and asserts:
English UI shows the support-email button before WhatsApp and tapping it
leaves the app (mail intent); Arabic UI shows WhatsApp only (no email
button) and tapping it leaves the app (wa.me intent); the phone number
never appears as text; double-back-to-exit still works on home.
Prints CONTACT_PROOF_PASS lines as evidence; exits non-zero on failure.
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

PKG = "com.roidnet.dgsprep"


def sh(*args, timeout=60):
    return subprocess.run(args, capture_output=True, text=True,
                          timeout=timeout).stdout


def dump():
    sh("adb", "shell", "uiautomator", "dump", "/sdcard/w.xml")
    xml = sh("adb", "exec-out", "cat", "/sdcard/w.xml")
    nodes = []
    try:
        root = ET.fromstring(xml)
    except ET.ParseError:
        return nodes
    for n in root.iter("node"):
        text = (n.get("text") or "").strip()
        desc = (n.get("content-desc") or "").strip()
        m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", n.get("bounds") or "")
        if m and (text or desc):
            x1, y1, x2, y2 = map(int, m.groups())
            nodes.append({"text": text, "desc": desc,
                          "cx": (x1 + x2) // 2, "cy": (y1 + y2) // 2})
    return nodes


def texts(nodes):
    return [n["text"] or n["desc"] for n in nodes]


def find(nodes, needle, exact=False):
    for n in nodes:
        for v in (n["text"], n["desc"]):
            if (v == needle) if exact else (needle in v):
                return n
    return None


def tap(node):
    sh("adb", "shell", "input", "tap", str(node["cx"]), str(node["cy"]))
    time.sleep(2)


def wait_for(needle, timeout=40, exact=False):
    end = time.time() + timeout
    nodes = []
    while time.time() < end:
        nodes = dump()
        if find(nodes, needle, exact):
            return nodes
        time.sleep(2)
    raise AssertionError(f"not found: {needle!r}; saw {texts(nodes)[:40]}")


def foreground():
    out = sh("adb", "shell", "dumpsys", "window", "windows")
    m = re.search(r"mCurrentFocus=Window\{[^ ]+ [^ ]+ ([^}]+)\}", out)
    if m:
        return m.group(1)
    out = sh("adb", "shell", "dumpsys", "activity", "activities")
    m = re.search(r"topResumedActivity=ActivityRecord\{[^ ]+ [^ ]+ ([^ ]+)", out)
    return m.group(1) if m else "unknown"


def shot(name):
    sh("adb", "shell", "screencap", "-p", f"/sdcard/{name}")
    sh("adb", "pull", f"/sdcard/{name}", name)


def assert_no_number(nodes, where):
    joined = " ".join(texts(nodes))
    assert "963" not in joined and "933" not in joined, \
        f"phone number rendered as text in {where}: {joined[:300]}"
    print(f"CONTACT_PROOF_PASS no number as text ({where})", flush=True)


def main():
    sh("adb", "shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    time.sleep(6)
    # Onboarding (fresh install): Next, Next, Start.
    for label in ("Next", "Next", "Start"):
        nodes = wait_for(label, exact=True)
        tap(find(nodes, label, exact=True))
    # Tab semantics merge label + position: "Settings\nTab 2 of 2".
    nodes = wait_for("Settings")
    tap(find(nodes, "Settings"))
    nodes = wait_for("Contact us")
    assert_no_number(nodes, "English settings")
    email = find(nodes, "Email support", exact=True)
    whatsapp = find(nodes, "WhatsApp", exact=True)
    assert email and whatsapp, f"contact buttons missing: {texts(nodes)}"
    assert find(nodes, "info@roidnet.com"), "support email not shown"
    assert email["cy"] < whatsapp["cy"], "email must come before WhatsApp"
    print("CONTACT_PROOF_PASS English: email button first, WhatsApp second",
          flush=True)
    shot("contact_en.png")

    # Tap email: a mail app / chooser must take the foreground.
    tap(email)
    time.sleep(3)
    fg = foreground()
    print(f"after email tap foreground: {fg}", flush=True)
    assert PKG not in fg, "email tap did not leave the app (no mail intent)"
    print("CONTACT_PROOF_PASS email intent opened outside the app", flush=True)
    sh("adb", "shell", "input", "keyevent", "4")  # back
    time.sleep(2)
    if PKG not in foreground():
        sh("adb", "shell", "am", "start", "-n", f"{PKG}/.MainActivity")
        time.sleep(3)

    # Switch to Arabic (language button cycles en -> ar).
    nodes = wait_for("العربية", exact=True)
    tap(find(nodes, "العربية", exact=True))
    nodes = wait_for("تواصل معنا")
    assert_no_number(nodes, "Arabic settings")
    assert not find(nodes, "info@roidnet.com"), \
        "Arabic UI must show WhatsApp only, no email button"
    whatsapp = find(nodes, "واتساب", exact=True)
    assert whatsapp, f"Arabic WhatsApp button missing: {texts(nodes)}"
    print("CONTACT_PROOF_PASS Arabic: WhatsApp only, no email button",
          flush=True)
    shot("contact_ar.png")

    tap(whatsapp)
    time.sleep(4)
    fg = foreground()
    print(f"after WhatsApp tap foreground: {fg}", flush=True)
    assert PKG not in fg, "WhatsApp tap did not leave the app (no wa.me intent)"
    print("CONTACT_PROOF_PASS WhatsApp intent opened outside the app",
          flush=True)
    sh("adb", "shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    time.sleep(3)

    # Double-back exit intact: settings tab -> back returns home first,
    # then first back shows the notice and stays, second exits.
    sh("adb", "shell", "input", "keyevent", "4")
    time.sleep(2)
    sh("adb", "shell", "input", "keyevent", "4")
    nodes = wait_for("اضغط رجوع مرة أخرى للخروج", timeout=15)
    assert sh("adb", "shell", "pidof", PKG).strip(), \
        "app exited on first back press"
    print("CONTACT_PROOF_PASS first back shows exit notice and stays",
          flush=True)
    sh("adb", "shell", "input", "keyevent", "4")
    time.sleep(3)
    assert not sh("adb", "shell", "pidof", PKG).strip(), \
        "app did not exit on second back press"
    print("CONTACT_PROOF_PASS second back exits", flush=True)
    print("CONTACT_PROOF_ALL_PASS", flush=True)


if __name__ == "__main__":
    try:
        main()
    except AssertionError as e:
        print(f"CONTACT_PROOF_FAIL: {e}", flush=True)
        shot("contact_fail.png")
        sys.exit(1)
