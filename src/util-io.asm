source-fault:
push rsi
call :find-line-start
mov rbp rax
call :find-line-end
mov rbx rbp
mov rbp rax
call :string-size
addi rax 0c 00 00 00
push rax
mov rsi rbp
sub rsi rbx
add rsi rsi
add rsi rax
addi rsi 02 00 00 00
call :alloc
push rax
mov rsi rax
mov rdx rbp
call :write-line-text
mov rsi rax
mov rdx rdi
load rdi &rsp+08
call :write-caret-line
pop rdx
pop rax
pop rbx
xor esi esi
jmp :err-fatal

file-fault:
mov rdi rsi
mov rdx rax
movi esi 01 00 00 00
call :new-dynarray
mov rsi rax
call :append-string
movi ebx :reason-separator-str
call :append-string
call :append-errno
xor ebx ebx
call :append-byte
load rdx &rsi+18
mov rbx rdi
movi esi 02 00 00 00
jmp :err-fatal
reason-separator-str:
db ": " 00

info:
push rsi
movi esi :info-tag-str
call :print
pop rsi
jmp :log

info-tag-str:
db 1B "[1;34minformation:" 1B "[22;39m " 00

pass:
push rsi
movi esi :pass-tag-str
call :print
pop rsi
jmp :log

pass-tag-str:
db 1B "[1;32msuccess:" 1B "[22;39m " 00

warn:
push rsi
movi esi :warn-tag-str
call :printerr
pop rsi
jmp :logerr

warn-tag-str:
db 1B "[1;33mwarning:" 1B "[22;39m " 00

err:
push rsi
movi esi :err-tag-str
call :printerr
pop rsi
jmp :logerr

err-tag-str:
db 1B "[1;31merror:" 1B "[22;39m " 00

err-fatal:
push rsi
movi esi :err-fatal-tag-str
call :printerr
mov rsi rbx
mov rbx rdx
call :logerr
pop rsi
or esi esi
jne :exit
movi esi 01 00 00 00
jmp :exit

err-fatal-tag-str:
db 1B "[1;31mfatal error:" 1B "[22;39m " 00

log:
or rbx rbx
je :println
push rsi
movi esi :bold-str
call :print
pop rsi
call :print
push rsi
movi esi :normal-intensity-str
call :print
mov rsi rbx
call :println
pop rsi
ret

logerr:
or rbx rbx
je :printerrln
push rsi
movi esi :bold-str
call :printerr
pop rsi
call :printerr
push rsi
movi esi :normal-intensity-str
call :printerr
mov rsi rbx
call :printerrln
pop rsi
ret

bold-str:
db 1B "[1m" 00
normal-intensity-str:
db 1B "[22m" 00

println:
push rsi
call :print
movi esi :newline-str
call :print
pop rsi
ret

printerrln:
push rsi
call :printerr
movi esi :newline-str
call :printerr
pop rsi
ret

newline-str:
db 0A 00

print:
push rdi
movi edi 01 00 00 00
call :printfd
pop rdi
ret

printerr:
push rdi
movi edi 02 00 00 00
call :printfd
pop rdi
ret

write-view-to-file:
push rax
push rsi
push rsi
mov rsi rbx
call :create-file
pop rsi
push rbx
mov rbx rax
call :print-view
mov rsi rbx
pop rbx
or rdi rdi
je :write-view-to-file-close
call :make-executable
write-view-to-file-close:
call :close-file
pop rsi
pop rax
ret

make-dirs:
push rax
push rbx
mov rbx rsi
make-dirs-loop:
addi rbx 01 00 00 00
loadb eax &rbx
or eax eax
je :make-dirs-done
cmpi eax 2f 00 00 00
jne :make-dirs-loop
xor eax eax
storeb &rbx al
call :make-directory
movi eax 2f 00 00 00
storeb &rbx al
jmp :make-dirs-loop
make-dirs-done:
pop rbx
pop rax
ret

open-input:
call :open-for-reading
or rax rax
jl :open-input-fault
ret
open-input-fault:
mov rbx rsi
movi esi :cannot-open-input-str
jmp :file-fault
cannot-open-input-str:
db "file fault: cannot open input file: " 00

create-file:
call :open-for-writing
or rax rax
jl :create-file-fault
ret
create-file-fault:
mov rbx rsi
movi esi :cannot-open-output-str
jmp :file-fault
cannot-open-output-str:
db "file fault: cannot open output file: " 00

read-file:
push rbx
push rcx
push rsi
mov rcx rsi
call :file-size
or rax rax
jl :read-failed-fault
push rax
mov rsi rax
addi rsi 03 00 00 00
call :alloc
push rax
mov rbx rax
load rdx &rsp+08
mov rsi rcx
read-file-loop:
or rdx rdx
je :read-file-done
call :read-chunk
or rax rax
jle :read-failed-fault
add rbx rax
sub rdx rax
jmp :read-file-loop
read-file-done:
pop rax
pop rdx
pop rsi
pop rcx
pop rbx
ret

write-file:
push rax
push rbx
push rdx
write-file-loop:
or rdx rdx
je :write-file-done
call :write-chunk
or rax rax
jle :write-failed-fault
add rbx rax
sub rdx rax
jmp :write-file-loop
write-file-done:
pop rdx
pop rbx
pop rax
ret

printfd:
push rax
push rbx
push rdx
push rsi
call :string-size
mov rdx rax
subi rdx 01 00 00 00
mov rbx rsi
mov rsi rdi
call :standard-stream
mov rsi rax
call :write-chunk
pop rsi
pop rdx
pop rbx
pop rax
ret

read-failed-fault:
xor esi esi
movi ebx :file-fault-str
movi edx :read-failed-str
jmp :err-fatal
read-failed-str:
db "read failed" 00

write-failed-fault:
xor esi esi
movi ebx :file-fault-str
movi edx :write-failed-str
jmp :err-fatal
write-failed-str:
db "write failed" 00

file-fault-str:
db "file fault: " 00

find-line-start:
push rdx
mov rax rcx
find-line-start-loop:
cmp rax rbx
jbe :find-line-start-return
load edx &rax+fc
cmpi edx 0a 00 00 00
je :find-line-start-return
subi rax 04 00 00 00
jmp :find-line-start-loop
find-line-start-return:
pop rdx
ret

find-line-end:
push rbx
mov rax rcx
find-line-end-loop:
cmp rax rdx
jae :find-line-end-return
load ebx &rax
cmpi ebx 0a 00 00 00
je :find-line-end-return
addi rax 04 00 00 00
jmp :find-line-end-loop
find-line-end-return:
pop rbx
ret

write-line-text:
push rbx
push rcx
mov rax rsi
write-line-text-loop:
cmp rbx rdx
jae :write-line-text-return
loadb ecx &rbx
addi rbx 01 00 00 00
or ecx ecx
je :write-line-text-loop
storeb &rax cl
addi rax 01 00 00 00
jmp :write-line-text-loop
write-line-text-return:
pop rcx
pop rbx
ret

write-caret-line:
push rax
push rbx
push rcx
push rsi
push rdi
mov rax rsi
movi esi 0a 00 00 00
storeb &rax sil
addi rax 01 00 00 00
movi esi 20 00 00 00
write-caret-line-margin:
storeb &rax sil
addi rax 01 00 00 00
subi rdi 01 00 00 00
jne :write-caret-line-margin
write-caret-line-indent:
cmp rbx rcx
jae :write-caret-line-marks
load esi &rbx
addi rbx 04 00 00 00
cmpi esi 09 00 00 00
je :write-caret-line-indent-store
movi esi 20 00 00 00
write-caret-line-indent-store:
storeb &rax sil
addi rax 01 00 00 00
jmp :write-caret-line-indent
write-caret-line-marks:
movi esi 5e 00 00 00
write-caret-line-mark:
storeb &rax sil
addi rax 01 00 00 00
addi rcx 04 00 00 00
cmp rcx rdx
jb :write-caret-line-mark
xor esi esi
storeb &rax sil
pop rdi
pop rsi
pop rcx
pop rbx
pop rax
ret

append-errno:
push rax
push rbx
push rdx
xor eax eax
sub rax rdx
movi ebx :errno-table
append-errno-entry:
loadb edx &rbx
or edx edx
je :append-errno-number
addi rbx 01 00 00 00
cmp eax edx
je :append-errno-name
append-errno-skip:
loadb edx &rbx
addi rbx 01 00 00 00
or edx edx
jne :append-errno-skip
jmp :append-errno-entry
append-errno-name:
call :append-string
jmp :append-errno-done
append-errno-number:
movi ebx :error-number-str
call :append-string
call :append-decimal
append-errno-done:
pop rdx
pop rbx
pop rax
ret
error-number-str:
db "error " 00
