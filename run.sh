#!/bin/sh
# Builds and runs a program of the port with the Atmos compiler.
#
#   ./run.sh [file.atm] [args]      (default: main.atm)
#
# Environment:
#   ATMOS        the compiler, ia-atmos/lang (default: ../lang/atmos,
#                ../ceu-atmos/atmos, its former name, or `atmos`)
#   ATMOS_ASAN=1 builds with the address sanitizer
#   FLARE_DATA   the directory with the folder `mods` of the original
#                (default: ../flare-orig/data, made by tools/bench/setup.sh)
#   ENV_SDL      the checkout of ia-atmos/env-sdl, at the commit of
#                env-sdl.txt (default: ../env-sdl, as main.cfg)
#
# A program with a .cfg beside it (main.atm: main.cfg) takes its
# environment from it; the others (the tests, the tools) are given
# --env=$ENV_SDL/. The normal run of the game needs none of this:
# `atmos main`.
#
# The test variables of the patched original are converted to those of
# env-sdl: FLARE_FRAMES, FLARE_SHOT, FLARE_INPUT (tools/env-input.sh), and
# FLARE_MUTE. FLARE_SEED and FLARE_TRACE are the port's. FLARE_FAST is the
# test mode (no sleep between frames), on with FLARE_FRAMES.

ROOT=$(cd "$(dirname "$0")" && pwd)

if [ -z "$ATMOS" ]; then
	if [ -x "$ROOT/../lang/atmos" ]; then
		ATMOS="$ROOT/../lang/atmos"
	elif [ -x "$ROOT/../ceu-atmos/atmos" ]; then
		ATMOS="$ROOT/../ceu-atmos/atmos"
	else
		ATMOS=atmos
	fi
fi

export FLARE_DATA="${FLARE_DATA:-$ROOT/../flare-orig/data}"

ENV_SDL=$(cd "${ENV_SDL:-$ROOT/../env-sdl}" && pwd) || exit 1
WANT=$(sed -n '1p' "$ROOT/env-sdl.txt")
HAVE=$(git -C "$ENV_SDL" rev-parse HEAD 2>/dev/null)
case "$HAVE" in
	"$WANT"*) ;;
	*) echo "run.sh : env-sdl at ${HAVE:-?}, not at $WANT (env-sdl.txt)" >&2 ;;
esac

TMPIN=""
if [ -n "$FLARE_FRAMES" ]; then
	export SDL_ATM_FRAMES="$FLARE_FRAMES"
fi
if [ -n "$FLARE_SHOT" ]; then
	export SDL_ATM_SHOT="$FLARE_SHOT"
fi
if [ -n "$FLARE_MUTE" ]; then
	export SDL_ATM_MUTE=1
fi
if [ -n "$FLARE_INPUT" ]; then
	TMPIN=$(mktemp)
	"$ROOT/tools/env-input.sh" "$FLARE_INPUT" "$TMPIN"
	export SDL_ATM_KEYS="@$TMPIN.keys" SDL_ATM_MOUSE="@$TMPIN.mouse"
fi

FILE=${1:-main.atm}
[ $# -gt 0 ] && shift

# a program with no .cfg: the environment and pin off, as main.cfg (#25)
ENVOPT="--env=$ENV_SDL/"
if [ -f "$ROOT/${FILE%.atm}.cfg" ]; then
	ENVOPT=""
else
	export ATMOS_PIN="${ATMOS_PIN:-off}"
fi
export ATMOS_CFLAGS="${ATMOS_CFLAGS:--O2} -I$ROOT"

cd "$ROOT" && "$ATMOS" $ENVOPT "$FILE" "$@"
RET=$?
[ -n "$TMPIN" ] && rm -f "$TMPIN" "$TMPIN.keys" "$TMPIN.mouse"
exit $RET
