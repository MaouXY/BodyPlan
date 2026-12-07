# -*- coding: utf-8 -*-
"""Minimal PDF outline reader (no third-party dependencies).

Supports classical ``N 0 obj`` objects as well as compressed object streams
(``/Type /ObjStm``), which is what recent LibreOffice builds emit.  Only the
pieces needed to walk the document catalog, the page tree and the outline tree
are implemented.
"""
import re
import sys
import zlib

OBJ_RE = re.compile(rb"(\d+)\s+(\d+)\s+obj\b")
STREAM_RE = re.compile(rb"stream\r?\n")


class Pdf:
    def __init__(self, path):
        with open(path, "rb") as f:
            self.raw = f.read()
        self.offsets = {}          # obj number -> (start, end) in raw
        self.compressed = {}       # obj number -> bytes of the object body
        for m in OBJ_RE.finditer(self.raw):
            num = int(m.group(1))
            end = self.raw.find(b"endobj", m.end())
            self.offsets[num] = (m.end(), end if end > 0 else len(self.raw))
        self._load_object_streams()

    # ---------- object access ----------
    def _stream_bytes(self, num):
        start, end = self.offsets.get(num, (None, None))
        if start is None:
            return None
        m = STREAM_RE.search(self.raw, start, end)
        if not m:
            return None
        stop = self.raw.find(b"endstream", m.end(), end)
        data = self.raw[m.end():stop if stop > 0 else end]
        try:
            return zlib.decompress(data)
        except Exception:
            try:
                return zlib.decompressobj().decompress(data)
            except Exception:
                return None

    def _load_object_streams(self):
        for num, (start, end) in list(self.offsets.items()):
            head = self.raw[start:min(end, start + 600)]
            if b"/ObjStm" not in head:
                continue
            body = self._stream_bytes(num)
            if not body:
                continue
            nm = re.search(rb"/N\s+(\d+)", head)
            fm = re.search(rb"/First\s+(\d+)", head)
            if not nm or not fm:
                continue
            n, first = int(nm.group(1)), int(fm.group(1))
            header = body[:first].split()
            pairs = []
            for i in range(0, min(len(header), 2 * n), 2):
                try:
                    pairs.append((int(header[i]), int(header[i + 1])))
                except (ValueError, IndexError):
                    break
            pairs.sort(key=lambda p: p[1])
            for idx, (objnum, rel) in enumerate(pairs):
                begin = first + rel
                stop = first + pairs[idx + 1][1] if idx + 1 < len(pairs) else len(body)
                self.compressed[objnum] = body[begin:stop]

    def src(self, num):
        if num in self.compressed:
            return self.compressed[num]
        start, end = self.offsets.get(num, (None, None))
        if start is None:
            return b""
        return self.raw[start:end]

    # ---------- document structure ----------
    def catalog(self):
        for num in self.offsets:
            s = self.src(num)
            if b"/Type" in s and re.search(rb"/Type\s*/Catalog", s):
                return num
        for num in self.compressed:
            s = self.src(num)
            if re.search(rb"/Type\s*/Catalog", s):
                return num
        return None

    def page_list(self):
        root = self.catalog()
        pages = []
        if root is None:
            return pages
        m = re.search(rb"/Pages\s+(\d+)\s+\d+\s+R", self.src(root))
        if not m:
            return pages
        seen = set()

        def walk(num, depth=0):
            if depth > 60 or num in seen:
                return
            seen.add(num)
            s = self.src(num)
            if re.search(rb"/Type\s*/Page\b(?!s)", s):
                pages.append(num)
                return
            kids = re.search(rb"/Kids\s*\[(.*?)\]", s, re.S)
            if kids:
                for km in re.finditer(rb"(\d+)\s+\d+\s+R", kids.group(1)):
                    walk(int(km.group(1)), depth + 1)

        walk(int(m.group(1)))
        return pages

    def outline(self):
        pages = self.page_list()
        index = {num: i + 1 for i, num in enumerate(pages)}
        root = None
        cat = self.catalog()
        if cat is not None:
            m = re.search(rb"/Outlines\s+(\d+)\s+\d+\s+R", self.src(cat))
            if m:
                root = int(m.group(1))
        if root is None:
            cands = list(self.offsets) + [n for n in self.compressed if n not in self.offsets]
            for num in cands:
                if re.search(rb"/Type\s*/Outlines\b", self.src(num)):
                    root = num
                    break
        if root is None:
            return []
        out = []

        def walk(num, depth=0):
            if depth > 20 or num is None:
                return
            s = self.src(num)
            tm = re.search(rb"/Title\s*(\((?:[^()\\]|\\.)*\)|<[0-9A-Fa-f\s]*>)", s, re.S)
            title = decode_string(tm.group(1)) if tm else ""
            page = None
            dm = re.search(rb"/Dest\s*\[?\s*(\d+)\s+\d+\s+R", s)
            if dm:
                page = index.get(int(dm.group(1)))
            else:
                am = re.search(rb"/Dest\s*/(\w+)", s)
                if am:
                    target = self._named_dest(am.group(1))
                    if target:
                        page = index.get(target)
            out.append((depth, title, page))
            fm = re.search(rb"/First\s+(\d+)\s+\d+\s+R", s)
            if fm:
                walk(int(fm.group(1)), depth + 1)
            nm = re.search(rb"/Next\s+(\d+)\s+\d+\s+R", s)
            if nm:
                walk(int(nm.group(1)), depth)

        m = re.search(rb"/First\s+(\d+)\s+\d+\s+R", self.src(root))
        if m:
            walk(int(m.group(1)), 1)
        return out

    def _named_dest(self, name):
        for num in list(self.offsets) + list(self.compressed):
            s = self.src(num)
            if b"/Names" not in s and b"/Dests" not in s:
                continue
            m = re.search(rb"/" + re.escape(name) + rb"\s*\[\s*(\d+)\s+\d+\s+R", s)
            if m:
                return int(m.group(1))
        return None


def decode_string(token):
    token = token.strip()
    if token.startswith(b"<"):
        hexs = re.sub(rb"\s", b"", token[1:-1])
        if len(hexs) % 2:
            hexs += b"0"
        try:
            data = bytes.fromhex(hexs.decode("ascii"))
        except ValueError:
            return ""
        if data[:2] == b"\xfe\xff":
            return data[2:].decode("utf-16-be", "replace")
        try:
            return data.decode("utf-16-be")
        except Exception:
            return data.decode("latin-1", "replace")
    body = token[1:-1]
    out = bytearray()
    i = 0
    mapping = {0x6E: 10, 0x72: 13, 0x74: 9, 0x62: 8, 0x66: 12,
               0x28: 0x28, 0x29: 0x29, 0x5C: 0x5C}
    while i < len(body):
        c = body[i]
        if c == 0x5C and i + 1 < len(body):
            nxt = body[i + 1]
            if nxt in mapping:
                out.append(mapping[nxt])
                i += 2
                continue
            if 0x30 <= nxt <= 0x37:
                digits = body[i + 1:i + 4]
                k = 0
                while k < len(digits) and 0x30 <= digits[k] <= 0x37:
                    k += 1
                out.append(int(digits[:k], 8) & 0xFF)
                i += 1 + k
                continue
            out.append(nxt)
            i += 2
            continue
        out.append(c)
        i += 1
    data = bytes(out)
    if data[:2] == b"\xfe\xff":
        return data[2:].decode("utf-16-be", "replace")
    for enc in ("utf-8", "gbk", "latin-1"):
        try:
            return data.decode(enc)
        except Exception:
            continue
    return ""


if __name__ == "__main__":
    pdf = Pdf(sys.argv[1])
    items = pdf.outline()
    print("pages:", len(pdf.page_list()), "outline entries:", len(items))
    for level, title, page in items:
        print("  " * level + f"p{page} {title}")