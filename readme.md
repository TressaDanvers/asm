# asm
asm is a machine-instruction assembler built for a [reduced instruction set](doc/isa.md) over amd64.

## build
**requirements:**\
[sh-utils](https://github.com/TressaDanvers/sh-utils)\
[shasum](https://perldoc.perl.org/shasum)

**instructions:**\
The build pipeline is the standard sh-utils pipeline, and it has definitions for `build`, `check`, `deploy`, and `clean`.

## usage
```
  asm [options] file...

examples:
  asm input.asm -o output.bin
  asm --hex input.asm

options:
  --hex              Assemble only, do not emit.
  --resolve          Resolve names only, do not assemble.
  --no-packing       Do not pack instructions.
  --symbols <file>   Place resolved names into <file>.
  -o <file>          Place the output into <file>.
  -d <dir>           Place the output files into <dir>.
  --help             Show this help.
  --version          Show the version.
```

# disasm
disasm is a disassembler for rasm machine-assembly. It forms an automorphism with asm if provided symbol files.

## usage
```
  disasm [options] file [symbols]

examples:
  disasm input.bin symbols.sym -d output
  disasm input.bin --localized -o output.asm

options:
  --localized  Disassemble only, do not symbolize.
  -d <dir>     Place the output files into <dir>.
  -o <file>    Place the output into <file>.
  --help       Show this help.
  --version    Show the version.
```

# emit
emit is a hex-binary emitter written in both hex and amd64 machine-assembly.

## usage
```
  emit [options] file...

examples:
  emit input.hex -o output.bin
  emit input.hex

options:
  -o <file>   Place the output into <file>.
  --help      Show this help.
  --version   Show the version.
```

# dump
dump is a binary-hex dump program which produces lines of hex bytes followed by the source chars. It forms an automorphism with emit.

## usage
```
  dump [options] file...

examples:
  dump input.bin -o output.hex
  dump input.bin

options:
  -o <file>   Place the output into <file>.
  --help      Show this help.
  --version   Show the version.
```
