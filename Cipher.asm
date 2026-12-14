INCLUDE Irvine32.inc

.data
menuTitle BYTE 13,10,"===== CIPHER MENU =====",13,10,0
menuOpts  BYTE "1. Caesar Encrypt",13,10,
               "2. Caesar Decrypt",13,10,
               "3. XOR Cipher",13,10,
               "4. Exit",13,10,
               "Enter your choice: ",0
msgSoon   BYTE "This option will be added in the next part.",13,10,0
errMenu   BYTE "Invalid choice! Try again.",13,10,0
msgBye    BYTE "Program ended.",13,10,0

msgText   BYTE "Enter text: ",0
msgKey    BYTE "Enter key (1-25): ",0
errKey    BYTE "Invalid key! Must be between 1 and 25.",13,10,0
msgResult BYTE "Result: ",0
buffer    BYTE 101 DUP(0)            ; stores the user's text
key       DWORD ?                    ; stores the user's key
msgXKey   BYTE "Enter XOR key (1-255): ",0
errXKey   BYTE "Invalid key! Must be between 1 and 255.",13,10,0
msgCipher BYTE "Encrypted (hex): ",0
msgPlain  BYTE "Decrypted back : ",0
xorLen    DWORD ?                  ; number of characters typed
xorKey    BYTE ?                   ; XOR key (1-255)
.code
main PROC

MainMenu:
    mov eax, yellow            ; yellow text for the title
    call SetTextColor
    mov edx, OFFSET menuTitle
    call WriteString

    mov eax, white             ; back to white for the options
    call SetTextColor
    mov edx, OFFSET menuOpts
    call WriteString

    call ReadChar              ; choice goes into AL
    call WriteChar             ; echo the choice
    call Crlf

    cmp al, '1'
    je DoEncrypt               ; Caesar Encrypt
    cmp al, '2'
    je DoDecrypt               ; Caesar Decrypt
    cmp al, '3'
    je DoXor                   ; XOR Cipher
    cmp al, '4'
    je ExitProgram

    mov eax, lightRed          ; errors are shown in red
    call SetTextColor
    mov edx, OFFSET errMenu
    call WriteString
    jmp MainMenu

    DoEncrypt:
    call GetInput              ; CF = 1 if the key was invalid
    jc MainMenu
    mov ebx, key               ; shift = key
    jmp Process

DoDecrypt:
    call GetInput
    jc MainMenu
    mov ebx, 26
    sub ebx, key               ; shift = 26 - key (undoes the encryption)

Process:
    mov esi, OFFSET buffer     ; ESI = address of the text
    call ShiftText             ; EBX = shift amount
    mov eax, lightGreen        ; result in green
    call SetTextColor
    mov edx, OFFSET msgResult
    call WriteString
    mov edx, OFFSET buffer
    call WriteString
    call Crlf
    mov eax, white
    call SetTextColor
    jmp MainMenu

    DoXor:
    mov edx, OFFSET msgText
    call WriteString
    mov edx, OFFSET buffer
    mov ecx, SIZEOF buffer - 1
    call ReadString            ; EAX = number of characters typed
    mov xorLen, eax            ; keep the length (XOR output may contain 0)

    mov edx, OFFSET msgXKey
    call WriteString
    call ReadInt               ; key goes into EAX
    cmp eax, 1
    jl BadXKey
    cmp eax, 255
    jg BadXKey
    mov xorKey, al             ; a byte is enough for 1-255

    mov esi, OFFSET buffer
    mov ecx, xorLen
    call XorText               ; encrypt

    mov eax, lightCyan
    call SetTextColor
    mov edx, OFFSET msgCipher
    call WriteString
    mov esi, OFFSET buffer
    mov ecx, xorLen
    call ShowHex               ; show the encrypted bytes in hex

    mov esi, OFFSET buffer
    mov ecx, xorLen
    call XorText               ; same operation again = decrypt

    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET msgPlain
    call WriteString
    mov edx, OFFSET buffer
    call WriteString
    call Crlf
    mov eax, white
    call SetTextColor
    jmp MainMenu

BadXKey:
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET errXKey
    call WriteString
    mov eax, white
    call SetTextColor
    jmp MainMenu
NotReady:
    mov eax, lightCyan
    call SetTextColor
    mov edx, OFFSET msgSoon
    call WriteString
    jmp MainMenu

ExitProgram:
    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET msgBye
    call WriteString
    mov eax, white             ; reset the console color
    call SetTextColor
    exit
main ENDP

;------------------------------------------------------------
; GetInput: reads the text into buffer and the key into "key"
; Returns: CF = 0 if OK, CF = 1 if the key is invalid
;------------------------------------------------------------
GetInput PROC
    mov edx, OFFSET msgText
    call WriteString
    mov edx, OFFSET buffer
    mov ecx, SIZEOF buffer - 1 ; max characters (leave room for the 0)
    call ReadString            ; text stored in buffer, null terminated

    mov edx, OFFSET msgKey
    call WriteString
    call ReadInt               ; key goes into EAX
    cmp eax, 1
    jl BadKey                  ; less than 1 -> invalid
    cmp eax, 25
    jg BadKey                  ; more than 25 -> invalid
    mov key, eax               ; valid, save it
    clc                        ; CF = 0 -> success
    ret

BadKey:
    mov eax, lightRed          ; error in red
    call SetTextColor
    mov edx, OFFSET errKey
    call WriteString
    mov eax, white             ; back to white
    call SetTextColor
    stc                        ; CF = 1 -> failure
    ret
GetInput ENDP
;------------------------------------------------------------
; ShiftText: shifts every letter in the string by EBX positions
; Receives: ESI = offset of string, EBX = shift amount
;------------------------------------------------------------
ShiftText PROC
    push eax                   ; save the caller's registers
    push ecx
    push edx
    push esi
    push edi

NextChar:
    mov al, [esi]              ; get the current character
    cmp al, 0
    je ShiftDone               ; null terminator -> finished

    cmp al, 'A'
    jb SkipChar                ; below 'A' -> not a letter
    cmp al, 'Z'
    jbe IsUpper                ; 'A' to 'Z'
    cmp al, 'a'
    jb SkipChar                ; between 'Z' and 'a' -> not a letter
    cmp al, 'z'
    ja SkipChar                ; above 'z' -> not a letter
    mov cl, 'a'                ; lowercase letter, base = 'a'
    jmp Rotate

IsUpper:
    mov cl, 'A'                ; uppercase letter, base = 'A'

Rotate:
    sub al, cl                 ; AL = position in the alphabet (0-25)
    movzx eax, al              ; extend to 32 bits for DIV
    add eax, ebx               ; add the shift
    mov edx, 0                 ; clear EDX before DIV
    mov edi, 26
    div edi                    ; EDX = remainder = (position + shift) mod 26
    add dl, cl                 ; convert back to a letter
    mov [esi], dl              ; store it in the buffer

SkipChar:
    inc esi                    ; next character
    jmp NextChar

ShiftDone:
    pop edi                    ; restore in reverse order of the pushes
    pop esi                    ; <-- this line was missing
    pop edx
    pop ecx
    pop eax
    ret
ShiftText ENDP
;------------------------------------------------------------
; XorText: XORs every byte of the text with xorKey
; Receives: ESI = offset of text, ECX = number of bytes
;------------------------------------------------------------
XorText PROC
    push eax                   ; save registers
    push ecx
    push esi
    jecxz XDone                ; length 0 -> nothing to do
    mov al, xorKey             ; AL = the key
XLoop:
    xor BYTE PTR [esi], al     ; byte = byte XOR key
    inc esi
    loop XLoop
XDone:
    pop esi                    ; restore in reverse order
    pop ecx
    pop eax
    ret
XorText ENDP

;------------------------------------------------------------
; ShowHex: prints every byte as 2 hex digits
; Receives: ESI = offset of text, ECX = number of bytes
;------------------------------------------------------------
ShowHex PROC
    push eax
    push ebx
    push ecx
    push esi
    jecxz HDone
    mov ebx, 1                 ; WriteHexB: EBX = size in bytes
HLoop:
    movzx eax, BYTE PTR [esi]  ; get one byte
    call WriteHexB             ; prints it as 2 hex digits
    mov al, ' '
    call WriteChar             ; space between bytes
    inc esi
    loop HLoop
HDone:
    call Crlf
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
ShowHex ENDP
END main
