# Frame2web — design to website (Figma plugin)

Turns the open Figma design into a website: HTML/CSS pages with your fonts,
images, vectors and texts, built on [gomc.dev](https://gomc.dev).

This repository is the whole plugin, so you can check exactly what it reads
and what it sends. It is plain JavaScript with nothing to compile:

| File            | What it does                                                                                     |
|-----------------|--------------------------------------------------------------------------------------------------|
| `manifest.json` | the plugin for Figma; network access only to `https://gomc.dev`                                  |
| `code.js`       | runs in Figma: reads the open file (`exportFile`), keeps the settings, opens links in the browser |
| `ui.html`       | the form: sends the export to gomc.dev and shows the build log                                   |
| `install.sh`    | checks the files and packs the zip                                                               |

## What leaves Figma

Nothing is sent until you click **Create all HTML**. Then `ui.html` sends one
request, `POST https://gomc.dev/project/figma/json` (multipart):

| Field       | What it is                                                                                     |
|-------------|------------------------------------------------------------------------------------------------|
| `document`  | the design: every top-level frame of every page as the JSON of the Figma REST API, gzipped    |
| `images`    | the image fills the design uses, one file per `imageRef`                                       |
| `name`      | the name of the file: the folder of the site (`gomc.dev/<name>/`)                              |
| `api_key`   | your gomc.dev API key: the run is paid by its credits                                          |
| `lang`, `languages`, `id_themes` | the language of the design, the translations, the theme of the pages    |

The plugin does **not** ask for a Figma personal access token or the link of
the file, and gomc.dev makes no request to Figma: `code.js` exports the file
itself with `exportAsync({format: 'JSON_REST_V1'})` and adds the geometry the
REST API gives with `?geometry=paths` (`fillGeometry`, `strokeGeometry`,
`relativeTransform`, `size`).

The answer is `206 {"message", "url"}`; `url` is the server-sent-events stream
of the build (`/httpgo/store/sse?id=N`), shown line by line until its `closed`
event. The other requests are `POST /figma/credits` (the balance of the key)
and `POST /project/figma/improve` (the paid improvement of a generated site).

**The generated site is public**: anyone with the link `gomc.dev/<name>/` can
open it. Privacy policy: <https://gomc.dev/frame2web-privacy.html>.

## Credits

Every generation costs credits of the gomc.dev account of the API key (1 by
default; "Improve the site" costs more). A run that makes no pages gives them
back. Keys and credits: <https://gomc.dev/figma/account>.

## Install from source

1. `./install.sh` (needs `zip`; `node` and `python3` for the checks).
2. Figma desktop app → **Plugins → Development → Import plugin from manifest…**
3. Choose `build/frame2web-figma-plugin/manifest.json`.
4. Run **Plugins → Development → Frame2web — design to website**.

```
./install.sh                                  # checks, build/frame2web-figma-plugin/, dist/frame2web-figma-plugin-<version>.zip
./install.sh --server http://localhost:8080   # a copy for a local gomc server (development)
./install.sh --open                           # then shows the manifest to import in Figma
SALES_DIR=../gozaurus/www/download ./install.sh   # also the zip of the sales page of gomc.dev
```

The settings (API key, languages, theme) are kept in `figma.clientStorage` on
your computer only.

## Limits

- The whole request is up to 16 MB (images included). For a bigger design,
  move the pages you do not need into another file.
- Known gap of `JSON_REST_V1`: a node that is both flipped and rotated loses
  the flip.

## Publishing

`community/` has the Figma Community listing: `listing.md`, `icon-128.png`,
`cover-1920x1080.png`.

## License

[MIT](LICENSE)
