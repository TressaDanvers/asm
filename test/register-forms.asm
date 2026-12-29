movi esi :test-subheading
movi ebx :register-forms-name
call :info
movi edx 01 00 00 00
movi esi :register-forms-rows

register-forms-row:
loadb eax &rsi
or eax eax
je :register-forms-done
movi edi :register-forms-mnemonic
store &rdi esi
call :test-skip-string
movi edi :register-forms-fields
store &rdi esi
loadb ecx &rsi
call :register-forms-class
movi edi :register-forms-left
store &rdi esi

register-forms-each-left:
movi edi :register-forms-left
load esi &rdi
loadb eax &rsi
cmpi eax FF 00 00 00
je :register-forms-row-done
movi edi :register-forms-fields
load esi &rdi
loadb ecx &rsi+01
call :register-forms-class
movi edi :register-forms-right
store &rdi esi

register-forms-each-right:
movi edi :register-forms-right
load esi &rdi
loadb eax &rsi
cmpi eax FF 00 00 00
je :register-forms-right-done
call :register-forms-write-source
call :register-forms-write-expected
call :test-assemble
movi eax :test-source
xor ebx ebx
call :test-compare
movi edi :register-forms-right
load esi &rdi
call :register-forms-skip-member
store &rdi esi
jmp :register-forms-each-right

register-forms-right-done:
movi edi :register-forms-left
load esi &rdi
call :register-forms-skip-member
store &rdi esi
jmp :register-forms-each-left

register-forms-row-done:
movi edi :register-forms-fields
load esi &rdi
loadb ecx &rsi+03
add esi ecx
addi esi 05 00 00 00
jmp :register-forms-row

register-forms-done:
call :test-count-failure
jmp :register-forms-end

register-forms-skip-member:
call :register-forms-member-text
jmp :test-skip-string

register-forms-class:
movi esi :register-forms-classes
register-forms-class-scan:
or ecx ecx
je :register-forms-class-found
loadb eax &rsi
cmpi eax FF 00 00 00
je :register-forms-class-end
call :register-forms-skip-member
jmp :register-forms-class-scan
register-forms-class-end:
add esi edx
sub ecx edx
jmp :register-forms-class-scan
register-forms-class-found:
ret

register-forms-write-source:
movi edi :test-source
movi esi :register-forms-mnemonic
load esi &rsi
call :test-copy-string
movi esi :register-forms-left
load esi &rsi
call :register-forms-member-text
call :test-copy-string
movi esi :register-forms-right
load esi &rsi
call :register-forms-member-text
call :test-copy-string
xor eax eax
storeb &rdi al
ret

register-forms-write-expected:
movi edi :test-expected
movi esi :register-forms-left
load esi &rsi
loadb eax &rsi+01
movi esi :register-forms-right
load esi &rsi
loadb ecx &rsi+01
or eax ecx
je :register-forms-write-opcode
movi eax 40 00 00 00
storeb &rdi al
add edi edx
register-forms-write-opcode:
movi esi :register-forms-fields
load esi &rsi
loadb ecx &rsi+03
addi esi 04 00 00 00
call :test-copy-bytes
loadb ebx &rsi
movi esi :register-forms-left
load esi &rsi
loadb eax &rsi
movi esi :register-forms-right
load esi &rsi
loadb ecx &rsi
movi esi :register-forms-fields
load esi &rsi
loadb esi &rsi+02
or esi esi
je :register-forms-shift-right
shl eax 03
jmp :register-forms-write-modrm
register-forms-shift-right:
shl ecx 03
register-forms-write-modrm:
add eax ecx
add eax ebx
storeb &rdi al
add edi edx
movi esi :register-forms-left
load esi &rsi
call :register-forms-copy-tail
movi esi :register-forms-right
load esi &rsi
call :register-forms-copy-tail
movi esi :test-expected-end
store &rsi edi
ret

register-forms-member-text:
loadb eax &rsi+02
add esi eax
addi esi 03 00 00 00
ret

register-forms-copy-tail:
loadb ecx &rsi+02
addi esi 03 00 00 00
jmp :test-copy-bytes

register-forms-name:
db "register-forms" 00

register-forms-classes:
db 00 00 00 " rax" 00
db 01 00 00 " rcx" 00
db 02 00 00 " rdx" 00
db 03 00 00 " rbx" 00
db 04 00 00 " rsp" 00
db 05 00 00 " rbp" 00
db 06 00 00 " rsi" 00
db 07 00 00 " rdi" 00
db FF
db 00 00 00 " eax" 00
db 01 00 00 " ecx" 00
db 02 00 00 " edx" 00
db 03 00 00 " ebx" 00
db 04 00 00 " esp" 00
db 05 00 00 " ebp" 00
db 06 00 00 " esi" 00
db 07 00 00 " edi" 00
db FF
db 00 00 00 " ax" 00
db 01 00 00 " cx" 00
db 02 00 00 " dx" 00
db 03 00 00 " bx" 00
db 04 00 00 " sp" 00
db 05 00 00 " bp" 00
db 06 00 00 " si" 00
db 07 00 00 " di" 00
db FF
db 00 00 00 " al" 00
db 01 00 00 " cl" 00
db 02 00 00 " dl" 00
db 03 00 00 " bl" 00
db 04 01 00 " spl" 00
db 05 01 00 " bpl" 00
db 06 01 00 " sil" 00
db 07 01 00 " dil" 00
db FF
db 00 00 00 " xmm0" 00
db 01 00 00 " xmm1" 00
db 02 00 00 " xmm2" 00
db 03 00 00 " xmm3" 00
db 04 00 00 " xmm4" 00
db 05 00 00 " xmm5" 00
db 06 00 00 " xmm6" 00
db 07 00 00 " xmm7" 00
db FF
db 00 00 00 " &rax" 00
db 01 00 00 " &rcx" 00
db 02 00 00 " &rdx" 00
db 03 00 00 " &rbx" 00
db 04 00 01 24 " &rsp" 00
db 45 00 01 00 " &rbp" 00
db 06 00 00 " &rsi" 00
db 07 00 00 " &rdi" 00
db 40 00 01 05 " &rax+05" 00
db 41 00 01 05 " &rcx+05" 00
db 42 00 01 05 " &rdx+05" 00
db 43 00 01 05 " &rbx+05" 00
db 44 00 02 24 05 " &rsp+05" 00
db 45 00 01 05 " &rbp+05" 00
db 46 00 01 05 " &rsi+05" 00
db 47 00 01 05 " &rdi+05" 00
db 80 00 04 05 00 00 00 " &rax+05000000" 00
db 81 00 04 05 00 00 00 " &rcx+05000000" 00
db 82 00 04 05 00 00 00 " &rdx+05000000" 00
db 83 00 04 05 00 00 00 " &rbx+05000000" 00
db 84 00 05 24 05 00 00 00 " &rsp+05000000" 00
db 85 00 04 05 00 00 00 " &rbp+05000000" 00
db 86 00 04 05 00 00 00 " &rsi+05000000" 00
db 87 00 04 05 00 00 00 " &rdi+05000000" 00
db FF
db 00 00 00 00
db FF
db 00 00 01 05 " 05" 00
db FF
db 00 00 02 05 00 " 05 00" 00
db FF
db 00 00 04 05 00 00 00 " 05 00 00 00" 00
db FF
db 00 00 04 05 00 00 00 " 05 00 00 00 00 00 00 00" 00
db 00 00 04 FF FF FF FF " FF FF FF FF 00 00 00 00" 00
db FF
db 00 00 01 05 " 05 00 00 00" 00
db 00 00 01 7F " 7F 00 00 00" 00
db 00 00 01 80 " 80 FF FF FF" 00
db FF
db 00 00 01 05 " 05 00" 00
db 00 00 01 7F " 7F 00" 00
db 00 00 01 80 " 80 FF" 00
db FF
db 00 00 04 80 00 00 00 " 80 00 00 00" 00
db 00 00 04 7F FF FF FF " 7F FF FF FF" 00
db FF
db 00 00 02 80 00 " 80 00" 00
db 00 00 02 7F FF " 7F FF" 00
db FF
db 00 00 04 00 00 00 80 " 00 00 00 80 FF FF FF FF" 00
db FF
db 00 00 08 00 00 00 00 01 00 00 00 " 00 00 00 00 01 00 00 00" 00
db 00 00 08 FF FF FF 7F FF FF FF FF " FF FF FF 7F FF FF FF FF" 00
db FF
db 00 00 00 " 01" 00
db FF

register-forms-rows:
db "push" 00 00 06 00 00 50
db "pop" 00 00 06 00 00 58
db "jmp" 00 00 06 00 01 FF E0
db "jmp" 00 05 06 00 01 FF 20
db "not" 00 00 06 00 02 48 F7 D0
db "not" 00 01 06 00 01 F7 D0
db "not" 00 02 06 00 02 66 F7 D0
db "not" 00 03 06 00 01 F6 D0
db "mul" 00 00 06 00 02 48 F7 E0
db "mul" 00 01 06 00 01 F7 E0
db "mul" 00 02 06 00 02 66 F7 E0
db "mul" 00 03 06 00 01 F6 E0
db "imul" 00 00 06 00 02 48 F7 E8
db "imul" 00 01 06 00 01 F7 E8
db "imul" 00 02 06 00 02 66 F7 E8
db "imul" 00 03 06 00 01 F6 E8
db "div" 00 00 06 00 02 48 F7 F0
db "div" 00 01 06 00 01 F7 F0
db "div" 00 02 06 00 02 66 F7 F0
db "div" 00 03 06 00 01 F6 F0
db "idiv" 00 00 06 00 02 48 F7 F8
db "idiv" 00 01 06 00 01 F7 F8
db "idiv" 00 02 06 00 02 66 F7 F8
db "idiv" 00 03 06 00 01 F6 F8
db "shl" 00 00 07 00 02 48 C1 E0
db "shl" 00 01 07 00 01 C1 E0
db "shl" 00 02 07 00 02 66 C1 E0
db "shl" 00 03 07 00 01 C0 E0
db "shl" 00 00 11 00 02 48 D1 E0
db "shl" 00 01 11 00 01 D1 E0
db "shl" 00 02 11 00 02 66 D1 E0
db "shl" 00 03 11 00 01 D0 E0
db "shr" 00 00 07 00 02 48 C1 E8
db "shr" 00 01 07 00 01 C1 E8
db "shr" 00 02 07 00 02 66 C1 E8
db "shr" 00 03 07 00 01 C0 E8
db "shr" 00 00 11 00 02 48 D1 E8
db "shr" 00 01 11 00 01 D1 E8
db "shr" 00 02 11 00 02 66 D1 E8
db "shr" 00 03 11 00 01 D0 E8
db "sar" 00 00 07 00 02 48 C1 F8
db "sar" 00 01 07 00 01 C1 F8
db "sar" 00 02 07 00 02 66 C1 F8
db "sar" 00 03 07 00 01 C0 F8
db "sar" 00 00 11 00 02 48 D1 F8
db "sar" 00 01 11 00 01 D1 F8
db "sar" 00 02 11 00 02 66 D1 F8
db "sar" 00 03 11 00 01 D0 F8
db "movi" 00 00 0A 00 00 B8
db "movi" 00 01 09 00 00 B8
db "movi" 00 02 08 00 01 66 B8
db "movi" 00 03 07 00 00 B0
db "movi" 00 00 0F 00 02 48 C7 C0
db "movi" 00 00 10 00 01 48 B8
db "cmpi" 00 00 0B 00 02 48 83 F8
db "cmpi" 00 01 0B 00 01 83 F8
db "cmpi" 00 02 0C 00 02 66 83 F8
db "cmpi" 00 03 07 00 01 80 F8
db "cmpi" 00 00 0D 00 02 48 81 F8
db "cmpi" 00 01 0D 00 01 81 F8
db "cmpi" 00 02 0E 00 02 66 81 F8
db "addi" 00 00 0B 00 02 48 83 C0
db "addi" 00 01 0B 00 01 83 C0
db "addi" 00 02 0C 00 02 66 83 C0
db "addi" 00 03 07 00 01 80 C0
db "addi" 00 00 0D 00 02 48 81 C0
db "addi" 00 01 0D 00 01 81 C0
db "addi" 00 02 0E 00 02 66 81 C0
db "ori" 00 00 0B 00 02 48 83 C8
db "ori" 00 01 0B 00 01 83 C8
db "ori" 00 02 0C 00 02 66 83 C8
db "ori" 00 03 07 00 01 80 C8
db "ori" 00 00 0D 00 02 48 81 C8
db "ori" 00 01 0D 00 01 81 C8
db "ori" 00 02 0E 00 02 66 81 C8
db "andi" 00 00 0B 00 02 48 83 E0
db "andi" 00 01 0B 00 01 83 E0
db "andi" 00 02 0C 00 02 66 83 E0
db "andi" 00 03 07 00 01 80 E0
db "andi" 00 00 0D 00 02 48 81 E0
db "andi" 00 01 0D 00 01 81 E0
db "andi" 00 02 0E 00 02 66 81 E0
db "subi" 00 00 0B 00 02 48 83 E8
db "subi" 00 01 0B 00 01 83 E8
db "subi" 00 02 0C 00 02 66 83 E8
db "subi" 00 03 07 00 01 80 E8
db "subi" 00 00 0D 00 02 48 81 E8
db "subi" 00 01 0D 00 01 81 E8
db "subi" 00 02 0E 00 02 66 81 E8
db "xori" 00 00 0B 00 02 48 83 F0
db "xori" 00 01 0B 00 01 83 F0
db "xori" 00 02 0C 00 02 66 83 F0
db "xori" 00 03 07 00 01 80 F0
db "xori" 00 00 0D 00 02 48 81 F0
db "xori" 00 01 0D 00 01 81 F0
db "xori" 00 02 0E 00 02 66 81 F0
db "mov" 00 00 00 00 02 48 89 C0
db "mov" 00 01 01 00 01 89 C0
db "mov" 00 02 02 00 02 66 89 C0
db "mov" 00 03 03 00 01 88 C0
db "add" 00 00 00 00 02 48 01 C0
db "add" 00 01 01 00 01 01 C0
db "add" 00 02 02 00 02 66 01 C0
db "add" 00 03 03 00 01 00 C0
db "sub" 00 00 00 00 02 48 29 C0
db "sub" 00 01 01 00 01 29 C0
db "sub" 00 02 02 00 02 66 29 C0
db "sub" 00 03 03 00 01 28 C0
db "and" 00 00 00 00 02 48 21 C0
db "and" 00 01 01 00 01 21 C0
db "and" 00 02 02 00 02 66 21 C0
db "and" 00 03 03 00 01 20 C0
db "or" 00 00 00 00 02 48 09 C0
db "or" 00 01 01 00 01 09 C0
db "or" 00 02 02 00 02 66 09 C0
db "or" 00 03 03 00 01 08 C0
db "xor" 00 00 00 00 02 48 31 C0
db "xor" 00 01 01 00 01 31 C0
db "xor" 00 02 02 00 02 66 31 C0
db "xor" 00 03 03 00 01 30 C0
db "cmp" 00 00 00 00 02 48 39 C0
db "cmp" 00 01 01 00 01 39 C0
db "cmp" 00 02 02 00 02 66 39 C0
db "cmp" 00 03 03 00 01 38 C0
db "load" 00 00 05 01 02 48 8B 00
db "load" 00 01 05 01 01 8B 00
db "load" 00 02 05 01 02 66 8B 00
db "load" 00 03 05 01 01 8A 00
db "loadb" 00 00 05 01 03 48 0F B6 00
db "loadb" 00 01 05 01 02 0F B6 00
db "loadb" 00 02 05 01 03 66 0F B6 00
db "store" 00 05 00 00 02 48 89 00
db "store" 00 05 01 00 01 89 00
db "store" 00 05 02 00 02 66 89 00
db "store" 00 05 03 00 01 88 00
db "storeb" 00 05 03 00 01 88 00
db "movf" 00 04 04 01 03 F3 0F 10 C0
db "movd" 00 04 04 01 03 F2 0F 10 C0
db "addf" 00 04 04 01 03 F3 0F 58 C0
db "addd" 00 04 04 01 03 F2 0F 58 C0
db "subf" 00 04 04 01 03 F3 0F 5C C0
db "subd" 00 04 04 01 03 F2 0F 5C C0
db "mulf" 00 04 04 01 03 F3 0F 59 C0
db "muld" 00 04 04 01 03 F2 0F 59 C0
db "divf" 00 04 04 01 03 F3 0F 5E C0
db "divd" 00 04 04 01 03 F2 0F 5E C0
db "cmpf" 00 04 04 01 02 0F 2E C0
db "cmpd" 00 04 04 01 03 66 0F 2E C0
db "convdf" 00 04 04 01 03 F2 0F 5A C0
db "convdi" 00 01 04 01 03 F2 0F 2C C0
db "convfd" 00 04 04 01 03 F3 0F 5A C0
db "convfi" 00 01 04 01 03 F3 0F 2C C0
db "convid" 00 04 01 01 03 F2 0F 2A C0
db "convif" 00 04 01 01 03 F3 0F 2A C0
db "sqrtf" 00 04 04 01 03 F3 0F 51 C0
db "sqrtd" 00 04 04 01 03 F2 0F 51 C0
db "minf" 00 04 04 01 03 F3 0F 5D C0
db "mind" 00 04 04 01 03 F2 0F 5D C0
db "maxf" 00 04 04 01 03 F3 0F 5F C0
db "maxd" 00 04 04 01 03 F2 0F 5F C0
db "andf" 00 04 04 01 02 0F 54 C0
db "andd" 00 04 04 01 03 66 0F 54 C0
db "xorf" 00 04 04 01 02 0F 57 C0
db "xord" 00 04 04 01 03 66 0F 57 C0
db "loadf" 00 04 05 01 03 F3 0F 10 00
db "storef" 00 05 04 00 03 F3 0F 11 00
db "loadd" 00 04 05 01 03 F2 0F 10 00
db "stored" 00 05 04 00 03 F2 0F 11 00
db 00

register-forms-mnemonic:
db 00 00 00 00
register-forms-fields:
db 00 00 00 00
register-forms-left:
db 00 00 00 00
register-forms-right:
db 00 00 00 00
register-forms-end:
xor eax eax
xor ebx ebx
xor ecx ecx
xor edx edx
xor esi esi
xor edi edi
