.data
msgCorrect BYTE "Correct phrases: ",0
msgLocks BYTE "Locks breached:  ",0
msgOfThree BYTE "/3",0
msgActiveTime BYTE "Active seconds:  ",0
.code
ShowScore PROC USES eax ebx edx
    mov edx, OFFSET msgCorrect
    call WriteString
    mov eax, correctCount
    call WriteDec
    call Crlf
    mov edx, OFFSET msgLocks
    call WriteString
    movzx eax, lock1Unlocked
    movzx ebx, lock2Unlocked
    add eax, ebx
    movzx ebx, lock3Unlocked
    add eax, ebx
    call WriteDec
    mov edx, OFFSET msgOfThree
    call WriteString
    call Crlf
    mov edx, OFFSET msgActiveTime
    call WriteString
    mov eax, elapsedMs
    xor edx, edx
    mov ebx, 1000
    div ebx
    call WriteDec
    call Crlf
    ret
ShowScore ENDP
