# -*- coding: utf-8 -*-
"""Run build -> render -> page-number resolution until the numbering settles."""
import json
import io
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
NODE = (r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources\runtime"
        r"\primary-runtime\dependencies\node\bin\node.exe")
CLI = (r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources"
       r"\app.asar.unpacked\dsh\node_modules\@deepseek-ai\libreoffice-kit\lib\cli.js")
DOCX = os.environ.get("THESIS_DOCX") or os.path.join(HERE, "个性化健身管理系统的设计与实现_论文初稿.docx")
PDF = os.path.join(HERE, "preview", "thesis.pdf")
PY = sys.executable


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0:
        print(r.stdout)
        print(r.stderr)
        raise SystemExit(f"command failed: {cmd[1:3]}")
    return r.stdout


def main():
    os.makedirs(os.path.dirname(PDF), exist_ok=True)
    prev = None
    for i in range(1, 5):
        run([PY, os.path.join(HERE, "build_thesis.py")])
        if os.path.exists(PDF):
            os.remove(PDF)
        run([NODE, CLI, "convert", "--input", DOCX, "--output", PDF])
        run([PY, os.path.join(HERE, "make_pages.py")])
        with io.open(os.path.join(HERE, "_pages.json"), encoding="utf-8") as f:
            pages = json.load(f)
        if pages == prev:
            print(f"pass {i}: stable ({len(pages)} entries)")
            break
        prev = pages
        print(f"pass {i}: numbers changed, iterating")
    with io.open(os.path.join(HERE, "_pages_final.json"), "w", encoding="utf-8") as f:
        json.dump(pages, f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()