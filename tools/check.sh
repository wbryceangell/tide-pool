#!/usr/bin/env bash
# One command for every check a card or merge runs. From the repo root, in Git Bash:
#
#   tools/check.sh                       import twice, the GUT suite, the real start check, the folder guard
#   tools/check.sh -t test_thing.gd      the same, but only that test script (verdict says "partial")
#   tools/check.sh --twice               the GUT suite twice (merges; catches flaky tests)
#   tools/check.sh --export              also the Windows release export to build/windows/, then a headless
#                                        start of the exported .exe
#   tools/check.sh --shot <scene> <png>  also a windowed screenshot of a scene, for the maker and the human
#
# Prints one line per step and only the lines that matter. Full logs land in build/check/.
# The last line is the verdict: "check: PASS" or "check: FAIL (<steps>)". Exit code 0 on PASS.
set -u

GODOT="${GODOT:-/c/Godot/Godot_v4.7.2-stable_win64_console.exe}"
OUT=build/check
NOISE='ObjectDB instances were leaked at exit|resources still in use at exit|WASAPI|GetBufferSize error'
mkdir -p "$OUT"

twice=0; export_win=0; select=; shot_scene=; shot_png=
while [ "$#" -gt 0 ]; do
	case "$1" in
		-t) select="$2"; shift ;;
		--twice) twice=1 ;;
		--export) export_win=1 ;;
		--shot) shot_scene="$2"; shot_png="$3"; shift 2 ;;
		*) echo "check: unknown option $1"; exit 2 ;;
	esac
	shift
done

failed=()
fail() { failed+=("$1"); }
# Real errors in a log: ERROR or SCRIPT ERROR lines that aren't known shutdown noise.
errors() { grep -E 'SCRIPT ERROR|^ERROR|Parse Error' "$1" | grep -vE "$NOISE" | head -8; }
step() {
	local name="$1" log="$2" errs
	errs=$(errors "$log")
	if [ -n "$errs" ]; then echo "$name: FAIL (log: $log)"; echo "$errs"; fail "$name"; else echo "$name: ok"; fi
}

# Import twice: the first can report files that aren't imported yet.
"$GODOT" --headless --path . --import > "$OUT/import1.log" 2>&1
"$GODOT" --headless --path . --import > "$OUT/import.log" 2>&1
step import "$OUT/import.log"

run_gut() {
	local log="$1"; local args=(-gdir=res://game -ginclude_subdirs)
	[ -n "$select" ] && args+=(-gselect="$select")
	"$GODOT" --headless --path . -s addons/gut/gut_cmdln.gd -gexit "${args[@]}" > "$log" 2>&1
	local code=$?
	local summary; summary=$(grep -E '^(Passing|Failing|Risky|Pending) Tests|^Tests +[0-9]|^Asserts' "$log" | tr -s ' ' | paste -sd ';' -)
	if [ $code -ne 0 ] || grep -q '\[Failed\]' "$log" || [ -n "$(errors "$log")" ]; then
		echo "tests: FAIL (log: $log) $summary"
		grep -B1 -A2 '\[Failed\]' "$log" | head -20
		errors "$log"
		fail tests
	else
		echo "tests: ok $summary"
	fi
}
run_gut "$OUT/gut.log"
[ "$twice" -eq 1 ] && run_gut "$OUT/gut2.log"

# Real start: the main scene runs for 240 frames headless with no errors.
if [ -f game/pool/pool.tscn ]; then
	"$GODOT" --headless --path . --quit-after 240 > "$OUT/start.log" 2>&1
	step start "$OUT/start.log"
else
	echo "start: skipped (no main scene yet: game/pool/pool.tscn)"
fi

# Folder guard: on a card branch, every changed file must sit in the card's folders.
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
case "$branch" in
	card/*)
		if node tools/checks/guard.js "$branch" > "$OUT/guard.log" 2>&1; then echo "guard: ok"
		else echo "guard: FAIL"; cat "$OUT/guard.log"; fail guard; fi ;;
esac

if [ -n "$shot_scene" ]; then
	"$GODOT" --path . -s tools/checks/screenshot.gd -- "$shot_scene" "$shot_png" > "$OUT/shot.log" 2>&1
	if [ -f "$shot_png" ] && [ -z "$(errors "$OUT/shot.log")" ]; then echo "shot: ok ($shot_png)"
	else echo "shot: FAIL (log: $OUT/shot.log)"; errors "$OUT/shot.log"; fail shot; fi
fi

if [ "$export_win" -eq 1 ]; then
	mkdir -p build/windows
	"$GODOT" --headless --path . --export-release "Windows Desktop" build/windows/TidePool.exe > "$OUT/export.log" 2>&1
	if [ ! -f build/windows/TidePool.exe ]; then
		echo "export: FAIL (log: $OUT/export.log)"; tail -5 "$OUT/export.log"; fail export
	else
		build/windows/TidePool.console.exe --headless --quit-after 240 > "$OUT/launch.log" 2>&1
		step export "$OUT/launch.log"
	fi
fi

if [ ${#failed[@]} -eq 0 ]; then
	if [ -n "$select" ]; then echo "check: PASS, partial"; else echo "check: PASS"; fi
	exit 0
fi
echo "check: FAIL (${failed[*]})"
exit 1
