; Irvine Ch. 4 (arrays), Ch. 5 (WriteChar).
HandleBackspace PROC USES eax esi
    mov esi, inputIndex
    cmp esi, 0
    je BackspaceDone
    dec esi
    mov inputIndex, esi
    mov userBuffer[esi], 0
    mov al, 8
    call WriteChar
    mov al, ' '
    call WriteChar
    mov al, 8
    call WriteChar
BackspaceDone:
    ret
HandleBackspace ENDP
