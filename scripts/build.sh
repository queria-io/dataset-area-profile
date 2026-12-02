#!/usr/bin/env bash
# 地域類型のモデルの JSON をアセットとして入れる (main.py が data/assets に写す)
mkdir -p data/assets
export FDL_ASSETS="${FDL_ASSETS:-$PWD/data/assets}"
exec "$(dirname "$0")/../shared/scripts/build-fdl.sh" "$@"
