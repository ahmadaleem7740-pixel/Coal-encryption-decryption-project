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
    je NotReady                ; Caesar Encrypt (next part)
    cmp al, '2'
    je NotReady                ; Caesar Decrypt (next part)
    cmp al, '3'
    je NotReady                ; XOR Cipher (later part)
    cmp al, '4'
    je ExitProgram

    mov eax, lightRed          ; errors are shown in red
    call SetTextColor
    mov edx, OFFSET errMenu
    call WriteString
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
END main
