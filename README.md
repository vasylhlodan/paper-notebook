<div align="center">

<img src="icon-512.png" width="96" height="96" alt="Paper Notebook icon">

# Paper Notebook

**A realistic paper notebook that lives in your browser.**<br>
Turn pages in 3D, write on A4 lined paper in handwriting fonts, draw with a pressure-sensitive pen,<br>
and keep a shelf of leather-bound notebooks with gold-foil covers. Perfect for journaling and <b>morning pages</b>.<br>
Free, open source, private.

[**✨ Try the live demo →**](https://paper-notebook.vercel.app) &nbsp;·&nbsp; [**🍎 Download for Mac**](https://github.com/vasylhlodan/paper-notebook/releases/latest/download/PaperNotebook-macOS.zip)

[![Live demo](https://img.shields.io/badge/demo-paper--notebook.vercel.app-black?style=flat-square&logo=vercel)](https://paper-notebook.vercel.app)
[![MIT License](https://img.shields.io/badge/license-MIT-c9a227?style=flat-square)](LICENSE)
[![Zero dependencies](https://img.shields.io/badge/dependencies-0-2ea44f?style=flat-square)](index.html)
[![Single HTML file](https://img.shields.io/badge/one%20file-index.html-1f3a93?style=flat-square)](index.html)
[![No tracking](https://img.shields.io/badge/tracking-none-7b4321?style=flat-square)](#-private-by-design)
[![GitHub stars](https://img.shields.io/github/stars/vasylhlodan/paper-notebook?style=flat-square&color=f3c35a)](https://github.com/vasylhlodan/paper-notebook/stargazers)

<img src="docs/demo.gif" alt="Opening the notebook, turning a page by dragging its edge, and closing it again" width="100%">

<sub>Open the cover · drag a page edge to turn it · close the book · <a href="docs/demo.mp4">watch in HD</a></sub>

</div>

---

Most note apps feel like a text box. **Paper Notebook** feels like the notebook on your desk: the cover swings open, pages curl when you turn them, ink sits on the ruled lines, and the date is stamped at the top of every page you write on. There's no account, no server and no build step. It's a single `index.html` you can open, host anywhere, or read in one sitting.

## ☀️ Made for morning pages

Morning pages, from Julia Cameron's [*The Artist's Way*](https://en.wikipedia.org/wiki/The_Artist%27s_Way), are three pages of longhand, stream-of-consciousness writing done first thing every morning. Paper Notebook is a calm home for that ritual:

- **A fresh, dated page every morning.** Press <kbd>D</kbd> (Today) and the notebook opens to a clean page stamped with today's date, or back to the one you started earlier.
- **It feels like longhand.** Write in a handwriting font on real ruled A4 paper, and watch the pages fill and turn as you go.
- **Just keep writing.** Text flows onto the next page by itself, so you never stop to scroll or make room.
- **A timer for the ritual.** Press <kbd>W</kbd> and pick 30 minutes (marked "morning pages") or any length. The countdown sits quietly with the date, a soft bell rings at the end, and you see how many words you wrote.
- **No distractions.** Full screen (<kbd>F</kbd>), an auto-hiding toolbar, and the desk lamp (<kbd>L</kbd>) for an early, dark morning.
- **Truly private.** Pages never leave your device: no account, no cloud, nothing to log in to. Morning pages aren't meant to be read by anyone, and these can't be.
- **A dedicated notebook.** Keep a separate "Morning Pages" notebook on your shelf, with its own cover, next to your journal and to-do lists.

## Contents

- [Made for morning pages](#️-made-for-morning-pages)
- [Features](#-features)
- [Keyboard shortcuts](#-keyboard-shortcuts)
- [Getting started](#-getting-started)
- [Mac app](#-mac-app)
- [Deploy your own](#-deploy-your-own)
- [Private by design](#-private-by-design)
- [How it works](#-how-it-works)
- [Українською](#-українською)
- [Roadmap & contributing](#-roadmap--contributing)

## ✨ Features

### A notebook you can hold
A closed 3D notebook greets you, with its spine, page block and elastic band visible. Click the cover and it swings open; press <kbd>C</kbd> to close it again. The notebook remembers where you left off.

<img src="docs/screenshots/cover.png" alt="Closed black leather notebook with gold-foil title, gilded page edges and an elastic band" width="100%">

### Real two-page spreads in A4
Pages use the true A4 proportion (1 : √2) and fill the screen. The spine casts a shadow, the paper has grain, the page block on each side gets thinner as you move through the book, and each page has its own date stamp.

<img src="docs/screenshots/spread.png" alt="Open notebook spread with a weekly checklist, highlighted line, reading list, circled item and hand-drawn doodles" width="100%">

### Turn pages like paper
Grab a page edge or corner and drag: the page follows your hand in 3D, with light and shadow. Let go past a third of the way and it turns; otherwise it falls back. You can also click, use the arrow keys, swipe on a touchscreen, or swipe sideways with two fingers on a trackpad. Jumping far, from search or a tab, riffles through the pages.

<img src="docs/screenshots/page-turn.png" alt="A page caught mid-turn, curling over the spine" width="100%">

### Write anywhere, draw anything
- **Write anywhere.** Click any line, even halfway down an empty page, and start typing right there.
- **Text flows to the next page.** When a page fills up, the text continues overleaf and the notebook turns the page for you. Nothing you type during the turn is lost.
- **Pen, highlighter and eraser.** The ink line thins as you write faster, like a fountain pen, and responds to stylus pressure. Undo with <kbd>⌘Z</kbd>.
- **Checklists.** Type `[] ` to get a checkbox; ticking it crosses the line out. `->` becomes →.
- **Dictation.** Speak and your words are written onto the page (Chrome and Edge).
- **Writing timer.** Press <kbd>W</kbd> and choose "write for 15 minutes" (5–60 minutes, pomodoro, or any length). Pause it with one click; it keeps counting through a reload, shows in the browser tab, rings a soft bell and reports the words you wrote.
- **Search everything** with <kbd>⌘K</kbd>, and jump straight to the page.
- **Index tabs and a ribbon bookmark** stick out of the page edge, like in a real notebook.

### Tags across all your notebooks
Write a tag anywhere on a page, just like jotting it in the margin: `#ideas`, `#travel/lviv`, `#reading/kobzar`, or in Ukrainian, `#ідеї/застосунок`.

- **Tags are plain ink.** There are no forms or tag fields, and tags are saved as normal text, so they export to Markdown and work in Obsidian or Bear.
- **They're highlighted on the page** in a warm ink colour, without changing what's saved.
- **Nested tags:** searching `#ideas` also finds `#ideas/app` and `#ideas/pricing`.
- **Search every notebook at once:** type `#` in search (<kbd>⌘K</kbd>) to browse all tags with page counts. Pick one to see every tagged page from every notebook, newest first, then jump straight there.
- <kbd>⌘</kbd>/<kbd>Ctrl</kbd>-click a tag on the page to see everything else with that tag.
- **The shelf shows your top tags** above your notebooks.
- **No false matches:** `#12`, `C#` and colour codes like `#fff000` are left alone.

### Design your cover
Twelve hand-tuned covers: Noir leather, Cognac, Midnight, Forest, Bordeaux, **Kyiv** (blue cloth with sunflower-yellow details), Kraft, Sand linen, Sage, Blush, Arctic and Graphite. Or design your own:

- **Material:** pebbled leather, woven cloth, kraft card or soft-touch.
- **Lettering:** metallic gold, silver, rose gold or copper foil (it shimmers on hover), black or white ink, or blind emboss.
- **Extras:** your title and a subtitle in any font, a foil frame, an elastic band in any colour, and gilded page edges.
- **Page count:** from 24 to 1000 pages. The book visibly gets thicker (192 pages ≈ 14 mm).

<img src="docs/screenshots/cover-designer.png" alt="Style panel with cover presets, material, colour and foil options next to the closed notebook" width="100%">

### Fonts, paper & colours
- **16 fonts:** handwriting, calligraphy, book serifs, rounded sans, an Old Slavic display face and typewriter fonts. Every one supports Cyrillic and Ukrainian (ї є і ґ).
- **Upload your own font** (`.ttf`, `.otf`, `.woff`, `.woff2`). It's sized automatically and sits on the ruled lines.
- **Paper:** lined, squared, dotted or plain, in 12 paper colours (ivory, kraft, mint, midnight…) or any colour you pick.
- **Ruling:** narrow, regular or wide line spacing; a margin line on the outer edge of each page (like a real notebook) or on the left, right, both or inner side; colours for the lines and the margin.
- **Per-page styling:** give a single spread its own paper.

<img src="docs/screenshots/fonts.png" alt="Font picker showing 16 Cyrillic-capable fonts beside an open notebook" width="100%">

### A shelf of notebooks
Keep as many notebooks as you like: a journal, a sketchbook, recipes, work. Each has its own pages, cover, paper, tabs and bookmark. Rename one by double-clicking its title; delete with undo.

<img src="docs/screenshots/library.png" alt="Library shelf with six notebooks in different covers and a New notebook card" width="100%">

### Desk lamp, scroll view & phones
- <kbd>L</kbd> dims the room; a warm pool of light follows your cursor, or your caret while you type.
- <kbd>V</kbd> switches to **scroll view**, with pages stacked vertically like a PDF and still fully editable.
- On phones and portrait screens you get one full A4 page at a time, with swipe to turn.

<table>
<tr>
<td width="50%"><img src="docs/screenshots/lamp.png" alt="Desk lamp mode lighting part of the page"></td>
<td width="50%"><img src="docs/screenshots/scroll-view.png" alt="Scroll view with pages stacked vertically"></td>
</tr>
</table>

<p align="center"><img src="docs/screenshots/mobile.png" alt="Single A4 page on a phone" width="300"></p>

### And the small things
- The date header shows the day, date, ISO week and clock, plus a hairline showing how far through the year you are. It's available in English or Ukrainian.
- Synthesized paper sounds when you turn pages (toggle in the ⋯ menu).
- Full-screen mode (<kbd>F</kbd>), an auto-hiding toolbar, and print a spread.
- Export as Markdown, download or restore a JSON backup, and tear out pages with undo.
- Installable as an app via the browser's "Install" or "Add to Home Screen".

## ⌨️ Keyboard shortcuts

| Key | Action | | Key | Action |
|---|---|---|---|---|
| <kbd>→</kbd> <kbd>←</kbd> | Turn page | | <kbd>⌘K</kbd> / <kbd>/</kbd> | Search all pages |
| <kbd>T</kbd> | Write (type) | | <kbd>D</kbd> | Today's page |
| <kbd>P</kbd> | Pen | | <kbd>B</kbd> | Bookmark this spread |
| <kbd>H</kbd> | Highlighter | | <kbd>S</kbd> | Style panel (fonts, paper, cover) |
| <kbd>E</kbd> | Eraser | | <kbd>N</kbd> | All notebooks |
| <kbd>⌘Z</kbd> | Undo ink | | <kbd>V</kbd> | Book ⇄ scroll view |
| <kbd>C</kbd> | Close / open the notebook | | <kbd>L</kbd> | Desk lamp |
| <kbd>F</kbd> | Full screen | | <kbd>Esc</kbd> | Stop editing / close panels |
| <kbd>W</kbd> | Writing timer | | <kbd>⌘</kbd>-click a `#tag` | Pages with that tag |

## 🍎 Mac app

There's also a **native macOS app**: the same notebook in a proper Mac window.

<img src="docs/screenshots/mac-app.png" alt="Paper Notebook running as a native macOS app" width="100%">

- **A full menu bar** with Mac shortcuts: ⌘N new notebook, ⌘F find, ⌘P print, ⌘[ ⌘] turn pages, ⌘T today, ⌘, settings. Dictation and Emoji come for free.
- **Notebooks saved as real files** in `~/Library/Application Support`, so Time Machine backs them up.
- **Native dialogs** to save, open and print.
- **A writing timer** that shows a countdown badge on the Dock icon and sends a notification when time's up.
- **Trackpad haptics** when a page turns.
- **Works fully offline,** with every font bundled.
- **Universal** (Apple Silicon and Intel), macOS 13 or later, about 3 MB.

**[⬇ Download Paper Notebook for Mac](https://github.com/vasylhlodan/paper-notebook/releases/latest/download/PaperNotebook-macOS.zip)**: unzip it and drag the app to **Applications**.

> **First launch:** the app is free and open source but not notarized by Apple, so macOS asks once. **Right-click the app → Open → Open.** On recent macOS, go to *System Settings → Privacy & Security* and click **Open Anyway**. Alternatively, run `xattr -dr com.apple.quarantine "/Applications/Paper Notebook.app"`.

To build it yourself, run `cd macos && ./build.sh --install`. See [macos/README.md](macos/README.md) for all shortcuts and details.

## 🚀 Getting started

**Use it online:** open **[paper-notebook.vercel.app](https://paper-notebook.vercel.app)**. That's it.

**Run it locally.** There's nothing to install or build:

```bash
git clone https://github.com/vasylhlodan/paper-notebook.git
cd paper-notebook
open index.html            # macOS  ·  or just double-click the file
```

Or serve it if you prefer `http://` over `file://`:

```bash
npx serve .                # or: python3 -m http.server
```

> **Note:** Notes are stored in the browser you use. Opening the file in a different browser, or via a different address (`file://` vs `localhost`), gives you a separate, empty notebook. Your notes are still safe in the other one.

## ☁️ Deploy your own

It's a static site, so any static host works.

[![Deploy with Vercel](https://vercel.com/button)](https://vercel.com/new/clone?repository-url=https%3A%2F%2Fgithub.com%2Fvasylhlodan%2Fpaper-notebook&project-name=paper-notebook&repository-name=paper-notebook)

- **Vercel:** click the button above, or run `npx vercel --prod` in the folder.
- **GitHub Pages:** fork the repo, go to *Settings → Pages*, and deploy from the `main` branch root.
- **Netlify or Cloudflare Pages:** drag and drop the folder. There's no build command and the output directory is `/`.

## 🔒 Private by design

- **No account, no server, no analytics, no cookies.** Your writing never leaves your device.
- Pages and settings are kept in your browser's `localStorage`; uploaded fonts in `IndexedDB`.
- The only network requests are for the Google Fonts stylesheet and font files. Self-host them if you want zero third-party requests.
- Back up anytime from <kbd>⋯</kbd> → *Download backup* (JSON) or *Export as Markdown*.
- Browser storage is about 5 MB in total. Text is tiny; lots of drawings use more.

## 🛠 How it works

Paper Notebook is deliberately **one file of vanilla HTML, CSS and JavaScript**: no framework, no bundler, no dependencies. That makes it easy to read, fork and hack on.

- **Page turning:** CSS 3D transforms (`rotateY` with `preserve-3d` and `backface-visibility`), with dynamic shading. Drag progress maps to the page angle; a fast riffle stacks several leaves with z-ordering.
- **Text on the lines:** each font's ascent and descent are measured with the Canvas API, so the baseline lands exactly on the printed rule. This works for any uploaded font too.
- **Text flow:** when a page overflows, the split point is found with `Range` rects and binary search, and the remainder is moved overleaf. Keystrokes typed during the automatic page turn are buffered and replayed.
- **Ink:** strokes are stored as resolution-independent vectors on a `<canvas>` and smoothed with quadratic curves. Line width comes from stylus pressure, or from speed for a mouse.
- **Covers:** generated entirely in CSS: SVG lighting filters for leather grain, `background-clip: text` for metallic foil, and container query units so one cover scales from thumbnail to full screen.
- **Sound:** paper rustles are synthesized with the Web Audio API (filtered noise), so there are no audio files.
- **Scroll view:** virtualized, so only the pages near the screen are built and a 400-page notebook scrolls smoothly.

## 🇺🇦 Українською

**Paper Notebook** — реалістичний паперовий записник у браузері: тривимірне гортання сторінок, папір формату A4 (лінія, клітинка, крапка), рукописні шрифти з підтримкою української (ї, є, і, ґ), ручка й маркер, обкладинки зі шкіри із золотим тисненням та кілька записників на полиці. Дату можна показувати українською. Чудово підходить для «ранкових сторінок» (morning pages) — щоранку нова сторінка з датою, без відволікань і повністю приватно. Безкоштовно, з відкритим кодом, без реєстрації — усі записи зберігаються лише на вашому пристрої.

👉 **[Спробувати онлайн](https://paper-notebook.vercel.app)**

## 🗺 Roadmap & contributing

Ideas that would make great contributions:

- [ ] Planner templates: weekly and monthly calendar pages, habit trackers, Cornell notes
- [ ] Export a notebook to PDF
- [ ] Optional sync (e.g. a user-owned file or WebDAV), still local-first
- [ ] Interface translations (the UI is English; dates and covers already speak Ukrainian)
- [ ] Images and stickers on pages
- [ ] Offline service worker with bundled fonts

Bug reports, ideas and pull requests are very welcome: open an [issue](https://github.com/vasylhlodan/paper-notebook/issues). Since it's a single file, getting started is just editing `index.html` and refreshing.

If you enjoy Paper Notebook, **please give it a ⭐ on GitHub.** It helps other people find it.

## 📄 License

[MIT](LICENSE) © Vasyl Hlodan
