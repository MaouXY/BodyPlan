# -*- coding: utf-8 -*-
"""Pass 2 helper: read the page numbers of every heading from the rendered PDF
and write them as JSON so the table of contents can show real page numbers."""
import io
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from pdf_outline import Pdf  # noqa: E402

PDF = os.path.join(HERE, "preview", "thesis.pdf")
ENTRIES = os.path.join(HERE, "_toc_entries.json")
PAGES = os.path.join(HERE, "_pages.json")


def main():
    with io.open(ENTRIES, encoding="utf-8") as f:
        entries = json.load(f)
    pdf = Pdf(PDF)
    outline = [(t, p) for _, t, p in pdf.outline()]
    print(f"pdf pages={len(pdf.page_list())} outline={len(outline)} toc={len(entries)}")

    # physical page of the first chapter -> offset of the printed page number
    first = None
    for title, page in outline:
        if title.endswith("绪论"):
            first = page
            break
    offset = (first - 1) if first else 0
    print("first chapter physical page:", first, "offset:", offset)

    pages = {}
    cursor = 0
    missing = []
    for entry in entries:
        hit = None
        for i in range(cursor, len(outline)):
            title, page = outline[i]
            if title == entry or title.endswith(entry):
                hit = (i, page)
                break
        if hit is None:
            missing.append(entry)
            continue
        cursor, page = hit
        pages[entry] = page - offset
    if missing:
        print("MISSING:", missing)
    with io.open(PAGES, "w", encoding="utf-8") as f:
        json.dump(pages, f, ensure_ascii=False, indent=1)
    print("resolved", len(pages), "of", len(entries))
    for k in list(pages)[:6]:
        print(" ", pages[k], k)
    print("  ...")
    for k in list(pages)[-4:]:
        print(" ", pages[k], k)


if __name__ == "__main__":
    main()