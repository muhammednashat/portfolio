# Mohammed Nashat — Flutter Developer Portfolio

A creative, animated portfolio built entirely with **Flutter Web**.

## What's inside

- **`flutter run` intro**: the site boots like a terminal session (tap or press any key to skip).
- **Living constellation background**: particles drift, link up, and scatter away from the cursor.
- **3D floating phone**: tilts toward the pointer and cycles through the Gazzer Customer / Vendor / Delivery apps, while the tech stack orbits around it in 3D.
- **Hot Reload button** (hero, navbar, footer): glitch flash plus a fake `flutter` toast, and the whole site swaps to a new colour scheme.
- **Typewriter tagline**, flowing gradient name, magnetic "Say hello" button, and a cursor spotlight.
- **Count-up stats** (10K+ downloads, 4.6 rating, 35%, 30%) and animated impact bars.
- **3D tilt project cards** with a spotlight that follows the mouse.
- **Skills written as a Dart widget** in an editor window, typed line by line.
- Scroll-triggered reveals everywhere; fully responsive for mobile.

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Edit your content

Everything personal (links, stats, projects, skills) lives in **`lib/core/data.dart`**.
The CV served by the "Download CV" button is **`web/cv.pdf`**. Replace it to update it.

## Deploy free on GitHub Pages

1. Create a new GitHub repo (for example `portfolio`) and push this folder to the `main` branch.
2. In the repo, open **Settings → Pages** and set **Source** to **GitHub Actions**.
3. The included workflow (`.github/workflows/deploy.yml`) builds and deploys on every push.
4. Your site will be live at `https://muhammednashat.github.io/portfolio/`.

> Tip: if you name the repo `muhammednashat.github.io`, change `--base-href` in the
> workflow to `"/"` and the site will be at `https://muhammednashat.github.io/`.

## Structure

```
lib/
  main.dart              app entry
  page.dart              page shell: intro, navbar, hot reload, cursor glow
  core/                  data, theme, palettes, link helper
  widgets/               particle field, reveal-on-scroll, buttons, cards
  sections/              hero, phone mockup, stats, projects, experience, skills, contact
web/                     index.html, manifest, cv.pdf
```
