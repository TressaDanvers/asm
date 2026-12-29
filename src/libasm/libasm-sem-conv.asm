convert-parameters:
push rbx
push rcx
push rdi
push rbp
xor eax eax
push rdi
push rax
push rax
push rax
push rax
push rsi
push rbx
push rcx
push rdx
xor eax eax
push rax
push rax
mov rbp rsp
convert-parameters-loop:
load rsi &rbp+28
call :fill-of-dynarray
load rbx &rbp+08
cmp rbx rax
jae :convert-parameters-done
call :load-reference-in-dynarray
mov rdi rax
loadb ebx &rdi
cmpi ebx fd 00 00 00
je :convert-parameters-file
load rsi &rbp+18
load rcx &rbp
call :next-head-lexeme
store &rbp rcx
loadb ebx &rdi
cmpi ebx ff 00 00 00
je :convert-parameters-next
mov rsi rdi
load rcx &rbp+20
load rdx &rbp+10
or ebx ebx
je :convert-parameters-data
cmpi ebx 4b 00 00 00
je :convert-parameters-header
cmpi ebx 4c 00 00 00
je :convert-parameters-header
mov rbx rax
call :convert-instruction
jmp :convert-parameters-mnemonic
convert-parameters-data:
mov rbx rax
call :convert-data
jmp :convert-parameters-mnemonic
convert-parameters-header:
mov rbx rax
load rdx &rbp+38
call :convert-header
push rsi
load rsi &rbp+10
call :set-import-targets
pop rsi
store &rbp+30 rdx
store &rbp+40 rax
convert-parameters-mnemonic:
store &rbp+38 rbx
convert-parameters-store:
mov rsi rax
load rdx &rbp+10
call :attach-label-name
load rbx &rax+28
load rsi &rbp+40
call :add-to-file-size
push rax
mov rdx rsp
load rsi &rbp+28
load rbx &rbp+08
call :set-in-dynarray
pop rax
mov rsi rdi
call :free
convert-parameters-next:
load rax &rbp+08
addi rax 01 00 00 00
store &rbp+08 rax
jmp :convert-parameters-loop
convert-parameters-file:
load rsi &rbp+50
load rbx &rbp+48
call :get-in-dynarray
load rcx &rax+08
store &rbp+18 rcx
load rcx &rax+10
store &rbp+20 rcx
xor ecx ecx
store &rbp rcx
addi rbx 01 00 00 00
store &rbp+48 rbx
jmp :convert-parameters-next
convert-parameters-done:
load rsi &rbp+28
load rdx &rbp+10
load rax &rbp+30
addi rsp 58 00 00 00
pop rbp
pop rdi
pop rcx
pop rbx
ret

convert-instruction:
push rbx
push rcx
push rsi
push rdi
push rbp
mov rbp rcx
push rsi
xor esi esi
call :new-record
pop rsi
mov rdi rax
loadb eax &rsi
storeb &rdi al
call :span-of-sememe
store &rdi+20 rax
loadb eax &rsi
add rax rax
movi ebx :mnemonic-operand-list
add rbx rax
addi rsi 01 00 00 00
xor ecx ecx
convert-instruction-operand:
push rbx
loadb ebx &rbx
call :convert-operand
pop rbx
cmpi eax 01 00 00 00
jne :convert-instruction-fault
addi rbx 01 00 00 00
addi rcx 01 00 00 00
cmpi rcx 02 00 00 00
jb :convert-instruction-operand
loadb eax &rsi
or eax eax
jne :convert-instruction-fault
call :simple-form
storeb &rdi+07 al
call :size-of-form
store &rdi+28 rax
mov rax rdi
pop rbp
pop rdi
pop rsi
pop rcx
pop rbx
ret

convert-data:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
addi rsi 01 00 00 00
xor edx edx
convert-data-measure:
loadb eax &rsi
or eax eax
je :convert-data-allocate
call :data-length-of-member
cmpi rax ff ff ff ff
je :convert-data-fault
add rdx rax
call :advance-member
jmp :convert-data-measure
convert-data-allocate:
mov rcx rsi
sub rcx rdi
mov rsi rcx
call :new-record
push rax
push rbx
push rdx
mov rsi rax
addi rsi 30 00 00 00
mov rbx rdi
addi rbx 01 00 00 00
mov rdx rcx
call :memcpy
pop rdx
pop rbx
mov rsi rdi
call :span-of-sememe
mov rcx rax
pop rax
store &rax+20 rcx
store &rax+28 rdx
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

convert-header:
or rdx rdx
jne :convert-header-place-fault
call :convert-data
loadb edx &rsi
cmpi edx 4c 00 00 00
je :convert-pe-header
jmp :convert-elf-header
convert-header-place-fault:
movi esi :header-place-fault-str
jmp :convert-header-fault
convert-header-size-fault:
movi esi :header-size-fault-str
jmp :convert-header-fault
convert-header-address-fault:
movi esi :load-address-fault-str
convert-header-fault:
mov rdx rbx
mov rbx rcx
jmp :member-fault
header-place-fault-str:
db "misplaced header fault: " 00
header-size-fault-str:
db "header size fault: " 00
load-address-fault-str:
db "load address fault: " 00

decode-data-record:
push rbx
push rdx
push rsi
push rdi
mov rdi rax
load rsi &rdi+28
addi rsi 30 00 00 00
call :alloc
mov rsi rax
mov rbx rdi
movi edx 30 00 00 00
call :memcpy
mov rsi rbx
addi rsi 30 00 00 00
mov rdi rax
addi rdi 30 00 00 00
call :decode-members
mov rsi rbx
call :free
pop rdi
pop rsi
pop rdx
pop rbx
ret

convert-instruction-fault:
mov rdx rsi
movi esi :operand-fault-str
cmpi eax 02 00 00 00
jne :convert-instruction-fault-place
movi esi :undefined-label-fault-str
convert-instruction-fault-place:
mov rbx rbp
loadb eax &rdx
or eax eax
jne :member-fault
load rcx &rdi+18
load rdx &rdi+10
load rdi &rdi+20
jmp :semantic-fault
operand-fault-str:
db "operand fault: " 00
undefined-label-fault-str:
db "undefined label fault: " 00

convert-data-fault:
mov rbx rcx
mov rdx rsi
movi esi :operand-fault-str
jmp :member-fault

convert-operand:
or ebx ebx
je :convert-operand-none
cmpi ebx 20 00 00 00
je :convert-memory-operand
cmpi ebx 40 00 00 00
je :convert-relative-operand
cmpi ebx 41 00 00 00
je :convert-byte-operand
cmpi ebx 42 00 00 00
je :convert-immediate-operand
cmpi ebx 43 00 00 00
je :convert-immediate-operand
cmpi ebx 60 00 00 00
je :convert-jump-operand
jmp :convert-register-operand
convert-operand-none:
movi eax 01 00 00 00
ret

convert-register-operand:
push rbx
push rcx
push rdx
call :register-of-member
cmpi rax ff ff ff ff
je :convert-register-operand-invalid
mov rdx rax
shr rdx 04
push rax
movi eax 01 00 00 00
convert-register-operand-bit:
or rdx rdx
je :convert-register-operand-mask
add rax rax
subi rdx 01 00 00 00
jmp :convert-register-operand-bit
convert-register-operand-mask:
and rax rbx
pop rax
je :convert-register-operand-invalid
mov rdx rax
shr rdx 04
andi rax 0f 00 00 00
or rcx rcx
je :convert-register-operand-first
push rax
call :first-operand-spec
mov rcx rax
pop rax
cmpi rcx 20 00 00 00
jae :convert-register-operand-first
cmpi rcx 0f 00 00 00
jne :convert-register-operand-second
cmpi rbx 0f 00 00 00
jne :convert-register-operand-second
loadb ecx &rdi+02
cmp rcx rdx
jne :convert-register-operand-invalid
convert-register-operand-second:
storeb &rdi+04 al
jmp :convert-register-operand-valid
convert-register-operand-first:
storeb &rdi+02 dl
storeb &rdi+03 al
convert-register-operand-valid:
call :advance-member
movi eax 01 00 00 00
jmp :convert-register-operand-done
convert-register-operand-invalid:
xor eax eax
convert-register-operand-done:
pop rdx
pop rcx
pop rbx
ret

convert-memory-operand:
push rbx
push rcx
push rdx
movi ebx 26 00 00 00
call :take-operator
or eax eax
je :convert-memory-operand-invalid
call :register-of-member
cmpi rax 10 00 00 00
jae :convert-memory-operand-invalid
storeb &rdi+04 al
call :advance-member
movi ebx 2b 00 00 00
call :take-operator
or eax eax
je :convert-memory-operand-valid
call :count-byte-members
cmpi rax 01 00 00 00
je :convert-memory-operand-displacement
cmpi rax 04 00 00 00
jne :convert-memory-operand-invalid
convert-memory-operand-displacement:
mov rbx rax
storeb &rdi+06 bl
call :take-bytes
cmpi rbx 01 00 00 00
jne :convert-memory-operand-long
shl rax 38
sar rax 38
jmp :convert-memory-operand-store
convert-memory-operand-long:
shl rax 20
sar rax 20
convert-memory-operand-store:
store &rdi+08 rax
convert-memory-operand-valid:
movi eax 01 00 00 00
jmp :convert-memory-operand-done
convert-memory-operand-invalid:
xor eax eax
convert-memory-operand-done:
pop rdx
pop rcx
pop rbx
ret

convert-relative-operand:
loadb eax &rsi
cmpi eax 04 00 00 00
je :convert-label-operand
push rbx
movi ebx 04 00 00 00
call :convert-bytes-operand
pop rbx
push rbx
load rbx &rdi+08
shl rbx 20
sar rbx 20
store &rdi+08 rbx
pop rbx
ret

convert-byte-operand:
push rbx
movi ebx 01 00 00 00
call :convert-bytes-operand
pop rbx
ret

convert-immediate-operand:
push rbx
push rcx
loadb ecx &rdi+02
call :immediate-size
mov rbx rax
loadb eax &rsi
cmpi eax 04 00 00 00
je :convert-immediate-operand-label
call :convert-bytes-operand
jmp :convert-immediate-operand-done
convert-immediate-operand-label:
xor eax eax
cmpi rbx 04 00 00 00
jb :convert-immediate-operand-done
call :convert-label-operand
convert-immediate-operand-done:
pop rcx
pop rbx
ret

convert-jump-operand:
loadb eax &rsi
cmpi eax 05 00 00 00
je :convert-jump-register-operand
cmpi eax 08 00 00 00
je :convert-jump-memory-operand
jmp :convert-relative-operand

convert-jump-register-operand:
call :register-of-member
cmpi rax 10 00 00 00
jae :convert-jump-register-operand-invalid
storeb &rdi+03 al
push rbx
movi ebx 01 00 00 00
storeb &rdi+01 bl
pop rbx
call :advance-member
movi eax 01 00 00 00
ret
convert-jump-register-operand-invalid:
xor eax eax
ret

convert-jump-memory-operand:
movi eax 02 00 00 00
storeb &rdi+01 al
jmp :convert-memory-operand

convert-label-operand:
push rbx
push rsi
mov rbx rsi
addi rbx 12 00 00 00
mov rsi rdx
call :find-definition
pop rsi
cmpi rax ff ff ff ff
je :convert-label-operand-undefined
store &rdi+08 rax
movi ebx 01 00 00 00
storeb &rdi+05 bl
call :advance-member
movi eax 01 00 00 00
pop rbx
ret
convert-label-operand-undefined:
movi eax 02 00 00 00
pop rbx
ret

convert-bytes-operand:
call :count-byte-members
cmp rax rbx
jne :convert-bytes-operand-invalid
call :take-bytes
store &rdi+08 rax
movi eax 01 00 00 00
ret
convert-bytes-operand-invalid:
xor eax eax
ret

immediate-size:
push rcx
movi eax 08 00 00 00
immediate-size-loop:
or rcx rcx
je :immediate-size-limit
shr rax 01
subi rcx 01 00 00 00
jmp :immediate-size-loop
immediate-size-limit:
cmpi rbx 43 00 00 00
jne :immediate-size-done
cmpi rax 08 00 00 00
jne :immediate-size-done
movi eax 04 00 00 00
immediate-size-done:
pop rcx
ret

simple-form:
push rbx
push rcx
loadb ecx &rdi
add rcx rcx
movi ebx :mnemonic-operand-list
add rbx rcx
loadb ecx &rdi+01
cmpi ecx 02 00 00 00
je :simple-form-memory
loadb ecx &rbx
cmpi ecx 20 00 00 00
je :simple-form-memory
loadb ecx &rbx+01
cmpi ecx 20 00 00 00
je :simple-form-memory
xor eax eax
cmpi ecx 42 00 00 00
jne :simple-form-done
loadb eax &rdi+05
jmp :simple-form-done
simple-form-memory:
loadb eax &rdi+06
cmpi eax 04 00 00 00
je :simple-form-long
or eax eax
jne :simple-form-done
loadb ebx &rdi+04
andi ebx 07 00 00 00
cmpi ebx 05 00 00 00
jne :simple-form-done
movi eax 01 00 00 00
jmp :simple-form-done
simple-form-long:
movi eax 02 00 00 00
simple-form-done:
pop rcx
pop rbx
ret

attach-label-name:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rax rsi
loadb ebx &rdi+05
or ebx ebx
je :attach-label-name-done
mov rsi rdx
load rbx &rdi+08
call :load-reference-in-dynarray
mov rcx rax
addi rcx 11 00 00 00
mov rsi rcx
call :string-size
mov rdx rax
mov rsi rax
addi rsi 30 00 00 00
call :alloc
mov rsi rax
mov rbx rdi
push rdx
movi edx 30 00 00 00
call :memcpy
pop rdx
addi rsi 30 00 00 00
mov rbx rcx
call :memcpy
mov rsi rdi
call :free
attach-label-name-done:
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

new-record:
push rcx
push rsi
addi rsi 30 00 00 00
call :alloc
xor ecx ecx
store &rax rcx
store &rax+08 rcx
store &rax+20 rcx
store &rax+28 rcx
load rcx &rbx+01
store &rax+10 rcx
load rcx &rbx+09
store &rax+18 rcx
pop rsi
pop rcx
ret

next-head-lexeme:
push rbx
next-head-lexeme-loop:
mov rbx rcx
call :load-reference-in-dynarray
addi rcx 01 00 00 00
loadb ebx &rax
cmpi ebx 02 00 00 00
je :next-head-lexeme-found
cmpi ebx 03 00 00 00
jne :next-head-lexeme-loop
next-head-lexeme-found:
pop rbx
ret

advance-member:
push rax
call :token-size
add rsi rax
pop rax
ret

register-of-member:
loadb eax &rsi
cmpi eax 05 00 00 00
jne :register-of-member-none
push rdx
push rsi
addi rsi 11 00 00 00
movi edx :register-str-list
call :index-of-string-in-list
pop rsi
pop rdx
ret
register-of-member-none:
xor eax eax
not rax
ret

take-operator:
loadb eax &rsi
cmpi eax 08 00 00 00
jne :take-operator-none
loadb eax &rsi+11
cmp eax ebx
jne :take-operator-none
call :advance-member
movi eax 01 00 00 00
ret
take-operator-none:
xor eax eax
ret

count-byte-members:
push rbx
push rsi
xor ebx ebx
count-byte-members-loop:
loadb eax &rsi
cmpi eax 06 00 00 00
jne :count-byte-members-done
addi rbx 01 00 00 00
call :advance-member
jmp :count-byte-members-loop
count-byte-members-done:
mov rax rbx
pop rsi
pop rbx
ret

take-bytes:
push rcx
push rdi
xor eax eax
push rax
mov rdi rsp
mov rcx rbx
take-bytes-loop:
or rcx rcx
je :take-bytes-done
call :byte-of-member
storeb &rdi al
addi rdi 01 00 00 00
call :advance-member
subi rcx 01 00 00 00
jmp :take-bytes-loop
take-bytes-done:
pop rax
pop rdi
pop rcx
ret

byte-of-member:
push rbx
loadb eax &rsi+11
call :hex-value
shl rax 04
mov rbx rax
loadb eax &rsi+12
call :hex-value
add rax rbx
pop rbx
ret

hex-value:
cmpi eax 41 00 00 00
jb :hex-value-digit
cmpi eax 61 00 00 00
jb :hex-value-upper
subi eax 57 00 00 00
ret
hex-value-upper:
subi eax 37 00 00 00
ret
hex-value-digit:
subi eax 30 00 00 00
ret

data-length-of-member:
loadb eax &rsi
cmpi eax 06 00 00 00
je :data-length-of-member-byte
cmpi eax 07 00 00 00
jne :data-length-of-member-none
push rsi
addi rsi 11 00 00 00
call :string-size
subi rax 03 00 00 00
pop rsi
ret
data-length-of-member-byte:
movi eax 01 00 00 00
ret
data-length-of-member-none:
xor eax eax
not rax
ret

decode-members:
push rax
push rsi
push rdi
decode-members-loop:
loadb eax &rsi
or eax eax
je :decode-members-done
call :write-data-of-member
call :advance-member
jmp :decode-members-loop
decode-members-done:
pop rdi
pop rsi
pop rax
ret

write-data-of-member:
push rax
push rbx
push rdx
push rsi
loadb eax &rsi
cmpi eax 06 00 00 00
jne :write-data-of-member-string
call :byte-of-member
storeb &rdi al
addi rdi 01 00 00 00
jmp :write-data-of-member-done
write-data-of-member-string:
mov rbx rsi
addi rbx 12 00 00 00
addi rsi 11 00 00 00
call :string-size
mov rdx rax
subi rdx 03 00 00 00
mov rsi rdi
call :memcpy
add rdi rdx
write-data-of-member-done:
pop rsi
pop rdx
pop rbx
pop rax
ret

span-of-sememe:
push rdx
push rsi
mov rdx rbx
addi rsi 01 00 00 00
span-of-sememe-loop:
loadb eax &rsi
or eax eax
je :span-of-sememe-end
mov rdx rsi
call :advance-member
jmp :span-of-sememe-loop
span-of-sememe-end:
mov rsi rdx
addi rsi 11 00 00 00
call :utf8-char-count
load rsi &rdx+09
add rax rsi
load rsi &rbx+09
sub rax rsi
pop rsi
pop rdx
ret
