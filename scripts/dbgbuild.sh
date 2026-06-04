source "$(dirname "$0")/common.sh"
odin build src/run -debug -out=$OUT_DEBUG $GAME_COLLECTIONS
