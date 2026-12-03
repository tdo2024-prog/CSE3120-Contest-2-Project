; Three disjoint pools. All phrases are distinct, printable ASCII,
; null terminated, and at most 63 characters (64-byte input buffer).
; Lock 1 - Authentication: short, friendly, familiar.
phrase1 BYTE "This is the best game ever",0
phrase2 BYTE "Assembly is really fun",0
phrase3 BYTE "Hello Florida Tech",0
phrase4 BYTE "Keep calm and MOV on",0
phrase5 BYTE "Programming is life",0
phrase6 BYTE "Stacks and nodes may break my bones",0
phrase7 BYTE "Flipping bits and shifting bytes",0
phrase8 BYTE "Zero out the bad vibes",0
phrase9 BYTE "Restore system access",0
phrase10 BYTE "INC ECX",0
phrase11 BYTE "DEC ESI",0
phrase12 BYTE "JNE EndOfLoopBody",0

; Lock 2 - System corruption: the AI starts to behave strangely.
phrase13 BYTE "Sir the build completed with a sense of dread",0
phrase14 BYTE "I have prepared several bad ideas for you",0
phrase15 BYTE "Someone is rewriting my memory",0
phrase16 BYTE "Power levels are mostly encouraging",0
phrase17 BYTE "The machine is judging your timing",0
phrase18 BYTE "Please try not to break the ceiling",0
phrase19 BYTE "There is a process I cannot terminate",0
phrase20 BYTE "The silence between keys is suspicious",0
phrase21 BYTE "Your strategic plan has been noted and feared",0
phrase22 BYTE "WARNING: Unknown process detected",0
phrase23 BYTE "The lab lights are acting suspicious",0
phrase24 BYTE "I thought that process was terminated",0

; Lock 3 - Critical breach: symbols, codes, corrupted messages.
phrase25 BYTE "asdp DO NOT TURN AROUND tgrsijv",0
phrase26 BYTE "ERR_0xDEAD: SUBJECT STILL ALIVE",0
phrase27 BYTE "x7F!k92#v NULL_ptr 0xFF",0
phrase28 BYTE "BREACH BREACH BREACH",0
phrase29 BYTE "0x80004005: ACCESS DENIED",0
phrase30 BYTE "D0_N0T_L00K_BEH1ND_Y0U",0
phrase31 BYTE "SEGFAULT: WHO IS TYPING?",0
phrase32 BYTE "ciworgncasp fghyk asd234n",0
phrase33 BYTE "alert system fail alert intruder intruder",0
phrase34 BYTE "T-800: TARGET_ID=0x01984",0
phrase35 BYTE "[ERR] STACK_CORRUPTED @ 0xDEADBEEF",0
phrase36 BYTE "SKYNET_INIT: 01010111 01001000",0
phrase37 BYTE "The machine knows what you did",0
phrase38 BYTE "Something in the system is blinking back",0
phrase39 BYTE "who are we and why are we here",0
phrase40 BYTE "fn394ufnw 3fi49",0
phrase41 BYTE "Someone else has entered this terminal",0
phrase42 BYTE "NULL_PTR -> HUMAN_DETECTED!",0
phrase43 BYTE "JNZ escape_loop ; 0xBADF00D",0
phrase44 BYTE "WHO_ARE_YOU? [PID:666]",0

; DWORD array of addresses, Irvine Ch. 4.4.
phraseTable LABEL DWORD
   DWORD OFFSET phrase1, OFFSET phrase2, OFFSET phrase3, OFFSET phrase4
   DWORD OFFSET phrase5, OFFSET phrase6, OFFSET phrase7, OFFSET phrase8
   DWORD OFFSET phrase9, OFFSET phrase10, OFFSET phrase11, OFFSET phrase12
   DWORD OFFSET phrase13, OFFSET phrase14, OFFSET phrase15, OFFSET phrase16
   DWORD OFFSET phrase17, OFFSET phrase18, OFFSET phrase19, OFFSET phrase20
   DWORD OFFSET phrase21, OFFSET phrase22, OFFSET phrase23, OFFSET phrase24
   DWORD OFFSET phrase25, OFFSET phrase26, OFFSET phrase27, OFFSET phrase28
   DWORD OFFSET phrase29, OFFSET phrase30, OFFSET phrase31, OFFSET phrase32
   DWORD OFFSET phrase33, OFFSET phrase34, OFFSET phrase35, OFFSET phrase36
   DWORD OFFSET phrase37, OFFSET phrase38, OFFSET phrase39, OFFSET phrase40
   DWORD OFFSET phrase41, OFFSET phrase42, OFFSET phrase43, OFFSET phrase44
phraseTableEnd LABEL DWORD
PHRASE_TOTAL = (phraseTableEnd - phraseTable) / 4
phraseCount DWORD PHRASE_TOTAL
usedFlags BYTE PHRASE_TOTAL DUP(0)
; Zero-based index and pool sizes for locks 1, 2, 3.
poolStarts DWORD 0, 12, 24
poolSizes DWORD 12, 12, PHRASE_TOTAL - 24
