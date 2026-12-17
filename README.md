# Waves: Firefox ESR for Sailfish OS

Waves is the Sailfish OS browser with a current Gecko engine (Firefox ESR
153.9.0). It comes as one RPM that installs next to the stock Sailfish Browser
and keeps its engine, components and profile to itself:

| What | Where |
|---|---|
| App | `/usr/bin/waves`, launcher entry "Waves" |
| Engine, frontend libraries, QML modules | `/usr/lib64/waves` |
| Browser QML and data | `/usr/share/waves` |
| D-Bus | `fyi.pip.waves`, `fyi.pip.waves.ui` |
| Profile | `~/.local/share/fyi.pip/waves` |
| Sandbox | Sailjail profile `waves`, booster `booster-silica-qt5@waves` |

It is based on Jolla's ESR 153 work on the Sailfish browser stack.

## Sources

| Component | Repository | Branch |
|---|---|---|
| Engine (EmbedLite + Firefox patch series) | [pipobscure/gecko-dev](https://github.com/pipobscure/gecko-dev) | `sf/esr153` |
| JS components (incl. WebAuthn prompts) | [pipobscure/embedlite-components](https://github.com/pipobscure/embedlite-components) | `sf/esr153` |
| Browser UI | [pipobscure/sailfish-browser](https://github.com/pipobscure/sailfish-browser) | `sf/esr153` |
| Qt embedding | [sailfishos/qtmozembed](https://github.com/sailfishos/qtmozembed) | `7ddaca3` |
| WebView QML | [pipobscure/sailfish-components-webview](https://github.com/pipobscure/sailfish-components-webview) | `sf/esr153` |
| Firefox | [mozilla-firefox/firefox](https://github.com/mozilla-firefox/firefox) | `FIREFOX_153_9_0esr_RELEASE` + `gecko-dev/rpm/*.patch` |

qtmozembed and the WebView are based on their state just before Jolla's
media controller work (JB#65442), which needs engine changes that are not
published yet.

This repository holds the build: the host cross-build of the engine, the
staging that gives the frontends Waves' identity (`tools/rename-waves.sh`),
and the spec that packages everything as one RPM.

## Building

The engine is cross-compiled on a Linux host (rust with the
`aarch64-unknown-linux-gnu` target, clang/lld, cbindgen >= 0.29.4) against a
sysroot exported from a Sailfish SDK aarch64 target; the Sailfish SDK's own
toolchain is too old for Gecko 153. The frontends and the RPM are built with
`sfdk` in that target. `stage.sh` renders the launcher icon with
`rsvg-convert` (librsvg).

Expected layout: this repository's scripts run from a worktree at
`.claude/worktrees/<name>` (they find the checkout three directories up),
with the component checkouts next to it under `.claude/worktrees/`:
`gecko-dev/` with the Firefox tree, the patch series applied, at
`gecko-dev/gecko-dev`, and `qtmozembed/`, `embedlite-components/`,
`sailfish-components-webview/`, `sailfish-browser/`. The sysroot is
`sysroot-aarch64/`.

```sh
./build-gecko.sh            # configure and build the engine (obj-aarch64/)
./stage.sh                  # install the engine, export and rename the frontends
cd stage && sfdk -c target=<sdk target> -c no-fix-version build
```

The RPM lands in `stage/RPMS/`.
