run:
mov rdi rsi
movi esi 00 12 00 00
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
call :add-byte
pop rcx
pop rsi
addi rsi 01 00 00 00
subi ecx 01 00 00 00
jne :chunk-loop
jmp :read-loop

file-done:
load rsi &rbp+08
call :close-file
jmp :file-loop

all-done:
load ecx &rbp+68
or ecx ecx
je :all-done-write
call :render-line
all-done-write:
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
db "out.hex" 00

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

add-byte:
load ecx &rbp+68
mov rsi rbp
addi rsi 00 11 00 00
add rsi rcx
storeb &rsi al
addi ecx 01 00 00 00
store &rbp+68 rcx
cmpi ecx 10 00 00 00
jne :add-done
call :render-line
add-done:
ret

render-line:
xor eax eax
store &rbp+70 rax
render-hex:
load eax &rbp+70
cmpi eax 10 00 00 00
jge :render-hash
load ecx &rbp+68
cmp eax ecx
jge :render-pad
mov rsi rbp
addi rsi 00 11 00 00
add rsi rax
loadb eax &rsi
call :put-hex
jmp :render-next
render-pad:
movi eax 20 00 00 00
call :put-char
movi eax 20 00 00 00
call :put-char
movi eax 20 00 00 00
call :put-char
render-next:
load eax &rbp+70
addi eax 01 00 00 00
store &rbp+70 rax
jmp :render-hex
render-hash:
movi eax 23 00 00 00
call :put-char
movi eax 20 00 00 00
call :put-char
xor eax eax
store &rbp+70 rax
render-chars:
load eax &rbp+70
load ecx &rbp+68
cmp eax ecx
jge :render-end
mov rsi rbp
addi rsi 00 11 00 00
add rsi rax
loadb eax &rsi
cmpi eax 20 00 00 00
jb :render-dot
cmpi eax 7f 00 00 00
jae :render-dot
jmp :render-char
render-dot:
movi eax 2e 00 00 00
render-char:
call :put-char
load eax &rbp+70
addi eax 01 00 00 00
store &rbp+70 rax
jmp :render-chars
render-end:
movi eax 0a 00 00 00
call :put-char
xor eax eax
store &rbp+68 rax
ret

put-hex:
push rax
shr eax 04
call :put-nibble
pop rax
andi eax 0f 00 00 00
call :put-nibble
movi eax 20 00 00 00
jmp :put-char

put-nibble:
cmpi eax 0a 00 00 00
jb :put-digit
addi eax 37 00 00 00
jmp :put-char
put-digit:
addi eax 30 00 00 00
put-char:
mov edx eax
jmp :put-byte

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
db "dump v2.0.0 " 00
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
db "Usage: dump [options] file..." 0A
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
