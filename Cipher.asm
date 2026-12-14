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
msgGot    BYTE "Text received: ",0
buffer    BYTE 101 DUP(0)            ; stores the user's text
key       DWORD ?                    ; stores the user's key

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
    je GetData                 ; Caesar Encrypt
    cmp al, '2'
    je GetData                 ; Caesar Decrypt
    cmp al, '3'
    je NotReady                ; XOR Cipher (later part)
    cmp al, '4'
    je ExitProgram

    mov eax, lightRed          ; errors are shown in red
    call SetTextColor
    mov edx, OFFSET errMenu
    call WriteString
    jmp MainMenu
GetData:
    call GetInput              ; CF = 1 if the key was invalid
    jc MainMenu                ; invalid key -> back to the menu
    mov edx, OFFSET msgGot     ; temporary check, replaced in Part 3
    call WriteString
    mov edx, OFFSET buffer
    call WriteString
    call Crlf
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
END main
