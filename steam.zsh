#!/bin/zsh
set -eu
exec /bin/zsh "${0:A:h}/patch.zsh" "${1:-}" run
