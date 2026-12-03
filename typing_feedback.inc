; Irvine Ch. 5: AL = typed character, DL = expected character.
ColorTypedChar PROC USES eax
    push eax
    cmp al, dl
    jne BadColor
    mov eax, lightGreen
    jmp PrintColor
BadColor:
    mov eax, lightRed
PrintColor:
    call SetTextColor
    pop eax
    call WriteChar
    mov eax, lightGray
    call SetTextColor
    ret
ColorTypedChar ENDP
