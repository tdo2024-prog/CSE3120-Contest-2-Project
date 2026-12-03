; Irvine Ch. 7: WPM = correct chars * 12000 / total active ms.
; Five characters are one standard word. Only accepted phrases count.
.data
msgWPM BYTE "Words per minute: ",0
.code
ShowWPM PROC USES eax ebx edx
    mov edx, OFFSET msgWPM
    call WriteString
    mov eax, correctChars
    mov ebx, 12000
    mul ebx
    mov ebx, elapsedMs
    cmp ebx, 0
    jne WpmDivide
    mov ebx, 1
WpmDivide:
    div ebx
    call WriteDec
    call Crlf
    ret
ShowWPM ENDP
