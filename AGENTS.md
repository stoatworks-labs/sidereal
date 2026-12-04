# AGENTS.md — Sidereal

The why. `CLAUDE.md` is the commands; this is the reasoning, the traps actually hit, what is
verified and what is assumed, and what isn't done.

## The idea

Allan asked (2026-10-25) for "a new resolume effect, which creates generative space scenes,
based on real nasa images (ideally including presets to recreate some famous ones like the
pillars of creation), it should be able to model nebulas, galaxies, starfields, shooting
stars, supernovas etc...".

"Based on real NASA images" is taken at its most literal useful reading: build the scene
the way those images are made. Each release is a stack of single-filter grey images, each
stretched to its own range, given a hue in chromatic order, summed and stretched again. So
the plugin computes what each filter would record from a physically lit scene, and applies
the release's own colour key. No image is shipped or sampled: the famous targets are
outlines traced by eye from the releases (ATTRIBUTIONS.md lists them) plus each release's
published filters and key.

**Two plugins, though the request said "effect".** In Resolume a generator is a source; an
effect needs a clip under it. One core gives both: the source (`SD01`) and the Over
(`SD02`), which either puts the sky over the clip (Behind: the clip is what lies behind the
nebula, dimmed by its dust) or makes the clip's brightness the gas (Gas). The name is
**Sidereal** ("of the stars"), eight letters so that `SW Sidereal Over` is exactly FFGL's
sixteen. Both decided without asking, as the brief says; cheap to change before a release.

Public at github.com/stoatworks-labs/sidereal, released at **v0.1.0** on 2026-10-25. **v0.1.1**
adds Arena-native presets (eleven, *Arena-native presets* below) and the fixes under *Resolume's
habits, found for v0.1.1* in the traps. On macOS Resolume has only driven it through its REST
API (the presets); v0.1.1 on Windows: Arena 7.27.1 on win-lab (Mesa llvmpipe) loaded both plugins with every control as declared and listed and recalled all 11 presets exactly; the gate passed 15 checks and failed none (2 skipped).

## The model

### A picture is flat, the gas is not

Everything is 2D in the picture's plane. Each element carries two numbers: its **column
density** along the line of sight Σ (what dims the light behind it, and what it glows with)
and its **thickness** L. Starlight crosses the picture through the in-plane opacity
α = IonK Σ / L. So a pillar 0.1 wide with Σ 1 and L 0.09 is opaque to ionising photons
across a hundredth of the frame, and its rim is thin; the ionised interior (haze) has Σ ~0.1
spread over L 1.

A **shell** is the exception: its in-plane opacity is the mid-plane slice, the ring between
the inner and outer radii, density / (2R chord) — not its projected column, which is
non-zero across the whole face (the caps in front and behind). Using the column put every
planetary nebula's white dwarf inside gas and absorbed its light next to the star: found by
rendering the Ring and seeing only the star.

### Light: every ionising photon is a recombination

The light pass marches from each pixel to each source (up to twelve) through the field's
opacity, with **quadratically spaced steps** (fine at the pixel, where the front is, coarse
far away) read from the mip level each step spans, and lengthened by d3/r for a star off
the plane. What survives sets the emission per unit area:

- **H** (recombination): E = EmitH × IonK Σ × F e^{−τ}. Integrated along a ray, Σ α e^{−τ} ds
  = 1 − e^{−τ_total}: the photon budget, which `--photons` measures from the picture (0.996
  and 1.001).
- **[O III]**: the zone the hard photons (>35.1 eV) reach, F h e^{−3τ}, h the O++ share of
  the star's ionising photons from the closed-form series of the Planck photon integral.
  Its strength is normalised to a 40 kK star's hardness (`HardRef`) and saturates at four
  times it (oxygen can't be more than all O++; past it, O+++). A forbidden line carries much
  of the cooling where O++ lives, so it is not one photon per ionisation; counting it that
  way made [O III] 5% of H-alpha, where HII regions show 30–100%.
- **[S II]**: the partly ionised skin just past the front, F (e^{−0.75τ} − e^{−τ}).
- **Aromatics (PAH) and warm dust**: the far-UV beyond the front, e^{−0.5τ}; dust radiates
  what it absorbs as a modified blackbody (β = 2), so T = 90 K × (u / u_ref)^{1/6}.
- The order O < H < S < PAH is what `--strata` measures. The first cut had [S II] decaying
  slower than the aromatics (0.4 against 0.6), which put [S II] deeper: backwards. The partly
  ionised zone is at the front, the photodissociation region beyond it.

### The haze is lit round the dense gas

In flatland a pillar shadows everything below it, including the ionised interior in front of
and behind it, which in 3D the starlight reaches round it. So the haze is split: FrontHaze
(40%) in front of the dense gas, lit through the haze alone and dimmed only by foreground
dust; the rest behind, lit through the haze plus HazeShade × the dense gas's depth and
dimmed by the whole column. HazeShade is per target: 0.6 for the Pillars, **0 for the
Horsehead**, where IC 434 is the far cloud's lit skin behind the horse (with it at 0.6 the
head's shadow erased the snout's profile: the horse was a tombstone).

The haze absorbs only `hazeShadow` (20%) of what its photon count would say. An ionised
interior's true brightness goes as density squared, not as photons absorbed; at full
opacity the haze shadowed itself into darkness a frame from the star. A documented cheat.

### Faces

The stars stand off the plane (h), so the faces of the dense gas towards us are lit: an
ionisation front seen face on, brightness F cos(incidence), the normal from the column's
gradient as a height field (Relief 0.012). What lies between a face and the star is bounded:
FaceShadow × 6 (1 − e^{−τ/6}) × e^{−4h/r}, because past a few optical depths the ray has
risen clear of the gas. Unbounded, every big wall's face was black. Relief 0.08 made faces
flip lit/unlit: tiger stripes.

### The telescope: tables

`physics::BuildPalette(instrument, mix)`:

- every filter's **response** to each component (lines summed inside a top-hat band, broad
  Gaussian features integrated; continua by Simpson's rule on 64 panels);
- each filter's **gain** brings the TARGET's own light in it to 1 (`Mix`: nebula, planetary,
  remnant, starlight). This is the honest reading of "each filter stretched to its own
  range". A single generic reference made the Webb Ring invisible (its filters were
  stretched to starlight) and broadband filters with no lines in them (F814W) amplified
  every star into an orange blob. The nebula mix has a continuum floor (star weight 40) for
  the same reason;
- the release's **hues**, balanced so an equal signal in every filter is grey; broadband
  sets then white-balanced (`whiteBalance`) so a 5800 K star is white, as broad-band
  pictures are. Narrow-band sets are not, so their stars go magenta, as Hubble's narrow-band
  stars do;
- **tables** of display RGB: each line component through τ_V 0..12; stars, scattered light
  and dust through temperature and τ_V; galaxies through temperature and redshift (the Lyman
  break, the forest, (1 + z)^{−5} per unit wavelength).

**Continua are normalised per palette** (`continuumNorm`, `scatterNorm`, `deepNorm`,
`meteorNorm`, `starGain`): one unit of each looks the same brightness through every
telescope, and only its colour changes. Without it galaxies vanished through broadband sets,
the Pleiades' reflection nebula never showed, and meteors divided by zero through Hubble's
narrow bands (none of their lines fall in F502N/F657N/F673N: a NaN in every pixel). Meteors
now carry a broad continuum band, as their vapour does.

### Stars

Bright stars (each target's list, the visible sources, a supernova) are sprites, drawn per
filter: a Gaussian core of σ ∝ λ/D (0.85 px at 2 µm on Webb, scaled to the raster), a 6%
Moffat halo of six core sigmas, seeing and the detector's pixel in quadrature, and spikes —
Hubble's four from the spider at 45°, Webb's six from the segments and two fainter from the
strut — falling as r0²/(r0² + a²) and lengthening with wavelength (so spikes go red at their
ends). Faint stars are a hashed grid in three depth layers, plus young stars embedded in the
dense gas that only the infrared sees (τ through 0.6 of the column).

### Galaxies, deep fields, lensing

A galaxy is a Sérsic bulge (b_n from Ciotti & Bertin, its total normalised in closed form),
an exponential disk seen at inclination (thin, 1/cos i, a little thickness), logarithmic arms
with dust on their inner edges and H II regions along them inside 4 scale lengths, a dust
ring for the Sombrero. The deep field is two hashed layers of galaxies at redshifts to 5.7,
angular size from a physical size over D_A(z) (flat ΛCDM, a table), brightness evolving as
(1 + z)^{2.5} (star formation was busier) against the (1 + z)^{−5} dimming. A lens is a
singular isothermal sphere: each pixel looks at β = θ − θ_E θ̂ in the source plane, so arcs
and conserved surface brightness both fall out.

### Events

Meteors: the classical single-body curve (2.25 x (1 − x/3)², x = ρ/ρ_peak growing as
e^{v sin(entry) t / H}), first seen at x = 0.02, gone at x = 3; on-sky length from the path
over a 150 km range and a 20° frame, times sin of the distance from the radiant; colour by
speed (Na/Fe slow, Mg/O fast), a green [O I] train for fast bright ones. The supernova:
Nadyozhin's decay heating with γ-ray escape (T0 35 d) and positrons, Arnett's diffusion
(τ_m 13 d) integrated stably (the e^{(t/τ)²} growth would overflow at day 400 if done
literally), a remnant on a compressed clock (60 light-curve days to Sedov-Taylor), and a
light echo off a dust sheet in front: delay (√(ρ² + z²) − z)/c. From v0.1.1 both run on the
events' clock, `eventTime` (see *Resolume's habits* in the traps), and the supernova's day
advances by dt × SN Speed each frame: SN Speed is a rate, not a scale on the time since the
press.

### Display

Lupton's asinh of the mean, applied to every channel (colour survives a star's core), times
the target's stretch factor (galaxies 4–6×: their releases are stretched hard), then
saturation and a per-channel clip.

## The traps

- **The drift's Lissajous wasn't zero at phase zero.** sin(0.77φ + 1.3) is 0.96 at φ = 0, so
  Drift 0 still left the camera 0.035 frame heights off: Pan's centre wasn't the centre.
  Found by `--spikes`, whose star wasn't where it should have been.
- **A parallax check through the sprites tests the CPU's camera, not the shader's.** The
  bright stars are placed on the CPU; a one-character mutant of the GLSL's `sceneAt`
  survived. The check now measures gas too.
- **An observational range can't see a parameter it doesn't constrain.** The γ-trap mutant
  (35 → 95 days) stayed inside the observed tail decline (1.2–1.6 mag per 100 days). Arnett's
  rule, exact for this formulation, now guards the diffusion integral.
- **A lensed field's galaxies are behind the lens, so fainter**: comparing a lensed field to
  an unlensed one compares redshifts, not lenses. The test lens sits at z ≈ 0.
- **Comparing the brightest pixels can't see a geometry error**: any remapping conserves
  surface brightness. The Einstein ring's radius, read from the source radius each pixel sees
  (`kHookLensMap`), does.
- **`--offline`'s verdicts accumulated** across checks (one failure made every later check
  report FAIL). Each check now starts from zero.
- **A test PSF has to be resolved.** Hubble's core is 0.6 px at 1080 lines and under a
  pixel at CI's raster; `--psf` runs at 1920×1080 and 3840×2160, and measures each channel's
  peak over its total (exact for a Gaussian and a halo that scales with it) rather than
  second moments, which the halo and the box biased to 1.19 against 1.31.
- **A spike ring has to sit inside the spikes and outside the halo**: at 30 px Hubble's had
  faded into noise; at 10 px Webb's wider halo hid its two weak spikes. 10 px for Hubble,
  20 for Webb, with runs above twice the ring's median as peaks.
- **A Ia's light echo is brightest at the centre** (still 25% of peak at day 100, and the
  inverse square): the ring is the light curve's peak only once the geometric dilution is
  divided out. Physics, not a bug; the check divides.
- **Apple's driver logs an unloadable texture unit** when a sampler points at unit with
  texture 0 (the source's Clip): it gets the light-curve table instead.
- **BSD sed has no `\b`**; perl does.

### Found by writing the user guide, fixed before v0.1.0

The guide-writer renders every claim. These were its, and each fix is in the code with a
comment saying what it was:

- **Fire Meteor did nothing on one press in ten**: a meteor could start just off the frame
  heading out, or be a faint scratch gone in a few frames. A press is now placed by its middle,
  well inside any picture from 4:3 to 21:9, as a fireball on a shallow path; `--meteorcurve`
  checks 960 presses.
- **The Pleiades was black at its defaults** (99th percentile 0.075). It gets three stops of
  its own exposure; `--targets` checks every target at 640×360 (at 320×180 the crowded stars
  lift the percentile, and the black Pleiades passed).
- **Deep-field galaxies had square edges**: the hashed layers search a 3×3 of cells and a big
  galaxy ran past it. Each is now kept to a quarter of a cell and faded to nothing a cell from
  its centre; a 5×5 search then draws the same pixels, bit for bit.
- **The planetaries were filled discs.** Three things together: the shell's flux softened as
  r² + r_in² (a ring's gas is at its drawn radius, so now the larger of the two), its wall at a
  neutral wall's opacity (the ionised skin a texel or two thick; now a third, as a mostly
  density-bounded shell is), and closed caps over a barrel the Ring is seen down. A shell has
  an openness now (`Element::x2`), set on the Ring, Southern Ring and Helix and drawn for Gen
  Planetary. The faces term was suspected and wasn't it; it is now off inside a shell's cavity
  all the same, since the caps' column already counts that gas.
- **Bipolar Gen Planetary lobes were dark bites**: dense shells outside the main shell, which
  took all the light in a flat picture. They are ionised haze now.
- **Orion's Bar threw a hard black wedge** to the corner: a dense, blunt column. It is thinner
  and tapered.
- **A ridge across the Pillars' feet**: the pillars' polygons ran on into the base's and the
  columns added. Traced polygons now join by the denser of the two. Trimming them to meet
  made a groove instead, since two soft edges meeting dip.
- **A one-row step along the Sombrero**: the bulge's far half switched behind the dust at the
  major axis with `?:`. It ramps across the disk's projected thickness.
- **Hubble Infrared was two stops darker** than any other telescope on a nebula: broad bands
  catch little line light. Instruments carry an exposure offset; it has +1.5.

### Resolume's habits, found for v0.1.1

The fleet sweep of what Arena 7.29 does to a plugin. Each was a real defect, and each has a
check that fails on v0.1.0's code (the sweep's runs of the old code are where the "v0.1.0"
figures come from).

- **The host's GL state came back as defaults, or not at all.** v0.1.0's guard (radar's, by
  way of vectrix and resolume-scopes) saved what the passes changed and assumed the rest came
  back as a default: it left the composite's program bound, the unpack alignment at the 1 its
  tables are uploaded with, and units 0 to 11 cleared, the host's own texture on unit 3 with
  them (`--state` now checks unit 3). InitGL had no guard: compiling through ffglex and
  building the quad left the vertex array and the array buffer at 0, and the light curve's
  upload cleared the active unit and set the pixel store. And with a host's pixel-unpack
  buffer bound, every table upload read from the host's buffer: every frame failed
  (`--glstate`: 230,400 of 230,400 floats differed from a clean run). **`HostGLState`
  (`GLState.h`: the fleet's, downlink's, widened to the 16 units the composite reaches past)
  wraps InitGL, ProcessOpenGL and DeInitGL.** It saves the viewport, clear colour, colour mask,
  blend, depth, scissor and cull enables, the blend function and equation, program, vertex
  array, array buffer, draw and read framebuffers, the pixel-unpack buffer, the pixel store
  (pack and unpack alignment, row length, skips), the active unit and units 0 to 15 on entry,
  and puts them all back on every return; meanwhile blend, depth, scissor and cull are off, all
  channels are written, no unpack buffer is bound and the pixel store is tight. `--glstate`
  hands it the dirtiest state the fleet knows (a MAX blend equation, front-face culling, a
  quarter-frame scissor, a texture on every unit with unit 5 active, an unpack buffer bound)
  and compares the state after InitGL, two frames and DeInitGL, and the picture, float for
  float.
- **The events ran on the host's raw clock; the camera on a clamped one.** `dt` was clamped to
  [0, 0.1] s, but the meteors and the supernova read `now` itself. With Resolume's millisecond
  clock, `now` leaps from a fraction of a second (the wall clock, before the vote settles) to
  88,000-odd at the switch: a supernova pressed in the first frames went straight to day
  1,762,272 (gone) and a meteor fired then was never drawn (`--hostclock`). A 0.5 s step back
  ran the supernova backwards and hid the meteors until the clock caught up; a 3 s leap moved
  the day 6.03 (`--events`). **The events now run on `eventTime = now + eventOffset`**, where
  the offset takes up whatever the clamp threw away (`eventOffset += dt − step`), the switch
  included; it is exactly 0 on a steady clock, so nothing moves there. After: day 12.34 at the
  end of `--hostclock`, the meteor still in the sky; a leap moves the day 0.20 (one clamped
  frame, 0.1 s at the check's 2 days a second), a step back holds it, and a meteor survives a
  step back to before it was fired.
- **SN Speed scaled the time since the press.** `days = (now − novaStart) × daysPerSecond`, so
  20 → 200 at day 40 jumped to day 403.3 and 200 → 2 ran it back to day 4. **The day now
  advances by `dt × daysPerSecond`** in `Events::Advance` (43.33 after that move). A repeat
  draw has dt 0, so it moves nothing.
- **The palette was keyed on the scene.** Every Seed step on a generative target (a new scene,
  the same mix) built the instrument's palette and the Hubble Narrow reference again, two
  `BuildPalette` calls and five table uploads: 7.01 ms of CPU a frame while Seed moved, against
  0.20 still (`--seedsweep`, Gen Nebula, this thread's CPU time in ProcessOpenGL). **It is keyed
  on (instrument, mix)** (`sameMix`), the reference cached per mix: 0.23 ms. The "target" log
  line is written once a target, not once a scene: a Seed on an LFO wrote sixty lines a second.
- **The log folder came from a shell.** `std::system( "mkdir -p '<path>'" )` spawned a shell
  inside the host, and a quote in the path (an apostrophe in a home folder's name) closed the
  quoted word early: no folder, no log, and the log is what says which shader failed.
  **`createDirectories` uses mkdir(2) a component at a time**, and the constructor never calls
  `diag::init` (InitGL does, under its `HostGLState`). `--diag` constructs both plugins twenty
  times (the slowest under 2 ms; Arena 7.29 deletes the SDK's prototype mid-instantiateGL behind
  a slow constructor) with `SIDEREAL_LOG_DIR` naming a folder that must not exist after them,
  then runs InitGL through `the operator's/logs`, two levels down. The log is armed once per
  process, so `--diag` has to be its process's first InitGL: verify.sh runs every check in its
  own process. The one thing the constructor does that may touch the disk is `installBundled`
  (the presets), only inside Arena or Avenue; its logger (`presetLog`) calls `diag::init`
  itself so the line isn't lost.
- **Repeat draws.** Resolume draws each instant two or more times at one SetTime (preview,
  output, thumbnails); anything stepped per call rather than per elapsed time would run fast,
  and until v0.1.1 nothing checked it. `--repeat N`
  draws every frame N times at one host time, and verify.sh's "Repeat draws" step renders 120
  frames of Gen Starfield with everything moving (Drift, Flow, Fly, Meteors 1, a pressed meteor
  and a supernova at SN Speed 1) once and three times, both plugins: the same 6,912,000 bytes.

Traps found doing it:

- **make compares timestamps to the second.** When swapping old sources back in to prove a
  check fails on them, delete the `.o` files in `sidereal_core`, `SiderealEffect`,
  `SiderealSource` and `sdtest` first: a mixed build gives false results either way.
- **Anything timed from an event's start must use `eventTime`, never `now`.** The sprite pass's
  meteor `elapsed` read `now` and had to move with the events; a new event-timed quantity on
  `now` reopens the switch bug.
- **A palette input other than the instrument or the mix must be added to the palette key**
  (`sameMix`, and the port's), or changing it won't rebuild the tables.
- **A natively built plugin class needs the installer stub.** The constructor calls
  `installBundled`, so the crosscheck's native build links
  `demo/tools/crosscheck/arena_presets_stub.cpp` in place of `source/ArenaPresets.cpp`; any
  other harness that compiles `Sidereal.cpp` on its own needs the same.

## Would this hold on another rasteriser, at another raster?

| check | rasters | why it holds / the tolerance's source |
| --- | --- | --- |
| `--photons` | 1280×720, 320×180, software | an integral of resolved quantities: the front is five field texels wide at 320×180 by construction (density 0.3 over thickness 0.4); 5% is the half-float buffers summed over the front plus the bilinear front |
| `--strata` | both, software | the zones must be a field texel apart, measured in that raster's texels |
| `--psf` | 1920×1080, 3840×2160 | peak over total is exact for the shape; 5% is the centre sample of a 0.6 px Gaussian (1.5%) plus 2% channel contamination |
| `--spikes` | 1280×720 | angles to ±2°; the slope is a ratio over 6–18 px with the halo subtracted |
| `--reddening` | both, software | totals over the frame; 2% for half floats and the star table's linear temperature filtering |
| `--parallax` | both, software | centroids to a pixel (stars) and two field texels (gas) |
| `--lens` | both | percentiles over thousands of galaxies; the ring to a pixel |
| `--echo` | both | 0.01 frame heights (the curve's peak is flat to 1% over two days) plus a pixel |
| `--meteor` | both | two frames, plus the 0.12 s wake that delays the summed light's peak |
| `--alpha` | both, software | exact on the GPU; 6e-8 on the software renderer, under the 1e-6 bound |
| `--glstate` | 320×180 | exact: every item handed back is API state, not raster; the picture is compared float for float against a default-state run at the same raster |
| `--diag` | none drawn (InitGL needs a context) | a 2 ms bound on the slowest of twenty constructions, against a shell's several ms; the folder test is a path, not a measurement |
| `--hostclock` | 160×90 | the unit vote by instant 12 and the clock to 1e-6 s; the supernova's day within 25% of the expected (one step is lost at the switch), its move across the switch at most a clamped frame's |
| `--events` | 160×90 | the day to 1e-6 (it is arithmetic on dt); a leap at most a clamped frame's; a meteor's light after a step back at least half what it was |
| `--seedsweep` | 160×90 | CPU time, not pixels: the moving median within 1 ms of the still one, a margin the old code's 7 ms could not hide in |
| repeat draws (verify.sh) | 160×90 | byte-identical: a repeat is the same arithmetic on the same inputs, so any difference is a step taken per call |
| offline checks | none | double precision; tolerances are the references' own (CCM's table rounding, Wright's four figures) |

## Negative controls and mutants

`sdtest --negative`, all must fail: the photon tail's series cut to one term; every
wavelength dimmed like V (twice: `--extinction` and `--reddening`); D_A without deceleration;
γ rays that never escape; one gain for every filter; gas that absorbs nothing; oxygen ionised
as easily as hydrogen; every filter's core the same size; spikes falling as 1/r; parallax
growing with depth; lensed images brightened by the magnification; an echo delayed as if
the dust were a shell round the star.

`tools/mutate.sh`, one character each: the march's path not lengthened off the plane
(`--photons`); [O III]'s photons growing with depth, the partly ionised zone summed
(`--strata`); the core shrinking with wavelength (`--psf`); the spike's 1/r² broken
(`--spikes`); the echo's delay with the distance added (`--echo`); parallax offset by two
depths (`--parallax`, through the gas); a deflection that grows with radius (`--lens`, the
ring); CCM's first optical coefficient and the silicate feature (`--extinction`); the photon
tail's second term (`--hardness`); Ω_m 0.4 (`--cosmology`); Arnett's prefactor
(`--supernova`); the meteor curve, a shower meteor off its radiant (`--meteorcurve`); each
filter stretched to twice its own light (`--palette`).

v0.1.1 leaves both sets as they were (13 negative controls, 18 mutants, all caught). Its new
checks have no perturbation bits: each was proven by running it against v0.1.0's sources
instead (`--glstate`, `--diag`, `--hostclock`, `--events`, `--seedsweep` and `--state`'s unit 3
all fail there; see the trap about make's timestamps). The sweep still finds all 30 and 32
controls alive.

## Verified, assumed, tuned

**Verified** (numbers in the README): the photon budget; the zones' order; the core against
wavelength; the spikes' count, angles and law; reddening through each filter; parallax in the
CPU and the shaders; the lens's surface brightness and Einstein radius; the light echo's
paraboloid; the meteor's peak and end; the Planck series; CCM; the cosmology; Arnett's rule
and the Ia tail; the palette's gains and balance; GL state; resize; alpha; the pipe contract.
From v0.1.1: the host's GL state handed back through InitGL, frames and DeInitGL, and none of it
reaching the picture; a constructor that touches no disk outside Resolume and a log folder made
through a quoted path; the events across Resolume's clock switch, a step back and a leap; SN
Speed as a rate; a Seed sweep's CPU cost; repeat draws byte-identical; the compiled-in preset
XML current against `presets/arena.json`. In Arena 7.29 on macOS, through its REST API: both
plugins load, all eleven presets are listed and each recalls exactly (`arena_presets.py
check`), and each was drawn there as a still (`arena_presets.py shots`). None was checked
moving.

**Assumed** (physics simplified on purpose): flatland with thicknesses; straight 3D paths
lengthened by d3/r; [O III] normalised to hardness, not cooling; haze opacity at 20%; faces
as a height field; scattering by Henyey-Greenstein g 0.5 with a λ^{−1} efficiency; dust at
β 2; PAH bands as Gaussians; a fixed 20° frame for meteors; the remnant's compressed clock.

**Tuned by eye against the releases**: every Emit constant, the stars' gain, each target's
exposure and stretch, the continuum normalisations' constants, the galaxies' gains. The
`--stats` style summary line of `sdtest --out` was used to set them by number.

## Open questions

- The Pillars through Webb NIRCam are grey where the release is amber: the hot small-grain
  continuum (a 4.4 µm band in the PAH spectrum) may be too weak, or the release's processing
  weights F335M/F444W harder.
- The Cosmic Cliffs' ridge is a harder line than Webb's steam; the ridge's polygon could be
  rougher, or the haze sheet's streaks stronger.
- The planetaries through Webb's own keys (Ring, Southern Ring) are blue and lilac where the
  releases are orange and red: their NIR lines (H2, Brackett) and PAH are weak against the
  PlanetaryMix's normalisation. The Ring through Hubble Narrow clips in its middle.
- Dust has a ceiling: the extinction tables stop at τ_V 12, so Dust 1 barely dims a lit
  pillar through NIRCam and never hides the stars inside it.
- Flow turns the galaxies' arms (the Whirlpool's arm leaves NGC 5195 within a minute), the
  remnant is the same size on every target (a third of the Whirlpool), and Fly replaces the
  faint field, the infrared's embedded stars with it.
- Hubble Infrared's gas is one flat blue; Andromeda's lanes are concentric ellipses; the
  Horsehead's base is two lit blocks in the bottom corners.
- Faint-star density against raster: at 320×180 the PSF floor makes rich fields crowd.
- Audio: none. Resolume can map Fire Meteor and Supernova to its own audio and BPM; a built-in
  onset drive (regauss's) is the obvious v0.2.
- No Preset control: v0.1.1's eleven presets are Arena-native only (below), and Resolume saves
  parameter presets itself.
- Found in the v0.1.1 sweep, not fixed: small per-frame heap allocations, and the sprite table
  uploaded every frame. Both negligible.

## The browser demo

`demo/` is the page at <https://sidereal-demo.stoatworks-labs.com/>, built 2026-10-28: Worker
`sidereal-demo`, a route on a proxied AAAA 100:: record (the zone's custom domains are full;
delete the record and the page goes dark while its deploys stay green), redeployed by
`.github/workflows/deploy.yml` on a push to main. `demo/vendor/` is the shared kit from
stoatworks-backend's `resolume-demo/kit`; never edit it, re-vendor it.

**What is the plugin and what is a port.** The four passes' GLSL is the plugin's, spliced into
`demo/shaders.js` by `demo/tools/check_shaders.py --write` and compared character for character,
the assembly included. Everything the shaders read is built in JavaScript. The PORT block of
`demo/plugin.js` is Physics.cpp (BuildPalette and everything under it, the light curve, the
cosmology), Controls.cpp, Scene.cpp (every target, and the PCG32 behind them with its 64-bit state
in BigInt) and Events.cpp; the FRAME block is ProcessOpenGL's CPU half, as a class whose `frame()`
returns the uploads and the uniforms, so the GL code only binds and draws. From v0.1.1 the FRAME
block carries the events' clock (`eventTime`, `eventOffset`, and the sprite pass's meteors timed
from it) and keys the palette on (instrument, mix) with the Hubble Narrow reference cached per mix,
as Sidereal.cpp does; the PORT block's Events has SN Speed as a rate. JavaScript has no erfc
or tgamma: the port carries fdlibm's erfc and a Lanczos gamma (only ever asked for Γ(8) and Γ(4.4)).
The C++'s float arithmetic is written `f32( ... )` an operation at a time.

**How it is held to the plugin** (`demo/tools/crosscheck/crosscheck.sh`, run by verify.sh, about
two minutes; `CROSSCHECK_KEEP=dir` keeps the printouts):

- printer.cpp against run.mjs, the PORT block: 123,432 lines, 122,418 identical to the bit. Every
  float the GPU reads from all 48 palettes (twelve instruments by four mixes) is identical; every
  target at ten seeds and the generative ones at every third seed is identical in structure, its
  stars' floats within 2 ulps; six event runs, 24,000 frames, identical; doubles within 7e-15
  relative.
- uniforms.cpp against frames.mjs, the FRAME block: the real class in a CGL context through 4,430
  frames of both plugins, with Sidereal.cpp compiled `-DglTexImage2D=recordTexImage2D` so every
  table it uploads is printed at the call, and `arena_presets_stub.cpp` linked in place of the
  preset installer (from v0.1.1 the constructor calls `installBundled`). Every uniform of all four programs is identical to the
  bit; the palettes, outlines and light curve are identical; 68 of 2,061,928 element and sprite
  table values are 1 ulp apart.
- compare.py's limits (floats 64 ulps, doubles 1e-10 relative) are a libm's reach, not a port
  error's, and its docstring says why. There is no libm replay (slipstream has one); the counts
  above say how little it would buy.
- Built `-ffp-contract=off`, the x86_64 slice's arithmetic. The arm64 build's fused multiply-adds
  are reported, not required: they move a sprite or a scene's float by at most 0.004 (thousands of
  ulps where the value sits near zero).

**Pixels, checked once (2026-10-28).** The page's renderer, driven headlessly (Chrome, ANGLE on
Metal) through the same 180 frames at 60 fps from t = 0 as `sdtest --out`: the Pillars as released
and through NIRCam, the Cosmic Cliffs, Orion through MIRI, the Ring, the Whirlpool, the First Deep
Field and Gen Nebula at seed 500, at 1280×720; the Over with Clip As Gas (on a card, a grey, a
gradient) and Behind, at 640×360 and 906×394 (whose field is 512×256). 99.86% to 99.99% of pixels
identical, every other one within one level of 255.

**Traps**

- That comparison first had the Over's Clip As Gas 15% different, 57 levels at worst, in a band
  along the top. The harness's test clip had no wrap mode, and WebGL's default is REPEAT: the
  field's margin samples the clip at its clamped edge, which REPEAT blends with the opposite edge.
  The kit's clips are CLAMP_TO_EDGE; a harness's clip has to be too.
- The seeded generator matches only if the port makes its calls in clang's order. Several builders
  make two Random calls in one argument list (`star( ..., fieldTemperature( r ), layer,
  r.range( 0.5f, 3.0f ) )` in every field of bright stars; most `blob`, `planetary` and `spiral`
  calls in the generative targets), and C++ leaves the order of a call's arguments unspecified:
  clang goes left to right, MSVC is free not to. **So the Windows build may place the bright field
  stars, and build the generative skies, differently from the macOS build for the same seed.** Not
  checked on Windows. Hoisting those calls into named locals in Scene.cpp would pin it (the port
  already reads that way).
- `std::cos` of a float is `cosf`, and `g.bulgeAxis * g.bulgeAxis * si` is a float product before it
  meets a double: those are where a careless port drifts by an ulp.

**Gaps the page states**: the clock's seconds-or-milliseconds vote is not ported (still true in
v0.1.1, though the events' clock that absorbs the switch is); the Arena presets are not on the
page (they are Resolume's menu, not a control); Fire Meteor and
Supernova are toggles the page releases after a frame; the harness hooks are not ported; the
palette tables and light curve fall back to half float without OES_texture_float_linear; the sprite
pass's vertex texture fetch is lowp in GLSL ES unless the driver ignores that; no audio (the plugin
has none either).

**Verifying the page**: serve `demo/` locally and load it headlessly. `window.siderealDemo` has the
pieces: `renderer.processFrame( renderer.newInstance( isEffect ), input, w, h, t, fbo )` renders one
plugin frame into a framebuffer of yours, which is how the pixel comparison above was driven, and
`renderer.stats` is what the status line shows. `?plugin=over`, `?embed=1` and every control id as a
query parameter work.

## Arena-native presets (v0.1.1)

Eleven presets in Resolume's own preset menu, written by the fleet kit
(`~/Projects/infrastructure/stoatworks-backend/resolume-presets/`). **SW Sidereal**, under
Sources: Pillars Webb (Webb NIRCam), Cosmic Cliffs Rough (Turbulence 1, Haze 0.75), Starfield
Flight (Gen Starfield, Seed 0, Fly 0.5, Stars 1, Drift 0), Perseid Shower (Gen Starfield, Seed 0,
Meteors 0.75, Shower, Fly 0), Horsehead Supernova Ready (SN Speed 0.8, Light Echo 0.75) and Still
Whirlpool (Flow 0). **SW Sidereal Over**, under Video Effects: Behind the Cosmic Cliffs (Behind,
Webb NIRCam), Pillar Silhouettes (Behind, the Pillars as released, Exposure 0), Translucent
Silhouettes (the same through Webb NIRCam), Logo Lit from the Front and Logo Lit from Above (Gas,
the Pillars, Pan X 1, Drift 0, Light Angle 0.25 and 0.5). Each sets Target and Telescope. One
ledger, keyed `SD01`, for both plugins (`arena_presets_embed(sidereal_core … SD01)`: the core is
shared, so whichever plugin is constructed first writes all eleven).

- **There is no Preset control, so every preset is Arena-only and `presets/arena.json` is
  written by hand.** Edit it, then run
  `python3 ~/Projects/infrastructure/stoatworks-backend/resolume-presets/arena_presets.py build <worktree>`,
  which writes `presets/arena/**.xml`. `cmake/ArenaPresets.cmake` compiles that in, so commit
  both: the build needs nothing but CMake. verify.sh's "Arena presets" step runs the kit's
  `build . --check` and fails if the XML is stale; it is skipped loudly when the kit is missing
  (`ARENA_PRESETS_KIT` overrides the path).
- **Choices are written by option NAME** ("Gen Starfield", "Webb NIRCam", "Gas"), looked up in
  `presets/arena-schema.json`'s stored values, never by position.
- **`keep` (no preset touches them):** the source's Zoom, Pan X, Pan Y and Spin (framing); the
  Over's Zoom, Pan Y, Spin, Mix and Arena's Opacity. Pan X is not kept on the Over: the logo
  presets set it to move the target's own gas aside, so the other three put it back to 0.5.
  Every other control a preset doesn't name goes to its default. The About block is text and
  buttons: never carried.
- **Fire Meteor and Supernova are events and never stored**, so Horsehead Supernova Ready waits
  for a press. Changing Target or Seed clears an event in progress (a new `sceneKey`), so a
  preset that changes either does too. Perseid Shower's meteors are random: a still (`shots`)
  may show none.
- **Against a running Arena:** `arena_presets.py harvest <worktree>` re-reads both plugins'
  control lists into `presets/arena-schema.json` (redo it when a control changes); `check` and
  `shots` need Arena restarted on the new build, because it reads the preset folder once, at
  startup.
- **The install:** the constructor calls `installBundled` once per process, only inside Arena
  or Avenue. It replaces only a preset it wrote and the user hasn't edited, and never deletes
  one, so a renamed or dropped preset stays on users' disks: keep the names stable. A deleted
  group folder is written again. `STOATWORKS_ARENA_PRESETS=off` stops it.
  `source/ArenaPresets.{h,cpp}` and `cmake/ArenaPresets.cmake` are vendored by the kit's
  `sync.sh`: fix the master, never here. The crosscheck links its stub instead (above).
- Names are file names: Arena drops commas from a listed name, and the kit's `build` refuses
  one.
- In Arena 7.29 on macOS all eleven were listed, recalled exactly and drawn as stills (the
  Over's on the kit's test picture), never watched moving.

## Not done

In Resolume on macOS, only driven through Arena's REST API (the presets, above): the v0.1.1
fixes are proven by the harness against what Arena does, not watched in Arena. No OpenFX port,
Preset control or audio drive. Released as v0.1.0 (public repo, site page and user guide);
v0.1.1 is next. The Windows build is gated in Arena on win-lab by plugin-bench's
`arena/expect/sidereal.json` (v0.1.0 passed); v0.1.1 on Windows: Arena 7.27.1 on win-lab (Mesa llvmpipe) loaded both plugins with every control as declared and listed and recalled all 11 presets exactly; the gate passed 15 checks and failed none (2 skipped).
