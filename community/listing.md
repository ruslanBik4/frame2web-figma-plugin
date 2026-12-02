# Figma Community listing — Frame2web

Paste these into **Publish → Publish to Community** (Figma desktop app).

## Images

| Field          | File                                                   |
|----------------|--------------------------------------------------------|
| Icon           | `icon-128.png` (128×128; `icon-1024.png` is the source) |
| Cover art      | `cover-1920x1080.png`                                   |
| Carousel, in order | `01-one-click.png`, `02-pages-ready.png`, `03-working-site.png`, `04-open-source.png` (1920×1080) |

The sample site on the images ("Lumen Studio") is invented for them.

## Name

Frame2web — design to website

## Tagline

Turn your Figma design into a live HTML/CSS website in one click — fonts, images and vectors included.

(Shorter, if the field is tight: **Your Figma design, live as a website — in one click.**)

## Description

**Frame2web turns the design you have open into a real website.** Every top-level frame becomes an HTML/CSS page with your texts, fonts, images and vectors — built on gomc.dev and online in about a minute, at a link you can share.

**How it works**
1. Open your design and run **Plugins → Frame2web**.
2. Paste your gomc.dev API key, choose the language of the design and a theme.
3. Click **Create all HTML** and follow the build live. The finished pages open in your browser.

**What you get**
- Real HTML and CSS pages, not screenshots: one page per frame
- Your fonts found for you, images kept, vectors as SVG
- Translations of the pages into other languages
- Themes for the pages
- **Improve the site** (optional): real links between pages, buttons, forms with checks, tabs, accordions and dialogs, plus a layout that re-flows for phones and tablets

**Private and open source**
- No Figma access token and no file link: the plugin reads the open design itself
- Nothing is sent until you click Create all HTML
- It talks to one server only, gomc.dev (the only domain in the plugin's network access)
- The code is public, MIT licensed: https://github.com/ruslanBik4/frame2web-figma-plugin

**Good to know**
- You need a gomc.dev account and API key (free to make): https://gomc.dev/figma/account
- Each generation costs credits of that account (1 credit; Improve the site costs more). A run that makes no pages gives its credits back.
- A run sends up to 16 MB, images included.
- The generated pages are public: anyone with their link can open them.

Privacy policy: https://gomc.dev/frame2web-privacy.html

## Other fields

| Field           | Value                                                    |
|-----------------|----------------------------------------------------------|
| Tags            | html, css, website, export, code, landing page, publish  |
| Support contact | <support email or https://gomc.dev/figma/account>        |
| Network access  | https://gomc.dev (in manifest.json, with the reason)     |

## Before submitting — checklist

- [ ] Figma **plugin ID**: Plugins → Development → **New plugin…** (or the Publish
      dialog) gives a numeric ID; put it in `manifest.json` → `"id"` instead of
      `gomc-site-from-figma`, run `./install.sh`, re-import the manifest.
- [ ] gomc.dev runs the endpoint `POST /project/figma/json` (gozaurus, projects/figma_export.go).
- [ ] Two-factor authentication on the publishing Figma account.
- [ ] `https://gomc.dev/frame2web-privacy.html` opens.
- [ ] Support contact filled in.
