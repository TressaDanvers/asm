reach-analysis:
push rax
push rbx
push rcx
push rdx
call :find-entry
cmpi rax ff ff ff ff
je :reach-analysis-done
mov rbx rax
push rsi
load rsi &rsi+08
addi rsi 01 00 00 00
call :new-map
mov rdx rax
movi esi 08 00 00 00
call :new-dynarray
mov rsi rax
call :append-reference-to-dynarray
mov rcx rsi
pop rsi
reach-analysis-loop:
push rsi
mov rsi rcx
call :fill-of-dynarray
or rax rax
je :reach-analysis-finish
call :last-in-dynarray
load rbx &rax
call :remove-last-in-dynarray
pop rsi
call :walk-path
or rax rax
jne :reach-analysis-loop
push rsi
mov rsi rdx
call :free
jmp :reach-analysis-release
reach-analysis-finish:
load rsi &rsp
store &rsi+20 rdx
reach-analysis-release:
mov rsi rcx
call :release-dynarray
pop rsi
reach-analysis-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

walk-path:
push rbx
push rdx
push rdi
push rbp
mov rbp rdx
xor edi edi
walk-path-loop:
load rax &rsi+08
cmp rbx rax
jae :walk-path-end
load rax &rsi+28
cmp rbx rax
jb :walk-path-end
mov rax rbp
add rax rbx
loadb edx &rax
or edx edx
jne :walk-path-end
movi edx 01 00 00 00
storeb &rax dl
call :decode-at
or rax rax
je :walk-path-end
add rbx rdx
mov rdx rax
call :follow-instruction
push rsi
mov rsi rdx
call :free
pop rsi
cmpi eax 01 00 00 00
je :walk-path-loop
cmpi eax 02 00 00 00
jne :walk-path-end
xor eax eax
jmp :walk-path-done
walk-path-end:
movi eax 01 00 00 00
walk-path-done:
pop rbp
pop rdi
pop rdx
pop rbx
ret

follow-instruction:
loadb eax &rdx
cmpi eax 01 00 00 00
je :follow-instruction-stop
cmpi eax 02 00 00 00
je :follow-instruction-system
cmpi eax 05 00 00 00
je :follow-instruction-call
cmpi eax 06 00 00 00
je :follow-instruction-jump
cmpi eax 21 00 00 00
jb :follow-instruction-other
cmpi eax 2a 00 00 00
ja :follow-instruction-other
call :push-target
movi eax 01 00 00 00
ret
follow-instruction-system:
cmpi edi 3c 00 00 00
je :follow-instruction-stop
cmpi edi e7 00 00 00
je :follow-instruction-stop
follow-instruction-clear:
xor edi edi
movi eax 01 00 00 00
ret
follow-instruction-call:
call :push-target
jmp :follow-instruction-clear
follow-instruction-jump:
loadb eax &rdx+01
or eax eax
jne :follow-instruction-abandon
call :push-target
follow-instruction-stop:
xor eax eax
ret
follow-instruction-abandon:
movi eax 02 00 00 00
ret
follow-instruction-other:
call :track-accumulator
movi eax 01 00 00 00
ret

find-entry:
push rbx
push rcx
push rdx
load rdx &rsi+28
xor eax eax
or rdx rdx
je :find-entry-bounds
load rbx &rsi
loadb ecx &rbx
cmpi ecx 4d 00 00 00
je :find-entry-pe
cmpi rdx 78 00 00 00
jb :find-entry-none
load rbx &rsi
load rax &rbx+20
cmpi rax 40 00 00 00
jne :find-entry-none
loadb eax &rbx+38
or eax eax
je :find-entry-none
load rax &rbx+18
load rcx &rbx+50
sub rax rcx
load rcx &rbx+48
add rax rcx
jmp :find-entry-bounds
find-entry-pe:
load eax &rbx+68
subi rax 00 0e 00 00
find-entry-bounds:
load rcx &rsi+08
cmp rax rcx
jae :find-entry-none
cmp rax rdx
jae :find-entry-done
find-entry-none:
xor eax eax
not rax
find-entry-done:
pop rdx
pop rcx
pop rbx
ret

new-map:
push rcx
push rdx
call :alloc
mov rcx rax
mov rdx rax
add rdx rsi
new-map-loop:
cmp rcx rdx
jae :new-map-done
push rax
xor eax eax
storeb &rcx al
pop rax
addi rcx 01 00 00 00
jmp :new-map-loop
new-map-done:
pop rdx
pop rcx
ret

push-target:
push rax
push rbx
load rax &rdx+08
add rbx rax
load rax &rsi+08
cmp rbx rax
jae :push-target-done
load rax &rsi+28
cmp rbx rax
jb :push-target-done
push rsi
mov rsi rcx
call :append-reference-to-dynarray
mov rcx rsi
pop rsi
push-target-done:
pop rbx
pop rax
ret

track-accumulator:
push rax
push rbx
loadb eax &rdx+03
loadb ebx &rdx
cmpi ebx 0f 00 00 00
jne :track-accumulator-implicit
or eax eax
jne :track-accumulator-done
loadb eax &rdx+07
cmpi eax 02 00 00 00
je :track-accumulator-clear
loadb eax &rdx+02
cmpi eax 02 00 00 00
jae :track-accumulator-clear
load edi &rdx+08
jmp :track-accumulator-done
track-accumulator-implicit:
cmpi ebx 08 00 00 00
jb :track-accumulator-operand
cmpi ebx 0b 00 00 00
jbe :track-accumulator-clear
track-accumulator-operand:
or eax eax
jne :track-accumulator-done
loadb eax &rdx+02
cmpi eax 04 00 00 00
jae :track-accumulator-done
push rdi
mov rdi rdx
call :first-operand-spec
pop rdi
or eax eax
je :track-accumulator-done
cmpi eax 20 00 00 00
jae :track-accumulator-done
track-accumulator-clear:
xor edi edi
track-accumulator-done:
pop rbx
pop rax
ret
