symbol-analysis:
push rbx
push rcx
push rdx
push rsi
push rdi
push rbp
mov rbp rcx
mov rdi rdx
mov rdx rsi
add rdx rbx
movi ebx :table-header-str
call :skip-text
or rax rax
je :table-fault
call :skip-line
mov rbx rsi
movi esi 20 00 00 00
call :new-dynarray
mov rcx rax
mov rsi rbx
subi rsp 20 00 00 00
symbol-analysis-loop:
cmp rsi rdx
jae :symbol-analysis-end
loadb eax &rsi
cmpi eax 0A 00 00 00
je :symbol-analysis-blank
cmpi eax 0D 00 00 00
je :symbol-analysis-blank
mov rbx rsp
call :parse-symbol-row
or rax rax
je :table-fault
load rax &rsp
cmpi eax 03 00 00 00
je :symbol-analysis-loop
load rax &rsp+08
cmp rax rdi
ja :table-fault
push rsi
mov rsi rcx
call :fill-of-dynarray
or rax rax
je :symbol-analysis-append
call :last-in-dynarray
load rax &rax+08
load rbx &rsp+10
cmp rbx rax
jb :table-fault
symbol-analysis-append:
mov rbx rsp
addi rbx 08 00 00 00
call :append-to-dynarray
mov rcx rsi
pop rsi
jmp :symbol-analysis-loop
symbol-analysis-blank:
addi rsi 01 00 00 00
jmp :symbol-analysis-loop
symbol-analysis-end:
addi rsp 20 00 00 00
mov rsi rcx
call :fill-of-dynarray
or rax rax
je :table-fault
xor ebx ebx
call :get-in-dynarray
load rbx &rax
cmpi ebx 02 00 00 00
jne :table-fault
load rbx &rax+08
or rbx rbx
jne :table-fault
call :prepare-file-names
mov rax rsi
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret
table-header-str:
db "kind" 00

table-fault:
mov rdx rbp
movi ebx :table-fault-str
movi esi 02 00 00 00
jmp :err-fatal
table-fault-str:
db "usage fault: invalid symbol table: " 00

parse-symbol-row:
push rcx
push rdi
mov rdi rbx
call :parse-symbol-kind
cmpi rax ff ff ff ff
je :parse-symbol-row-reject
store &rdi rax
call :skip-spaces
cmpi eax 02 00 00 00
je :parse-symbol-row-file
call :parse-raw-name
jmp :parse-symbol-row-name
parse-symbol-row-file:
call :parse-quoted-name
parse-symbol-row-name:
or rax rax
je :parse-symbol-row-reject
store &rdi+10 rax
call :skip-spaces
call :parse-address
cmpi rax ff ff ff ff
je :parse-symbol-row-reject
store &rdi+08 rax
xor eax eax
store &rdi+18 rax
load rax &rdi
cmpi eax 02 00 00 00
je :parse-symbol-row-end
loadb eax &rsi
cmpi eax 2c 00 00 00
jne :parse-symbol-row-reject
addi rsi 01 00 00 00
call :skip-spaces
call :parse-address
cmpi rax ff ff ff ff
je :parse-symbol-row-reject
store &rdi+18 rax
parse-symbol-row-end:
call :skip-line
movi eax 01 00 00 00
jmp :parse-symbol-row-done
parse-symbol-row-reject:
xor eax eax
parse-symbol-row-done:
pop rdi
pop rcx
ret

prepare-file-names:
push rax
push rbx
push rcx
push rdx
push rdi
xor ebx ebx
call :get-in-dynarray
load rdi &rax+10
mov rbx rdi
call :measure-directory
mov rdx rax
movi ecx 01 00 00 00
prepare-file-names-common:
call :fill-of-dynarray
cmp rcx rax
jae :prepare-file-names-strip
mov rbx rcx
call :get-in-dynarray
addi rcx 01 00 00 00
load rbx &rax
cmpi ebx 02 00 00 00
jne :prepare-file-names-common
load rbx &rax+10
call :shared-directory
mov rdx rax
jmp :prepare-file-names-common
prepare-file-names-strip:
xor ecx ecx
prepare-file-names-row:
call :fill-of-dynarray
cmp rcx rax
jae :prepare-file-names-done
mov rbx rcx
call :get-in-dynarray
addi rcx 01 00 00 00
load rbx &rax
cmpi ebx 02 00 00 00
jne :prepare-file-names-row
load rbx &rax+10
add rbx rdx
store &rax+10 rbx
call :check-file-name
jmp :prepare-file-names-row
prepare-file-names-done:
pop rdi
pop rdx
pop rcx
pop rbx
pop rax
ret

parse-symbol-kind:
push rbx
push rcx
mov rcx rsi
movi ebx :definition-word-str
call :skip-text
or eax eax
je :parse-symbol-kind-use
xor eax eax
jmp :parse-symbol-kind-done
parse-symbol-kind-use:
mov rsi rcx
movi ebx :use-word-str
call :skip-text
or eax eax
je :parse-symbol-kind-file
movi eax 01 00 00 00
jmp :parse-symbol-kind-done
parse-symbol-kind-file:
mov rsi rcx
movi ebx :file-word-str
call :skip-text
or eax eax
je :parse-symbol-kind-import
movi eax 02 00 00 00
jmp :parse-symbol-kind-done
parse-symbol-kind-import:
mov rsi rcx
movi ebx :import-word-str
call :skip-text
or eax eax
je :parse-symbol-kind-unknown
movi eax 03 00 00 00
jmp :parse-symbol-kind-done
parse-symbol-kind-unknown:
mov rsi rcx
xor eax eax
not rax
parse-symbol-kind-done:
pop rcx
pop rbx
ret
definition-word-str:
db "definition," 00
use-word-str:
db "use," 00
file-word-str:
db "file," 00
import-word-str:
db "import," 00

skip-spaces:
push rbx
skip-spaces-loop:
loadb ebx &rsi
cmpi ebx 20 00 00 00
jne :skip-spaces-done
addi rsi 01 00 00 00
jmp :skip-spaces-loop
skip-spaces-done:
pop rbx
ret

parse-raw-name:
push rbx
mov rax rsi
parse-raw-name-loop:
cmp rsi rdx
jae :parse-raw-name-reject
loadb ebx &rsi
cmpi ebx 2c 00 00 00
je :parse-raw-name-end
or ebx ebx
je :parse-raw-name-reject
cmpi ebx 0A 00 00 00
je :parse-raw-name-reject
addi rsi 01 00 00 00
jmp :parse-raw-name-loop
parse-raw-name-end:
cmp rsi rax
je :parse-raw-name-reject
xor ebx ebx
storeb &rsi bl
addi rsi 01 00 00 00
jmp :parse-raw-name-done
parse-raw-name-reject:
xor eax eax
parse-raw-name-done:
pop rbx
ret

parse-quoted-name:
push rbx
push rcx
push rdi
loadb ebx &rsi
cmpi ebx 22 00 00 00
jne :parse-quoted-name-reject
mov rax rsi
mov rdi rsi
addi rsi 01 00 00 00
parse-quoted-name-loop:
cmp rsi rdx
jae :parse-quoted-name-reject
loadb ebx &rsi
or ebx ebx
je :parse-quoted-name-reject
cmpi ebx 0A 00 00 00
je :parse-quoted-name-reject
cmpi ebx 22 00 00 00
jne :parse-quoted-name-copy
loadb ecx &rsi+01
cmpi ecx 22 00 00 00
jne :parse-quoted-name-end
addi rsi 01 00 00 00
parse-quoted-name-copy:
storeb &rdi bl
addi rdi 01 00 00 00
addi rsi 01 00 00 00
jmp :parse-quoted-name-loop
parse-quoted-name-end:
addi rsi 01 00 00 00
xor ebx ebx
storeb &rdi bl
loadb ebx &rsi
cmpi ebx 2c 00 00 00
jne :parse-quoted-name-reject
addi rsi 01 00 00 00
push rsi
mov rsi rax
call :convert-separators
call :normalize-path
pop rsi
jmp :parse-quoted-name-done
parse-quoted-name-reject:
xor eax eax
parse-quoted-name-done:
pop rdi
pop rcx
pop rbx
ret

parse-address:
push rbx
push rcx
loadb eax &rsi
cmpi eax 30 00 00 00
jne :parse-address-reject
loadb eax &rsi+01
cmpi eax 78 00 00 00
jne :parse-address-reject
addi rsi 02 00 00 00
xor ebx ebx
xor ecx ecx
parse-address-loop:
loadb eax &rsi
call :check-if-hex-digit
or eax eax
je :parse-address-end
loadb eax &rsi
call :hex-value
shl rbx 04
or rbx rax
addi rsi 01 00 00 00
addi rcx 01 00 00 00
jmp :parse-address-loop
parse-address-end:
or rcx rcx
je :parse-address-reject
mov rax rbx
jmp :parse-address-done
parse-address-reject:
xor eax eax
not rax
parse-address-done:
pop rcx
pop rbx
ret

skip-line:
push rax
skip-line-loop:
cmp rsi rdx
jae :skip-line-done
loadb eax &rsi
addi rsi 01 00 00 00
cmpi eax 0A 00 00 00
jne :skip-line-loop
skip-line-done:
pop rax
ret

measure-directory:
push rcx
push rdx
xor eax eax
mov rdx rbx
measure-directory-loop:
loadb ecx &rdx
or ecx ecx
je :measure-directory-done
addi rdx 01 00 00 00
cmpi ecx 2f 00 00 00
jne :measure-directory-loop
mov rax rdx
sub rax rbx
jmp :measure-directory-loop
measure-directory-done:
pop rdx
pop rcx
ret

shared-directory:
push rcx
push rsi
xor eax eax
shared-directory-match:
cmp rax rdx
jae :shared-directory-cut
mov rsi rdi
add rsi rax
loadb ecx &rsi
mov rsi rbx
add rsi rax
loadb esi &rsi
cmp ecx esi
jne :shared-directory-cut
addi rax 01 00 00 00
jmp :shared-directory-match
shared-directory-cut:
or rax rax
je :shared-directory-done
mov rsi rdi
add rsi rax
loadb ecx &rsi+ff
cmpi ecx 2f 00 00 00
je :shared-directory-done
subi rax 01 00 00 00
jmp :shared-directory-cut
shared-directory-done:
pop rsi
pop rcx
ret

check-file-name:
push rax
push rbx
push rsi
loadb eax &rbx
or eax eax
je :empty-file-name-fault
mov rsi rbx
call :string-size
mov rsi rax
call :alloc
mov rsi rax
push rsi
call :append-path-components
pop rsi
call :free
pop rsi
pop rbx
pop rax
ret
empty-file-name-fault:
movi esi 02 00 00 00
movi ebx :empty-file-name-str
xor edx edx
jmp :err-fatal
empty-file-name-str:
db "usage fault: invalid file name" 00

normalize-path:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rbx rsi
normalize-path-component:
loadb eax &rsi
cmpi eax 2f 00 00 00
jne :normalize-path-start
addi rsi 01 00 00 00
jmp :normalize-path-component
normalize-path-start:
or eax eax
je :normalize-path-done
mov rdx rsi
normalize-path-scan:
loadb eax &rdx
or eax eax
je :normalize-path-measure
cmpi eax 2f 00 00 00
je :normalize-path-measure
addi rdx 01 00 00 00
jmp :normalize-path-scan
normalize-path-measure:
mov rcx rdx
sub rcx rsi
cmpi ecx 01 00 00 00
jne :normalize-path-separate
loadb eax &rsi
cmpi eax 2e 00 00 00
jne :normalize-path-separate
mov rsi rdx
jmp :normalize-path-component
normalize-path-separate:
cmp rdi rbx
je :normalize-path-copy
movi eax 2f 00 00 00
storeb &rdi al
addi rdi 01 00 00 00
normalize-path-copy:
cmp rsi rdx
je :normalize-path-component
loadb eax &rsi
storeb &rdi al
addi rdi 01 00 00 00
addi rsi 01 00 00 00
jmp :normalize-path-copy
normalize-path-done:
xor eax eax
storeb &rdi al
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret
