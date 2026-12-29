binary-analysis:
push rsi
call :new-analysis
mov rsi rax
call :reach-analysis
call :analyze-header
call :analyze-content
load rax &rsi+18
call :release-analysis
pop rsi
ret

analyze-content:
push rax
push rbx
push rcx
analyze-content-loop:
load rax &rsi+38
load rcx &rsi+08
cmp rax rcx
jae :analyze-content-done
call :analyze-position
jmp :analyze-content-loop
analyze-content-done:
call :flush-data
load rbx &rsi+08
call :append-row-sememes
pop rcx
pop rbx
pop rax
ret

analyze-header:
push rax
push rbx
call :check-header-rows
or rax rax
je :analyze-header-done
push rsi
load rbx &rsi+08
load rsi &rsi
call :header-sememe
pop rsi
or rax rax
je :analyze-header-done
xor ebx ebx
call :append-row-sememes
mov rbx rax
call :append-sememe
load rax &rbx+28
store &rsi+38 rax
analyze-header-done:
pop rbx
pop rax
ret

analyze-position:
push rax
push rbx
push rcx
push rdx
call :bound-position
load rax &rsi+38
load rcx &rsi+28
cmp rax rcx
jb :analyze-position-data
load rbx &rsi+58
call :find-use
store &rsi+58 rdx
mov rbx rax
or rax rax
je :analyze-position-instruction
load rax &rbx+08
load rcx &rsi+38
cmp rax rcx
jne :analyze-position-instruction
call :analyze-reference
jmp :analyze-position-result
analyze-position-instruction:
call :analyze-instruction
analyze-position-result:
or rax rax
jne :analyze-position-done
analyze-position-data:
call :count-data-byte
analyze-position-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

analyze-reference:
push rbx
push rcx
push rdx
push rdi
mov rdi rbx
load rax &rsi+38
addi rax 08 00 00 00
load rcx &rsi+40
cmp rax rcx
ja :analyze-reference-reject
load rbx &rsi+58
addi rbx 01 00 00 00
call :find-use
or rax rax
je :analyze-reference-value
load rcx &rax+08
load rax &rsi+38
addi rax 08 00 00 00
cmp rcx rax
jb :analyze-reference-reject
analyze-reference-value:
load rdx &rsi
load rax &rsi+38
add rdx rax
load eax &rdx
load ecx &rdi+18
cmp eax ecx
jne :analyze-reference-reject
load eax &rdx+04
or eax eax
jne :analyze-reference-reject
call :flush-data
load rbx &rsi+38
call :append-row-sememes
push rsi
mov rsi rdx
load rbx &rdi+10
call :reference-sememe
pop rsi
mov rbx rax
call :append-sememe
load rax &rsi+38
addi rax 08 00 00 00
store &rsi+38 rax
movi eax 01 00 00 00
jmp :analyze-reference-done
analyze-reference-reject:
xor eax eax
analyze-reference-done:
pop rdi
pop rdx
pop rcx
pop rbx
ret

analyze-instruction:
push rbx
push rcx
push rdx
push rdi
push rbp
mov rbp rbx
load rax &rsi+20
or rax rax
je :analyze-instruction-decode
load rcx &rsi+38
add rax rcx
loadb eax &rax
cmpi eax 01 00 00 00
jne :analyze-instruction-reject
analyze-instruction-decode:
load rbx &rsi+38
call :decode-at
or rax rax
je :analyze-instruction-reject
mov rdi rax
load rcx &rsi+38
add rcx rdx
load rax &rsi+40
cmp rcx rax
ja :analyze-instruction-release
or rbp rbp
je :analyze-instruction-append
load rax &rbp+08
cmp rax rcx
jae :analyze-instruction-append
mov rbx rbp
mov rdx rcx
call :label-instruction
or rax rax
je :analyze-instruction-release
mov rdi rax
analyze-instruction-append:
call :flush-data
load rbx &rsi+38
call :append-row-sememes
mov rbx rdi
call :append-sememe
store &rsi+38 rcx
movi eax 01 00 00 00
jmp :analyze-instruction-done
analyze-instruction-release:
push rsi
mov rsi rdi
call :free
pop rsi
analyze-instruction-reject:
xor eax eax
analyze-instruction-done:
pop rbp
pop rdi
pop rdx
pop rcx
pop rbx
ret

label-instruction:
push rbx
push rcx
push rdx
push rsi
call :label-width
or rax rax
je :label-instruction-reject
load rcx &rbx+08
add rcx rax
cmp rcx rdx
jne :label-instruction-reject
push rbx
push rdx
load rbx &rsi+58
addi rbx 01 00 00 00
call :find-use
pop rdx
pop rbx
or rax rax
je :label-instruction-value
load rax &rax+08
cmp rax rdx
jb :label-instruction-reject
label-instruction-value:
call :check-label-value
or rax rax
je :label-instruction-reject
mov rsi rdi
load rbx &rbx+10
call :named-sememe
jmp :label-instruction-done
label-instruction-reject:
xor eax eax
label-instruction-done:
pop rsi
pop rdx
pop rcx
pop rbx
ret

flush-data:
push rax
push rbx
push rcx
flush-data-loop:
load rcx &rsi+50
or rcx rcx
je :flush-data-done
load rbx &rsi+38
sub rbx rcx
call :append-row-sememes
cmpi rcx 10 00 00 00
jbe :flush-data-line
movi ecx 10 00 00 00
flush-data-line:
load rax &rsi+50
sub rax rcx
store &rsi+50 rax
push rsi
load rsi &rsi
add rsi rbx
mov rbx rcx
call :data-sememe
pop rsi
mov rbx rax
call :append-sememe
jmp :flush-data-loop
flush-data-done:
pop rcx
pop rbx
pop rax
ret

append-row-sememes:
push rax
push rbx
push rcx
push rdx
mov rcx rbx
append-row-sememes-loop:
load rbx &rsi+48
call :row-at
or rax rax
je :append-row-sememes-done
load rdx &rax+08
cmp rdx rcx
ja :append-row-sememes-done
addi rbx 01 00 00 00
store &rsi+48 rbx
load rdx &rax
cmpi edx 01 00 00 00
je :append-row-sememes-loop
push rsi
load rsi &rax+10
or rdx rdx
je :append-row-sememes-definition
call :file-sememe
jmp :append-row-sememes-append
append-row-sememes-definition:
call :definition-sememe
append-row-sememes-append:
pop rsi
mov rbx rax
call :append-sememe
jmp :append-row-sememes-loop
append-row-sememes-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

append-sememe:
push rdx
push rsi
mov rdx rsi
load rsi &rsi+18
call :append-reference-to-dynarray
store &rdx+18 rsi
pop rsi
pop rdx
ret

new-analysis:
push rcx
push rsi
push rdi
mov rdi rsi
movi esi 60 00 00 00
call :alloc
store &rax rdi
store &rax+08 rbx
store &rax+10 rdx
mov rdi rax
movi esi 08 00 00 00
call :new-dynarray
store &rdi+18 rax
xor eax eax
store &rdi+20 rax
store &rdi+28 rax
store &rdi+30 rax
store &rdi+38 rax
store &rdi+40 rax
store &rdi+48 rax
store &rdi+50 rax
store &rdi+58 rax
mov rsi rdi
call :measure-header
call :measure-base
mov rax rdi
pop rdi
pop rsi
pop rcx
ret

measure-header:
push rax
push rbx
push rcx
push rdx
load rbx &rsi
load rcx &rsi+08
xor eax eax
cmpi rcx 40 00 00 00
jb :measure-header-store
load edx &rbx
cmpi edx 4D 5A 00 00
jne :measure-header-elf
cmpi rcx 00 06 00 00
jb :measure-header-store
movi eax 00 06 00 00
jmp :measure-header-store
measure-header-elf:
cmpi edx 7F 45 4C 46
jne :measure-header-store
loadb edx &rbx+04
cmpi edx 02 00 00 00
jne :measure-header-store
load rax &rbx+20
cmp rax rcx
ja :measure-header-minimum
load eax &rbx+36
mov ebx eax
andi eax FF FF 00 00
shr ebx 10
mul ebx
load rbx &rsi
load rdx &rbx+20
add rax rdx
cmp rax rcx
jbe :measure-header-fit
mov rax rcx
measure-header-fit:
cmpi rax 40 00 00 00
jae :measure-header-store
measure-header-minimum:
movi eax 40 00 00 00
measure-header-store:
store &rsi+28 rax
pop rdx
pop rcx
pop rbx
pop rax
ret

measure-base:
push rax
push rbx
push rcx
xor ebx ebx
measure-base-loop:
call :row-at
or rax rax
je :measure-base-done
load rcx &rax
or rcx rcx
je :measure-base-definition
addi rbx 01 00 00 00
jmp :measure-base-loop
measure-base-definition:
load rcx &rax+18
load rax &rax+08
sub rcx rax
store &rsi+30 rcx
measure-base-done:
pop rcx
pop rbx
pop rax
ret

release-analysis:
push rsi
load rsi &rsi+20
or rsi rsi
je :release-analysis-context
call :free
release-analysis-context:
pop rsi
jmp :free

check-header-rows:
push rbx
push rcx
push rdx
load rdx &rsi+28
xor ebx ebx
check-header-rows-loop:
call :row-at
or rax rax
je :check-header-rows-pass
load rcx &rax+08
cmp rcx rdx
jae :check-header-rows-pass
or rcx rcx
jne :check-header-rows-reject
load rcx &rax
cmpi ecx 01 00 00 00
je :check-header-rows-reject
addi rbx 01 00 00 00
jmp :check-header-rows-loop
check-header-rows-pass:
movi eax 01 00 00 00
jmp :check-header-rows-done
check-header-rows-reject:
xor eax eax
check-header-rows-done:
pop rdx
pop rcx
pop rbx
ret

bound-position:
push rax
push rbx
push rcx
push rdx
load rcx &rsi+38
load rax &rsi+40
cmp rcx rax
jb :bound-position-done
call :flush-data
load rbx &rsi+48
bound-position-loop:
call :row-at
or rax rax
je :bound-position-end
load rdx &rax
cmpi edx 01 00 00 00
je :bound-position-next
load rdx &rax+08
cmp rdx rcx
ja :bound-position-store
bound-position-next:
addi rbx 01 00 00 00
jmp :bound-position-loop
bound-position-end:
load rdx &rsi+08
bound-position-store:
store &rsi+40 rdx
bound-position-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

find-use:
push rbx
push rcx
mov rdx rbx
find-use-loop:
mov rbx rdx
call :row-at
or rax rax
je :find-use-done
load rcx &rax
cmpi ecx 01 00 00 00
jne :find-use-next
load rcx &rax+08
load rbx &rsi+38
cmp rcx rbx
jae :find-use-done
find-use-next:
addi rdx 01 00 00 00
jmp :find-use-loop
find-use-done:
pop rcx
pop rbx
ret

row-at:
push rsi
load rsi &rsi+10
or rsi rsi
je :row-at-missing
call :fill-of-dynarray
cmp rbx rax
jae :row-at-missing
call :get-in-dynarray
jmp :row-at-done
row-at-missing:
xor eax eax
row-at-done:
pop rsi
ret

label-width:
push rbx
call :first-operand-spec
cmpi eax 40 00 00 00
je :label-width-relative
cmpi eax 60 00 00 00
jne :label-width-immediate
loadb eax &rdi+01
or eax eax
jne :label-width-none
label-width-relative:
movi eax 01 00 00 00
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :label-width-done
movi eax 04 00 00 00
jmp :label-width-done
label-width-immediate:
loadb eax &rdi+07
or eax eax
jne :label-width-none
loadb ebx &rdi+02
loadb eax &rdi
cmpi eax 0f 00 00 00
jne :label-width-arithmetic
cmpi ebx 01 00 00 00
jne :label-width-none
movi eax 04 00 00 00
jmp :label-width-done
label-width-arithmetic:
cmpi eax 10 00 00 00
jb :label-width-none
cmpi eax 15 00 00 00
ja :label-width-none
cmpi ebx 02 00 00 00
jae :label-width-none
movi eax 04 00 00 00
jmp :label-width-done
label-width-none:
xor eax eax
label-width-done:
pop rbx
ret

check-label-value:
push rcx
push rdx
load rcx &rbx+18
call :first-operand-spec
cmpi eax 40 00 00 00
je :check-label-value-relative
cmpi eax 60 00 00 00
jne :check-label-value-compare
check-label-value-relative:
load rax &rsi+30
add rdx rax
sub rcx rdx
check-label-value-compare:
load rax &rdi+08
cmp eax ecx
movi eax 01 00 00 00
je :check-label-value-done
xor eax eax
check-label-value-done:
pop rdx
pop rcx
ret

count-data-byte:
push rax
load rax &rsi+50
addi rax 01 00 00 00
store &rsi+50 rax
load rax &rsi+38
addi rax 01 00 00 00
store &rsi+38 rax
pop rax
ret
