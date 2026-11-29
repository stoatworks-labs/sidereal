#!/usr/bin/env bash
#
# Everything, in the order that fails fastest.
#
# The build is universal on purpose. An arm64-only bundle builds and tests
# perfectly well here and then fails to load in an Intel Resolume, and the
# build log calls it a success either way -- so the architecture is checked
# with lipo, never with the log.
#
#     tools/verify.sh [BUILD_DIR]
#
# In a sandboxed Claude session set TMPDIR to a writable scratch directory,
# or glslc.sh hangs on its heredoc (the fleet's trap, cause not found).
#
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="${1:-$REPO/build-verify}"

cd "$REPO"

step() { printf '\n\033[1m== %s\033[0m\n' "$1"; }
fail() { printf '\033[31mFAIL\033[0m %s\n' "$1"; exit 1; }

#---------------------------------------------------------------------------
# GLSL reserved words, declared as identifiers.
#
# glslc catches these, but glslc is optional -- so the trap most likely to be
# walked into gets its own grep that always runs. The list is GLSL 4.10's
# keywords reserved for future use (3.6) plus the ones already bitten:
# `packed` passed Apple's compiler and glslc and failed only Mesa (atrac);
# noise1..noise4 are built-ins a user function is silently shadowed by (dice).
#---------------------------------------------------------------------------
reserved_words() {
	local words="common partition active asm class union enum typedef template this resource goto inline noinline
	             public static extern external interface long short half fixed unsigned superp input output filter
	             sizeof cast namespace using packed sample patch layout flat smooth noperspective precise
	             noise1 noise2 noise3 noise4"
	local bad=0 word
	for word in $words; do
		if grep -nE "(float|int|uint|bool|vec[234]|ivec[234]|uvec[234]|mat[234])[[:space:]]+$word[[:space:]]*[;=,)(]" \
		            source/Shaders.cpp >/dev/null 2>&1; then
			printf '   "%s" is declared as an identifier and is a GLSL reserved word\n' "$word"
			bad=$(( bad + 1 ))
		fi
	done
	[ "$bad" -eq 0 ] && printf '   none of the reserved words is used as an identifier\n'
	return "$bad"
}

step "GLSL reserved words"
reserved_words || fail "a GLSL reserved word is used as an identifier"

#---------------------------------------------------------------------------
step "GLSL: every piece under MSVC's literal limit"
#---------------------------------------------------------------------------
# MSVC refuses a single string literal past about 16 KB (C2026). Each shader
# piece is its own raw literal; keep each under 15 000 bytes.
big=$( python3 - <<'PY'
import re, pathlib
text = pathlib.Path( "source/Shaders.cpp" ).read_text()
for name, body in re.findall( r'(\w+)\s*=\s*R"\((.*?)\)"', text, re.S ):
	if len( body.encode() ) > 15000:
		print( f"{name}: {len( body.encode() )} bytes" )
PY
)
[[ -z "$big" ]] || { printf '%s\n' "$big" | sed 's/^/   /'; fail "a shader piece is too long for MSVC"; }
echo "   every piece under 15 000 bytes"

#---------------------------------------------------------------------------
step "GLSL: nothing WebGL2 lacks"
#---------------------------------------------------------------------------
# A browser demo would run these shaders in WebGL2 (GLSL ES 3.00); these
# built-ins arrived in GLSL 4.00 / ES 3.10 and compile everywhere here but there.
if grep -nE '(^|[^A-Za-z_])(findMSB|findLSB|bitCount|bitfieldExtract|bitfieldInsert|bitfieldReverse|uaddCarry|usubBorrow|umulExtended|imulExtended|frexp|ldexp|fma|textureGather|textureQueryLevels|packUnorm4x8|unpackUnorm4x8)[[:space:]]*\(' source/Shaders.cpp | grep -vE '^[0-9]+:[[:space:]]*//' ; then
	fail "a built-in GLSL ES 3.00 does not have is in the GLSL"
fi
echo "   none"

#---------------------------------------------------------------------------
step "Shaders"
#---------------------------------------------------------------------------
tools/glslc.sh || fail "a shader does not compile"

#---------------------------------------------------------------------------
step "Browser demo's shaders"
#---------------------------------------------------------------------------
# demo/shaders.js carries copies of source/Shaders.cpp. A copy that drifts
# still paints a plausible nebula, so the drift has to fail here instead: rerun
# `python3 demo/tools/check_shaders.py --write` after changing a shader.
if [[ -f demo/tools/check_shaders.py ]]; then
	log="$( mktemp )"
	if python3 demo/tools/check_shaders.py >"$log" 2>&1; then
		echo "   $( tail -1 "$log" )"
	else
		tail -14 "$log"
		fail "the demo's shaders have drifted from source/Shaders.cpp"
	fi
	rm -f "$log"
elif [[ -d demo ]]; then
	fail "demo/ exists but demo/tools/check_shaders.py does not"
else
	echo "   skipped: no demo/"
fi

#---------------------------------------------------------------------------
step "Browser demo's port of the CPU half"
#---------------------------------------------------------------------------
# demo/plugin.js builds in JavaScript what Physics.cpp, Scene.cpp, Events.cpp
# and Controls.cpp build in C++ (the palettes, every target, the meteors and
# the supernova, the mappings), and every pass's uniforms and tables the way
# Sidereal.cpp's ProcessOpenGL does. A port that drifts still paints a
# plausible sky, so demo/tools/crosscheck/ runs the plugin's own sources and
# the port through one scenario, and the REAL plugin class (in a GL context,
# its uploads recorded and its uniforms read back out of its programs) and the
# port's frame logic through another, and both must agree within a libm's last
# place (compare.py says why there is a limit at all). Needs node and a GL
# context; about two minutes.
if [[ -f demo/tools/crosscheck/crosscheck.sh ]]; then
	if ! command -v node >/dev/null 2>&1; then
		echo "   skipped: no node on this machine"
	elif out=$( bash demo/tools/crosscheck/crosscheck.sh 2>&1 ); then
		printf '%s\n' "$out" | sed 's/^/   /'
	else
		printf '%s\n' "$out" | tail -14
		fail "the demo's port of the CPU half has drifted from the plugin's C++"
	fi
elif [[ -d demo ]]; then
	fail "demo/ exists but demo/tools/crosscheck/crosscheck.sh does not"
else
	echo "   skipped: no demo/"
fi

#---------------------------------------------------------------------------
step "Submodule"
#---------------------------------------------------------------------------
if [[ ! -f external/ffgl/CMakeLists.txt ]]; then
	fail "FFGL SDK missing -- run: git submodule update --init --recursive"
fi
pin="$(git -C external/ffgl rev-parse --short=7 HEAD)"
[[ "$pin" == "b1afaf9" ]] || fail "FFGL SDK at $pin, not the fleet's b1afaf9"
echo "ok   FFGL SDK pinned at $pin"

#---------------------------------------------------------------------------
step "Build (universal)"
#---------------------------------------------------------------------------
log="$( mktemp )"
cmake -B "$BUILD" -DCMAKE_BUILD_TYPE=Release >"$log" 2>&1 || { cat "$log"; fail "configure"; }
cmake --build "$BUILD" -j8 >"$log" 2>&1 || { tail -40 "$log"; fail "build"; }
# The SDK's own FFGLUtilities.cpp warns about RAND_MAX; anything else is ours.
if grep -E 'warning:' "$log" | grep -v 'external/ffgl' | grep -q .; then
	grep -E 'warning:' "$log" | grep -v 'external/ffgl' | sed 's/^/   /'
	fail "a warning in this repo's code"
fi
rm -f "$log"
echo "ok   built, no warnings outside the SDK"
SDTEST="$BUILD/sdtest"

#---------------------------------------------------------------------------
step "Bundles"
#---------------------------------------------------------------------------
OXBOW="${OXBOW:-$HOME/Projects/resolume/oxbow/build/oxbow}"
declared="$( sed -n 's/^[[:space:]]*VERSION \([0-9.]*\)$/\1/p' CMakeLists.txt | head -1 )"
grep -q "versionFallback = \"v$declared\"" source/StoatworksAbout.h || fail "StoatworksAbout.h's versionFallback is not v$declared"
check_bundle() {
	local name="$1" id="$2" display="$3" ffid="$4" kind="$5"
	local bundle="$BUILD/$name.bundle" binary="$BUILD/$name.bundle/Contents/MacOS/$name"
	[[ -f "$binary" ]] || fail "no binary at $binary"
	local arches; arches="$(lipo -archs "$binary")"
	[[ "$arches" == *arm64* ]]  || fail "$name: no arm64 slice (got: $arches)"
	[[ "$arches" == *x86_64* ]] || fail "$name: no x86_64 slice (got: $arches)"
	# Captured, then matched from a herestring -- never `nm ... | grep -q`: under
	# pipefail the grep's early exit SIGPIPEs nm and fails the pipeline.
	local symbols; symbols=$( nm -gU "$binary" 2>/dev/null || true )
	grep -q '_plugMain' <<<"$symbols" || fail "$name: plugMain not exported"
	local plist="$bundle/Contents/Info.plist"
	[[ -f "$plist" ]] || fail "$name: no Info.plist"
	read_plist() { /usr/libexec/PlistBuddy -c "Print :$1" "$plist" 2>/dev/null || true; }
	[[ "$( read_plist CFBundleIdentifier )" == "$id" ]] || fail "$name: bundle id is '$( read_plist CFBundleIdentifier )'"
	[[ "$( read_plist CFBundleExecutable )" == "$name" ]] || fail "$name: CFBundleExecutable is wrong"
	[[ "$( read_plist CFBundlePackageType )" == "BNDL" ]] || fail "$name: CFBundlePackageType is not BNDL"
	[[ "$( read_plist CFBundleVersion )" == "$declared" ]] || fail "$name: plist version != CMakeLists $declared"
	codesign --force --sign - --timestamp=none "$bundle" >/dev/null 2>&1 || fail "$name: could not be ad-hoc signed"
	codesign --verify --deep --strict "$bundle" >/dev/null 2>&1 || fail "$name: the ad-hoc signature does not verify"
	echo "ok   $name: $arches, plugMain exported, $id, BNDL, v$declared, ad-hoc signed and verified"
	# What a host reads: id, name, type. The FFGL name field is char[16] and not
	# null-terminated, so only something reading it back as a host does notices
	# a truncation -- and "SW Sidereal Over" is exactly sixteen.
	if [[ -x "$OXBOW" ]]; then
		local probe; probe="$( "$OXBOW" probe "$bundle" 2>&1 || true )"
		printf '%s\n' "$probe" | sed -n '1,3p' | sed 's/^/   /'
		grep -q "id:          $ffid" <<<"$probe" || fail "oxbow did not read the id $ffid"
		grep -q "name:        $display\$" <<<"$probe" || fail "oxbow did not read the name '$display'"
		grep -q "type:        $kind" <<<"$probe" || fail "oxbow did not read the type as $kind"
		local selftest; selftest="$( "$OXBOW" selftest "$bundle" 2>&1 || true )"
		grep -q "selftest:    PASS" <<<"$selftest" || { printf '%s\n' "$selftest" | tail -5; fail "oxbow selftest failed on $name"; }
		echo "ok   a host reads $display $ffid $kind, and oxbow selftest renders through it"
	else
		echo "   skipped: no oxbow at $OXBOW (set OXBOW=...)"
	fi
}
check_bundle "Sidereal" "com.stoatworks.ffgl.sidereal" "SW Sidereal" "SD01" "source"
check_bundle "Sidereal Over" "com.stoatworks.ffgl.sidereal.over" "SW Sidereal Over" "SD02" "effect"

#---------------------------------------------------------------------------
step "Checks (this Mac's GPU)"
#---------------------------------------------------------------------------
# Every claim the README makes, in the order the README makes them. Each picture
# check runs at 1280x720 and 320x180 itself, except psf (1920x1080 and
# 3840x2160: the core is under a pixel at CI's raster) and spikes (1280x720:
# a spike's 1 / r^2 needs a few dozen pixels); AGENTS.md says why, check by check.
# Then the host's side: GL state, the constructor and the log folder (--diag
# must be its process's first InitGL, which running each check on its own
# gives it), Resolume's millisecond clock paced on the wall, the events' clock,
# and what moving Seed costs.
CHECKS="photons strata psf spikes reddening parallax lens echo meteor state resize alpha targets glstate diag hostclock events seedsweep"
for check in $CHECKS hardness extinction cosmology supernova meteorcurve palette names; do
	if out=$( "$SDTEST" --$check 2>&1 ); then
		printf '   ok   sdtest --%s: %s checks\n' "$check" "$( printf '%s\n' "$out" | grep -c '^  ok' )"
	else
		printf '%s\n' "$out" | grep -E 'FAIL' | sed 's/^/      /'
		fail "sdtest --$check"
	fi
done

#---------------------------------------------------------------------------
step "Software renderer (CI's, at 320x180)"
#---------------------------------------------------------------------------
# The photon budget, the zones, the reddening, the parallax and the Over's
# alpha on Apple's software renderer, which is what a GPU-less CI runner falls
# back to: 20-80 s each here.
SOFTWARE="photons strata reddening parallax alpha"
for check in $SOFTWARE; do
	if out=$( SDTEST_RENDERER=software "$SDTEST" --$check --size 320x180 2>&1 ); then
		printf '   ok   sdtest --%s (software): %s checks\n' "$check" "$( printf '%s\n' "$out" | grep -c '^  ok' )"
	else
		printf '%s\n' "$out" | grep -E 'FAIL' | sed 's/^/      /'
		fail "sdtest --$check on the software renderer -- run: SDTEST_RENDERER=software $SDTEST --$check --size 320x180"
	fi
done

#---------------------------------------------------------------------------
step "Offline (what CI runs)"
#---------------------------------------------------------------------------
"$SDTEST" --offline >/dev/null || fail "sdtest --offline"
echo "ok   sdtest --offline"

#---------------------------------------------------------------------------
step "Pipe"
#---------------------------------------------------------------------------
# The fleet's --pipe frame format, which a video renders through, for both
# plugins. Two and a half frames in must be exactly two out and a clean exit --
# a partial frame is the end of the stream, never a frame -- --film N must be N
# frames, a cue naming no parameter and a --set that is not a number or an
# option must be refused, and a reader that hangs up must end the run with
# exit 1, not SIGPIPE's silent 141.
frame=$(( 64 * 36 * 4 ))
raw=$( mktemp ); cues=$( mktemp ); out=$( mktemp )
for flavour in "" "--over"; do
	label=${flavour:-source}
	head -c $(( frame * 5 / 2 )) /dev/zero > "$raw"
	status=0
	"$SDTEST" $flavour --pipe --size 64x36 < "$raw" > "$out" 2>/dev/null || status=$?
	got=$( wc -c < "$out" | tr -d ' ' )
	[[ "$status" -eq 0 && "$got" == "$(( frame * 2 ))" ]] \
		|| fail "$label: 2.5 frames in gave $got bytes out (want $(( frame * 2 ))), exit $status"
	status=0
	"$SDTEST" $flavour --film 3 --size 64x36 > "$out" 2>/dev/null || status=$?
	got=$( wc -c < "$out" | tr -d ' ' )
	[[ "$status" -eq 0 && "$got" == "$(( frame * 3 ))" ]] || fail "$label: --film 3 gave $got bytes, exit $status"
	# Read from a file, not a pipe: a writer killed by SIGPIPE would fail the
	# pipeline whatever sdtest did, and the refusal would pass for the wrong reason.
	printf '0 No Such Control 0.5\n' > "$cues"
	status=0
	"$SDTEST" $flavour --pipe --size 64x36 --script "$cues" < "$raw" >/dev/null 2>&1 || status=$?
	[[ "$status" -eq 2 ]] || fail "$label: a cue naming no parameter gave exit $status, not 2"
	status=0
	"$SDTEST" $flavour --film 1 --size 64x36 --set "Target=Nowhere" >/dev/null 2>&1 || status=$?
	[[ "$status" -eq 2 ]] || fail "$label: --set 'Target=Nowhere' (no such option) gave exit $status, not 2"
	status=0
	"$SDTEST" $flavour --film 1 --size 64x36 --set "Target=Cosmic Cliffs" >/dev/null 2>&1 || status=$?
	[[ "$status" -eq 0 ]] || fail "$label: --set 'Target=Cosmic Cliffs' (an option by name) gave exit $status"
	head -c $(( frame * 20 )) /dev/zero > "$raw"
	set +e
	"$SDTEST" $flavour --pipe --size 64x36 < "$raw" 2>/dev/null | head -c 1 >/dev/null
	s1=${PIPESTATUS[0]}
	"$SDTEST" $flavour --film 20 --size 64x36 2>/dev/null | head -c 1 >/dev/null
	s2=${PIPESTATUS[0]}
	set -e
	[[ "$s1" -eq 1 && "$s2" -eq 1 ]] || fail "$label: a closed stdout gave exit $s1 (--pipe), $s2 (--film), not 1"
	echo "ok   $label: 2.5 frames in, exactly 2 out; --film 3 is 3; a bad cue and a bad option refused (exit 2); | head -c 1 exits 1, not 141"
done
rm -f "$raw" "$cues" "$out"

#---------------------------------------------------------------------------
step "Repeat draws"
#---------------------------------------------------------------------------
# Resolume draws each instant two or more times (preview, output, thumbnails)
# with SetTime repeating the same time. Anything stepped per call rather than
# per elapsed time would run fast and make the three disagree. The same film
# with every frame drawn once and three times at one host time, both plugins,
# with everything that moves moving -- drift, flow, fly, a meteor shower, a
# pressed meteor and a supernova -- must be the same bytes.
cues=$( mktemp ); once=$( mktemp ); thrice=$( mktemp )
printf '10 Fire Meteor 1\n11 Fire Meteor 0\n20 Supernova 1\n21 Supernova 0\n' > "$cues"
for flavour in "" "--over"; do
	label=${flavour:-source}
	args=( $flavour --film 120 --size 160x90 --script "$cues" --set "Target=Gen Starfield" --set "Meteors=1" --set "Drift=1"
	       --set "Flow=1" --set "Fly=0.5" --set "SN Speed=1" )
	"$SDTEST" "${args[@]}" > "$once" 2>/dev/null || fail "$label: the film drawn once did not render"
	"$SDTEST" "${args[@]}" --repeat 3 > "$thrice" 2>/dev/null || fail "$label: the film drawn three times did not render"
	frame=$(( 160 * 90 * 4 ))
	cmp -s <( head -c "$frame" "$once" ) <( tail -c "$frame" "$once" ) && fail "$label: the film's first and last frames are the same: nothing moved"
	cmp -s "$once" "$thrice" || fail "$label: 120 frames drawn three times each are not the frames drawn once ($( cmp "$once" "$thrice" | head -1 ))"
	echo "ok   $label: 120 frames, each drawn once and three times at one host time, the same $( wc -c < "$once" | tr -d ' ' ) bytes"
done
rm -f "$cues" "$once" "$thrice"

#---------------------------------------------------------------------------
step "Negative controls"
#---------------------------------------------------------------------------
# Every check above, against a model that is deliberately wrong, required to
# FAIL. A check that cannot fail is not a check.
if out=$( "$SDTEST" --negative 2>&1 ); then
	printf '%s\n' "$out" | grep -E '^negative controls' | sed 's/^/   /'
else
	printf '%s\n' "$out" | grep -E 'PASSED against' | sed 's/^/      /'
	fail "a negative control went undetected"
fi

#---------------------------------------------------------------------------
step "Mutants"
#---------------------------------------------------------------------------
tools/mutate.sh | grep -E '^== mutant|^   (ok|FAIL)|^mutants' || fail "a mutant survived"

#---------------------------------------------------------------------------
step "Dead controls"
#---------------------------------------------------------------------------
# The only thing that catches a uniform whose name does not match the C++.
python3 tools/sweep.py --build "$BUILD" || fail "a dead control"

#---------------------------------------------------------------------------
step "Arena presets"
#---------------------------------------------------------------------------
# The XML compiled into both plugins (presets/arena/**.xml) must be what
# presets/arena.json says, built by the fleet kit in
# stoatworks-backend/resolume-presets. The kit lives outside this repo, so a
# machine without the backend checkout skips the check.
KIT="${ARENA_PRESETS_KIT:-$HOME/Projects/infrastructure/stoatworks-backend/resolume-presets/arena_presets.py}"
if [[ ! -f "$KIT" ]]; then
	printf '   skipped: no kit at %s -- presets/arena/**.xml is UNCHECKED\n' "$KIT"
elif python3 "$KIT" build . --check >/dev/null 2>&1; then
	printf '   ok   presets/arena/**.xml agrees with presets/arena.json\n'
else
	fail "presets/arena/**.xml is stale: run $KIT build ."
fi


#---------------------------------------------------------------------------
step "Cost"
#---------------------------------------------------------------------------
"$SDTEST" --bench

printf '\n\033[32mall green\033[0m\n'
