# KeySense landing page

React + Vite + Tailwind + Framer Motion. Four routes: home, about, privacy, contact.

```bash
npm install
npm run dev      # http://localhost:5173
npm run build    # → dist/
```

---

## Before it goes live

Two placeholders need real values.

**1. The repository slug** — in [`src/lib/download.ts`](src/lib/download.ts):

```ts
export const REPO = 'YOUR_USERNAME/keysense';
```

Every link on the site (source, releases, issues, discussions, licence) and the
download URL derive from this one constant.

**2. The contact email** — in [`src/pages/Contact.tsx`](src/pages/Contact.tsx):

```ts
const EMAIL = 'hello@keysense.app';
```

Then bump `VERSION` and `SHA256` in `download.ts` for each release. The build
script already prints the checksum.

---

## How the download works

The button links straight at a GitHub Releases asset:

```
https://github.com/OWNER/REPO/releases/download/v1.0.0/KeySense-1.0.0-setup.exe
```

GitHub serves release assets with `Content-Disposition: attachment`, so the
browser starts downloading immediately — no interstitial, no navigation away
from the page.

**Google Drive cannot do this.** For anything above a few megabytes Drive
returns an HTML virus-scan warning page instead of the file, so the browser
navigates to a page rather than downloading. The confirmation-token workaround
is unstable and breaks without notice. Dropbox has the same class of problem
unless you rewrite `?dl=0` to `?dl=1`, and neither gives you download counts.

GitHub Releases is free, uncapped for public repos, versioned, and counts
downloads for you. For an open-source desktop app there is no reason to use
anything else.

To publish a release:

```bash
gh release create v1.0.0 build/installer/KeySense-1.0.0-setup.exe \
  --title "KeySense 1.0.0" --notes-file CHANGELOG.md
```

The filename must match `ASSET` in `download.ts`.

---

## Deploying

Static output. Any host works — the one requirement is a **SPA rewrite**, so
that `/privacy` served directly returns `index.html` instead of a 404.

**Cloudflare Pages** — build `npm run build`, output `dist`. Add `public/_redirects`:

```
/*  /index.html  200
```

**Netlify** — same, via `public/_redirects` or `netlify.toml`.

**Vercel** — add `vercel.json`:

```json
{ "rewrites": [{ "source": "/(.*)", "destination": "/index.html" }] }
```

**GitHub Pages** — needs `HashRouter` instead of `BrowserRouter` in
`src/main.tsx`, since Pages cannot rewrite. Everything else works unchanged.

---

## Design notes

Worth knowing before editing, because several choices are deliberate rather
than arbitrary.

**The hero is the real product, built in the DOM.** Not a screenshot. Research
on developer-tool landing pages is consistent on this: abstract illustration is
what teams use when they have no product to show. Building the heatmap as live
DOM keeps it sharp at any resolution, responsive, animatable, and a few
kilobytes rather than a megabyte PNG. The layout data in
[`src/lib/keyboard.ts`](src/lib/keyboard.ts) mirrors the app's own.

**The colours come from the app.** `tailwind.config.js` carries the desktop
app's tokens verbatim, including the seven-stop heatmap ramp and its fixed
bucket thresholds, so the site and the product read as one thing.

**Motion is restrained on purpose.** Custom `ease-out` curves — the built-in
CSS easings are too weak to feel intentional. Reveals fire once and never
re-trigger on scroll back. Key caps stagger by position so the heatmap reads as
a sweep rather than a glitch. Everything respects `prefers-reduced-motion`, and
buttons scale to `0.97` on press so they feel like they heard you.

**Ambient washes are CSS, not images.** Sharper, responsive, theme-aware, and a
few bytes. `tool/gen_images.py` in the repo root generates artwork via the
Gemini image API for the OG card — it needs quota on the key to run.

**The privacy page is not a legal template.** KeySense collects nothing
remotely, so boilerplate about processors and transfers would be dishonest
padding. It states what the software does, including what it cannot protect.

**Contact has no form** — a form needs a backend, and the whole pitch is that
this project runs no servers.

---

## Still to do

- [ ] Set `REPO` and `EMAIL`
- [ ] Publish the GitHub release so the download URL resolves
- [ ] Generate `public/img/og-card.png` (1200×630) for social previews
- [ ] Add the SPA rewrite rule for your host
