meta-semantic-analysis:
push rdi
push rbp
mov rdi rsi
movi ebp :produce-merged-records
call :coordinate-semantic-analysis
pop rbp
pop rdi
ret

semantic-analysis:
push rbp
movi ebp :produce-records
call :coordinate-semantic-analysis
pop rbp
ret

coordinate-semantic-analysis:
cmpi rdx 01 00 00 00
je :unnamed-semantic-analysis
cmpi rdx 02 00 00 00
je :unpacked-semantic-analysis
cmpi rdx 03 00 00 00
je :unnamed-unpacked-semantic-analysis
cmpi rdx 04 00 00 00
je :unresolved-semantic-analysis
full-semantic-analysis:
push rcx
push rsi
call :invoke-producer
call :pack-forms
call :resolve-names
call :require-loadable-sememes
mov rax rsi
pop rsi
pop rcx
ret

unnamed-semantic-analysis:
push rcx
push rsi
call :invoke-producer
call :pack-forms
call :require-no-names
call :require-loadable-sememes
mov rax rsi
pop rsi
pop rcx
ret

unresolved-semantic-analysis:
push rcx
push rsi
call :invoke-producer
call :pack-forms
mov rax rsi
pop rsi
pop rcx
ret

unpacked-semantic-analysis:
push rcx
push rsi
call :invoke-producer
call :resolve-names
call :require-loadable-sememes
mov rax rsi
pop rsi
pop rcx
ret

unnamed-unpacked-semantic-analysis:
push rcx
push rsi
call :invoke-producer
call :require-no-names
call :require-loadable-sememes
mov rax rsi
pop rsi
pop rcx
ret

invoke-producer:
jmp rbp

produce-merged-records:
call :produce-merged-sememes
mov rsi rax
call :convert-parameters
mov rcx rax
ret

produce-records:
call :produce-sememes
mov rcx rsi
mov rsi rax
call :convert-parameters
mov rcx rax
ret

produce-merged-sememes:
push rbx
push rcx
push rsi
push rdi
push rbp
mov rbp rsi
call :new-sememe-arrays
xor ecx ecx
produce-merged-sememes-loop:
mov rsi rbp
call :fill-of-dynarray
cmp rcx rax
jae :produce-merged-sememes-done
mov rbx rcx
call :get-in-dynarray
load rsi &rax
call :add-file-start-sememe
call :add-file-symbol
load rsi &rax+08
load rbx &rax+10
call :append-stream-sememes
addi rcx 01 00 00 00
jmp :produce-merged-sememes-loop
produce-merged-sememes-done:
mov rax rdi
pop rbp
pop rdi
pop rsi
pop rcx
pop rbx
ret

produce-sememes:
push rdi
call :new-sememe-arrays
call :append-stream-sememes
mov rax rdi
pop rdi
ret

append-stream-sememes:
push rax
push rcx
push rsi
push rbp
mov rbp rsi
xor ecx ecx
append-stream-sememes-loop:
mov rsi rbp
call :fill-of-dynarray
cmp rcx rax
jae :append-stream-sememes-done
push rbx
mov rbx rcx
call :load-reference-in-dynarray
pop rbx
loadb esi &rax
cmpi esi 03 00 00 00
je :append-stream-sememes-label
cmpi esi 02 00 00 00
je :append-stream-sememes-instruction
addi rcx 01 00 00 00
jmp :append-stream-sememes-loop
append-stream-sememes-label:
mov rsi rax
call :add-label-sememe
addi rcx 01 00 00 00
jmp :append-stream-sememes-loop
append-stream-sememes-instruction:
mov rsi rbp
call :add-instruction-sememe
jmp :append-stream-sememes-loop
append-stream-sememes-done:
pop rbp
pop rsi
pop rcx
pop rax
ret

new-sememe-arrays:
push rax
push rsi
movi esi 08 00 00 00
call :new-dynarray
mov rdi rax
call :new-dynarray
mov rdx rax
pop rsi
pop rax
ret

add-file-start-sememe:
push rax
push rbx
push rdx
push rsi
mov rbx rsi
call :string-size
mov rdx rax
mov rsi rax
addi rsi 01 00 00 00
call :alloc
movi esi fd 00 00 00
storeb &rax sil
mov rsi rax
addi rsi 01 00 00 00
call :memcpy
mov rbx rax
mov rsi rdi
call :append-reference-to-dynarray
mov rdi rsi
pop rsi
pop rdx
pop rbx
pop rax
ret

add-file-symbol:
push rax
push rbx
push rcx
push rsi
mov rbx rsi
call :string-size
mov rcx rax
subi rcx 01 00 00 00
xor esi esi
call :new-symbol
mov rbx rax
mov rsi rdx
call :append-reference-to-dynarray
mov rdx rsi
pop rsi
pop rcx
pop rbx
pop rax
ret

add-label-sememe:
push rax
push rbx
push rsi
call :define-label
push rdx
call :token-size
mov rdx rax
subi rdx 02 00 00 00
mov rbx rsi
mov rsi rax
call :alloc
mov rsi rax
call :memcpy
add rsi rdx
xor edx edx
storeb &rsi dl
storeb &rsi+01 dl
movi edx ff 00 00 00
storeb &rax dl
pop rdx
mov rbx rax
mov rsi rdi
call :append-reference-to-dynarray
mov rdi rsi
pop rsi
pop rbx
pop rax
ret

define-label:
push rax
push rbx
push rcx
push rsi
push rbx
push rsi
addi rsi 11 00 00 00
call :string-size
mov rcx rax
subi rcx 02 00 00 00
mov rbx rsi
movi esi 01 00 00 00
call :new-symbol
push rax
mov rbx rax
addi rbx 11 00 00 00
mov rsi rdx
call :find-definition
cmpi rax ff ff ff ff
pop rax
pop rsi
pop rbx
jne :duplicate-label-fault
mov rbx rax
mov rsi rdx
call :append-reference-to-dynarray
mov rdx rsi
pop rsi
pop rcx
pop rbx
pop rax
ret

add-instruction-sememe:
push rax
push rbx
push rsi
call :new-instruction-sememe
loadb ebx &rax
cmpi ebx 4c 00 00 00
jne :add-instruction-sememe-record
call :add-import-symbols
add-instruction-sememe-record:
call :record-label-uses
mov rbx rax
mov rsi rdi
call :append-reference-to-dynarray
mov rdi rsi
pop rsi
pop rbx
pop rax
ret

new-instruction-sememe:
push rbx
push rdx
push rsi
push rdi
push rcx
movi edx 02 00 00 00
new-instruction-sememe-measure:
addi rcx 01 00 00 00
call :next-member-lexeme
or rax rax
je :new-instruction-sememe-allocate
push rsi
mov rsi rax
call :token-size
add rdx rax
pop rsi
jmp :new-instruction-sememe-measure
new-instruction-sememe-allocate:
mov rdi rcx
pop rcx
push rsi
mov rsi rdx
call :alloc
mov rdx rax
pop rsi
mov rbx rcx
call :load-reference-in-dynarray
push rsi
mov rsi rax
addi rsi 11 00 00 00
push rdx
movi edx :mnemonic-str-list
call :index-of-string-in-list
pop rdx
storeb &rdx al
pop rsi
push rdx
addi rdx 01 00 00 00
new-instruction-sememe-copy:
addi rcx 01 00 00 00
call :next-member-lexeme
or rax rax
je :new-instruction-sememe-done
push rsi
mov rsi rax
mov rbx rax
call :token-size
push rdx
mov rsi rdx
mov rdx rax
call :memcpy
pop rdx
add rdx rax
pop rsi
jmp :new-instruction-sememe-copy
new-instruction-sememe-done:
xor eax eax
storeb &rdx al
pop rax
mov rcx rdi
pop rdi
pop rsi
pop rdx
pop rbx
ret

record-label-uses:
push rax
push rbx
push rcx
push rsi
push rdi
mov rdi rax
addi rdi 01 00 00 00
record-label-uses-loop:
loadb eax &rdi
or eax eax
je :record-label-uses-done
cmpi eax 04 00 00 00
jne :record-label-uses-next
mov rsi rdi
addi rsi 11 00 00 00
call :string-size
mov rcx rax
subi rcx 02 00 00 00
mov rbx rsi
addi rbx 01 00 00 00
movi esi 02 00 00 00
call :new-symbol
mov rbx rax
mov rsi rdx
call :append-reference-to-dynarray
mov rdx rsi
record-label-uses-next:
mov rsi rdi
call :token-size
add rdi rax
jmp :record-label-uses-loop
record-label-uses-done:
pop rdi
pop rsi
pop rcx
pop rbx
pop rax
ret

duplicate-label-fault:
mov rdx rsi
movi esi :duplicate-label-fault-str
jmp :member-fault
duplicate-label-fault-str:
db "duplicate label fault: " 00

require-no-names:
push rax
push rbx
push rsi
mov rsi rdx
xor ebx ebx
require-no-names-loop:
call :fill-of-dynarray
cmp rbx rax
jae :require-no-names-done
call :load-reference-in-dynarray
addi rbx 01 00 00 00
loadb eax &rax
or eax eax
je :require-no-names-loop
cmpi eax 03 00 00 00
je :require-no-names-loop
pop rsi
pop rbx
jmp :name-fault
require-no-names-done:
pop rsi
pop rbx
pop rax
ret
require-loadable-sememes:
push rax
push rbx
push rcx
push rdx
push rdi
push rbp
mov rbp rdi
mov rcx rbx
xor ebx ebx
xor edx edx
require-loadable-sememes-loop:
call :fill-of-dynarray
cmp rbx rax
jae :require-loadable-sememes-done
call :load-reference-in-dynarray
addi rbx 01 00 00 00
mov rdi rax
loadb eax &rdi
cmpi eax fd 00 00 00
je :require-loadable-sememes-file
jae :require-loadable-sememes-loop
cmpi eax 4b 00 00 00
je :require-loadable-sememes-elf
cmpi eax 4c 00 00 00
je :require-loadable-sememes-pe
call :find-label-use-fault
jmp :require-loadable-sememes-check
require-loadable-sememes-elf:
call :find-elf-header-fault
jmp :require-loadable-sememes-check
require-loadable-sememes-pe:
call :find-pe-header-fault
require-loadable-sememes-check:
or rax rax
je :require-loadable-sememes-loop
mov rsi rax
jmp :sememe-fault
require-loadable-sememes-file:
call :load-file-source
mov rcx rax
addi rdx 01 00 00 00
jmp :require-loadable-sememes-loop
require-loadable-sememes-done:
pop rbp
pop rdi
pop rdx
pop rcx
pop rbx
pop rax
ret

find-label-use-fault:
call :is-sign-extended-label-use
or eax eax
je :find-label-use-fault-none
load rax &rdi+08
shr rax 1f
or rax rax
je :find-label-use-fault-none
movi eax :label-address-fault-str
ret
find-label-use-fault-none:
xor eax eax
ret
label-address-fault-str:
db "label address fault: " 00

is-sign-extended-label-use:
loadb eax &rdi+05
or eax eax
je :is-sign-extended-label-use-no
loadb eax &rdi+02
or eax eax
jne :is-sign-extended-label-use-no
call :second-operand-spec
cmpi eax 43 00 00 00
jne :is-sign-extended-label-use-no
movi eax 01 00 00 00
ret
is-sign-extended-label-use-no:
xor eax eax
ret

sememe-fault:
mov rbx rcx
load rdx &rdi+10
load rcx &rdi+18
load rdi &rdi+20
jmp :semantic-fault

machine-fault-str:
db "machine fault: " 00
entry-point-fault-str:
db "entry point fault: " 00
memory-size-fault-str:
db "memory size fault: " 00

load-file-source:
push rbx
push rsi
mov rsi rbp
mov rbx rdx
call :get-in-dynarray
load rax &rax+10
pop rsi
pop rbx
ret

name-fault:
mov rbp rdi
mov rdi rbx
xor ebx ebx
xor edx edx
name-fault-find:
call :load-reference-in-dynarray
addi rbx 01 00 00 00
loadb ecx &rax
cmpi ecx ff 00 00 00
je :name-fault-found
cmpi ecx fd 00 00 00
je :name-fault-file
loadb ecx &rax+05
or ecx ecx
je :name-fault-find
name-fault-found:
mov rbx rdi
cmpi ecx ff 00 00 00
je :name-fault-definition
load rdx &rax+10
load rcx &rax+18
load rdi &rax+20
movi esi :name-fault-str
jmp :semantic-fault
name-fault-definition:
mov rdx rax
movi esi :name-fault-str
jmp :member-fault
name-fault-file:
call :load-file-source
mov rdi rax
addi rdx 01 00 00 00
jmp :name-fault-find

name-fault-str:
db "name fault: " 00

new-symbol:
push rbx
push rdx
push rsi
mov rsi rcx
addi rsi 12 00 00 00
call :alloc
pop rsi
storeb &rax sil
xor edx edx
store &rax+01 rdx
store &rax+09 rdx
push rsi
mov rsi rax
addi rsi 11 00 00 00
mov rdx rcx
call :memcpy
add rsi rcx
xor edx edx
storeb &rsi dl
pop rsi
pop rdx
pop rbx
ret

find-definition:
push rbx
push rcx
push rdx
push rsi
mov rdx rbx
xor ecx ecx
find-definition-loop:
call :fill-of-dynarray
cmp rcx rax
jae :find-definition-missing
mov rbx rcx
call :load-reference-in-dynarray
loadb ebx &rax
cmpi ebx 01 00 00 00
je :find-definition-compare
cmpi ebx 03 00 00 00
jne :find-definition-next
find-definition-compare:
push rsi
mov rsi rax
addi rsi 11 00 00 00
mov rbx rdx
call :string-equal
pop rsi
or eax eax
jne :find-definition-found
find-definition-next:
addi rcx 01 00 00 00
jmp :find-definition-loop
find-definition-found:
mov rax rcx
jmp :find-definition-done
find-definition-missing:
xor eax eax
not rax
find-definition-done:
pop rsi
pop rdx
pop rcx
pop rbx
ret

next-symbol-of-kind:
push rbx
push rdx
next-symbol-of-kind-loop:
call :load-reference-in-dynarray
loadb edx &rax
cmp rdx rcx
je :next-symbol-of-kind-found
addi rbx 01 00 00 00
jmp :next-symbol-of-kind-loop
next-symbol-of-kind-found:
mov rax rbx
pop rdx
pop rbx
ret

next-member-lexeme:
push rbx
next-member-lexeme-loop:
call :fill-of-dynarray
cmp rcx rax
jae :next-member-lexeme-end
mov rbx rcx
call :load-reference-in-dynarray
loadb ebx &rax
or ebx ebx
je :next-member-lexeme-end
cmpi ebx 01 00 00 00
jne :next-member-lexeme-done
addi rcx 01 00 00 00
jmp :next-member-lexeme-loop
next-member-lexeme-end:
xor eax eax
next-member-lexeme-done:
pop rbx
ret

token-size:
push rsi
addi rsi 11 00 00 00
call :string-size
addi rax 11 00 00 00
pop rsi
ret

member-fault:
push rsi
mov rsi rdx
addi rsi 11 00 00 00
call :utf8-char-count
mov rdi rax
load rcx &rdx+09
load rdx &rdx+01
pop rsi
jmp :semantic-fault

semantic-fault:
push rsi
mov rsi rbx
xor ebx ebx
call :get-in-dynarray
mov rbx rax
call :fill-of-dynarray
shl rax 02
add rax rbx
push rax
mov rax rbx
semantic-fault-line:
cmpi rdx 01 00 00 00
jbe :semantic-fault-mark
load esi &rax
addi rax 04 00 00 00
cmpi esi 0a 00 00 00
jne :semantic-fault-line
subi rdx 01 00 00 00
jmp :semantic-fault-line
semantic-fault-mark:
shl rcx 02
subi rcx 04 00 00 00
add rcx rax
shl rdi 02
add rdi rcx
pop rdx
pop rsi
jmp :source-fault

find-header-sememe:
push rbx
push rcx
xor ebx ebx
find-header-sememe-loop:
call :fill-of-dynarray
cmp rbx rax
jae :find-header-sememe-missing
call :load-reference-in-dynarray
addi rbx 01 00 00 00
loadb ecx &rax
cmpi ecx fd 00 00 00
jae :find-header-sememe-loop
cmpi ecx 4b 00 00 00
je :find-header-sememe-done
cmpi ecx 4c 00 00 00
je :find-header-sememe-done
find-header-sememe-missing:
xor eax eax
find-header-sememe-done:
pop rcx
pop rbx
ret

add-to-file-size:
or rsi rsi
je :add-to-file-size-done
push rax
load rax &rsi+08
add rax rbx
store &rsi+08 rax
pop rax
add-to-file-size-done:
ret

first-operand-spec:
push rbx
loadb eax &rdi
add rax rax
movi ebx :mnemonic-operand-list
add rbx rax
loadb eax &rbx
pop rbx
ret

second-operand-spec:
push rbx
loadb eax &rdi
add rax rax
movi ebx :mnemonic-operand-list
add rbx rax
loadb eax &rbx+01
pop rbx
ret

mnemonic-operand-list:
db 00 00 00 00 00 00 01 00 01 00 40 00 60 00 0f 00
db 0f 00 0f 00 0f 00 0f 00 0f 41 0f 41 0f 41 0f 42
db 0f 43 0f 43 0f 43 0f 43 0f 43 0f 43 0f 0f 0f 0f
db 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 20 07 20 20 0f
db 20 08 40 00 40 00 40 00 40 00 40 00 40 00 40 00
db 40 00 40 00 40 00 10 10 10 10 10 10 10 10 10 10
db 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10
db 02 10 10 10 02 10 10 02 10 02 10 20 20 10 10 20
db 20 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10
db 10 10 10 10 10 10 00 00 00 00
