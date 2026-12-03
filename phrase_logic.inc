; Irvine Ch. 4 (arrays), Ch. 5 (procedures), Ch. 7 (arithmetic),
; Ch. 9 (string primitives).
ResetPhrases PROC USES ecx edi
    mov ecx, phraseCount
    mov edi, OFFSET usedFlags
    cld
    xor eax, eax
    rep stosb
    ret
ResetPhrases ENDP

ResetInput PROC
    mov inputIndex, 0
    mov BYTE PTR userBuffer, 0
    ret
ResetInput ENDP

; Time = base + longest phrase * required phrases * ms per char
;        + 10 seconds for each additional security tier.
; Budget is fixed once the lock begins; errors cannot extend it.
SetLockBudget PROC USES eax ebx ecx edx esi
    mov eax, currentLock
    dec eax
    mov esi, poolStarts[eax*4]
    mov poolFirst, esi
    mov ecx, poolSizes[eax*4]
    mov poolSize, ecx
    xor ebx, ebx                 ; max length found so far
FindLongest:
    push ecx
    push esi
    push ebx
    mov edx, phraseTable[esi*4]
    INVOKE Str_length, edx
    pop ebx
    pop esi
    pop ecx
    cmp eax, ebx
    jbe NextLength
    mov ebx, eax
NextLength:
    inc esi
    loop FindLongest
    mov eax, ebx
    imul eax, targetPerLock
    imul eax, msPerChar
    add eax, baseMs
    mov ebx, currentLock
    dec ebx
    imul ebx, 10000
    add eax, ebx
    mov durationMs, eax
    ret
SetLockBudget ENDP

; EAX = uniformly selected unused index, or -1 if pool exhausted.
; First count the available entries, then select a random rank.
PickUnusedPhrase PROC USES ebx ecx edx esi
    mov esi, poolFirst
    mov ecx, poolSize
    xor ebx, ebx
CountUnused:
    cmp usedFlags[esi], 0
    jne CountNext
    inc ebx
CountNext:
    inc esi
    loop CountUnused
    cmp ebx, 0
    je Exhausted
    mov eax, ebx
    call RandomRange             ; EAX = 0 .. unusedCount-1
    mov edx, eax
    mov esi, poolFirst
    mov ecx, poolSize
FindRank:
    cmp usedFlags[esi], 0
    jne ScanNext
    cmp edx, 0
    je FoundUnused
    dec edx
ScanNext:
    inc esi
    loop FindRank
Exhausted:
    mov eax, -1
    ret
FoundUnused:
    mov usedFlags[esi], 1        ; mark when displayed, not when solved
    mov eax, esi
    ret
PickUnusedPhrase ENDP
