lexical-analysis:
push rbx
push rcx
push rdx
push rsi
push rdi
push rbp
mov rbp rsi
xor eax eax
push rax
movi esi 08 00 00 00
call :new-dynarray
push rax
mov rsi rbp
call :fill-of-dynarray
mov rcx rax
shl rcx 02
xor eax eax
xor ebx ebx
or rcx rcx
je :lexical-analysis-setup
call :get-in-dynarray
lexical-analysis-setup:
add rcx rax
mov rsi rax
push rsi
push rcx
movi eax 01 00 00 00
push rax
push rax
xor eax eax
push rax
mov rbp rsp
lexical-analysis-loop:
load rbx &rbp+18
cmp rsi rbx
jae :lexical-analysis-done
load rdx &rbp
load rdi &rbp+20
call :find-lexeme-end
mov rdi rax
mov rcx rsi
mov rsi rdx
load rbx &rbp+10
load rdx &rbp+08
call :new-lexeme-from-view
push rax
mov rbx rsp
mov rdx rsi
load rsi &rbp+28
call :append-to-dynarray
store &rbp+28 rsi
pop rax
mov rsi rdi
or rdx rdx
je :lexical-analysis-next-line
cmpi rdx 02 00 00 00
jne :lexical-analysis-add-width
push rsi
push rdx
mov rsi rax
addi rsi 11 00 00 00
movi edx :header-str-list
call :index-of-string-in-list
pop rdx
pop rsi
addi rax 01 00 00 00
store &rbp+30 rax
movi eax 01 00 00 00
store &rbp rax
lexical-analysis-add-width:
sub rdi rcx
shr rdi 02
load rax &rbp+08
add rax rdi
store &rbp+08 rax
jmp :lexical-analysis-loop
lexical-analysis-next-line:
load rbx &rbp+30
or rbx rbx
je :lexical-analysis-end-statement
load rbx &rbp+18
cmp rsi rbx
jae :lexical-analysis-end-statement
load ebx &rsi
cmpi ebx 20 00 00 00
jne :lexical-analysis-end-statement
movi ebx 01 00 00 00
storeb &rax bl
jmp :lexical-analysis-count-line
lexical-analysis-end-statement:
xor eax eax
store &rbp rax
store &rbp+30 rax
lexical-analysis-count-line:
load rax &rbp+10
addi rax 01 00 00 00
store &rbp+10 rax
movi eax 01 00 00 00
store &rbp+08 rax
jmp :lexical-analysis-loop
lexical-analysis-done:
load rax &rbp+28
addi rsp 38 00 00 00
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret
header-str-list:
db "elf" 00 "pe" 00
db 00

validate-lexeme:
call :check-if-newln-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
call :check-if-comment-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
call :check-if-whsp-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
or rdx rdx
jne :validate-lexeme-in-line
call :check-if-mnemonic-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
jmp :check-if-label-definition-lexeme
validate-lexeme-in-line:
call :check-if-label-reference-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
call :check-if-register-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
call :check-if-byte-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
call :check-if-string-lexeme
cmpi eax ff 00 00 00
jne :validate-lexeme-done
jmp :check-if-operator-lexeme
validate-lexeme-done:
ret

check-if-newln-lexeme:
call :single-grapheme-of-view
cmpi eax 0a 00 00 00
jne :no-lexeme-type
xor eax eax
ret

check-if-comment-lexeme:
load eax &rsi
cmpi eax 23 00 00 00
jne :no-lexeme-type
push rsi
check-if-comment-lexeme-loop:
addi rsi 04 00 00 00
cmp rsi rbx
jae :check-if-comment-lexeme-invalid
load eax &rsi
cmpi eax 0a 00 00 00
jne :check-if-comment-lexeme-loop
addi rsi 04 00 00 00
cmp rsi rbx
jne :check-if-comment-lexeme-invalid
pop rsi
xor eax eax
ret
check-if-comment-lexeme-invalid:
pop rsi
jmp :no-lexeme-type

check-if-whsp-lexeme:
push rsi
check-if-whsp-lexeme-loop:
load eax &rsi
cmpi eax 20 00 00 00
je :check-if-whsp-lexeme-next
cmpi eax 09 00 00 00
jne :check-if-whsp-lexeme-invalid
check-if-whsp-lexeme-next:
addi rsi 04 00 00 00
cmp rsi rbx
jb :check-if-whsp-lexeme-loop
pop rsi
movi eax 01 00 00 00
ret
check-if-whsp-lexeme-invalid:
pop rsi
jmp :no-lexeme-type

check-if-mnemonic-lexeme:
push rdx
movi edx :mnemonic-str-list
call :check-if-view-in-str-list
pop rdx
or eax eax
je :no-lexeme-type
movi eax 02 00 00 00
ret

mnemonic-str-list:
db "db" 00 "ret" 00 "sys" 00 "push" 00 "pop" 00 "call" 00 "jmp" 00
db "not" 00 "mul" 00 "imul" 00 "div" 00 "idiv" 00 "shl" 00 "shr" 00 "sar" 00
db "movi" 00 "cmpi" 00 "addi" 00 "ori" 00 "andi" 00 "subi" 00 "xori" 00
db "mov" 00 "add" 00 "sub" 00 "and" 00 "or" 00 "xor" 00 "cmp" 00
db "load" 00 "loadb" 00 "store" 00 "storeb" 00
db "je" 00 "jne" 00 "jl" 00 "jge" 00 "jle" 00 "jg" 00
db "jb" 00 "jae" 00 "jbe" 00 "ja" 00
db "movf" 00 "addf" 00 "subf" 00 "mulf" 00 "divf" 00
db "movd" 00 "addd" 00 "subd" 00 "muld" 00 "divd" 00
db "cmpf" 00 "cmpd" 00 "convdf" 00 "convdi" 00 "convfd" 00 "convfi" 00
db "convid" 00 "convif" 00 "loadf" 00 "storef" 00 "loadd" 00 "stored" 00
db "sqrtf" 00 "sqrtd" 00 "minf" 00 "mind" 00 "maxf" 00 "maxd" 00
db "andf" 00 "andd" 00 "xorf" 00 "xord" 00 "elf" 00 "pe" 00
db 00

check-if-label-definition-lexeme:
push rbx
subi rbx 04 00 00 00
load eax &rbx
cmpi eax 3a 00 00 00
jne :check-if-label-definition-lexeme-intermediate
call :check-if-name-view
pop rbx
or eax eax
je :no-lexeme-type
movi eax 03 00 00 00
ret
check-if-label-definition-lexeme-intermediate:
pop rbx
call :check-if-name-view
or eax eax
je :no-lexeme-type
movi eax fe 00 00 00
ret

check-if-label-reference-lexeme:
load eax &rsi
cmpi eax 3a 00 00 00
jne :no-lexeme-type
push rsi
addi rsi 04 00 00 00
call :check-if-name-view
pop rsi
or eax eax
je :no-lexeme-type
movi eax 04 00 00 00
ret

check-if-register-lexeme:
push rdx
movi edx :register-str-list
call :check-if-view-in-str-list
pop rdx
or eax eax
je :no-lexeme-type
movi eax 05 00 00 00
ret

register-str-list:
db "rax" 00 "rcx" 00 "rdx" 00 "rbx" 00 "rsp" 00 "rbp" 00 "rsi" 00 "rdi" 00
db "r8" 00 "r9" 00 "r10" 00 "r11" 00 "r12" 00 "r13" 00 "r14" 00 "r15" 00
db "eax" 00 "ecx" 00 "edx" 00 "ebx" 00 "esp" 00 "ebp" 00 "esi" 00 "edi" 00
db "r8d" 00 "r9d" 00 "r10d" 00 "r11d" 00 "r12d" 00 "r13d" 00 "r14d" 00 "r15d" 00
db "ax" 00 "cx" 00 "dx" 00 "bx" 00 "sp" 00 "bp" 00 "si" 00 "di" 00
db "r8w" 00 "r9w" 00 "r10w" 00 "r11w" 00 "r12w" 00 "r13w" 00 "r14w" 00 "r15w" 00
db "al" 00 "cl" 00 "dl" 00 "bl" 00 "spl" 00 "bpl" 00 "sil" 00 "dil" 00
db "r8b" 00 "r9b" 00 "r10b" 00 "r11b" 00 "r12b" 00 "r13b" 00 "r14b" 00 "r15b" 00
db "xmm0" 00 "xmm1" 00 "xmm2" 00 "xmm3" 00
db "xmm4" 00 "xmm5" 00 "xmm6" 00 "xmm7" 00
db "xmm8" 00 "xmm9" 00 "xmm10" 00 "xmm11" 00
db "xmm12" 00 "xmm13" 00 "xmm14" 00 "xmm15" 00
db 00

check-if-byte-lexeme:
push rbx
sub rbx rsi
cmpi rbx 08 00 00 00
pop rbx
jne :no-lexeme-type
load eax &rsi
call :check-if-hex-digit
or eax eax
je :no-lexeme-type
load eax &rsi+04
call :check-if-hex-digit
or eax eax
je :no-lexeme-type
movi eax 06 00 00 00
ret

check-if-string-lexeme:
load eax &rsi
cmpi eax 22 00 00 00
jne :no-lexeme-type
push rsi
check-if-string-lexeme-loop:
addi rsi 04 00 00 00
cmp rsi rbx
jae :check-if-string-lexeme-invalid
load eax &rsi
cmpi eax 0a 00 00 00
je :check-if-string-lexeme-invalid
cmpi eax 22 00 00 00
jne :check-if-string-lexeme-loop
addi rsi 04 00 00 00
cmp rsi rbx
jne :check-if-string-lexeme-invalid
pop rsi
movi eax 07 00 00 00
ret
check-if-string-lexeme-invalid:
pop rsi
jmp :no-lexeme-type

check-if-operator-lexeme:
call :single-grapheme-of-view
cmpi eax 26 00 00 00
je :check-if-operator-lexeme-valid
cmpi eax 2b 00 00 00
jne :no-lexeme-type
check-if-operator-lexeme-valid:
movi eax 08 00 00 00
ret

lexeme-type:
loadb eax &rsi
ret

lexeme-line:
load rax &rsi+01
ret

lexeme-row:
load rax &rsi+09
ret

lexeme-text:
mov rax rsi
addi rax 11 00 00 00
ret

new-lexeme:
push rsi
push rbx
push rdx
mov rsi rcx
call :string-size
mov rdx rax
mov rsi rax
addi rsi 11 00 00 00
call :alloc
load rsi &rsp+10
storeb &rax sil
store &rax+01 rbx
load rsi &rsp
store &rax+09 rsi
mov rsi rax
addi rsi 11 00 00 00
mov rbx rcx
call :memcpy
pop rdx
pop rbx
pop rsi
ret

release-lexeme:
jmp :free

find-lexeme-end:
push rbx
push rcx
push rdi
mov rcx rbx
mov rbx rsi
find-lexeme-end-first:
cmp rbx rcx
jae :invalid-lexeme-fault
addi rbx 04 00 00 00
call :validate-lexeme
cmpi eax ff 00 00 00
je :find-lexeme-end-first
find-lexeme-end-longest:
mov rdi rax
cmp rbx rcx
jae :find-lexeme-end-done
addi rbx 04 00 00 00
call :validate-lexeme
cmpi eax ff 00 00 00
jne :find-lexeme-end-longest
subi rbx 04 00 00 00
find-lexeme-end-done:
mov rax rbx
mov rdx rdi
pop rdi
cmpi rdx fe 00 00 00
je :invalid-lexeme-fault
pop rcx
pop rbx
ret

new-lexeme-from-view:
push rcx
push rsi
mov rsi rdi
sub rsi rcx
addi rsi 01 00 00 00
call :alloc
push rax
new-lexeme-from-view-loop:
cmp rcx rdi
jae :new-lexeme-from-view-end
loadb esi &rcx
addi rcx 01 00 00 00
or esi esi
je :new-lexeme-from-view-loop
storeb &rax sil
addi rax 01 00 00 00
jmp :new-lexeme-from-view-loop
new-lexeme-from-view-end:
xor esi esi
storeb &rax sil
pop rcx
pop rsi
call :new-lexeme
push rsi
mov rsi rcx
call :free
pop rsi
pop rcx
ret

single-grapheme-of-view:
push rbx
sub rbx rsi
xor eax eax
cmpi rbx 04 00 00 00
jne :single-grapheme-of-view-done
load eax &rsi
single-grapheme-of-view-done:
pop rbx
ret

check-if-view-in-str-list:
push rcx
push rdx
push rdi
check-if-view-in-str-list-str:
mov rcx rsi
loadb eax &rdx
or eax eax
je :check-if-view-in-str-list-done
check-if-view-in-str-list-char:
loadb edi &rdx
or edi edi
je :check-if-view-in-str-list-end
cmp rcx rbx
jae :check-if-view-in-str-list-skip
load eax &rcx
cmp eax edi
jne :check-if-view-in-str-list-skip
addi rcx 04 00 00 00
addi rdx 01 00 00 00
jmp :check-if-view-in-str-list-char
check-if-view-in-str-list-end:
cmp rcx rbx
je :check-if-view-in-str-list-found
check-if-view-in-str-list-skip:
loadb edi &rdx
addi rdx 01 00 00 00
or edi edi
jne :check-if-view-in-str-list-skip
jmp :check-if-view-in-str-list-str
check-if-view-in-str-list-found:
movi eax 01 00 00 00
check-if-view-in-str-list-done:
pop rdi
pop rdx
pop rcx
ret

check-if-name-view:
push rsi
cmp rsi rbx
jae :check-if-name-view-invalid
check-if-name-view-loop:
load eax &rsi
cmpi eax 2d 00 00 00
je :check-if-name-view-next
cmpi eax 30 00 00 00
jb :check-if-name-view-invalid
cmpi eax 39 00 00 00
jbe :check-if-name-view-next
cmpi eax 41 00 00 00
jb :check-if-name-view-invalid
cmpi eax 5a 00 00 00
jbe :check-if-name-view-next
cmpi eax 61 00 00 00
jb :check-if-name-view-invalid
cmpi eax 7a 00 00 00
ja :check-if-name-view-invalid
check-if-name-view-next:
addi rsi 04 00 00 00
cmp rsi rbx
jb :check-if-name-view-loop
movi eax 01 00 00 00
pop rsi
ret
check-if-name-view-invalid:
xor eax eax
pop rsi
ret

check-if-hex-digit:
cmpi eax 30 00 00 00
jb :check-if-hex-digit-invalid
cmpi eax 39 00 00 00
jbe :check-if-hex-digit-valid
cmpi eax 41 00 00 00
jb :check-if-hex-digit-invalid
cmpi eax 46 00 00 00
jbe :check-if-hex-digit-valid
cmpi eax 61 00 00 00
jb :check-if-hex-digit-invalid
cmpi eax 66 00 00 00
ja :check-if-hex-digit-invalid
check-if-hex-digit-valid:
movi eax 01 00 00 00
ret
check-if-hex-digit-invalid:
xor eax eax
ret

no-lexeme-type:
movi eax ff 00 00 00
ret

invalid-lexeme-fault:
mov rbx rsi
invalid-lexeme-fault-end:
addi rbx 04 00 00 00
cmp rbx rcx
jae :invalid-lexeme-fault-report
load eax &rbx
cmpi eax 20 00 00 00
je :invalid-lexeme-fault-report
cmpi eax 09 00 00 00
je :invalid-lexeme-fault-report
cmpi eax 0a 00 00 00
jne :invalid-lexeme-fault-end
invalid-lexeme-fault-report:
mov rdx rcx
mov rcx rsi
mov rax rdi
mov rdi rbx
mov rbx rax
movi esi :lexical-fault-str
jmp :source-fault
lexical-fault-str:
db "lexical fault: " 00
