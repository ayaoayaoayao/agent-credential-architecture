#!/usr/bin/env python3
"""Generic sanitization & secret gate for the public template repository.

Scans repository text files (including .github/) and blocks potential secrets,
private keys, non-example email addresses, phone numbers, and local home paths.
Contains only generic rules—no personal denylist values.
"""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent

SKIP_DIRS = {".git", "__pycache__"}
ALLOWED_USER_SEGMENTS = {"<YOUR_USER>", "your-user", "example", "runner", "username"}
ALLOWED_EMAIL_DOMAINS = {
    "example.com",
    "example.org",
    "example.net",
    "example.agentmail.to",
    "users.noreply.github.com",
}

SECRET_PATTERNS = [
    ("Google API key", re.compile(r"AIzaSy[0-9A-Za-z_\-]{20,}")),
    ("Gemini AQ key", re.compile(r"AQ\.Ab8[0-9A-Za-z_\-]{10,}")),
    ("OpenAI/DeepSeek-style key", re.compile(r"\bsk-[0-9A-Za-z_\-]{12,}")),
    ("AgentMail API key", re.compile(r"\bam_[0-9A-Za-z_\-]{12,}")),
    ("GitHub token", re.compile(r"\b(?:ghp|gho|ghs|ghr|github_pat)_[0-9A-Za-z_]{16,}")),
    ("Hugging Face token", re.compile(r"\bhf_[0-9A-Za-z]{16,}")),
    ("AWS access key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("Slack token", re.compile(r"\bxox[baprs]-[0-9A-Za-z\-]{10,}")),
    ("Private key block", re.compile(r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----")),
]

EMAIL_RE = re.compile(r"\b[A-Za-z0-9._%+\-]+@([A-Za-z0-9.\-]+\.[A-Za-z]{2,})\b")
MAC_HOME_RE = re.compile(r"/" + r"Users/([^/\s`'\"<>]+)")
LINUX_HOME_RE = re.compile(r"/" + r"home/([^/\s`'\"<>]+)")
WIN_HOME_RE = re.compile(r"[A-Za-z]:\\" + r"Users\\([^\\\s`'\"<>]+)")
CN_PHONE_RE = re.compile(r"(?<!\d)(?:\+?86[\s\-]?)?1[3-9]\d[\s\-]?\d{4}[\s\-]?\d{4}(?!\d)")


def iter_files(root: Path):
    for path in sorted(root.rglob("*")):
        if any(part in SKIP_DIRS for part in path.parts):
            continue
        if path.is_file():
            yield path


def scan_file(path: Path):
    rel = path.relative_to(ROOT).as_posix()
    findings = []
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        print(f"WARN: skipped non-UTF-8 file: {rel}", file=sys.stderr)
        return findings

    for lineno, line in enumerate(text.splitlines(), 1):
        for label, regex in SECRET_PATTERNS:
            if regex.search(line):
                findings.append(f"{rel}:{lineno}: matched {label}")

        for match in EMAIL_RE.finditer(line):
            domain = match.group(1).lower()
            if domain not in ALLOWED_EMAIL_DOMAINS:
                findings.append(f"{rel}:{lineno}: non-example email domain @{domain}")

        for label, regex in (
            ("macOS home path", MAC_HOME_RE),
            ("Linux home path", LINUX_HOME_RE),
            ("Windows home path", WIN_HOME_RE),
        ):
            for match in regex.finditer(line):
                seg = match.group(1)
                if seg not in ALLOWED_USER_SEGMENTS:
                    findings.append(f"{rel}:{lineno}: non-placeholder {label} ({seg})")

        if CN_PHONE_RE.search(line):
            findings.append(f"{rel}:{lineno}: possible mobile phone number")

    return findings


def main() -> int:
    all_findings = []
    scanned = 0
    for path in iter_files(ROOT):
        scanned += 1
        all_findings.extend(scan_file(path))

    if all_findings:
        print(f"FAIL: {len(all_findings)} potential leak(s) found across {scanned} file(s):", file=sys.stderr)
        for item in all_findings:
            print(f"  - {item}", file=sys.stderr)
        return 1

    print(f"OK: scanned {scanned} file(s), 0 findings.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
