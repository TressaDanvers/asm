#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")"
build-script-arg "$@"

PREFIX=${PREFIX:-/usr/local}

command -v shasum >/dev/null || err-fatal tool "shasum not found"

sha256_of() {
  s=$(shasum -a 256 < "$1")
  printf %s "${s%% *}"
}

emit_a() {
  hex=$(LC_ALL=C sed 's/#.*//' | LC_ALL=C tr -cd '0-9A-Fa-f')
  [ $((${#hex} % 2)) -eq 0 ] || hex="$hex"0
  while [ -n "$hex" ]; do
    printf %b "\\0$(printf %03o "0x${hex%"${hex#??}"}")"
    hex=${hex#??}
  done
}

emit_b() {
  hex=$(LC_ALL=C awk '{ sub(/#.*/, ""); print }' | LC_ALL=C tr -cd '0-9A-Fa-f')
  [ $((${#hex} % 2)) -eq 0 ] || hex="$hex"0
  printf %s "$hex" | LC_ALL=C awk -v h=0123456789abcdef '{
    $0 = tolower($0)
    for (i = 1; i <= length; i += 2)
      printf "%c", 16 * index(h, substr($0, i, 1)) + index(h, substr($0, i + 1, 1)) - 17
  }'
}

with_runtime() {
  root=$1 platform=$2 tool=$3
  shift 3
  "$tool" "$@" "$root"/util-*.asm "$root/platform/$platform/io.asm" "$root/platform/$platform/mem.asm" \
    "$root/platform/$platform/name.asm" "$root/arch/amd64/name.asm"
}

with_asm_library() {
  root=$1 platform=$2 tool=$3
  shift 3
  with_runtime "$root" "$platform" "$tool" "$@" "$root"/libasm/*.asm "$root"/libgen/*.asm \
    "$root/arch/amd64/pack.asm" "$root/arch/amd64/encode.asm" \
    "$root/platform/linux/elf.asm" "$root/platform/nt/pe.asm"
}

with_disasm_library() {
  root=$1 platform=$2 tool=$3
  shift 3
  with_asm_library "$root" "$platform" "$tool" "$@" "$root"/libdasm/*.asm "$root/arch/amd64/decode.asm"
}

SRC_SHA=bab3dad407d0bc0ff6f980b76ca12803dfd1bd743b807952736d21f19e3f28f4
BIN_SHA=de53740bbb79940b4cd67dd7913119b43ece00f79a36da1e39f06d6499fe1319

case "${1:-}" in
  "")
    mkdir -p build/stages build/bootstrap build/symbols/linux || err-fatal build directories
    bootstrap=$(pwd)/build/bootstrap
    info build build/bootstrap/emit-bootstrap-1-a
    emit_a < src/bootstrap/emit-linux-amd64.hex > build/bootstrap/emit-bootstrap-1-a || err-fatal build emit bootstrap 1-a
    chmod +x build/bootstrap/emit-bootstrap-1-a || err-fatal build emit bootstrap 1-a
    info build build/bootstrap/emit-bootstrap-2-a
    build/bootstrap/emit-bootstrap-1-a < src/bootstrap/emit-linux-amd64.hex > build/bootstrap/emit-bootstrap-2-a \
      || err-fatal build emit bootstrap 2-a
    chmod +x build/bootstrap/emit-bootstrap-2-a || err-fatal build emit bootstrap 2-a
    info build build/bootstrap/emit-bootstrap-1-b
    emit_b < src/bootstrap/emit-linux-amd64.hex > build/bootstrap/emit-bootstrap-1-b || err-fatal build emit bootstrap 1-b
    chmod +x build/bootstrap/emit-bootstrap-1-b || err-fatal build emit bootstrap 1-b
    info build build/bootstrap/emit-bootstrap-2-b
    build/bootstrap/emit-bootstrap-1-b < src/bootstrap/emit-linux-amd64.hex > build/bootstrap/emit-bootstrap-2-b \
      || err-fatal build emit bootstrap 2-b
    chmod +x build/bootstrap/emit-bootstrap-2-b || err-fatal build emit bootstrap 2-b
    pass build emit bootstrap
    info build build/bootstrap/asm
    build/bootstrap/emit-bootstrap-2-b < src/bootstrap/asm-linux-amd64.hex > build/bootstrap/asm || err-fatal build tool asm
    chmod +x build/bootstrap/asm || err-fatal build tool asm
    info build build/bootstrap/res
    build/bootstrap/asm < src/bootstrap/res-linux-amd64.asm > build/bootstrap/res || err-fatal build tool res
    chmod +x build/bootstrap/res || err-fatal build tool res
    info build build/stages/asm-bootstrap
    printf '#!/usr/bin/env sh\n%s/res | %s/asm\n' "$bootstrap" "$bootstrap" > build/stages/asm-bootstrap || err-fatal build asm bootstrap
    chmod +x build/stages/asm-bootstrap || err-fatal build asm bootstrap
    pass build asm bootstrap
    info build build/stages/asm-stage-1
    with_asm_library src linux cat src/platform/linux/start.asm src/asm.asm \
      | build/stages/asm-bootstrap > build/stages/asm-stage-1 || err-fatal build asm stage 1
    [ -s build/stages/asm-stage-1 ] || err-fatal build asm stage 1
    chmod +x build/stages/asm-stage-1 || err-fatal build asm stage 1
    info build build/stages/asm-stage-2
    with_asm_library src linux build/stages/asm-stage-1 src/platform/linux/start.asm src/asm.asm \
      --symbols build/symbols/linux/asm.sym -o build/stages/asm-stage-2 || err-fatal build asm stage 2
    info build build/stages/asm-stage-3
    with_asm_library src linux build/stages/asm-stage-2 src/platform/linux/start.asm src/asm.asm \
      -o build/stages/asm-stage-3 || err-fatal build asm stage 3
    pass build asm stage 1 2 3
    info build build/stages/disasm-stage-1
    with_disasm_library src linux build/stages/asm-stage-2 src/platform/linux/start.asm src/disasm.asm \
      --symbols build/symbols/linux/disasm.sym -o build/stages/disasm-stage-1 || err-fatal build disasm stage 1
    pass build disasm stage 1
    info build build/stages/emit-stage-1
    with_runtime src linux build/stages/asm-stage-2 src/platform/linux/start.asm src/emit.asm \
      --symbols build/symbols/linux/emit.sym -o build/stages/emit-stage-1 || err-fatal build emit stage 1
    pass build emit stage 1
    info build build/stages/dump-stage-1
    with_runtime src linux build/stages/asm-stage-2 src/platform/linux/start.asm src/dump.asm \
      --symbols build/symbols/linux/dump.sym -o build/stages/dump-stage-1 || err-fatal build dump stage 1
    pass build dump stage 1
    ;;
  deploy)
    umask 022
    [ -f build/stages/asm-stage-2 ] || err-fatal deploy project is not built
    [ -f build/stages/disasm-stage-1 ] || err-fatal deploy project is not built
    [ -f build/stages/emit-stage-1 ] || err-fatal deploy project is not built
    [ -f build/stages/dump-stage-1 ] || err-fatal deploy project is not built
    mkdir -p "$PREFIX/bin" || err-fatal deploy "$PREFIX/bin"
    info deploy asm
    cp build/stages/asm-stage-2 "$PREFIX/bin/asm" || err-fatal deploy "$PREFIX/bin/asm"
    chmod 755 "$PREFIX/bin/asm" || err-fatal deploy "$PREFIX/bin/asm"
    mkdir -p "$PREFIX/share/man/man1" || err-fatal deploy "$PREFIX/share/man/man1"
    info deploy asm.1
    cp doc/asm.1 "$PREFIX/share/man/man1/asm.1" || err-fatal deploy "$PREFIX/share/man/man1/asm.1"
    chmod 644 "$PREFIX/share/man/man1/asm.1" || err-fatal deploy "$PREFIX/share/man/man1/asm.1"
    mkdir -p "$PREFIX/share/doc/asm" || err-fatal deploy "$PREFIX/share/doc/asm"
    info deploy example.asm
    cp doc/example.asm "$PREFIX/share/doc/asm/example.asm" || err-fatal deploy "$PREFIX/share/doc/asm/example.asm"
    chmod 644 "$PREFIX/share/doc/asm/example.asm" || err-fatal deploy "$PREFIX/share/doc/asm/example.asm"
    info deploy disasm
    cp build/stages/disasm-stage-1 "$PREFIX/bin/disasm" || err-fatal deploy "$PREFIX/bin/disasm"
    chmod 755 "$PREFIX/bin/disasm" || err-fatal deploy "$PREFIX/bin/disasm"
    info deploy disasm.1
    cp doc/disasm.1 "$PREFIX/share/man/man1/disasm.1" || err-fatal deploy "$PREFIX/share/man/man1/disasm.1"
    chmod 644 "$PREFIX/share/man/man1/disasm.1" || err-fatal deploy "$PREFIX/share/man/man1/disasm.1"
    mkdir -p "$PREFIX/share/doc/disasm" || err-fatal deploy "$PREFIX/share/doc/disasm"
    info deploy example.elf
    cp doc/example.elf "$PREFIX/share/doc/disasm/example.elf" || err-fatal deploy "$PREFIX/share/doc/disasm/example.elf"
    chmod 644 "$PREFIX/share/doc/disasm/example.elf" || err-fatal deploy "$PREFIX/share/doc/disasm/example.elf"
    info deploy example.sym
    cp doc/example.sym "$PREFIX/share/doc/disasm/example.sym" || err-fatal deploy "$PREFIX/share/doc/disasm/example.sym"
    chmod 644 "$PREFIX/share/doc/disasm/example.sym" || err-fatal deploy "$PREFIX/share/doc/disasm/example.sym"
    info deploy emit
    cp build/stages/emit-stage-1 "$PREFIX/bin/emit" || err-fatal deploy "$PREFIX/bin/emit"
    chmod 755 "$PREFIX/bin/emit" || err-fatal deploy "$PREFIX/bin/emit"
    info deploy emit.1
    cp doc/emit.1 "$PREFIX/share/man/man1/emit.1" || err-fatal deploy "$PREFIX/share/man/man1/emit.1"
    chmod 644 "$PREFIX/share/man/man1/emit.1" || err-fatal deploy "$PREFIX/share/man/man1/emit.1"
    mkdir -p "$PREFIX/share/doc/emit" || err-fatal deploy "$PREFIX/share/doc/emit"
    info deploy example.hex
    cp doc/example.hex "$PREFIX/share/doc/emit/example.hex" || err-fatal deploy "$PREFIX/share/doc/emit/example.hex"
    chmod 644 "$PREFIX/share/doc/emit/example.hex" || err-fatal deploy "$PREFIX/share/doc/emit/example.hex"
    info deploy dump
    cp build/stages/dump-stage-1 "$PREFIX/bin/dump" || err-fatal deploy "$PREFIX/bin/dump"
    chmod 755 "$PREFIX/bin/dump" || err-fatal deploy "$PREFIX/bin/dump"
    info deploy dump.1
    cp doc/dump.1 "$PREFIX/share/man/man1/dump.1" || err-fatal deploy "$PREFIX/share/man/man1/dump.1"
    chmod 644 "$PREFIX/share/man/man1/dump.1" || err-fatal deploy "$PREFIX/share/man/man1/dump.1"
    mkdir -p "$PREFIX/share/doc/dump" || err-fatal deploy "$PREFIX/share/doc/dump"
    info deploy example.txt
    cp doc/example.txt "$PREFIX/share/doc/dump/example.txt" || err-fatal deploy "$PREFIX/share/doc/dump/example.txt"
    chmod 644 "$PREFIX/share/doc/dump/example.txt" || err-fatal deploy "$PREFIX/share/doc/dump/example.txt"
    ;;
  check)
    [ -f build/stages/asm-stage-3 ] || err-fatal check project is not built
    [ -f build/stages/disasm-stage-1 ] || err-fatal check project is not built
    [ -f build/stages/emit-stage-1 ] || err-fatal check project is not built
    [ -f build/stages/dump-stage-1 ] || err-fatal check project is not built
    check-sh build.sh
    info check sha256 src/bootstrap/emit-linux-amd64.hex
    [ "$(sha256_of src/bootstrap/emit-linux-amd64.hex)" = "$SRC_SHA" ] || err-fatal check checksum
    info check sha256 build/bootstrap/emit-bootstrap-2-b
    [ "$(sha256_of build/bootstrap/emit-bootstrap-2-b)" = "$BIN_SHA" ] || err-fatal check checksum
    info check emit-bootstrap-2-a == emit-bootstrap-2-b
    cmp -s build/bootstrap/emit-bootstrap-2-a build/bootstrap/emit-bootstrap-2-b \
      || err-fatal check emit-bootstrap-2-a != emit-bootstrap-2-b
    info check sha256 build/stages/asm-stage-2
    hash_a=$(sha256_of build/stages/asm-stage-2) || err-fatal check checksum
    info check sha256 build/stages/asm-stage-3
    hash_b=$(sha256_of build/stages/asm-stage-3) || err-fatal check checksum
    info check asm-stage-2 == asm-stage-3
    [ "$hash_a" = "$hash_b" ] || err-fatal check asm-stage-2 != asm-stage-3
    mkdir -p build/dump || err-fatal check build/dump
    for file in doc/example.txt build/stages/dump-stage-1; do
      info check round trip "$file"
      build/stages/dump-stage-1 "$file" -o build/dump/check.hex || err-fatal check dump "$file"
      build/stages/emit-stage-1 build/dump/check.hex -o build/dump/check.bin || err-fatal check emit "$file"
      cmp -s "$file" build/dump/check.bin || err-fatal check round trip differs "$file"
    done
    rm -rf build/dump || err-fatal check build/dump
    pass check emit, dump
    set --
    for file in test/*.asm; do
      case $file in
        test/test.asm | test/cleanup.asm | test/asm-test.asm | test/disasm-test.asm | test/rt-*.asm) ;;
        *) set -- "$@" "$file" ;;
      esac
    done
    mkdir -p build/tests || err-fatal check build/tests
    info build build/tests/asm
    with_asm_library src linux build/stages/asm-stage-2 test/platform/linux/header.asm test/test.asm "$@" \
      test/cleanup.asm test/asm-test.asm -o build/tests/asm \
      || err-fatal check build/tests/asm
    info check build/tests/asm
    build/tests/asm
    pass check asm
    info check localized round trip build/stages/disasm-stage-1
    mkdir -p build/disasm || err-fatal check build/disasm
    build/stages/disasm-stage-1 build/stages/disasm-stage-1 --localized -o build/disasm/check.asm || err-fatal check disasm localized
    build/stages/asm-stage-2 build/disasm/check.asm -o build/disasm/check.bin || err-fatal check asm localized
    cmp -s build/stages/disasm-stage-1 build/disasm/check.bin || err-fatal check localized round trip differs
    info check symbolized round trip build/stages/disasm-stage-1
    rm -rf build/disasm/check || err-fatal check build/disasm/check
    build/stages/disasm-stage-1 build/stages/disasm-stage-1 build/symbols/linux/disasm.sym -d build/disasm/check || err-fatal check disasm symbolized
    with_disasm_library build/disasm/check linux build/stages/asm-stage-2 build/disasm/check/platform/linux/start.asm \
      build/disasm/check/disasm.asm -o build/disasm/check.bin || err-fatal check asm symbolized
    cmp -s build/stages/disasm-stage-1 build/disasm/check.bin || err-fatal check symbolized round trip differs
    rm -rf build/disasm || err-fatal check build/disasm
    info build build/tests/disasm
    with_disasm_library src linux build/stages/asm-stage-2 test/platform/linux/header.asm test/test.asm test/rt-*.asm \
      test/cleanup.asm test/asm-test.asm test/disasm-test.asm -o build/tests/disasm \
      || err-fatal check build/tests/disasm
    info check build/tests/disasm
    build/tests/disasm
    pass check disasm
    ;;
  clean)
    info clean asm
    rm -rf build || err-fatal clean build
    ;;
esac
