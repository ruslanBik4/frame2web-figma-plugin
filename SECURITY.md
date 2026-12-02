# Security policy

This policy covers the Frame2web Figma plugin (this repository) and the
service it talks to, **gomc.dev** (the site generator, its API and the sites
it publishes).

## Reporting a vulnerability

Please report privately — do not open a public issue:

- **GitHub:** [Report a vulnerability](https://github.com/ruslanBik4/frame2web-figma-plugin/security/advisories/new)
  (Security → Advisories → Report a vulnerability).

Include what is affected (the plugin, the gomc.dev API, a generated site),
the steps to reproduce, and the impact you see.

## What happens next

| Step                         | Within                     |
|------------------------------|----------------------------|
| We confirm we got the report | 3 working days             |
| First assessment and severity| 10 working days            |
| Fix of a critical/high issue | 30 days, sooner if we can  |
| Fix of a medium/low issue    | next regular release       |

We keep you informed while we work on it, credit you in the advisory if you
wish, and publish the advisory once the fix is released.

## Scope

In scope: the plugin code (`code.js`, `ui.html`, `manifest.json`), the
gomc.dev endpoints the plugin calls (`/project/figma/json`, `/figma/credits`,
`/project/figma/improve`, the build log stream) and the handling of the data
they receive (the exported design, its images, API keys).

Out of scope: denial of service by volume, reports from automated scanners
without a working proof, and issues of Figma itself (report those to
[Figma](https://www.figma.com/security/)).

## What the plugin sends

See [README.md → What leaves Figma](README.md#what-leaves-figma) and the
privacy policy: <https://gomc.dev/frame2web-privacy.html>.
