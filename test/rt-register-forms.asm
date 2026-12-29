movi esi :test-subheading
movi ebx :rt-register-forms-name
call :info
movi edx 01 00 00 00
movi esi :rt-register-forms-rows

rt-register-forms-row:
loadb eax &rsi
or eax eax
je :rt-register-forms-done
movi edi :rt-register-forms-mnemonic
store &rdi esi
call :test-skip-string
movi edi :rt-register-forms-fields
store &rdi esi
loadb ecx &rsi
call :rt-register-forms-class
movi edi :rt-register-forms-left
store &rdi esi

rt-register-forms-each-left:
movi edi :rt-register-forms-left
load esi &rdi
loadb eax &rsi
cmpi eax FF 00 00 00
je :rt-register-forms-row-done
movi edi :rt-register-forms-fields
load esi &rdi
loadb ecx &rsi+01
call :rt-register-forms-class
movi edi :rt-register-forms-right
store &rdi esi

rt-register-forms-each-right:
movi edi :rt-register-forms-right
load esi &rdi
loadb eax &rsi
cmpi eax FF 00 00 00
je :rt-register-forms-right-done
call :rt-register-forms-write-source
movi eax :test-source
call :test-round-trip-localized
movi edi :rt-register-forms-right
load esi &rdi
call :test-skip-string
store &rdi esi
jmp :rt-register-forms-each-right

rt-register-forms-right-done:
movi edi :rt-register-forms-left
load esi &rdi
call :test-skip-string
store &rdi esi
jmp :rt-register-forms-each-left

rt-register-forms-row-done:
movi edi :rt-register-forms-fields
load esi &rdi
addi esi 02 00 00 00
jmp :rt-register-forms-row

rt-register-forms-done:
call :test-count-failure
jmp :rt-register-forms-end

rt-register-forms-class:
movi esi :rt-register-forms-classes
rt-register-forms-class-scan:
or ecx ecx
je :rt-register-forms-class-found
loadb eax &rsi
cmpi eax FF 00 00 00
je :rt-register-forms-class-end
call :test-skip-string
jmp :rt-register-forms-class-scan
rt-register-forms-class-end:
add esi edx
sub ecx edx
jmp :rt-register-forms-class-scan
rt-register-forms-class-found:
ret

rt-register-forms-write-source:
movi edi :test-source
movi esi :rt-register-forms-mnemonic
load esi &rsi
call :test-copy-string
movi esi :rt-register-forms-left
load esi &rsi
call :test-copy-string
movi esi :rt-register-forms-right
load esi &rsi
call :test-copy-string
xor eax eax
storeb &rdi al
ret

rt-register-forms-name:
db "rt-register-forms" 00

rt-register-forms-classes:
db " rax" 00
db " rcx" 00
db " rdx" 00
db " rbx" 00
db " rsp" 00
db " rbp" 00
db " rsi" 00
db " rdi" 00
db FF
db " eax" 00
db " ecx" 00
db " edx" 00
db " ebx" 00
db " esp" 00
db " ebp" 00
db " esi" 00
db " edi" 00
db FF
db " ax" 00
db " cx" 00
db " dx" 00
db " bx" 00
db " sp" 00
db " bp" 00
db " si" 00
db " di" 00
db FF
db " al" 00
db " cl" 00
db " dl" 00
db " bl" 00
db " spl" 00
db " bpl" 00
db " sil" 00
db " dil" 00
db FF
db " xmm0" 00
db " xmm1" 00
db " xmm2" 00
db " xmm3" 00
db " xmm4" 00
db " xmm5" 00
db " xmm6" 00
db " xmm7" 00
db FF
db " &rax" 00
db " &rcx" 00
db " &rdx" 00
db " &rbx" 00
db " &rsp" 00
db " &rbp" 00
db " &rsi" 00
db " &rdi" 00
db " &rax+05" 00
db " &rcx+05" 00
db " &rdx+05" 00
db " &rbx+05" 00
db " &rsp+05" 00
db " &rbp+05" 00
db " &rsi+05" 00
db " &rdi+05" 00
db " &rax+05000000" 00
db " &rcx+05000000" 00
db " &rdx+05000000" 00
db " &rbx+05000000" 00
db " &rsp+05000000" 00
db " &rbp+05000000" 00
db " &rsi+05000000" 00
db " &rdi+05000000" 00
db FF
db 00
db FF
db " 05" 00
db FF
db " 05 00" 00
db FF
db " 05 00 00 00" 00
db FF
db " 05 00 00 00 00 00 00 00" 00
db " FF FF FF FF 00 00 00 00" 00
db FF
db " 05 00 00 00" 00
db " 7F 00 00 00" 00
db " 80 FF FF FF" 00
db FF
db " 05 00" 00
db " 7F 00" 00
db " 80 FF" 00
db FF
db " 80 00 00 00" 00
db " 7F FF FF FF" 00
db FF
db " 80 00" 00
db " 7F FF" 00
db FF
db " 00 00 00 80 FF FF FF FF" 00
db FF
db " 00 00 00 00 01 00 00 00" 00
db " FF FF FF 7F FF FF FF FF" 00
db FF
db " 01" 00
db FF

rt-register-forms-rows:
db "push" 00 00 06
db "pop" 00 00 06
db "jmp" 00 00 06
db "jmp" 00 05 06
db "not" 00 00 06
db "not" 00 01 06
db "not" 00 02 06
db "not" 00 03 06
db "mul" 00 00 06
db "mul" 00 01 06
db "mul" 00 02 06
db "mul" 00 03 06
db "imul" 00 00 06
db "imul" 00 01 06
db "imul" 00 02 06
db "imul" 00 03 06
db "div" 00 00 06
db "div" 00 01 06
db "div" 00 02 06
db "div" 00 03 06
db "idiv" 00 00 06
db "idiv" 00 01 06
db "idiv" 00 02 06
db "idiv" 00 03 06
db "shl" 00 00 07
db "shl" 00 01 07
db "shl" 00 02 07
db "shl" 00 03 07
db "shl" 00 00 11
db "shl" 00 01 11
db "shl" 00 02 11
db "shl" 00 03 11
db "shr" 00 00 07
db "shr" 00 01 07
db "shr" 00 02 07
db "shr" 00 03 07
db "shr" 00 00 11
db "shr" 00 01 11
db "shr" 00 02 11
db "shr" 00 03 11
db "sar" 00 00 07
db "sar" 00 01 07
db "sar" 00 02 07
db "sar" 00 03 07
db "sar" 00 00 11
db "sar" 00 01 11
db "sar" 00 02 11
db "sar" 00 03 11
db "movi" 00 00 0A
db "movi" 00 01 09
db "movi" 00 02 08
db "movi" 00 03 07
db "movi" 00 00 0F
db "movi" 00 00 10
db "cmpi" 00 00 0B
db "cmpi" 00 01 0B
db "cmpi" 00 02 0C
db "cmpi" 00 03 07
db "cmpi" 00 00 0D
db "cmpi" 00 01 0D
db "cmpi" 00 02 0E
db "addi" 00 00 0B
db "addi" 00 01 0B
db "addi" 00 02 0C
db "addi" 00 03 07
db "addi" 00 00 0D
db "addi" 00 01 0D
db "addi" 00 02 0E
db "ori" 00 00 0B
db "ori" 00 01 0B
db "ori" 00 02 0C
db "ori" 00 03 07
db "ori" 00 00 0D
db "ori" 00 01 0D
db "ori" 00 02 0E
db "andi" 00 00 0B
db "andi" 00 01 0B
db "andi" 00 02 0C
db "andi" 00 03 07
db "andi" 00 00 0D
db "andi" 00 01 0D
db "andi" 00 02 0E
db "subi" 00 00 0B
db "subi" 00 01 0B
db "subi" 00 02 0C
db "subi" 00 03 07
db "subi" 00 00 0D
db "subi" 00 01 0D
db "subi" 00 02 0E
db "xori" 00 00 0B
db "xori" 00 01 0B
db "xori" 00 02 0C
db "xori" 00 03 07
db "xori" 00 00 0D
db "xori" 00 01 0D
db "xori" 00 02 0E
db "mov" 00 00 00
db "mov" 00 01 01
db "mov" 00 02 02
db "mov" 00 03 03
db "add" 00 00 00
db "add" 00 01 01
db "add" 00 02 02
db "add" 00 03 03
db "sub" 00 00 00
db "sub" 00 01 01
db "sub" 00 02 02
db "sub" 00 03 03
db "and" 00 00 00
db "and" 00 01 01
db "and" 00 02 02
db "and" 00 03 03
db "or" 00 00 00
db "or" 00 01 01
db "or" 00 02 02
db "or" 00 03 03
db "xor" 00 00 00
db "xor" 00 01 01
db "xor" 00 02 02
db "xor" 00 03 03
db "cmp" 00 00 00
db "cmp" 00 01 01
db "cmp" 00 02 02
db "cmp" 00 03 03
db "load" 00 00 05
db "load" 00 01 05
db "load" 00 02 05
db "load" 00 03 05
db "loadb" 00 00 05
db "loadb" 00 01 05
db "loadb" 00 02 05
db "store" 00 05 00
db "store" 00 05 01
db "store" 00 05 02
db "store" 00 05 03
db "storeb" 00 05 03
db "movf" 00 04 04
db "movd" 00 04 04
db "addf" 00 04 04
db "addd" 00 04 04
db "subf" 00 04 04
db "subd" 00 04 04
db "mulf" 00 04 04
db "muld" 00 04 04
db "divf" 00 04 04
db "divd" 00 04 04
db "cmpf" 00 04 04
db "cmpd" 00 04 04
db "convdf" 00 04 04
db "convdi" 00 01 04
db "convfd" 00 04 04
db "convfi" 00 01 04
db "convid" 00 04 01
db "convif" 00 04 01
db "sqrtf" 00 04 04
db "sqrtd" 00 04 04
db "minf" 00 04 04
db "mind" 00 04 04
db "maxf" 00 04 04
db "maxd" 00 04 04
db "andf" 00 04 04
db "andd" 00 04 04
db "xorf" 00 04 04
db "xord" 00 04 04
db "loadf" 00 04 05
db "storef" 00 05 04
db "loadd" 00 04 05
db "stored" 00 05 04
db 00

rt-register-forms-mnemonic:
db 00 00 00 00
rt-register-forms-fields:
db 00 00 00 00
rt-register-forms-left:
db 00 00 00 00
rt-register-forms-right:
db 00 00 00 00
rt-register-forms-end:
xor eax eax
xor ebx ebx
xor ecx ecx
xor edx edx
xor esi esi
xor edi edi
