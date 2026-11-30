# Figma Community listing — Frame2web — design to website

Paste these into the **Publish → Publish to Community** form (Figma desktop app).

| Field           | Value                                                    |
|-----------------|----------------------------------------------------------|
| Icon            | `icon-128.png` (128×128)                                 |
| Cover art       | `cover-1920x1080.png` (1920×1080)                        |
| Name            | Frame2web — design to website                            |
| Tagline         | Turn your Figma design into a live HTML/CSS website      |
| Tags            | html, css, website, export, code, publish, landing page  |
| Support contact | <support email or https://gomc.dev/figma/account>        |
| Privacy policy  | https://gomc.dev/frame2web-privacy.html                  |
| Network access  | https://gomc.dev (already in manifest.json, with reason) |
| Source code     | https://github.com/ruslanBik4/frame2web-figma-plugin      |

Also add 2–3 screenshots / a short video of the plugin form, the build log and the
generated site — the review asks for previews of what the plugin really does.

## Description

Frame2web turns the open Figma design into a website: real HTML and CSS pages,
with your fonts, images, vectors and texts, built on gomc.dev in a minute.

**How it works**
1. Run the plugin in the design you want to publish.
2. Paste your gomc.dev API key, choose the language and a theme. No file link
   and no Figma access token: the plugin reads the open file itself.
3. Click **Generate** — the build log appears in the plugin, with links to the
   finished pages that open in your browser.
4. **Improve the site** turns the drawn pages into a working site (menus,
   links, forms).

**What you need — please read before installing**
- **A gomc.dev account and API key** (free to make: https://gomc.dev/figma/account).
- **Credits**: every generation costs credits of that account (1 credit per
  generation, more for "Improve"); credits are bought on gomc.dev by card.
  A run that makes no pages gives its credits back.
- Up to 16 MB per run, images included.

**Data sent to gomc.dev**, only when you click Generate: the design of the open
file (its frames as JSON and the images it uses), the file name, the API key,
the language and theme settings. The plugin is open source — see exactly what
it sends: https://github.com/ruslanBik4/frame2web-figma-plugin The generated pages are published at
`https://gomc.dev/<file-name>/` and can be opened by anyone with that link.
Privacy policy: https://gomc.dev/frame2web-privacy.html

## Before submitting — checklist

- [ ] Figma **plugin ID**: Plugins → Development → **New plugin…** (or the Publish
      dialog) gives a numeric ID; put it in `manifest.json` → `"id"` instead of
      `gomc-site-from-figma`, run `./install.sh`, re-import the manifest.
- [ ] gomc.dev runs the endpoint `POST /project/figma/json` (gozaurus, projects/figma_export.go).
- [ ] Two-factor authentication on the publishing Figma account.
- [ ] `https://gomc.dev/frame2web-privacy.html` opens (file: `www/frame2web-privacy.html`).
- [ ] Support contact filled in.
- [ ] Screenshots / video added.
- [ ] Optional: Figma's plugin security disclosure form (Publish dialog → Security).
