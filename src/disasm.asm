run:
push rax
push rsi
call :parse-arguments
mov rsi rax
call :check-options
call :disassemble-input
call :free
pop rsi
pop rax
ret

parse-arguments:
push rbx
push rcx
push rsi
push rdi
mov rdi rsi
movi esi 30 00 00 00
call :alloc
mov rsi rax
xor ebx ebx
store &rsi rbx
store &rsi+08 rbx
store &rsi+10 rbx
store &rsi+18 rbx
store &rsi+20 rbx
store &rsi+28 rbx
movi ecx 01 00 00 00
parse-arguments-loop:
load rax &rdi
cmp rcx rax
jae :parse-arguments-done
call :parse-argument
jmp :parse-arguments-loop
parse-arguments-done:
mov rax rsi
pop rdi
pop rsi
pop rcx
pop rbx
ret

parse-argument:
push rax
push rbx
push rdx
mov rax rcx
shl rax 03
add rax rdi
load rbx &rax+08
addi rcx 01 00 00 00
loadb eax &rbx
cmpi eax 2d 00 00 00
jne :parse-argument-input
push rsi
mov rsi rbx
movi edx :flag-str-list
call :index-of-string-in-list
pop rsi
or eax eax
je :parse-argument-localized
cmpi eax 01 00 00 00
je :parse-argument-output
cmpi eax 02 00 00 00
je :parse-argument-directory
cmpi eax 03 00 00 00
je :show-help
cmpi eax 04 00 00 00
je :show-version
mov rdx rbx
movi ebx :unknown-option-str
jmp :usage-fault
parse-argument-localized:
movi eax 01 00 00 00
store &rsi+10 rax
jmp :parse-argument-done
parse-argument-output:
movi edx 18 00 00 00
movi ebx :missing-output-str
jmp :parse-argument-value
parse-argument-directory:
movi edx 20 00 00 00
movi ebx :missing-directory-str
parse-argument-value:
load rax &rdi
cmp rcx rax
jae :plain-usage-fault
mov rax rcx
shl rax 03
add rax rdi
load rbx &rax+08
add rdx rsi
store &rdx rbx
addi rcx 01 00 00 00
jmp :parse-argument-done
parse-argument-input:
load rax &rsi+28
addi rax 01 00 00 00
store &rsi+28 rax
cmpi eax 01 00 00 00
je :parse-argument-file
cmpi eax 02 00 00 00
je :parse-argument-symbols
jmp :too-many-inputs-fault
parse-argument-file:
store &rsi rbx
jmp :parse-argument-done
parse-argument-symbols:
store &rsi+08 rbx
parse-argument-done:
pop rdx
pop rbx
pop rax
ret
flag-str-list:
db "--localized" 00 "-o" 00 "-d" 00 "--help" 00 "--version" 00
db 00
unknown-option-str:
db "usage fault: unknown option: " 00
missing-output-str:
db "usage fault: option -o needs a file name" 00
missing-directory-str:
db "usage fault: option -d needs a directory name" 00

show-help:
movi esi :help-str
call :print
xor esi esi
jmp :exit
help-str:
db "Usage: disasm [options] file [symbols]" 0A
db "Options:" 0A
db "  --localized  Disassemble only, do not symbolize." 0A
db "  -d <dir>     Place the output files into <dir>." 0A
db "  -o <file>    Place the output into <file>." 0A
db "  --help       Show this help." 0A
db "  --version    Show the version." 0A 00

show-version:
movi esi :version-str
call :print
call :print-target
movi esi :copyright-str
call :print
xor esi esi
jmp :exit
version-str:
db "disasm v2.0.0 " 00
copyright-str:
db "Copyright (C) 2026 Tressa Danvers" 0A
db "This is source-available software; see the source for copying conditions.  There is NO" 0A
db "warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE." 0A 00

check-options:
push rax
push rbx
load rax &rsi+28
or rax rax
je :no-input-fault
load rbx &rsi+10
or rbx rbx
jne :check-options-localized
cmpi rax 02 00 00 00
jb :no-table-fault
load rax &rsi+18
or rax rax
jne :output-with-table-fault
load rax &rsi+20
or rax rax
jne :check-options-done
movi eax :default-directory-str
store &rsi+20 rax
jmp :check-options-done
check-options-localized:
load rax &rsi+20
or rax rax
jne :directory-without-table-fault
load rax &rsi+18
or rax rax
jne :check-options-done
movi eax :default-assembly-str
store &rsi+18 rax
check-options-done:
pop rbx
pop rax
ret
default-directory-str:
db "out" 00
default-assembly-str:
db "out.asm" 00

disassemble-input:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
push rbp
mov rbp rsi
load rsi &rbp
call :load-input
mov rsi rax
mov rcx rdx
xor edx edx
xor edi edi
load rax &rbp+10
or rax rax
jne :disassemble-input-analyze
push rsi
push rcx
load rsi &rbp+08
call :load-input
mov rdi rax
mov rsi rax
mov rbx rdx
load rdx &rsp
load rcx &rbp+08
call :symbol-analysis
mov rdx rax
pop rcx
pop rsi
disassemble-input-analyze:
mov rbx rcx
call :binary-analysis
call :free
mov rsi rax
call :generate-assembly
call :release-references
mov rsi rax
or rdx rdx
je :disassemble-input-single
mov rbx rdx
load rdx &rbp+20
call :write-split-files
push rsi
mov rsi rbx
call :release-dynarray
mov rsi rdi
call :free
pop rsi
jmp :disassemble-input-release
disassemble-input-single:
load rbx &rbp+18
call :write-single-file
disassemble-input-release:
call :release-dynarray
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret

write-split-files:
push rax
push rbx
push rcx
push rdx
push rdi
push rbp
mov rbp rbx
mov rdi rdx
xor ebx ebx
call :next-file-name
mov rcx rax
xor edx edx
push rbx
mov rbx rcx
call :find-marker
pop rbx
mov rdx rax
write-split-files-loop:
or rcx rcx
je :write-split-files-done
call :next-file-name
push rbx
push rax
or rax rax
je :write-split-files-last
mov rbx rax
push rdx
addi rdx 01 00 00 00
call :find-marker
pop rdx
jmp :write-split-files-segment
write-split-files-last:
call :fill-of-dynarray
write-split-files-segment:
push rcx
mov rbx rcx
mov rcx rax
call :write-file-segment
mov rdx rcx
pop rcx
pop rcx
pop rbx
jmp :write-split-files-loop
write-split-files-done:
pop rbp
pop rdi
pop rdx
pop rcx
pop rbx
pop rax
ret

write-single-file:
push rax
push rcx
push rdx
push rdi
call :fill-of-dynarray
mov rcx rax
xor edx edx
xor edi edi
call :write-view-to-file
pop rdi
pop rdx
pop rcx
pop rax
ret

load-input:
push rsi
call :open-input
mov rsi rax
call :read-file
call :close-file
mov rsi rax
add rsi rdx
push rax
xor eax eax
storeb &rsi al
pop rax
pop rsi
ret

next-file-name:
push rsi
push rcx
mov rsi rbp
next-file-name-loop:
call :fill-of-dynarray
cmp rbx rax
jae :next-file-name-none
call :get-in-dynarray
addi rbx 01 00 00 00
load rcx &rax
cmpi ecx 02 00 00 00
jne :next-file-name-loop
load rax &rax+10
jmp :next-file-name-done
next-file-name-none:
xor eax eax
next-file-name-done:
pop rcx
pop rsi
ret

write-file-segment:
push rax
push rbx
push rsi
push rdi
push rsi
mov rsi rdi
call :join-path
mov rsi rax
call :make-dirs
mov rbx rax
pop rsi
xor edi edi
call :write-view-to-file
mov rsi rbx
call :free
pop rdi
pop rsi
pop rbx
pop rax
ret

join-path:
push rbx
push rcx
push rdx
push rsi
mov rcx rbx
call :string-size
mov rdx rax
push rsi
mov rsi rbx
call :string-size
pop rsi
add rax rdx
addi rax 01 00 00 00
mov rbx rsi
mov rsi rax
call :alloc
mov rsi rax
push rax
subi rdx 01 00 00 00
call :memcpy
add rsi rdx
movi ebx 2f 00 00 00
storeb &rsi bl
addi rsi 01 00 00 00
mov rbx rcx
call :append-path-components
xor ebx ebx
storeb &rsi bl
pop rax
pop rsi
pop rdx
pop rcx
pop rbx
ret

too-many-inputs-fault:
movi ebx :too-many-inputs-str
jmp :plain-usage-fault
too-many-inputs-str:
db "usage fault: too many input files" 00
no-input-fault:
movi ebx :no-input-str
jmp :plain-usage-fault
no-input-str:
db "usage fault: no input files" 00
no-table-fault:
movi ebx :no-table-str
jmp :plain-usage-fault
no-table-str:
db "usage fault: a symbol table or option --localized is needed" 00
output-with-table-fault:
movi ebx :output-with-table-str
jmp :plain-usage-fault
output-with-table-str:
db "usage fault: option -o is for output without a symbol table" 00
directory-without-table-fault:
movi ebx :directory-without-table-str
jmp :plain-usage-fault
directory-without-table-str:
db "usage fault: option -d needs a symbol table" 00

plain-usage-fault:
xor edx edx
jmp :usage-fault

usage-fault:
movi esi 02 00 00 00
jmp :err-fatal
