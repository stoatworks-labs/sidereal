# Sidereal

> **AI-assisted project.** This codebase was created with [Claude](https://claude.com/claude-code)
> (Anthropic), directed and reviewed by a human author. In Resolume on macOS it has **only been
> driven through Arena's REST API**: v0.1.1 loads in Arena 7.29, and both plugins' eleven presets
> are listed, recalled exactly and drawn there as stills, never watched moving. On macOS it is also
> loaded by [oxbow](https://github.com/stoatworks-labs/oxbow), a real FFGL host that is not
> Resolume. On Windows the fleet's gate loaded both plugins of v0.1.0 in Resolume Arena 7.27.1 on a
> software renderer, checked their controls and rendered through them; v0.1.1 on Windows:
> Arena 7.27.1 on win-lab (Mesa llvmpipe) loaded both plugins with every control as declared and listed and recalled all 11 presets exactly; the gate passed 15 checks and failed none (2 skipped). No one has played a show with it. What's measured is measured by an offline harness that
> drives the real plugin class in a headless GL context on a synthetic clock, on this Mac's
> GPU at two rasters, and reads the light back out of the plugin's own buffers and pixels.
> Along a ray from a star, the gas's recombination light adds up to **0.996** and **1.001**
> of the ionising photons the star sent that way (1 is every photon accounted for). The
> ionisation zones stand in the physics' order, [O III] nearest the star, then H, then
> [S II], then the aromatics, each more than a field texel apart. A star's diffraction core
> through F658N is **1.312** times its core through F502N, against the pivots' **1.314**;
> Hubble's spikes come out four at 45°, Webb's six and two, each falling as **r^−2.00**. A
> star behind a dust column dims in red, green and blue exactly as Cardelli, Clayton &
> Mathis's law through each filter predicts, to three figures. A lens's Einstein ring lands
> within a pixel of its radius; a light echo's ring at **0.3424** frame heights against the
> paraboloid's **0.3428**. **13** deliberately wrong models and **18** one-character mutants
> of the shipped code are all caught. What the pictures look like next to the real releases
> is a judgement, not a measurement: see [Status](#status).

The sky as the space telescopes photograph it, for [Resolume](https://resolume.com) Arena and
Avenue, as two FFGL plugins: **SW Sidereal**, a source that is a piece of sky on black, and
**SW Sidereal Over**, an effect that puts the sky over your clip, or turns your clip into the
gas and lets the stars light it.

![Four frames in a grid. Top left, three dark pillars of gas rising into a teal-green glow,
their tips rimmed in gold: the Pillars of Creation as Hubble's narrow bands show them. Top
right, the same pillars through Webb's infrared filters: a blue haze, translucent pillars
with stars showing through them, and a bright star with Webb's eight-pointed spikes. Bottom
left, a face-on spiral galaxy with blue arms, a yellow core and pink knots, a yellowish
companion at the end of one arm. Bottom right, a bright elliptical galaxy among hundreds of
tiny galaxies, some stretched into arcs round it](docs/hero.png)

<sub>Four frames of the source, rendered by `sdtest`, the offline harness, not captured from
Resolume, on 25 October 2026: the Pillars through As Released (Hubble's WFC3 narrow bands)
and through Webb NIRCam, the Whirlpool, and Webb's First Deep Field (`--set "Target=..."`,
one second in).</sub>

<!-- downloads:start -->

## Download

**[v0.1.1](https://github.com/stoatworks-labs/sidereal/releases/tag/v0.1.1)** — prebuilt for macOS and Windows. Pick your platform:

<details>
<summary><b>macOS</b> — Universal (Apple Silicon + Intel)</summary>

| Build | Download | Size |
| --- | --- | --- |
| Universal (Apple Silicon + Intel) · .dmg disk image | [`sidereal-0.1.1-macos-universal.dmg`](https://github.com/stoatworks-labs/sidereal/releases/download/v0.1.1/sidereal-0.1.1-macos-universal.dmg) | 810 KB |
| Universal (Apple Silicon + Intel) · .zip archive | [`sidereal-macos-universal.zip`](https://github.com/stoatworks-labs/sidereal/releases/latest/download/sidereal-macos-universal.zip) | 716 KB |

</details>

<details>
<summary><b>Windows</b> — x64</summary>

| Build | Download | Size |
| --- | --- | --- |
| x64 · .exe installer | [`sidereal-0.1.1-windows-x86_64-setup.exe`](https://github.com/stoatworks-labs/sidereal/releases/download/v0.1.1/sidereal-0.1.1-windows-x86_64-setup.exe) | 338 KB |
| x64 · .zip archive | [`sidereal-windows-x86_64.zip`](https://github.com/stoatworks-labs/sidereal/releases/latest/download/sidereal-windows-x86_64.zip) | 404 KB |

</details>

All builds, checksums and release notes: [github.com/stoatworks-labs/sidereal/releases](https://github.com/stoatworks-labs/sidereal/releases).

macOS builds are signed and notarised and open normally. The Windows builds are unsigned, so SmartScreen warns once.

<!-- downloads:end -->

There's a [user guide](https://stoatworks-labs.com/software/sidereal/guide/) (also as [PDF](https://stoatworks-labs.com/guides/sidereal.pdf)): every target and telescope, every control, and recipes for shows.
You can also try both plugins in a [browser demo](https://sidereal-demo.stoatworks-labs.com/) without installing anything; it's a demo, not the plugin, and it says what it leaves out.

## Video

[![Sidereal: the sky as Hubble and Webb photograph it, for Resolume](docs/video-thumb.png)](https://www.youtube.com/watch?v=jBJAr09OeGM)

## The one idea

**Build the scene the way the pictures are made: gas lit by the stars inside it, seen
through the telescope's real filters, each filter's grey image given the hue NASA gave it.**

The famous space pictures aren't photographs in the holiday sense. Each is a stack of grey
images, one per filter, every filter passing a narrow slice of light: one spectral line of
oxygen, of hydrogen, of sulphur, or a band of the infrared. The people who make them stretch
each grey image to its own range, give it a colour (blue for the shortest wavelength, red
for the longest), add them up, and stretch the result. The Pillars of Creation are gold and
teal because [S II] went in red, H-alpha green and [O III] blue.

So Sidereal is the gas, the stars and the telescope:

- **the gas** is columns, clouds, curtains, shells and filaments, each with a column
  density along the line of sight and a thickness. Dense clouds hold dust; the thin ionised
  interior fills the gaps; remnants glow from their own shocks;
- **the stars that light it** sit wherever the target says, usually off the frame. Their
  light is marched across the picture through the gas, and every ionising photon absorbed
  is a recombination: the gas glows with exactly the light it caught. Oxygen's harder
  photons are used up first, so [O III] sits nearest the star; [S II] lives in the partly
  ionised skin just past the front; the aromatic molecules and the warm dust further in;
- **the telescope** is a real filter set with its real colour key: Hubble's WFC3 narrow
  bands, Hubble's broad bands, Webb's NIRCam and MIRI, a backyard camera. Dust dims and
  reddens through each filter as the extinction law says, glows in the mid-infrared at the
  temperature the starlight holds it at, and the stars get each telescope's diffraction
  spikes.

## What falls out

None of this is drawn as a look. It's the light doing what it does, and the filters
deciding what you see of it.

- **Rims on the side facing the star.** A pillar is lit on its tip and its star-facing flank,
  and casts a shadow down the gas behind it. Light Angle swings the star round and the rims
  follow.
- **The colours of the zones.** Through Hubble's narrow bands the gas nearest the star goes
  teal ([O III] and H-alpha), the fronts gold (H-alpha and [S II]), the far gas olive. A
  hotter star (Star Heat) makes more [O III] and the teal spreads.
- **Infrared sees through the dust.** The same pillars through Webb NIRCam turn
  translucent: dust dims 2 µm light about a tenth as much as visible light, so the young
  stars still inside the pillars appear, and the photodissociation skins glow in the
  aromatic band at 3.3 µm. Through MIRI the dust glows on its own.
- **Narrow-band stars go magenta.** A narrow filter passes a sliver of a star's continuum,
  so a narrow-band picture's stars come out in whatever hue the filters' balance leaves them,
  which in Hubble's palette is pink, as in the real thing. Broad-band sets are balanced so a
  Sun-like star is white.
- **Planetary nebulae ring.** A shell seen face on is brightest at its limb, [O III] fills the
  cavity and H-alpha and [N II] the outer edge: the Ring Nebula's teal and orange through
  Hubble's narrow bands.
- **Galaxies have their parts.** A Sérsic bulge, an exponential disk with logarithmic spiral
  arms, dust lanes on the arms' inner edges, pink H II regions strung along them; inclined,
  the disk brightens as 1/cos i and the near side's dust crosses the bulge (the Sombrero).
- **Deep fields lens.** A cluster bends the light of the galaxies behind it, which come out
  as arcs round the Einstein radius with their surface brightness unchanged; distant
  galaxies stop getting smaller past redshift 1.6, as the angular diameter distance turns
  over, and fade as (1 + z)^−4.
- **Meteors brighten slowly and go out fast.** Each one follows the classical ablation curve
  against the air's density, peaking 78% of the way through its flight and gone when the
  body is used up. A shower's trails all point back to one radiant; fast ones burn green with
  magnesium and leave an oxygen train.
- **Supernovae are type Ia.** A star rises over two weeks to outshine everything near it,
  fades on the decay of nickel and then cobalt, cools from blue to orange, leaves a remnant
  that grows as t then t^(2/5), and sends a light echo racing out through any dust in front.

## The targets

**Drawn from pictures.** Each one is the target's structure placed as its release shows it,
with the release's own filter set and colour key reachable through Telescope = As Released.

| Target | As released | |
| --- | --- | --- |
| **Pillars** | Hubble WFC3 narrow bands (2014) | M16's three pillars traced from Hubble's 2014 framing; NGC 6611 off the top. Webb NIRCam and MIRI are a Telescope away. |
| **Cosmic Cliffs** | Webb NIRCam, the release's own key | NGC 3324's ridge traced from Webb's 2022 picture, steam rising off it. |
| **Horsehead** | Hubble broad bands + H-alpha | Barnard 33 traced from ESO's 2002 picture, back-lit against IC 434 by σ Orionis. |
| **Orion** | Hubble broad bands + H-alpha | The Trapezium's blister on OMC-1, the Bar, the Dark Bay, M43. |
| **Crab** | Hubble broad bands + H-alpha | A cage of shock-lit filaments round a pulsar wind's synchrotron glow. |
| **Ring** | Webb NIRCam, the 2023 key | M57's shell round its white dwarf. |
| **Southern Ring** | Webb NIRCam, the 2022 key | NGC 3132, its shell and its two central stars. |
| **Helix** | Hubble [O III] and H-alpha | NGC 7293, with cometary knots on the shell's inner face. |
| **Veil** | Hubble [O III] and H-alpha | The Cygnus Loop's shock front: oxygen and hydrogen filaments a little apart. |
| **Pleiades** | A backyard camera | Hot B stars in a dust cloud they only light: too few ionising photons to make it glow. |
| **Andromeda** | A backyard camera | M31 at 77°, with M32 and M110. |
| **Whirlpool** | Hubble broad bands + H-alpha | M51, its two arms and NGC 5195. |
| **Sombrero** | Hubble broad bands + H-alpha | M104 edge-on, its bulge behind its dust ring. |
| **Ultra Deep** | Hubble ACS, B V i z | Thousands of galaxies at every redshift. |
| **First Deep** | Webb NIRCam, SMACS 0723's key | A cluster at z = 0.39 bending the galaxies behind it into arcs. |

**Generative.** Built from the Seed, a different one each time: Gen Nebula (clouds and
pillars round a cluster), Gen Dark (dust silhouettes against the Milky Way), Gen Planetary,
Gen Remnant, Gen Spiral, Gen Cluster (a lensing cluster) and Gen Starfield (the Milky Way's
band and rifts; turn Fly up to go through it).

![Twenty-two small frames in a grid of four: each target in turn, from the Pillars to a
generative starfield](docs/targets.png)

## Controls

| Group | |
| --- | --- |
| **Scene** | Target (the fifteen pictures and seven generative skies), Telescope (As Released, Hubble Narrow, Hubble Colour, Hubble Infrared, Webb NIRCam, Webb MIRI, Webb Deep, Backyard), Seed. |
| **Gas** | Gas Density (0.25–4× the target's own), Turbulence (0–3×), Flow (how fast the turbulence evolves), Haze (the ionised interior, 0–3×), Dust (0.1–10× its dimming per unit of gas). |
| **Light** | Starlight (0.1–10× the stars' ionising output), Star Heat (0.6–1.6× their temperature), Light Angle (swing the stars round, ±180°). |
| **Stars** | Stars (0–3× the field's density), Spikes (0–3× the telescope's), Seeing (blur, up to 8 px). |
| **Camera** | Zoom (0.25–4×), Pan X, Pan Y, Spin, Drift (a slow wander), Depth (parallax between near and far), Fly (forward through the stars). |
| **Events** | Meteors (0, then 0.5–120 a minute), Meteor Kind (Sporadic, Shower), Fire Meteor, Supernova, SN Speed (2–200 days of the light curve a second), Light Echo. |
| **Output** | Exposure (±4 stops), Stretch (Lupton's asinh, 0 is linear), Saturation (0–2), Clip As and Mix (Over only). |

**Most controls are relative to the target**: at 0.5 a target looks as it was drawn, and the
control bends it either way. Gas Density 0.5 is the Pillars' own gas, not an absolute number
that would suit one target and drown the next.

**The Over's Clip As**: Behind puts your clip behind the nebula, dimmed and reddened by its
dust; Gas makes your clip's brightness the gas, so the stars light your logo as they lit the
Pillars.

## Presets in Resolume's preset menu

From v0.1.1, Resolume's own preset menu (the dropdown at the top of the panel) has eleven
presets: six for **SW Sidereal**, under Sources, and five for **SW Sidereal Over**, under Video
Effects. Sidereal has no Preset control, so all eleven are Arena-only. Each sets Target and
Telescope and the controls named here; the rest go back to their defaults, apart from the ones
it leaves alone (below).

SW Sidereal:

- **Pillars Webb**: the Pillars through Webb NIRCam. Translucent pillars in a blue haze, the
  young stars inside them showing.
- **Cosmic Cliffs Rough**: the Cosmic Cliffs as released, with Turbulence 1 and Haze 0.75: a
  ragged crest with blue sky above it, nearer Webb's billowing ridge.
- **Starfield Flight**: Gen Starfield at Seed 0, Fly 0.5, Stars 1, Drift 0: forward through
  the Milky Way.
- **Perseid Shower**: Gen Starfield at Seed 0, Meteors 0.75 (about thirty a minute), Meteor
  Kind Shower: green trails, all from one radiant off the top left. The meteors are random, so
  a still may show none.
- **Horsehead Supernova Ready**: the Horsehead with SN Speed 0.8 and Light Echo 0.75, set for
  a supernova on the drop. You press Supernova (a preset can't): the star peaks a fifth of a
  second later and the echo sweeps down through the horse.
- **Still Whirlpool**: the Whirlpool with Flow 0, so its arms stay as drawn, the companion at
  the end of one.

SW Sidereal Over:

- **Behind the Cosmic Cliffs**: Clip As Behind, the Cosmic Cliffs through Webb NIRCam: your
  clip behind the ridge, dimmed by its dust.
- **Pillar Silhouettes**: Clip As Behind, the Pillars as released, Exposure 0: the nebula's
  light all but goes and the pillars stand dark over your clip.
- **Translucent Silhouettes**: the same through Webb NIRCam: the pillars go translucent and
  your clip shows through them.
- **Logo Lit from the Front**: Clip As Gas, the Pillars as released, Pan X 1 (which moves the
  target's own gas aside), Drift 0, Light Angle 0.25: your clip's bright parts become gas, lit
  face on by the star.
- **Logo Lit from Above**: the same with Light Angle 0.5: lit from above, its shadows falling
  down the frame.

The two logo presets suit bright shapes on black; a busy full-frame picture becomes a wall of
gas with little contrast. `presets/arena.json` has the exact names and values; the
[user guide](docs/USER-GUIDE.md) says what each control does.

There's nothing to install: the first time Arena or Avenue loads either plugin, it writes all
eleven into `Documents/Resolume Arena/Presets/Sources/SW Sidereal/` and
`Documents/Resolume Arena/Presets/Video Effects/SW Sidereal Over/` (Avenue's own folders in
Avenue) before Resolume reads them. Loaded anywhere but Resolume, it writes nothing. No preset
touches Zoom, Pan Y or Spin (your framing), or Pan X on the source; on the Over they leave Mix
and Arena's Opacity alone too, but not Pan X, which the logo presets set to 1 and the other
three put back in the middle. Fire Meteor and Supernova are events, never stored. Changing
Target or Seed clears a meteor or supernova in progress, so a preset that changes either clears
it too. Sidereal only replaces a preset it wrote and you haven't changed: edit one and yours
stays, delete one and it stays gone. Delete a plugin's folder to get its presets back, or set
`STOATWORKS_ARENA_PRESETS=off` to stop it writing anything.

## Status

**v0.1.1, and still early days.** v0.1.0, the first release, came out on 25 October 2026.
v0.1.1 adds the presets above, and:

- It no longer leaves Resolume's drawing state changed (the textures bound on all sixteen
  units, its shader program, vertex buffers, framebuffers, pixel settings), when it loads and
  unloads as well as when it draws; before, it could upset other layers and effects. And a
  host that leaves a pixel-upload buffer bound no longer makes it draw nothing.
- With Resolume's millisecond clock, a supernova pressed in the first moments after the clip
  started vanished at once, and a meteor fired then never appeared. Both now carry on across
  the switch to Resolume's clock.
- If the clock jumps or steps back (scrubbing, a restart, a stall), meteors and a supernova no
  longer jump ahead, rewind or vanish: they run on the same clamped clock as the camera.
- SN Speed is a rate: moving it during a supernova only changes how fast it goes from then on.
  Before, 20 to 200 days a second at day 40 jumped it to day 403.
- Automating Seed costs about 0.2 ms of CPU a frame instead of about 7 ms: the telescope's
  tables are rebuilt only when the telescope or the kind of light the target is stretched to
  changes, not at every step of Seed or Target.
- The log is written even if your home folder's name contains an apostrophe, and no shell
  command runs inside Resolume. The log folder waits for the plugin's graphics set-up; inside
  Resolume the first instance also writes the presets.

**macOS, v0.1.1 in Resolume Arena 7.29**: Resolume has only driven it through its REST API.
Both plugins load, and every one of the eleven presets is listed under SW Sidereal or SW
Sidereal Over and recalls exactly the values `presets/arena.json` asks for, read back through
the API. Each was drawn there as a still (the Over's on a test picture); none was watched
moving, so the events, and the fixes above, are proven by the harness, not in Resolume.

### Measured offline, on macOS

`tools/verify.sh` passes on this machine (Apple M4 Max, macOS 26.4.1) against a fresh universal
Release build (29 November 2026, for v0.1.1). It runs every picture check at **two rasters**, 1280×720 and 320×180
(except where a check says otherwise), and five of them again on **Apple's software
renderer** at 320×180. What it establishes:

| check | result |
| --- | --- |
| `--photons` | a slab of gas lit along its axis: the recombination light summed along the ray, Σ E d² dx, over what the star sent, **0.996** at 1280×720, **1.001** at 320×180, **1.007** on the software renderer (bound 5%, the half-float buffers and a bilinear front) |
| `--strata` | mean depth into the gas of each zone's light: [O III] **0.017** < H **0.047** < [S II] **0.107** < aromatics **0.127** frame heights, each more than a field texel (0.003) apart; a hotter star makes relatively more [O III] |
| `--psf` | the core's width through Hubble's F658N over F502N, from each channel's peak over its total: **1.312** at 1920×1080, **1.310** at 3840×2160, against the pivots' **1.314** (bound 5%) |
| `--spikes` | Hubble: spikes at **45°, 135°, 225°, 315°**; Webb: **0°, 30°, 90°, 150°, 180°, 210°, 270°, 330°**; Hubble's along its length, halo subtracted, **r^−2.00** (bound 0.3) |
| `--reddening` | a 6000 K star behind τ_V = 1.6 of dust, its transmission in the picture R **0.360**, G **0.197**, B **0.130**, against **0.360, 0.197, 0.130** from the CCM law through each filter in double; both rasters |
| `--parallax` | stars and gas at depths 0.5 and 2 as the camera pans 0.2: moved **−0.4000** and **−0.1000** frame heights, the law exactly; the gas within a field texel |
| `--lens` | a lensed deep field's brightest pixels no brighter than the unlensed field's (**0.674** against **0.692**, 99.9th percentile); the Einstein ring at **0.1493** frame heights for θ_E 0.15 (one pixel) |
| `--echo` | a light echo off a dust sheet 0.05 in front, day 100: the ring at **0.3424** and **0.3417** frame heights, the paraboloid of constant delay at **0.3428** |
| `--meteor` | one meteor's light frame by frame: brightest at **0.833 s** and **0.800 s** of a 1.000 s flight, theory **0.781 s** plus its 0.12 s wake; gone to **4%** of peak 0.3 s after the end |
| `--hardness` | the O++ share of a blackbody's ionising photons, by its series, against Simpson's rule on x²/(eˣ − 1): equal to **1e-7** from x₀ 0.5 to 20 |
| `--extinction` | A_λ/A_V against Cardelli, Clayton & Mathis's Table 3 from U to K: within **2%** (the table's rounding); continuous past 3.33 µm; A_8/A_K **0.42** (Indebetouw: about 0.4); the 9.7 µm silicate bump |
| `--cosmology` | D_A against 10-point Gauss–Legendre to **1e-6**; **1651.91 Mpc** at z = 1 (Wright: 1651.9); galaxies stop shrinking at z = **1.61** |
| `--supernova` | peak on day **15.3**; Arnett's rule, light at peak against the decay heating then, to **0.04%**; the tail at **1.29 mag per 100 days** (observed type Ia tails 1.2–1.6, cobalt alone 0.98); the remnant as t¹ then t^0.4 |
| `--meteorcurve` | the classical curve peaks at x = 1.00000 at height 1, is gone at x = 3; 24 shower meteors all on their radiant lines to **8e-8**; **960** presses of Fire Meteor, sporadic and shower, each a fireball (peak 40 or more) lasting **0.92 s** or longer with its trail on a 4:3 picture |
| `--palette` | each narrow band passes its own line; every filter of every telescope stretched to its own light to **2e-16**; unbalanced keys make an equal signal grey, balanced ones a 5800 K star; the tables are the exact sums to a float's rounding |
| `--targets` | every target at its defaults, 640×360: the dimmest's 99th percentile **0.34** (floor 0.18; the Pleiades was 0.09 before its fix), none with over **0.83%** of its pixels clipped (limit 2%) |
| `--names`, `--state`, `--resize`, `--alpha` | names under 16 characters and unique, the GLSL's sizes, rows and hook bits the C++'s; the host's blend and viewport back as found, no texture of the plugin's left on units 0–15 and the host's own on unit 3 put back (v0.1.0 cleared it); a resized instance **0** different from a fresh one; the Over at Mix 0 returns the clip, its alpha mix(clip, 1, Mix) |
| `--glstate` | from v0.1.1: a host state as far from the default as one can make (blending on with a MAX equation, culling, a scissor, depth on, its own program, vertex array and array buffer, a texture on each of units 0–15 with unit 5 active, a pixel-unpack buffer bound, odd pixel-store values, a clear colour) comes back unchanged from InitGL, two frames and DeInitGL, in both plugins, and the frame drawn in it is the default state's, float for float. v0.1.0 drew nothing there: **230,400** of 230,400 floats differed |
| `--diag` | from v0.1.1: twenty constructions of both plugins, the slowest under 2 ms, make nothing on disk outside Resolume; InitGL then makes the log folder and writes to it through a path with an apostrophe in it (v0.1.0's shell command made no folder and wrote no log) |
| `--hostclock` | from v0.1.1: Resolume's clock as it arrives, milliseconds from 88,113,550, each instant drawn three times and paced on the wall, with Supernova and Fire Meteor pressed before the plugin has settled on the unit: after the switch the supernova still shines, day **12.34** at the end (v0.1.0's went out, at day 1,762,272), and the meteor is still in the sky (v0.1.0's was gone); both plugins |
| `--events` | from v0.1.1: SN Speed moved from 20 to 200 days a second at day 40 puts the next frame at day **43.33** (v0.1.0: 403.3); a 0.5 s step back of the host's clock holds the day, a 3 s leap moves it **0.20** days, one clamped frame's worth (v0.1.0: rewound, and 6.03 ahead); a meteor survives the host stepping back to before it was fired |
| `--seedsweep` | from v0.1.1: Seed stepping a thousandth a frame on Gen Nebula costs **0.23 ms** of CPU a frame, against 0.20 ms with it still (limit: still + 1 ms; v0.1.0: 7.01 ms) |
| `--pipe` | both plugins: 2.5 frames in, exactly 2 out; a closed stdout (`\| head -c 1`) exits 1, not 141 |
| repeat draws | from v0.1.1: 120 frames of Gen Starfield with everything moving (Drift, Flow, Fly, a shower, a pressed meteor, a supernova), each drawn once and then three times at one host time, as Resolume draws for its preview, output and thumbnails: the same **6,912,000** bytes, both plugins |
| `--negative` | **13** deliberately wrong models, **13** caught |
| mutation | **18** one-character mutants of the shipped GLSL and C++, **18** caught |
| `tools/sweep.py` | all **30** controls of the source and **32** of the Over that have pixels measurably change the picture |
| shaders | all 6 compile through `glslc`, not merely through Apple's driver |
| the bundles | both universal (`x86_64 arm64`), export `plugMain`, ad-hoc sign; `oxbow` reports `SW Sidereal` / `SD01` / `source` and `SW Sidereal Over` / `SD02` / `effect` and renders through both |
| Arena presets | from v0.1.1: the preset XML compiled into both plugins is what `presets/arena.json` says (the preset kit's `build . --check`) |

Render cost, GPU time by `GL_TIME_ELAPSED`, median of 60 frames after a warm-up, from
verify.sh's own run on an M4 Max: the Pillars **0.96 ms** at 720p, **1.98 ms** at 1080p,
**7.6 ms** at 4K; the Cosmic Cliffs 1.07, 2.16 and 8.2 ms; the Whirlpool 1.36, 2.90 and
11.4 ms; the lensed First Deep 1.19, 2.47 and 9.4 ms; the Over on the Pillars 0.98, 2.08 and
8.1 ms. Most of it is per pixel, so it scales with the raster; a smaller GPU will feel 4K.
macOS figures only.

### In Resolume, on Windows

v0.1.1 on Windows: Arena 7.27.1 on win-lab (Mesa llvmpipe) loaded both plugins with every control as declared and listed and recalled all 11 presets exactly; the gate passed 15 checks and failed none (2 skipped).

For v0.1.0, the fleet's Arena gate (`plugin-bench`, on win-lab: Resolume Arena 7.27.1 under Mesa's llvmpipe
software renderer) took CI's build of the release code: both DLLs load, both plugins register
(`SD01` a source, `SD02` an effect) and appear in Arena's lists, all 35 and 38 controls match their
names, order, types, ranges and defaults (the Over's include Arena's own Opacity), the names at
FFGL's 16-character limit come through whole, each renders a frame with content, and Arena logged
no shader errors and survived the run: **15 passed, 0 failed, 2 skipped**. Against stills, 24 of
the source's 25 testable controls and 27 of the Over's 28 moved the picture; Meteors, random and a
pixel or two wide, was inconclusive, and Meteor Kind, SN Speed and Light Echo act only on meteors
or a supernova, which a still never has. A first run, on the build before the guide's fixes, passed
everything but a row missing from the expectation. Software rendering says nothing about a GPU or
about speed, and nobody has played a show with it.

### Found before the first release, and fixed

Writing the user guide meant rendering every claim in it, and that turned up what the checks
hadn't looked at. Each fix has a comment in the code saying what it was, and AGENTS.md has the
list: Fire Meteor did nothing on about one press in ten (now a fireball placed on the picture,
checked over 960 presses); the Pleiades was black at its defaults (now checked, with every
other target, by `--targets`); deep-field galaxies had square edges where they outgrew the
search for them; the planetaries were filled discs rather than rings, and bipolar ones had two
dark bites out of them; Orion's Bar threw a hard black wedge to the corner; a ridge ran across
the Pillars' feet; the Sombrero had a one-row step along its middle; and Hubble Infrared sat
two stops below every other telescope.

### Not established

**In Resolume on macOS it has only been driven through Arena's REST API** (above): both
plugins load, and their presets list, recall and draw as stills. Otherwise it has run in
`oxbow`, the fleet's own FFGL test host. I haven't seen it moving in Arena's own window, how
the events feel on a show, or how it runs on anything slower than this Mac.

**The pictures are like the releases, not copies of them.** The Pillars, Cosmic Cliffs and
Horsehead are traced from their releases and land recognisably; the rest are built from what
their releases show. The colour of each telescope comes from its real filters and colour key,
but the strengths of the lines, the dust's glow and the stars against each other are this
model's, tuned by eye against the releases. Some land well (the Pillars through Hubble, the
Horsehead, the galaxies, the Ring through Hubble's narrow bands); some don't yet: the Pillars
through Webb come out grey where the release is amber, the Cosmic Cliffs' ridge is a harder
line than Webb's, and the planetaries through Webb's own keys come out blue and lilac where the
releases are orange and red. Dust stops dimming past an optical depth of 12, Flow turns the
galaxies' arms, the supernova's remnant is the same size on every target, and Fly replaces the
faint stars, the infrared's embedded ones too. The user guide's *Known limits* has the rest.

**The model's approximations**, all in AGENTS.md: the gas is a picture, flat, with a depth
along the line of sight that the light pass knows only as each element's thickness; the
light's path to a star off the plane is lengthened as if straight; the ionised interior's
light is counted by photons for its brightness but absorbs only a fifth of what that would
say (its true brightness goes as density squared); [O III] is normalised to a 40 kK star's
hard photons, not computed from oxygen's cooling; the faces of the gas towards us are lit as
a height field of its column; meteors appear through space telescopes, which are above the
air and would see none.

There's a user guide and a [browser demo](#browser-demo), but no OpenFX port, no Preset control (the eleven presets are only in Resolume's own menu) and no audio drive yet.

## Browser demo

**<https://sidereal-demo.stoatworks-labs.com/>** — both plugins, every control with its own name,
group and default, and two buttons for the events. The field, light, sprite and composite passes
are the plugin's own GLSL, spliced unedited into `demo/shaders.js` (`demo/tools/check_shaders.py`,
run by `tools/verify.sh`, fails on a changed character). The CPU half is a JavaScript port — the
telescopes' tables (`Physics.cpp`), every target and the seeded generator behind the generative ones
(`Scene.cpp`), the meteors and the supernova (`Events.cpp`), the mappings (`Controls.cpp`) and each
frame's uniforms (`Sidereal.cpp`) — and `demo/tools/crosscheck/` holds it to the plugin: the port
against the plugin's own C++ (122,418 of 123,432 lines identical to the bit, every palette float the
GPU reads identical, the rest a libm's last place or two apart), and the port's frame logic against
the **real plugin class** in a GL context, every table it uploads and every uniform of its four
programs read back over 4,430 frames: every uniform the same float. Frames drawn by the page and by
`sdtest` at the same settings agree to within one level of 255. It is still not the plugin: no
Resolume, WebGL2 rather than GL 4.1, and the page lists what else it doesn't reproduce.

## Build

macOS (universal: Apple Silicon and Intel). Needs CMake 3.15+, a C++17 compiler and the FFGL
SDK submodule:

```bash
git clone --recursive https://github.com/stoatworks-labs/sidereal
```

```bash
cd sidereal
```

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
```

```bash
cmake --build build
```

```bash
cmake --install build
```

The last one copies `Sidereal.bundle` and `Sidereal Over.bundle` into
`~/Documents/Resolume Arena/Extra Effects`. Restart Arena and they're under Sources as
**SW Sidereal** and under Effects as **SW Sidereal Over**.

Windows needs Visual Studio 2022 and vcpkg (for GLEW); `.github/workflows/ci.yml` builds
it on every push, and the release workflow makes the zip and the installer.

## Building and testing

```bash
tools/verify.sh
```

Everything: shader hygiene, `glslc`, a fresh universal build with no warnings, both bundles
through lipo, the plist, an ad-hoc signature and `oxbow`, every check at both rasters, five
again on the software renderer, the pipe contract, the repeat draws, the negative controls, the
mutants, the sweep, the Arena presets and the bench. Under eight minutes on this Mac, most of it the mutants' builds. In a sandboxed Claude
session set `TMPDIR` to a writable scratch directory first. `CLAUDE.md` has the harness's
commands.

The presets in Resolume's menu are written by hand in `presets/arena.json`.
`arena_presets.py build .`, from the fleet's preset kit (stoatworks-backend/resolume-presets),
turns that into the XML under `presets/arena/`, which is committed and compiled into both
plugins, and `tools/verify.sh` checks it is current.

<!-- attributions:start -->
This project is built on other people's work — see [ATTRIBUTIONS.md](ATTRIBUTIONS.md).
<!-- attributions:end -->

## Licence

MIT. See [LICENSE](LICENSE), and [ATTRIBUTIONS.md](ATTRIBUTIONS.md) for the work this rests
on and the releases the targets were traced from.
