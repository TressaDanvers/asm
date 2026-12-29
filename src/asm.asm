run:
push rax
push rbx
push rdx
push rsi
call :parse-arguments
mov rsi rax
call :check-options
call :translate-inputs
mov rbx rax
call :write-outputs
push rsi
mov rsi rbx
call :release-references
mov rsi rdx
call :release-references
pop rsi
push rsi
load rsi &rsi
call :release-dynarray
pop rsi
call :free
pop rsi
pop rdx
pop rbx
pop rax
ret

parse-arguments:
push rbx
push rcx
push rsi
push rdi
mov rdi rsi
movi esi 38 00 00 00
call :alloc
mov rsi rax
xor ebx ebx
store &rsi+08 rbx
store &rsi+10 rbx
store &rsi+18 rbx
store &rsi+20 rbx
store &rsi+28 rbx
store &rsi+30 rbx
push rsi
movi esi 08 00 00 00
call :new-dynarray
pop rsi
store &rsi rax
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
movi edx 01 00 00 00
or eax eax
je :parse-argument-hex
cmpi eax 01 00 00 00
je :parse-argument-resolve
cmpi eax 02 00 00 00
je :parse-argument-no-packing
cmpi eax 03 00 00 00
je :parse-argument-output
cmpi eax 04 00 00 00
je :parse-argument-directory
cmpi eax 05 00 00 00
je :parse-argument-symbols
cmpi eax 06 00 00 00
je :show-help
cmpi eax 07 00 00 00
je :show-version
mov rdx rbx
movi ebx :unknown-option-str
jmp :usage-fault
parse-argument-hex:
store &rsi+08 rdx
jmp :parse-argument-done
parse-argument-resolve:
store &rsi+10 rdx
jmp :parse-argument-done
parse-argument-no-packing:
addi rdx 01 00 00 00
store &rsi+18 rdx
jmp :parse-argument-done
parse-argument-output:
movi edx 20 00 00 00
movi ebx :missing-output-str
jmp :parse-argument-value
parse-argument-directory:
movi edx 28 00 00 00
movi ebx :missing-directory-str
jmp :parse-argument-value
parse-argument-symbols:
movi edx 30 00 00 00
movi ebx :missing-symbols-str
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
push rsi
load rsi &rsi
call :append-reference-to-dynarray
mov rdx rsi
pop rsi
store &rsi rdx
parse-argument-done:
pop rdx
pop rbx
pop rax
ret
flag-str-list:
db "--hex" 00 "--resolve" 00 "--no-packing" 00 "-o" 00 "-d" 00 "--symbols" 00
db "--help" 00 "--version" 00
db 00
unknown-option-str:
db "usage fault: unknown option: " 00
missing-output-str:
db "usage fault: option -o needs a file name" 00
missing-directory-str:
db "usage fault: option -d needs a directory name" 00
missing-symbols-str:
db "usage fault: option --symbols needs a file name" 00

show-help:
movi esi :help-str
call :print
xor esi esi
jmp :exit
help-str:
db "Usage: asm [options] file..." 0A
db "Options:" 0A
db "  --hex              Assemble only, do not emit." 0A
db "  --resolve          Resolve names only, do not assemble." 0A
db "  --no-packing       Do not pack instructions." 0A
db "  --symbols <file>   Place resolved names into <file>." 0A
db "  -o <file>          Place the output into <file>." 0A
db "  -d <dir>           Place the output files into <dir>." 0A
db "  --help             Show this help." 0A
db "  --version          Show the version." 0A 00

show-version:
movi esi :version-str
call :print
call :print-target
movi esi :copyright-str
call :print
xor esi esi
jmp :exit
version-str:
db "asm v2.0.0 " 00
copyright-str:
db "Copyright (C) 2026 Tressa Danvers" 0A
db "This is source-available software; see the source for copying conditions.  There is NO" 0A
db "warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE." 0A 00

check-options:
push rax
push rbx
push rdx
load rax &rsi+08
load rbx &rsi+10
and rax rbx
jne :conflicting-options-fault
push rsi
load rsi &rsi
call :fill-of-dynarray
pop rsi
or rax rax
je :no-input-fault
cmpi rax 02 00 00 00
jb :check-options-single
load rbx &rsi+08
load rdx &rsi+10
or rbx rdx
je :check-options-single
load rax &rsi+20
or rax rax
jne :single-output-option-fault
load rax &rsi+28
or rax rax
jne :check-options-done
movi eax :default-directory-str
store &rsi+28 rax
jmp :check-options-done
check-options-single:
load rax &rsi+28
or rax rax
jne :directory-option-fault
load rax &rsi+20
or rax rax
jne :check-options-done
movi eax :default-binary-str
load rbx &rsi+08
or rbx rbx
je :check-options-resolve
movi eax :default-hex-str
check-options-resolve:
load rbx &rsi+10
or rbx rbx
je :check-options-output
movi eax :default-assembly-str
check-options-output:
store &rsi+20 rax
check-options-done:
pop rdx
pop rbx
pop rax
ret
default-directory-str:
db "out" 00
default-binary-str:
db "out.bin" 00
default-hex-str:
db "out.hex" 00
default-assembly-str:
db "out.asm" 00
conflicting-options-fault:
movi ebx :conflicting-options-str
jmp :plain-usage-fault
conflicting-options-str:
db "usage fault: options --hex and --resolve cannot be used together" 00
no-input-fault:
movi ebx :no-input-str
jmp :plain-usage-fault
no-input-str:
db "usage fault: no input files" 00
single-output-option-fault:
movi ebx :single-output-option-str
jmp :plain-usage-fault
single-output-option-str:
db "usage fault: option -o is for one output file" 00
directory-option-fault:
movi ebx :directory-option-str
jmp :plain-usage-fault
directory-option-str:
db "usage fault: option -d is for several output files" 00

translate-inputs:
push rbx
push rcx
push rsi
push rdi
mov rdi rsi
movi esi 18 00 00 00
call :new-dynarray
mov rsi rax
xor ecx ecx
translate-inputs-loop:
push rsi
load rsi &rdi
call :fill-of-dynarray
cmp rcx rax
jae :translate-inputs-analyze
mov rbx rcx
call :load-reference-in-dynarray
pop rsi
mov rbx rax
call :append-stream
addi rcx 01 00 00 00
jmp :translate-inputs-loop
translate-inputs-analyze:
pop rsi
load rdx &rdi+18
call :meta-semantic-analysis
call :release-streams
pop rdi
pop rsi
pop rcx
pop rbx
ret

append-stream:
push rax
push rbx
subi rsp 18 00 00 00
store &rsp rbx
push rsi
mov rsi rbx
call :open-input
mov rsi rax
call :graphical-analysis
call :close-file
mov rsi rax
call :lexical-analysis
store &rsp+10 rax
store &rsp+18 rsi
pop rsi
mov rbx rsp
call :append-to-dynarray
addi rsp 18 00 00 00
pop rbx
pop rax
ret

write-outputs:
push rax
push rsi
push rdi
mov rdi rsi
mov rsi rbx
call :generate-output
mov rsi rdx
call :write-symbols
mov rsi rax
load rax &rdi+28
or rax rax
jne :write-outputs-split
call :write-single-output
jmp :write-outputs-release
write-outputs-split:
call :write-split-output
write-outputs-release:
call :release-dynarray
pop rdi
pop rsi
pop rax
ret

generate-output:
load rax &rdi+10
or rax rax
jne :generate-assembly
load rax &rdi+08
or rax rax
jne :generate-hex
jmp :generate-binary

write-symbols:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
load rax &rdi+30
or rax rax
je :write-symbols-done
call :generate-symbols
mov rsi rax
load rbx &rdi+30
call :fill-of-dynarray
mov rcx rax
xor edx edx
xor edi edi
call :write-view-to-file
call :release-dynarray
write-symbols-done:
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret

write-single-output:
push rax
push rbx
push rcx
push rdx
push rdi
xor eax eax
load rdx &rdi+08
load rcx &rdi+10
or rdx rcx
jne :write-single-output-view
push rsi
mov rsi rbx
call :find-header-sememe
pop rsi
write-single-output-view:
load rbx &rdi+20
mov rdi rax
call :fill-of-dynarray
mov rcx rax
xor edx edx
call :write-view-to-file
pop rdi
pop rdx
pop rcx
pop rbx
pop rax
ret

write-split-output:
push rax
push rbx
push rcx
push rdx
push rbp
load rbp &rdi
xor ecx ecx
xor edx edx
write-split-output-loop:
push rsi
mov rsi rbp
call :fill-of-dynarray
pop rsi
cmp rcx rax
jae :write-split-output-done
push rsi
mov rsi rbp
mov rbx rcx
call :load-reference-in-dynarray
pop rsi
mov rbx rax
call :find-segment-end
push rcx
mov rcx rax
call :write-input-file
mov rdx rcx
pop rcx
addi rcx 01 00 00 00
jmp :write-split-output-loop
write-split-output-done:
pop rbp
pop rdx
pop rcx
pop rbx
pop rax
ret

write-input-file:
push rax
push rbx
push rsi
push rdi
push rsi
load rsi &rdi+28
load rdi &rdi+08
call :output-path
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

release-streams:
push rax
push rbx
push rsi
xor ebx ebx
release-streams-loop:
call :fill-of-dynarray
cmp rbx rax
jae :release-streams-done
call :get-in-dynarray
push rsi
load rsi &rax+08
call :release-references
load rsi &rax+10
call :release-dynarray
pop rsi
addi rbx 01 00 00 00
jmp :release-streams-loop
release-streams-done:
call :release-dynarray
pop rsi
pop rbx
pop rax
ret

output-path:
push rbx
push rcx
push rdx
push rsi
mov rcx rsi
call :string-size
mov rdx rax
mov rsi rbx
call :string-size
add rax rdx
addi rax 08 00 00 00
mov rsi rax
call :alloc
mov rsi rax
push rbx
mov rbx rcx
subi rdx 01 00 00 00
call :memcpy
pop rbx
add rsi rdx
movi ecx 2f 00 00 00
storeb &rsi cl
addi rsi 01 00 00 00
call :append-path-components
load edx &rsi+fc
cmpi edx 2e 61 73 6d
jne :output-path-extension
subi rsi 04 00 00 00
output-path-extension:
movi edx 2e 61 73 6d
or rdi rdi
je :output-path-terminate
movi edx 2e 68 65 78
output-path-terminate:
store &rsi edx
xor edx edx
storeb &rsi+04 dl
pop rsi
pop rdx
pop rcx
pop rbx
ret

find-segment-end:
push rbx
push rdx
mov rbx rcx
addi rbx 01 00 00 00
push rsi
mov rsi rbp
call :fill-of-dynarray
cmp rbx rax
jae :find-segment-end-last
call :load-reference-in-dynarray
pop rsi
mov rbx rax
addi rdx 01 00 00 00
call :find-marker
jmp :find-segment-end-done
find-segment-end-last:
pop rsi
call :fill-of-dynarray
find-segment-end-done:
pop rdx
pop rbx
ret

plain-usage-fault:
xor edx edx
jmp :usage-fault

usage-fault:
movi esi 02 00 00 00
jmp :err-fatal
