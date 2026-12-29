movi esi :test-subheading
movi ebx :jump-distances-name
call :info
movi edx 01 00 00 00
movi esi :jump-distances-mnemonics

jump-distances-each-mnemonic:
loadb eax &rsi
or eax eax
je :jump-distances-done
movi edi :jump-distances-mnemonic
store &rdi esi
movi esi :jump-distances-cases
movi edi :jump-distances-case
store &rdi esi

jump-distances-each-case:
movi esi :jump-distances-case
load esi &rsi
loadb eax &rsi
or eax eax
je :jump-distances-cases-done
call :jump-distances-write-report
call :jump-distances-write-source
call :jump-distances-write-expected
call :jump-distances-write-expected
call :test-assemble
movi eax :jump-distances-report
movi ebx 78 00 00 00
call :test-compare
jmp :jump-distances-each-case

jump-distances-cases-done:
movi esi :jump-distances-mnemonic
load esi &rsi
call :test-skip-string
loadb ecx &rsi+01
add esi ecx
addi esi 02 00 00 00
jmp :jump-distances-each-mnemonic

jump-distances-done:
call :test-count-failure
jmp :jump-distances-end

jump-distances-write-report:
movi edi :jump-distances-report
movi esi :jump-distances-mnemonic
load esi &rsi
call :test-copy-string
movi eax 20 00 00 00
storeb &rdi al
add edi edx
movi esi :jump-distances-case
load esi &rsi
call :test-copy-string
xor eax eax
storeb &rdi al
add esi edx
movi edi :jump-distances-items
store &rdi esi
ret

jump-distances-write-source:
movi edi :test-source
movi esi :jump-distances-header
call :test-copy-string
movi esi :jump-distances-items
load esi &rsi
jmp :jump-distances-source-line-end
jump-distances-source-item:
loadb eax &rsi
or eax eax
je :jump-distances-source-written
cmpi eax 02 00 00 00
je :jump-distances-source-filler
cmpi eax 03 00 00 00
je :jump-distances-source-jump
loadb eax &rsi+01
storeb &rdi al
add edi edx
movi eax 3A 00 00 00
storeb &rdi al
add edi edx
addi esi 02 00 00 00
jmp :jump-distances-source-line-end
jump-distances-source-filler:
push rsi
movi esi :jump-distances-filler-start
call :test-copy-string
pop rsi
loadb ecx &rsi+01
movi eax 78 00 00 00
jump-distances-source-filler-byte:
storeb &rdi al
add edi edx
sub ecx edx
jne :jump-distances-source-filler-byte
movi eax 22 00 00 00
storeb &rdi al
add edi edx
addi esi 02 00 00 00
jmp :jump-distances-source-line-end
jump-distances-source-jump:
push rsi
movi esi :jump-distances-mnemonic
load esi &rsi
call :test-copy-string
movi eax 20 00 00 00
storeb &rdi al
add edi edx
movi eax 3A 00 00 00
storeb &rdi al
add edi edx
pop rsi
loadb eax &rsi+01
storeb &rdi al
add edi edx
addi esi 03 00 00 00
jump-distances-source-line-end:
movi eax 0A 00 00 00
storeb &rdi al
add edi edx
jmp :jump-distances-source-item
jump-distances-source-written:
xor eax eax
storeb &rdi al
add esi edx
movi edi :jump-distances-case
store &rdi esi
ret

jump-distances-write-expected:
movi esi :jump-distances-items
load esi &rsi
movi edi :test-expected
jump-distances-expected-item:
loadb eax &rsi
or eax eax
je :jump-distances-expected-written
cmpi eax 02 00 00 00
je :jump-distances-expected-filler
cmpi eax 03 00 00 00
je :jump-distances-expected-jump
call :jump-distances-label-slot
store &rbx edi
addi esi 02 00 00 00
jmp :jump-distances-expected-item
jump-distances-expected-filler:
loadb ecx &rsi+01
movi eax 78 00 00 00
jump-distances-expected-filler-byte:
storeb &rdi al
add edi edx
sub ecx edx
jne :jump-distances-expected-filler-byte
addi esi 02 00 00 00
jmp :jump-distances-expected-item
jump-distances-expected-jump:
loadb ebx &rsi+02
push rsi
movi esi :jump-distances-mnemonic
load esi &rsi
call :test-skip-string
loadb ecx &rsi
or ecx ecx
je :jump-distances-expected-long
or ebx ebx
jne :jump-distances-expected-long
storeb &rdi cl
add edi edx
pop rsi
call :jump-distances-label-slot
load eax &rbx
sub eax edi
sub eax edx
storeb &rdi al
add edi edx
addi esi 03 00 00 00
jmp :jump-distances-expected-item
jump-distances-expected-long:
loadb ecx &rsi+01
addi esi 02 00 00 00
call :test-copy-bytes
pop rsi
call :jump-distances-label-slot
load eax &rbx
sub eax edi
subi eax 04 00 00 00
store &rdi eax
addi edi 04 00 00 00
addi esi 03 00 00 00
jmp :jump-distances-expected-item
jump-distances-expected-written:
movi esi :test-expected-end
store &rsi edi
ret

jump-distances-label-slot:
loadb ebx &rsi+01
subi ebx 78 00 00 00
shl ebx 02
movi ecx :jump-distances-labels
add ebx ecx
ret

jump-distances-name:
db "jump-distances" 00

jump-distances-header:
db "elf 01 00 00 03 00 3E 00 00 00 00 00 00 00 00 00"
db " 00 00 00 00 01 00 00 00 07 00 00 00 00 00 00 00"
db " 00 00 00 00 00 00 00 00 00 00 00 00 00 56 10 00"
db " 00 00 00 00 00 10 00 00 00 00 00 00" 00

jump-distances-filler-start:
db "db " 22 00

jump-distances-mnemonics:
db "jmp" 00 EB 01 E9
db "call" 00 00 01 E8
db "je" 00 74 02 0F 84
db "jne" 00 75 02 0F 85
db "jl" 00 7C 02 0F 8C
db "jge" 00 7D 02 0F 8D
db "jle" 00 7E 02 0F 8E
db "jg" 00 7F 02 0F 8F
db "jb" 00 72 02 0F 82
db "jae" 00 73 02 0F 83
db "jbe" 00 76 02 0F 86
db "ja" 00 77 02 0F 87
db 00

jump-distances-cases:
db "forward 127" 00
db 03 "y" 00
db 02 7F
db 01 "y"
db 00
db "forward 128" 00
db 03 "y" 01
db 02 80
db 01 "y"
db 00
db "backward 128" 00
db 01 "x"
db 02 7E
db 03 "x" 00
db 00
db "backward 129" 00
db 01 "x"
db 02 7F
db 03 "x" 01
db 00
db "short through short" 00
db 03 "x" 00
db 02 7D
db 03 "y" 00
db 01 "x"
db 01 "y"
db 00
db "long through long" 00
db 03 "x" 01
db 02 7D
db 03 "y" 01
db 01 "x"
db 02 80
db 01 "y"
db 00
db "mutual short" 00
db 01 "x"
db 03 "y" 00
db 02 7C
db 03 "x" 00
db 01 "y"
db 00
db "mutual long" 00
db 01 "x"
db 03 "y" 01
db 02 7D
db 03 "x" 01
db 01 "y"
db 00
db 00

jump-distances-mnemonic:
db 00 00 00 00
jump-distances-case:
db 00 00 00 00
jump-distances-items:
db 00 00 00 00
jump-distances-labels:
db 00 00 00 00 00 00 00 00
jump-distances-report:
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00

jump-distances-end:
xor eax eax
xor ebx ebx
xor ecx ecx
xor edx edx
xor esi esi
xor edi edi
