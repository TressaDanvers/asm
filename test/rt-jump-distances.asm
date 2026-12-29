movi esi :test-subheading
movi ebx :rt-jump-distances-name
call :info
movi edx 01 00 00 00
movi esi :rt-jump-distances-mnemonics

rt-jump-distances-each-mnemonic:
loadb eax &rsi
or eax eax
je :rt-jump-distances-done
movi edi :rt-jump-distances-mnemonic
store &rdi esi
movi esi :rt-jump-distances-cases
movi edi :rt-jump-distances-case
store &rdi esi

rt-jump-distances-each-case:
movi esi :rt-jump-distances-case
load esi &rsi
loadb eax &rsi
or eax eax
je :rt-jump-distances-cases-done
call :rt-jump-distances-write-report
call :rt-jump-distances-write-source
movi eax :rt-jump-distances-report
call :test-round-trip-symbolized
jmp :rt-jump-distances-each-case

rt-jump-distances-cases-done:
movi esi :rt-jump-distances-mnemonic
load esi &rsi
call :test-skip-string
jmp :rt-jump-distances-each-mnemonic

rt-jump-distances-done:
call :test-count-failure
jmp :rt-jump-distances-end

rt-jump-distances-write-report:
movi edi :rt-jump-distances-report
movi esi :rt-jump-distances-mnemonic
load esi &rsi
call :test-copy-string
movi eax 20 00 00 00
storeb &rdi al
add edi edx
movi esi :rt-jump-distances-case
load esi &rsi
call :test-copy-string
xor eax eax
storeb &rdi al
add esi edx
movi edi :rt-jump-distances-items
store &rdi esi
ret

rt-jump-distances-write-source:
movi edi :test-source
movi esi :rt-jump-distances-header
call :test-copy-string
movi esi :rt-jump-distances-items
load esi &rsi
jmp :rt-jump-distances-source-line-end
rt-jump-distances-source-item:
loadb eax &rsi
or eax eax
je :rt-jump-distances-source-written
cmpi eax 02 00 00 00
je :rt-jump-distances-source-filler
cmpi eax 03 00 00 00
je :rt-jump-distances-source-jump
loadb eax &rsi+01
storeb &rdi al
add edi edx
movi eax 3A 00 00 00
storeb &rdi al
add edi edx
addi esi 02 00 00 00
jmp :rt-jump-distances-source-line-end
rt-jump-distances-source-filler:
push rsi
movi esi :rt-jump-distances-filler-start
call :test-copy-string
pop rsi
loadb ecx &rsi+01
movi eax 78 00 00 00
rt-jump-distances-source-filler-byte:
storeb &rdi al
add edi edx
sub ecx edx
jne :rt-jump-distances-source-filler-byte
movi eax 22 00 00 00
storeb &rdi al
add edi edx
addi esi 02 00 00 00
jmp :rt-jump-distances-source-line-end
rt-jump-distances-source-jump:
push rsi
movi esi :rt-jump-distances-mnemonic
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
addi esi 02 00 00 00
rt-jump-distances-source-line-end:
movi eax 0A 00 00 00
storeb &rdi al
add edi edx
jmp :rt-jump-distances-source-item
rt-jump-distances-source-written:
xor eax eax
storeb &rdi al
add esi edx
movi edi :rt-jump-distances-case
store &rdi esi
ret

rt-jump-distances-name:
db "rt-jump-distances" 00

rt-jump-distances-header:
db "elf 01 00 00 03 00 3E 00 00 00 00 00 00 00 00 00"
db " 00 00 00 00 01 00 00 00 07 00 00 00 00 00 00 00"
db " 00 00 00 00 00 00 00 00 00 00 00 00 00 56 10 00"
db " 00 00 00 00 00 10 00 00 00 00 00 00" 00

rt-jump-distances-filler-start:
db "db " 22 00

rt-jump-distances-mnemonics:
db "jmp" 00
db "call" 00
db "je" 00
db "jne" 00
db "jl" 00
db "jge" 00
db "jle" 00
db "jg" 00
db "jb" 00
db "jae" 00
db "jbe" 00
db "ja" 00
db 00

rt-jump-distances-cases:
db "forward 127" 00
db 03 "y"
db 02 7F
db 01 "y"
db 00
db "forward 128" 00
db 03 "y"
db 02 80
db 01 "y"
db 00
db "backward 128" 00
db 01 "x"
db 02 7E
db 03 "x"
db 00
db "backward 129" 00
db 01 "x"
db 02 7F
db 03 "x"
db 00
db "short through short" 00
db 03 "x"
db 02 7D
db 03 "y"
db 01 "x"
db 01 "y"
db 00
db "long through long" 00
db 03 "x"
db 02 7D
db 03 "y"
db 01 "x"
db 02 80
db 01 "y"
db 00
db "mutual short" 00
db 01 "x"
db 03 "y"
db 02 7C
db 03 "x"
db 01 "y"
db 00
db "mutual long" 00
db 01 "x"
db 03 "y"
db 02 7D
db 03 "x"
db 01 "y"
db 00
db 00

rt-jump-distances-mnemonic:
db 00 00 00 00
rt-jump-distances-case:
db 00 00 00 00
rt-jump-distances-items:
db 00 00 00 00
rt-jump-distances-report:
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00

rt-jump-distances-end:
xor eax eax
xor ebx ebx
xor ecx ecx
xor edx edx
xor esi esi
xor edi edi
