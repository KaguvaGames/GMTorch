#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMTorch.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMTorch/source/GMTorch_gml/extensions/GMTorch/source; O=/tmp/gmtorch_wasm; rm -rf $O; mkdir -p $O; cd $O
export F="-std=c++17 -O2 -DNDEBUG -DGTO_WEB -fno-exceptions -fno-rtti -ffunction-sections -fdata-sections -Wall -Wextra -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
ls $S/src/core/*.cpp $S/src/native/*.cpp $S/src/platform/*_web.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ $F -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMTorchInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ -O2 *.o -o GMTorch.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=1MB -sSTACK_SIZE=128KB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=1 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMTorch.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmtorch_wasm/GMTorch.wasm _work/web/
python tools/web/make_web.py _work/web/GMTorch.wasm
python tools/web/make_web.py --yy
