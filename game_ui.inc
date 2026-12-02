; update timer without moving the player's cursor while typing
; Ch. 5 Gotoxy; 
; Ch. 7 DIV; Win32 console API
ShowCountdown PROC USES eax ebx edx
   call GetMseconds
   sub eax, startTime
   cmp eax, durationMs
   jb HasTime
   mov eax, 0
   jmp CheckSeconds

HasTime:
   mov ebx, durationMs
   sub ebx, eax
   mov eax, ebx
   add eax, 999
   xor edx, edx
   mov ebx, 1000
   div ebx