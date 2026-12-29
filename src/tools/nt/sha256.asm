run:
load rax &rsi
cmpi eax 02 00 00 00
jne :usage-fault
load rsi &rsi+10
call :open-input
mov rsi rax
call :read-file
call :close-file
mov rsi rax
call :hash-bytes
mov rsi rax
call :print-digest
xor esi esi
jmp :exit

hash-bytes:
push rbx
push rcx
push rdx
push rsi
push rbp
movi esi 40 01 00 00
call :alloc
mov rbp rax
mov rsi rax
movi ebx :initial-state-words
movi edx 20 00 00 00
call :memcpy
load rbx &rsp+08
load rdx &rsp+10
mov rcx rdx
hash-bytes-block:
cmpi rcx 40 00 00 00
jb :hash-bytes-tail
mov rsi rbx
call :compress-block
addi rbx 40 00 00 00
subi rcx 40 00 00 00
jmp :hash-bytes-block
hash-bytes-tail:
call :compress-tail
mov rax rbp
pop rbp
pop rsi
pop rdx
pop rcx
pop rbx
ret
initial-state-words:
db 67 e6 09 6a 85 ae 67 bb 72 f3 6e 3c 3a f5 4f a5
db 7f 52 0e 51 8c 68 05 9b ab d9 83 1f 19 cd e0 5b

compress-tail:
push rax
push rsi
push rdi
movi esi 80 00 00 00
call :alloc
mov rsi rax
push rdx
mov rdx rcx
call :memcpy
pop rdx
mov rdi rsi
add rdi rcx
movi eax 80 00 00 00
storeb &rdi al
mov rdi rsi
addi rdi 40 00 00 00
cmpi ecx 38 00 00 00
jb :compress-tail-length
addi rdi 40 00 00 00
compress-tail-length:
mov rax rdx
shl rax 03
call :store-big-endian-length
push rsi
compress-tail-block:
call :compress-block
addi rsi 40 00 00 00
cmp rsi rdi
jb :compress-tail-block
pop rsi
call :free
pop rdi
pop rsi
pop rax
ret

compress-block:
push rdi
call :build-schedule
call :copy-state-to-working-words
xor edi edi
compress-block-round:
call :run-round
addi rdi 04 00 00 00
cmpi edi 00 01 00 00
jb :compress-block-round
call :add-working-words-to-state
pop rdi
ret

build-schedule:
push rax
push rcx
push rsi
push rdi
mov rdi rbp
addi rdi 40 00 00 00
movi ecx 10 00 00 00
build-schedule-block-word:
call :load-big-endian-word
store &rdi eax
addi rsi 04 00 00 00
addi rdi 04 00 00 00
subi ecx 01 00 00 00
jne :build-schedule-block-word
movi ecx 30 00 00 00
build-schedule-mixed-word:
load eax &rdi+f8
call :small-sigma-1
mov esi eax
load eax &rdi+c4
call :small-sigma-0
add eax esi
load esi &rdi+e4
add eax esi
load esi &rdi+c0
add eax esi
store &rdi eax
addi rdi 04 00 00 00
subi ecx 01 00 00 00
jne :build-schedule-mixed-word
pop rdi
pop rsi
pop rcx
pop rax
ret

copy-state-to-working-words:
push rax
push rcx
push rsi
mov rsi rbp
movi ecx 08 00 00 00
copy-state-word:
load eax &rsi
store &rsi+20 eax
addi rsi 04 00 00 00
subi ecx 01 00 00 00
jne :copy-state-word
pop rsi
pop rcx
pop rax
ret

add-working-words-to-state:
push rax
push rcx
push rdx
push rsi
mov rsi rbp
movi ecx 08 00 00 00
add-working-word:
load eax &rsi+20
load edx &rsi
add eax edx
store &rsi eax
addi rsi 04 00 00 00
subi ecx 01 00 00 00
jne :add-working-word
pop rsi
pop rdx
pop rcx
pop rax
ret

run-round:
push rax
push rbx
push rcx
call :temporary-word-1
call :temporary-word-2
call :shift-working-words
load ecx &rbp+30
add ecx ebx
store &rbp+30 ecx
add eax ebx
store &rbp+20 eax
pop rcx
pop rbx
pop rax
ret

temporary-word-1:
push rax
push rcx
push rdx
push rsi
load eax &rbp+30
call :big-sigma-1
mov ebx eax
load eax &rbp+34
load ecx &rbp+38
xor eax ecx
load edx &rbp+30
and eax edx
xor eax ecx
add ebx eax
load eax &rbp+3c
add ebx eax
movi esi :round-constant-words
add rsi rdi
load eax &rsi
add ebx eax
mov rsi rbp
add rsi rdi
load eax &rsi+40
add ebx eax
pop rsi
pop rdx
pop rcx
pop rax
ret
round-constant-words:
db 98 2f 8a 42 91 44 37 71 cf fb c0 b5 a5 db b5 e9
db 5b c2 56 39 f1 11 f1 59 a4 82 3f 92 d5 5e 1c ab
db 98 aa 07 d8 01 5b 83 12 be 85 31 24 c3 7d 0c 55
db 74 5d be 72 fe b1 de 80 a7 06 dc 9b 74 f1 9b c1
db c1 69 9b e4 86 47 be ef c6 9d c1 0f cc a1 0c 24
db 6f 2c e9 2d aa 84 74 4a dc a9 b0 5c da 88 f9 76
db 52 51 3e 98 6d c6 31 a8 c8 27 03 b0 c7 7f 59 bf
db f3 0b e0 c6 47 91 a7 d5 51 63 ca 06 67 29 29 14
db 85 0a b7 27 38 21 1b 2e fc 6d 2c 4d 13 0d 38 53
db 54 73 0a 65 bb 0a 6a 76 2e c9 c2 81 85 2c 72 92
db a1 e8 bf a2 4b 66 1a a8 70 8b 4b c2 a3 51 6c c7
db 19 e8 92 d1 24 06 99 d6 85 35 0e f4 70 a0 6a 10
db 16 c1 a4 19 08 6c 37 1e 4c 77 48 27 b5 bc b0 34
db b3 0c 1c 39 4a aa d8 4e 4f ca 9c 5b f3 6f 2e 68
db ee 82 8f 74 6f 63 a5 78 14 78 c8 84 08 02 c7 8c
db fa ff be 90 eb 6c 50 a4 f7 a3 f9 be f2 78 71 c6

temporary-word-2:
push rcx
push rdx
load eax &rbp+24
load ecx &rbp+28
mov edx eax
or edx ecx
and eax ecx
load ecx &rbp+20
and edx ecx
or edx eax
mov eax ecx
call :big-sigma-0
add eax edx
pop rdx
pop rcx
ret

shift-working-words:
push rcx
load ecx &rbp+38
store &rbp+3c ecx
load ecx &rbp+34
store &rbp+38 ecx
load ecx &rbp+30
store &rbp+34 ecx
load ecx &rbp+2c
store &rbp+30 ecx
load ecx &rbp+28
store &rbp+2c ecx
load ecx &rbp+24
store &rbp+28 ecx
load ecx &rbp+20
store &rbp+24 ecx
pop rcx
ret

big-sigma-0:
push rcx
push rdx
mov edx eax
xor eax eax
mov ecx edx
shr ecx 02
xor eax ecx
mov ecx edx
shl ecx 1e
xor eax ecx
mov ecx edx
shr ecx 0d
xor eax ecx
mov ecx edx
shl ecx 13
xor eax ecx
mov ecx edx
shr ecx 16
xor eax ecx
mov ecx edx
shl ecx 0a
xor eax ecx
pop rdx
pop rcx
ret

big-sigma-1:
push rcx
push rdx
mov edx eax
xor eax eax
mov ecx edx
shr ecx 06
xor eax ecx
mov ecx edx
shl ecx 1a
xor eax ecx
mov ecx edx
shr ecx 0b
xor eax ecx
mov ecx edx
shl ecx 15
xor eax ecx
mov ecx edx
shr ecx 19
xor eax ecx
mov ecx edx
shl ecx 07
xor eax ecx
pop rdx
pop rcx
ret

small-sigma-0:
push rcx
push rdx
mov edx eax
xor eax eax
mov ecx edx
shr ecx 07
xor eax ecx
mov ecx edx
shl ecx 19
xor eax ecx
mov ecx edx
shr ecx 12
xor eax ecx
mov ecx edx
shl ecx 0e
xor eax ecx
mov ecx edx
shr ecx 03
xor eax ecx
pop rdx
pop rcx
ret

small-sigma-1:
push rcx
push rdx
mov edx eax
xor eax eax
mov ecx edx
shr ecx 11
xor eax ecx
mov ecx edx
shl ecx 0f
xor eax ecx
mov ecx edx
shr ecx 13
xor eax ecx
mov ecx edx
shl ecx 0d
xor eax ecx
mov ecx edx
shr ecx 0a
xor eax ecx
pop rdx
pop rcx
ret

load-big-endian-word:
push rcx
loadb eax &rsi
shl eax 08
loadb ecx &rsi+01
or eax ecx
shl eax 08
loadb ecx &rsi+02
or eax ecx
shl eax 08
loadb ecx &rsi+03
or eax ecx
pop rcx
ret

store-big-endian-length:
push rax
push rcx
push rdi
movi ecx 08 00 00 00
store-big-endian-length-byte:
subi rdi 01 00 00 00
storeb &rdi al
shr rax 08
subi ecx 01 00 00 00
jne :store-big-endian-length-byte
pop rdi
pop rcx
pop rax
ret

print-digest:
push rax
push rcx
push rdx
push rsi
push rdi
mov rdx rsi
movi esi 41 00 00 00
call :alloc
mov rsi rax
mov rdi rax
movi ecx 08 00 00 00
print-digest-word:
load eax &rdx
call :store-hex-word
addi rdx 04 00 00 00
addi rdi 08 00 00 00
subi ecx 01 00 00 00
jne :print-digest-word
call :println
call :free
pop rdi
pop rsi
pop rdx
pop rcx
pop rax
ret

store-hex-word:
push rax
push rcx
push rdx
mov rcx rdi
addi rcx 08 00 00 00
store-hex-word-digit:
subi rcx 01 00 00 00
mov edx eax
andi edx 0f 00 00 00
addi edx 30 00 00 00
cmpi edx 3a 00 00 00
jb :store-hex-word-character
addi edx 27 00 00 00
store-hex-word-character:
storeb &rcx dl
shr eax 04
cmp rcx rdi
ja :store-hex-word-digit
pop rdx
pop rcx
pop rax
ret

usage-fault:
movi esi 02 00 00 00
movi ebx :usage-str
xor edx edx
jmp :err-fatal
usage-str:
db "usage fault: sha256 <file>" 00
