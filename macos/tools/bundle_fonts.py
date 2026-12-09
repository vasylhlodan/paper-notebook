#!/usr/bin/env python3
"""Bundle the Google Fonts used by index.html so the Mac app works fully offline.

Usage: bundle_fonts.py <index.html> <web-dir>
Writes <web-dir>/index.html (with the Google Fonts <link> replaced by a local stylesheet)
and <web-dir>/fonts/{fonts.css,*.woff2}. Only the latin, latin-ext, cyrillic and
cyrillic-ext subsets are kept (English + Ukrainian). If the network is unavailable,
the page is copied unchanged and keeps loading fonts online.
"""
import hashlib
import pathlib
import re
import sys
import urllib.request

UA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
KEEP = {"latin", "latin-ext", "cyrillic", "cyrillic-ext"}


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read()


def main() -> None:
    src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    html = src.read_text(encoding="utf-8")
    m = re.search(r'<link href="(https://fonts\.googleapis\.com/css2\?[^"]+)" rel="stylesheet">', html)
    out.mkdir(parents=True, exist_ok=True)
    if not m:
        (out / "index.html").write_text(html, encoding="utf-8")
        print("fonts: no Google Fonts link found; copied page unchanged")
        return
    try:
        css = fetch(m.group(1).replace("&amp;", "&")).decode("utf-8")
    except Exception as e:  # offline build
        (out / "index.html").write_text(html, encoding="utf-8")
        print(f"fonts: download failed ({e}); the app will load fonts online")
        return

    fonts = out / "fonts"
    fonts.mkdir(exist_ok=True)
    blocks = re.findall(r"/\* ([\w-]+) \*/\s*(@font-face \{.*?\})", css, re.S)
    kept, total = [], 0
    for subset, block in blocks:
        if subset not in KEEP:
            continue
        def localize(mm: re.Match) -> str:
            nonlocal total
            url = mm.group(1)
            name = hashlib.sha1(url.encode()).hexdigest()[:16] + ".woff2"
            path = fonts / name
            if not path.exists():
                data = fetch(url)
                path.write_bytes(data)
                total += len(data)
            return f"url(./{name})"
        kept.append(f"/* {subset} */\n" + re.sub(r"url\((https://[^)]+)\)", localize, block))
    (fonts / "fonts.css").write_text("\n".join(kept) + "\n", encoding="utf-8")

    html = re.sub(r'\s*<link rel="preconnect" href="https://fonts\.(googleapis|gstatic)\.com"[^>]*>', "", html)
    html = html.replace(m.group(0), '<link href="fonts/fonts.css" rel="stylesheet">')
    (out / "index.html").write_text(html, encoding="utf-8")
    print(f"fonts: bundled {len(kept)} faces, {len(list(fonts.glob('*.woff2')))} files, {total // 1024} KB downloaded")


if __name__ == "__main__":
    main()
