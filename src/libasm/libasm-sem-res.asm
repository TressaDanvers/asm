resolve-names:
push rax
push rbx
push rdi
call :find-header-sememe
mov rdi rax
resolve-names-loop:
call :place-labels
call :grow-jumps
or rax rax
je :resolve-names-replace
mov rbx rax
push rsi
mov rsi rdi
call :add-to-file-size
pop rsi
jmp :resolve-names-loop
resolve-names-replace:
call :replace-labels
pop rdi
pop rbx
pop rax
ret

place-labels:
push rax
push rbx
push rcx
push rdi
xor ebx ebx
xor ecx ecx
push rbx
push rbx
place-labels-loop:
call :fill-of-dynarray
cmp rbx rax
jae :place-labels-done
call :load-reference-in-dynarray
mov rdi rax
loadb eax &rdi
cmpi eax ff 00 00 00
je :place-labels-definition
cmpi eax fd 00 00 00
je :place-labels-file
load rax &rdi+28
add rcx rax
jmp :place-labels-next
place-labels-definition:
push rbx
push rsi
mov rsi rdx
push rcx
movi ecx 01 00 00 00
load rbx &rsp+18
call :next-symbol-of-kind
pop rcx
mov rbx rax
addi rax 01 00 00 00
store &rsp+10 rax
call :load-reference-in-dynarray
store &rax+01 rcx
load rbx &rsp+28
add rbx rcx
store &rax+09 rbx
pop rsi
pop rbx
jmp :place-labels-next
place-labels-file:
push rbx
push rsi
mov rsi rdx
push rcx
xor ecx ecx
load rbx &rsp+20
call :next-symbol-of-kind
pop rcx
mov rbx rax
addi rax 01 00 00 00
store &rsp+18 rax
call :load-reference-in-dynarray
store &rax+01 rcx
pop rsi
pop rbx
place-labels-next:
addi rbx 01 00 00 00
jmp :place-labels-loop
place-labels-done:
pop rax
pop rax
pop rdi
pop rcx
pop rbx
pop rax
ret

grow-jumps:
push rbx
push rcx
push rdi
xor ebx ebx
xor ecx ecx
push rbx
push rbx
grow-jumps-loop:
call :fill-of-dynarray
cmp rbx rax
jae :grow-jumps-done
call :load-reference-in-dynarray
mov rdi rax
loadb eax &rdi
cmpi eax fd 00 00 00
jae :grow-jumps-next
load rax &rdi+28
add rcx rax
loadb eax &rdi+05
or eax eax
je :grow-jumps-next
push rbx
push rsi
mov rsi rdx
push rcx
movi ecx 02 00 00 00
load rbx &rsp+20
call :next-symbol-of-kind
pop rcx
mov rbx rax
addi rax 01 00 00 00
store &rsp+18 rax
call :resolve-use
load rbx &rsp+10
add rbx rax
store &rsp+10 rbx
pop rsi
pop rbx
grow-jumps-next:
addi rbx 01 00 00 00
jmp :grow-jumps-loop
grow-jumps-done:
pop rax
pop rbx
pop rdi
pop rcx
pop rbx
ret

resolve-use:
push rbx
push rcx
push rdx
call :load-reference-in-dynarray
push rax
load rbx &rdi+08
call :load-reference-in-dynarray
mov rdx rax
pop rax
load rbx &rdx+09
store &rax+09 rbx
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
jne :resolve-use-wide
loadb ebx &rdi
cmpi ebx 0f 00 00 00
je :resolve-use-wide
mov rbx rcx
subi rbx 01 00 00 00
store &rax+01 rbx
load rbx &rdx+01
sub rbx rcx
addi rbx 80 00 00 00
cmpi rbx 00 01 00 00
jb :resolve-use-kept
xor ebx ebx
storeb &rdi+07 bl
load rbx &rdi+28
call :size-of-form
store &rdi+28 rax
sub rax rbx
jmp :resolve-use-done
resolve-use-wide:
mov rbx rcx
subi rbx 04 00 00 00
store &rax+01 rbx
resolve-use-kept:
xor eax eax
resolve-use-done:
pop rdx
pop rcx
pop rbx
ret

replace-labels:
push rax
push rbx
push rcx
push rdi
xor ebx ebx
xor ecx ecx
replace-labels-loop:
call :fill-of-dynarray
cmp rbx rax
jae :replace-labels-done
call :load-reference-in-dynarray
mov rdi rax
loadb eax &rdi
cmpi eax ff 00 00 00
je :replace-labels-definition
cmpi eax fd 00 00 00
je :replace-labels-next
load rax &rdi+28
add rcx rax
loadb eax &rdi+05
or eax eax
je :replace-labels-next
call :replace-label
jmp :replace-labels-next
replace-labels-definition:
movi eax fe 00 00 00
storeb &rdi al
replace-labels-next:
addi rbx 01 00 00 00
jmp :replace-labels-loop
replace-labels-done:
pop rdi
pop rcx
pop rbx
pop rax
ret

replace-label:
push rax
push rbx
push rsi
mov rsi rdx
load rbx &rdi+08
call :load-reference-in-dynarray
mov rbx rax
call :first-operand-spec
cmpi eax 40 00 00 00
je :replace-label-relative
cmpi eax 60 00 00 00
je :replace-label-relative
load rax &rbx+09
jmp :replace-label-store
replace-label-relative:
load rax &rbx+01
sub rax rcx
replace-label-store:
store &rdi+08 rax
movi eax 02 00 00 00
storeb &rdi+05 al
pop rsi
pop rbx
pop rax
ret
