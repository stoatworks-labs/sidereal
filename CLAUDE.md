# sidereal

The sky as the space telescopes photograph it, for Resolume Arena/Avenue, as two FFGL
plugins from one core: gas lit by its stars, seen through Hubble's and Webb's real filters
and colour keys. C++/GLSL, CMake MODULE → universal `.bundle` (macOS) + Windows `.dll`. MIT.

| | id | display name | bundle | type |
| --- | --- | --- | --- | --- |
| the sky on black | `SD01` | `SW Sidereal` | `Sidereal.bundle`, `com.stoatworks.ffgl.sidereal` | source |
| the sky over the clip, or the clip as gas | `SD02` | `SW Sidereal Over` | `Sidereal Over.bundle`, `com.stoatworks.ffgl.sidereal.over` | effect |

Read `AGENTS.md` before touching the light pass (the march, the zones, the faces), the
gain rule (`physics::BuildPalette` and each target's `Mix`), the continuum normalisations in
`rebuildPalette`, or a target's traced outline.

## Commands (CMake)
- Configure: `cmake -B build -DCMAKE_BUILD_TYPE=Release`
- Fast dev build: add `-DCMAKE_OSX_ARCHITECTURES=arm64`
- Build: `cmake --build build -j8`
- Install to Resolume: `cmake --install build` (both bundles into Arena's Extra Effects)
- Render offline: `./build/sdtest --out /tmp/frame.png` (the Pillars, 3 s in). The summary
  line gives the picture's mean, median, 99th percentile and clipped share: set exposures by
  number, not by eye.
- Another target or telescope: `--set "Target=Cosmic Cliffs" --set "Telescope=Webb MIRI"`
- The Over: `./build/sdtest --over --out /tmp/over.png` (the look card as the clip),
  or `--clip clip.rgba` (raw RGBA at `--size`, top row first); `--set "Clip As=Gas"`
- List parameters: `./build/sdtest --list` (`--over` for the effect's)
- Press something later: `--at 30 "Supernova=1"`, `--at 20 "Fire Meteor=1"`
- A stage on its own: `--hooks N` with shaders::Hook bits (1 raw emission O/H/S/PAH, 2 the
  field, 4 light 0, 8 no stars, 16 linear, 2048 the sprite buffer alone)
- Film: `./build/sdtest --film 600 --size 1280x720 --script cues | ffmpeg -f rawvideo -pix_fmt rgba -s 1280x720 -r 60 -i - out.mp4`
  (`--repeat N` draws every frame N times at one host time, as Resolume does for its preview,
  output and thumbnails; any mode takes it)
- A clip through it: `ffmpeg -i in.mov -vf fps=60 -f rawvideo -pix_fmt rgba - | ./build/sdtest --over --pipe --size WxH | ffmpeg …`

## Verify
- Everything: `tools/verify.sh` (under eight minutes on an M4 Max; set `TMPDIR` to a scratch directory in
  a sandboxed session or `glslc.sh` hangs on its heredoc; `OXBOW=` points at an oxbow binary
  if `~/Projects/resolume/oxbow/build/oxbow` isn't built). From v0.1.1 it also runs the
  "Repeat draws" step (120 frames of Gen Starfield with everything moving, drawn once and
  three times at one host time, byte-identical, 6,912,000 bytes each, both plugins) and the
  "Arena presets" step.
- **No GL** (`--offline` runs these and their negatives): `--hardness`, `--extinction`,
  `--cosmology`, `--supernova`, `--meteorcurve`, `--palette`, `--names`.
- **The gas and its light**: `--photons` (the photon budget along a ray), `--strata` (the
  zones' order).
- **The telescope**: `--psf` (the core against wavelength, 1920x1080 and 3840x2160),
  `--spikes` (count, angles, 1 / r^2), `--reddening` (CCM through each filter, in the picture).
- **The sky**: `--parallax`, `--lens` (surface brightness and the Einstein ring), `--echo`,
  `--meteor`.
- **The rest**: `--state` (also: the host's texture on unit 3 comes back), `--resize`,
  `--alpha`, `--targets` (every target visible at its defaults, none blown out).
- **The host's habits** (v0.1.1; GL, in verify.sh's list): `--glstate` (a dirtied host state
  through InitGL, two frames and DeInitGL: every item handed back, the picture a clean
  context's, both plugins), `--diag` (twenty constructions under 2 ms touching no disk, then
  InitGL makes the log folder through `the operator's/logs`; must be the process's first
  InitGL, so run it on its own), `--hostclock` (Resolume's ms clock from 88,113,550, three
  draws an instant, paced on the wall, events pressed before the vote settles survive the
  switch), `--events` (SN Speed is a rate; a step back holds and a leap clamps the events),
  `--seedsweep` (Seed stepping on Gen Nebula costs under 1 ms of CPU a frame more than still).
- The checks can fail: `./build/sdtest --negative` (13 wrong models), `tools/mutate.sh`
  (18 mutants). `SDTEST_DUMP=dir` makes `--spikes` write its frames.
- No dead controls: `python3 tools/sweep.py` (both plugins; `--bare` drops the contexts).
- Render cost: `./build/sdtest --bench`.
- `SDTEST_RENDERER=software` runs any of it on Apple's software renderer (verify runs
  photons, strata, reddening, parallax and alpha there).
- The Arena presets are current: verify.sh's "Arena presets" step runs the kit's
  `arena_presets.py build . --check` (kit path overridable with `ARENA_PRESETS_KIT`; skipped
  loudly without the backend checkout).
- Proving a new check fails on old code: swap the old sources in and delete the `.o` files in
  `sidereal_core`, `SiderealEffect`, `SiderealSource` and `sdtest` first. make compares
  timestamps to the second, and a mixed build gives false results.

## Arena presets
- Eleven, all Arena-only (there is no Preset control). SW Sidereal
  (`presets/arena/Sources/SW Sidereal/`): Pillars Webb, Cosmic Cliffs Rough, Starfield
  Flight, Perseid Shower, Horsehead Supernova Ready, Still Whirlpool. SW Sidereal Over
  (`presets/arena/Video Effects/SW Sidereal Over/`): Behind the Cosmic Cliffs, Pillar
  Silhouettes, Translucent Silhouettes, Logo Lit from the Front, Logo Lit from Above. One
  ledger, `SD01` (`arena_presets_embed(sidereal_core … SD01)`), for both.
- **`presets/arena.json` is hand-written.** Edit it, then
  `python3 ~/Projects/infrastructure/stoatworks-backend/resolume-presets/arena_presets.py build <worktree>`
  for `presets/arena/**.xml`, compiled in by `cmake/ArenaPresets.cmake`. Commit both: the
  build only embeds the XML. Choices are by option NAME, looked up in
  `presets/arena-schema.json`.
- `keep`: source Zoom, Pan X, Pan Y, Spin; Over Zoom, Pan Y, Spin, Mix, Opacity (Pan X is
  set by the logo presets, so the Over's others reset it). Fire Meteor and Supernova are
  events, never stored. Anything not named goes to its default.
- `presets/arena-schema.json` is `arena_presets.py harvest <worktree>` against a running
  Arena; redo it when a control changes. `check` and `shots` need Arena restarted on the new
  build.
- `source/ArenaPresets.{h,cpp}` and `cmake/ArenaPresets.cmake` are vendored by the kit's
  `sync.sh`; edit the master. The constructor calls `installBundled`, which writes only
  inside Arena/Avenue, once per process, and never deletes: keep preset names stable once
  shipped. A natively built plugin class (the crosscheck) links
  `demo/tools/crosscheck/arena_presets_stub.cpp` instead.

## Notes
- **Five passes a frame**: field (MRT, half raster plus 15% margin each side, A mipmapped),
  light (four targets), sprites (additive RGBA16F at the host raster), composite. No state
  survives a frame in GPU buffers: a resize is a fresh start.
- **A target is data** (`source/Scene.cpp`): elements (blob, column, polygon, shell,
  filaments, sheet) on channels (dense, haze, foreground, shock, oxygen, synchrotron, jets),
  sources, bright stars, galaxies, a deep field, a Milky Way band, and the `Mix` its filters
  are stretched to. Polygons are traced in the release's (u, v), v down.
- **The telescope is tables** (`physics::BuildPalette`): a line component through tau_V, a
  continuum (star, scattered, dust) through temperature and tau_V, galaxies through
  temperature and redshift, all as display RGB. Rebuilt when the instrument or the target's
  `Mix` changes (`sameMix`), never on a Seed or Target step that keeps both; the Hubble Narrow
  reference is cached per mix. **A new palette input must join that key** (here and in the
  demo's port), or changing it won't rebuild the tables.
- **The events run on `eventTime`** (`now` + `eventOffset`, the offset taking up the clamp's
  discards: the wall-to-host switch, steps back, leaps past 0.1 s; 0 on a steady clock).
  Anything timed from an event's start uses `eventTime`, never `now`. The supernova's day
  advances by dt × SN Speed.
- **`HostGLState` (`GLState.h`)** wraps InitGL, ProcessOpenGL and DeInitGL: viewport, clear
  colour, colour mask, blend/depth/scissor/cull and blend state, program, VAO, array buffer,
  draw/read framebuffers, the unpack buffer, the pixel store, the active unit and units 0-15,
  saved on entry and restored on every return; blend, depth, scissor and cull off and no
  unpack buffer for the passes. **A host's bound pixel-unpack buffer made every v0.1.0 frame
  fail.** `--glstate` dirties all of it.
- **Never call `diag::init` from the constructor**: InitGL calls it, and the folder is made by
  mkdir(2), never a shell. The constructor's one disk access is the preset installer, inside
  Arena/Avenue only, whose logger calls `diag::init` itself.
- All host parameters are 0..1 and mapped in `Controls.cpp`; options hold the element index;
  Fire Meteor and Supernova act on the rising edge.
- GLSL reserved words (`patch sample input output filter common active half layout flat
  packed`, `noise1`–`noise4`) must not be identifiers; `verify.sh` greps for them. Every
  shader piece stays under 15 000 bytes (MSVC C2026).
- Override `SetTextParameter` to return `FF_SUCCESS` for the About block, or no host can
  instantiate the plugin.
- `sidereal_core` is an OBJECT library: each plugin registers itself from a file-scope
  constructor nothing references.
- The macOS build must be universal. Check with `lipo`, never the build log.
- **Generated, do not edit here:** `source/StoatworksAbout*.h` (stoatworks-backend's
  `sync-about.py`, from the website's projects.json), `ATTRIBUTIONS.md` and the README's
  `attributions` block (`sync-attributions.py`), `.github/FUNDING.yml` and
  `.github/ISSUE_TEMPLATE/` (the backend's syncs), and the README's `downloads` block
  (`release/gen-downloads.py`).
- Public at <https://github.com/stoatworks-labs/sidereal>, released as v0.1.0 on
  25 October 2026, with a page and a user guide on stoatworks-labs.com; v0.1.1 next (the
  Arena presets and the host fixes).

## Browser demo
- `demo/` is the page at https://sidereal-demo.stoatworks-labs.com (Cloudflare Worker
  `sidereal-demo`, a ROUTE on a proxied AAAA 100:: record -- the zone's custom domains are full;
  deleting the record takes the page dark with a green deploy). `deploy.yml` redeploys it on a
  push to main; by hand: `cf-run npx wrangler deploy`.
- `demo/shaders.js` is GENERATED: after changing `source/Shaders.cpp` run
  `python3 demo/tools/check_shaders.py --write`; verify.sh fails on drift, on a new piece the
  check does not list, and on a change to how pieces are joined.
- `demo/plugin.js`'s PORT block (Physics, Controls, Scene, Events) and FRAME block
  (ProcessOpenGL's CPU half: it RETURNS each pass's uploads and uniforms) are held to the C++ by
  `demo/tools/crosscheck/crosscheck.sh` (verify.sh runs it; needs node, the submodule and a GL
  context, ~2 min): change the C++ and the port with it. A new uniform is a new entry in the
  FRAME block, or the check fails on the plugin's value; a new table is a new `uploads.push`.
  The FRAME block carries the events' clock and the (instrument, mix) palette key; after any
  edit to `demo/plugin.js`, run the crosscheck.
- No libm replay: compare.py holds floats to 64 ulps and doubles to 1e-10 relative, and reports
  how many are identical (AGENTS.md has the numbers).
- `demo/vendor/` is the shared kit: never edit it, re-vendor from stoatworks-backend's
  `resolume-demo/kit`.

## Not done yet
- **In Resolume on macOS, only driven through REST**: v0.1.1 loaded in Arena 7.29, all eleven
  presets listed and recalled exactly (`arena_presets.py check`) and drawn as stills
  (`shots`), never checked moving. The Windows build is gated in Arena on win-lab
  (plugin-bench's `arena/expect/sidereal.json`; v0.1.0 passed). v0.1.1 on Windows:
  Arena 7.27.1 on win-lab (Mesa llvmpipe) loaded both plugins with every control as declared and listed and recalled all 11 presets exactly; the gate passed 15 checks and failed none (2 skipped).
- No OpenFX port, no Preset control (the eleven presets are Arena-only), no audio drive.

## Diagnostics

`source/Diag.{h,cpp}`: log file only, no crash handler (this runs inside Resolume). The folder
and file are made on the first line logged (InitGL's, or the preset installer's inside
Resolume), never by a shell.

    ~/Library/Logs/sidereal/sidereal.YYYY-MM-DD.log
    %LOCALAPPDATA%\sidereal\logs\sidereal.YYYY-MM-DD.log

`SIDEREAL_LOG_DIR` overrides the folder.
