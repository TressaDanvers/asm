run:
mov rdi rsi
movi esi 00 11 00 00
call :alloc
mov rbp rax
load rcx &rdi
store &rbp+48 rcx
addi rdi 08 00 00 00
store &rbp+40 rdi
movi eax 01 00 00 00
store &rbp+50 rax
xor eax eax
store &rbp+38 rax
store &rbp+60 rax

arg-loop:
call :next-arg
or rbx rbx
je :args-done
store &rbp+58 rbx
loadb eax &rbx
cmpi eax 2d 00 00 00
jne :arg-file
mov rsi rbx
movi edx :flag-str-list
call :index-of-string-in-list
or eax eax
je :show-version
cmpi eax 01 00 00 00
je :show-help
cmpi eax 02 00 00 00
je :arg-output
mov rdx rbx
movi ebx :unknown-option-str
jmp :usage-fault
flag-str-list:
db "--version" 00 "--help" 00 "-o" 00
db 00
unknown-option-str:
db "usage fault: unknown option: " 00

arg-file:
load rax &rbp+60
addi rax 01 00 00 00
store &rbp+60 rax
jmp :arg-loop

arg-output:
call :next-arg
or rbx rbx
je :err-no-output-name
store &rbp+38 rbx
jmp :arg-loop

args-done:
load rax &rbp+60
or rax rax
je :err-no-input
load rax &rbp+38
or rax rax
jne :args-named
movi eax :default-output-str
store &rbp+38 rax
args-named:
movi esi 01 00 00 00
call :new-dynarray
store &rbp+30 rax
movi eax 01 00 00 00
store &rbp+50 rax

file-loop:
call :next-arg
or rbx rbx
je :all-done
loadb eax &rbx
cmpi eax 2d 00 00 00
jne :process-input
call :next-arg
jmp :file-loop

process-input:
store &rbp+58 rbx
mov rsi rbx
call :open-input
store &rbp+08 rax
xor eax eax
store &rbp+68 rax
store &rbp+78 rax
store &rbp+28 rax
store &rbp+18 rax
movi eax 01 00 00 00
store &rbp+70 rax

read-loop:
load rsi &rbp+08
mov rbx rbp
addi rbx 00 01 00 00
movi edx 00 10 00 00
call :read-chunk
or rax rax
jl :err-read-input
je :file-done
mov ecx eax
mov rsi rbp
addi rsi 00 01 00 00

chunk-loop:
loadb eax &rsi
push rsi
push rcx
call :process-byte
pop rcx
pop rsi
load edx &rbp+68
addi edx 01 00 00 00
store &rbp+68 rdx
loadb eax &rsi
cmpi eax 0a 00 00 00
jne :chunk-next
store &rbp+78 rdx
load eax &rbp+70
addi eax 01 00 00 00
store &rbp+70 rax
chunk-next:
addi rsi 01 00 00 00
subi ecx 01 00 00 00
jne :chunk-loop
jmp :read-loop

file-done:
load eax &rbp+18
or eax eax
jne :err-incomplete-hex-byte
load rsi &rbp+08
call :close-file
jmp :file-loop

all-done:
load rsi &rbp+38
call :create-file
mov rsi rax
load rax &rbp+30
load rbx &rax+18
load rdx &rax+08
call :write-file
call :close-file
xor esi esi
jmp :exit
default-output-str:
db "out.bin" 00

next-arg:
load rcx &rbp+50
load rax &rbp+48
xor ebx ebx
cmp rcx rax
jge :next-arg-done
load rsi &rbp+40
mov rax rcx
shl rax 03
add rsi rax
load rbx &rsi
addi rcx 01 00 00 00
store &rbp+50 rcx
next-arg-done:
ret

process-byte:
load ecx &rbp+28
or ecx ecx
je :not-comment
cmpi eax 0a 00 00 00
jne :byte-done
xor ecx ecx
store &rbp+28 rcx
jmp :byte-done

not-comment:
cmpi eax 20 00 00 00
je :separator
cmpi eax 09 00 00 00
je :separator
cmpi eax 0a 00 00 00
je :separator
cmpi eax 0d 00 00 00
je :separator
cmpi eax 23 00 00 00
je :start-comment
mov ecx eax
subi ecx 30 00 00 00
cmpi ecx 0a 00 00 00
jb :got-nibble
mov ecx eax
ori ecx 20 00 00 00
subi ecx 61 00 00 00
cmpi ecx 06 00 00 00
jae :err-invalid-hex-digit
addi ecx 0a 00 00 00

got-nibble:
load edx &rbp+18
or edx edx
jne :second-nibble
store &rbp+20 rcx
movi edx 01 00 00 00
store &rbp+18 rdx
load rax &rbp+68
store &rbp+80000000 rax
load rax &rbp+70
store &rbp+88000000 rax
load rax &rbp+78
store &rbp+90000000 rax
ret

second-nibble:
load edx &rbp+20
shl edx 04
or edx ecx
xor ecx ecx
store &rbp+18 rcx
jmp :put-byte

separator:
load edx &rbp+18
or edx edx
jne :err-incomplete-hex-byte
ret

start-comment:
load edx &rbp+18
or edx edx
jne :err-incomplete-hex-byte
movi edx 01 00 00 00
store &rbp+28 rdx
byte-done:
ret

put-byte:
push rbx
push rsi
mov rbx rdx
load rsi &rbp+30
call :append-byte
store &rbp+30 rsi
pop rsi
pop rbx
ret

show-version:
movi esi :version-str
call :print
call :print-target
movi esi :copyright-str
call :print
xor esi esi
jmp :exit
version-str:
db "emit v2.0.0 " 00
copyright-str:
db "Copyright (C) 2026 Tressa Danvers" 0A
db "This is source-available software; see the source for copying conditions.  There is NO" 0A
db "warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE." 0A 00

show-help:
movi esi :help-str
call :print
xor esi esi
jmp :exit
help-str:
db "Usage: emit [options] file..." 0A
db "Options:" 0A
db "  -o <file>   Place the output into <file>." 0A
db "  --help      Show this help." 0A
db "  --version   Show the version." 0A 00

err-no-output-name:
movi ebx :missing-output-str
jmp :plain-usage-fault
missing-output-str:
db "usage fault: option -o needs a file name" 00

err-no-input:
movi ebx :no-input-str
jmp :plain-usage-fault
no-input-str:
db "usage fault: no input files" 00

plain-usage-fault:
xor edx edx
jmp :usage-fault

usage-fault:
movi esi 02 00 00 00
jmp :err-fatal

err-read-input:
load rbx &rbp+58
movi esi :cannot-read-input-str
jmp :file-fault
cannot-read-input-str:
db "file fault: cannot read input file: " 00

err-invalid-hex-digit:
movi ebx :invalid-hex-digit-str
load rax &rbp+68
load rcx &rbp+70
load rdx &rbp+78
jmp :fail-at
invalid-hex-digit-str:
db "invalid hex digit" 00

err-incomplete-hex-byte:
movi ebx :incomplete-hex-byte-str
load rax &rbp+80000000
load rcx &rbp+88000000
load rdx &rbp+90000000
jmp :fail-at
incomplete-hex-byte-str:
db "incomplete hex byte" 00

fail-at:
mov rdi rbx
sub rax rdx
push rax
movi esi 01 00 00 00
call :new-dynarray
mov rsi rax
load rbx &rbp+58
call :append-string
movi ebx :location-open-str
call :append-string
mov rax rcx
call :append-decimal
movi ebx 2c 00 00 00
call :append-byte
load rax &rsp
addi rax 01 00 00 00
call :append-decimal
movi ebx :location-close-str
call :append-string
xor ebx ebx
call :append-byte
pop rax
load rcx &rsi+08
mov rbx rdi
call :append-string
call :append-source
xor ebx ebx
call :append-byte
load rbx &rsi+18
mov rdx rbx
add rdx rcx
movi esi 02 00 00 00
jmp :err-fatal
location-open-str:
db " (" 00
location-close-str:
db "): " 00

append-source:
push rax
push rbx
push rcx
push rdx
mov rcx rax
mov rax rdx
call :source-open
or eax eax
jl :append-source-done
movi ebx 0a 00 00 00
call :append-byte
load rdx &rsi+08
call :append-source-line
push rsi
mov rsi rax
call :close-file
pop rsi
movi ebx 0a 00 00 00
call :append-byte
call :append-caret
append-source-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

source-open:
push rbx
push rsi
mov rbx rax
load rsi &rbp+58
call :open-for-reading
or rax rax
jl :source-open-done
mov rsi rax
call :seek-file
or rax rax
mov rax rsi
jge :source-open-done
call :close-file
movi eax ff ff ff ff
source-open-done:
pop rsi
pop rbx
ret

append-source-line:
push rax
push rbx
push rcx
push rdx
push rdi
mov rdi rax
append-source-line-read:
push rbx
push rsi
mov rsi rdi
mov rbx rbp
addi rbx 00 01 00 00
movi edx 00 10 00 00
call :read-chunk
mov rdx rbx
pop rsi
pop rbx
or rax rax
jle :append-source-line-done
mov rcx rax
append-source-line-byte:
loadb ebx &rdx
cmpi ebx 0a 00 00 00
je :append-source-line-done
call :append-byte
addi rdx 01 00 00 00
subi rcx 01 00 00 00
jne :append-source-line-byte
jmp :append-source-line-read
append-source-line-done:
pop rdi
pop rdx
pop rcx
pop rbx
pop rax
ret

append-caret:
push rax
push rbx
push rcx
push rdx
add rcx rdx
append-caret-margin:
cmp rdx rcx
jae :append-caret-mark
movi ebx 20 00 00 00
load rax &rsi+18
add rax rdx
loadb eax &rax
cmpi eax 09 00 00 00
jne :append-caret-store
mov rbx rax
append-caret-store:
call :append-byte
addi rdx 01 00 00 00
jmp :append-caret-margin
append-caret-mark:
movi ebx 5e 00 00 00
call :append-byte
pop rdx
pop rcx
pop rbx
pop rax
ret
