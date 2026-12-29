graphical-analysis:
push rbx
push rcx
push rdx
push rsi
call :read-file
push rax
mov rbx rax
mov rcx rax
add rcx rdx
movi esi 04 00 00 00
call :new-dynarray
mov rsi rax
graphical-analysis-loop:
cmp rbx rcx
jae :graphical-analysis-done
call :check-if-valid-grapheme
or eax eax
je :invalid-grapheme-fault
call :load-grapheme
add rdx rbx
push rax
mov rbx rsp
call :append-to-dynarray
pop rax
mov rbx rdx
jmp :graphical-analysis-loop
graphical-analysis-done:
mov rax rsi
pop rsi
call :free
pop rsi
pop rdx
pop rcx
pop rbx
ret

check-if-valid-grapheme:
push rcx
push rdx
loadb eax &rbx
or eax eax
je :check-if-valid-grapheme-invalid
cmpi eax 80 00 00 00
jb :check-if-valid-grapheme-valid
cmpi eax c2 00 00 00
jb :check-if-valid-grapheme-invalid
cmpi eax f4 00 00 00
ja :check-if-valid-grapheme-invalid
call :second-byte-range
loadb eax &rbx+01
cmp eax edx
jb :check-if-valid-grapheme-invalid
cmp eax ecx
ja :check-if-valid-grapheme-invalid
loadb eax &rbx
cmpi eax e0 00 00 00
jb :check-if-valid-grapheme-valid
loadb eax &rbx+02
andi eax c0 00 00 00
cmpi eax 80 00 00 00
jne :check-if-valid-grapheme-invalid
loadb eax &rbx
cmpi eax f0 00 00 00
jb :check-if-valid-grapheme-valid
loadb eax &rbx+03
andi eax c0 00 00 00
cmpi eax 80 00 00 00
jne :check-if-valid-grapheme-invalid
check-if-valid-grapheme-valid:
movi eax 01 00 00 00
jmp :check-if-valid-grapheme-return
check-if-valid-grapheme-invalid:
xor eax eax
check-if-valid-grapheme-return:
pop rdx
pop rcx
ret

second-byte-range:
movi edx 80 00 00 00
movi ecx bf 00 00 00
cmpi eax e0 00 00 00
jne :second-byte-range-ed
movi edx a0 00 00 00
second-byte-range-ed:
cmpi eax ed 00 00 00
jne :second-byte-range-f0
movi ecx 9f 00 00 00
second-byte-range-f0:
cmpi eax f0 00 00 00
jne :second-byte-range-f4
movi edx 90 00 00 00
second-byte-range-f4:
cmpi eax f4 00 00 00
jne :second-byte-range-return
movi ecx 8f 00 00 00
second-byte-range-return:
ret

load-grapheme:
loadb eax &rbx
cmpi eax c0 00 00 00
jb :load-grapheme-one
cmpi eax e0 00 00 00
jb :load-grapheme-two
cmpi eax f0 00 00 00
jb :load-grapheme-three
load eax &rbx
movi edx 04 00 00 00
ret
load-grapheme-three:
load eax &rbx
andi eax ff ff ff 00
movi edx 03 00 00 00
ret
load-grapheme-two:
load eax &rbx
andi eax ff ff 00 00
movi edx 02 00 00 00
ret
load-grapheme-one:
movi edx 01 00 00 00
ret

invalid-grapheme-fault:
mov rdx rbx
call :fill-of-dynarray
mov rdi rax
movi eax 3f 00 00 00
invalid-grapheme-fault-append:
push rax
mov rbx rsp
call :append-to-dynarray
pop rax
addi rdx 01 00 00 00
cmp rdx rcx
jae :invalid-grapheme-fault-report
loadb eax &rdx
cmpi eax 0a 00 00 00
je :invalid-grapheme-fault-report
or eax eax
jne :invalid-grapheme-fault-append
movi eax 3f 00 00 00
jmp :invalid-grapheme-fault-append
invalid-grapheme-fault-report:
xor ebx ebx
call :get-in-dynarray
mov rbx rax
call :fill-of-dynarray
mov rdx rax
shl rdx 02
add rdx rbx
shl rdi 02
add rdi rbx
mov rcx rdi
addi rdi 04 00 00 00
movi esi :graphical-fault-str
jmp :source-fault
graphical-fault-str:
db "graphical fault: " 00
