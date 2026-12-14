# Caesar and XOR Cipher in Assembly (x86, MASM)

A menu driven encryption and decryption program written in 32-bit x86 assembly using MASM and the Irvine32 library.

**Course:** CEL-324 Computer Organization and Assembly Language Lab
**Author:** Ahmad Aleem (01-134242-146)
**University:** Bahria University, Islamabad

## Features

- **Caesar cipher** encryption and decryption with a key from 1 to 25
- **XOR cipher** with a key from 1 to 255, shown in hex, then decrypted back with the same operation
- Menu driven interface that returns to the menu after every operation
- Colored output: yellow title, green results, cyan hex output, red errors
- Input validation with error messages

## Menu

```
===== CIPHER MENU =====
1. Caesar Encrypt
2. Caesar Decrypt
3. XOR Cipher
4. Exit
Enter your choice:
```

## How it works

**Caesar cipher**
- Only letters are shifted. Uppercase stays uppercase and lowercase stays lowercase. Spaces, digits and symbols are unchanged.
- Encryption uses shift = key. Decryption uses shift = 26 - key, so the two shifts add up to a full circle of the alphabet.
- For each letter: `new position = (position + shift) mod 26`, calculated with the `DIV` instruction (the remainder is in EDX), so Z + 1 wraps around to A.

**XOR cipher**
- Every byte of the text is XORed with the key. XORing a second time with the same key restores the original text, so encryption and decryption are the same operation.
- The encrypted bytes can be unreadable, so they are shown in hex. The program uses the text length instead of the 0 terminator, because an XOR result can be 0.

## Procedures

| Procedure | Purpose |
|---|---|
| `main` | Shows the menu, reads the choice and calls the other procedures |
| `GetInput` | Reads the text and the key, validates the key (1-25) and reports errors with the Carry Flag |
| `ShiftText` | Applies the Caesar shift to every letter (ESI = text, EBX = shift) |
| `XorText` | XORs every byte with the key (ESI = text, ECX = length) |
| `ShowHex` | Prints bytes as 2-digit hex values |

## Examples

| Option | Input | Output |
|---|---|---|
| 1 | `Hello, World 123!`, key 5 | `Mjqqt, Btwqi 123!` |
| 2 | `Mjqqt, Btwqi 123!`, key 5 | `Hello, World 123!` |
| 1 | `XYZ`, key 3 | `ABC` |
| 3 | `Hi`, key 5 | `4D 6C`, then `Hi` |

## Assembly concepts used

- Procedures with `CALL` / `RET` and register parameters
- Stack: `PUSH` / `POP` to save and restore registers
- Conditional jumps: `JE`, `JB`, `JBE`, `JA`, `JL`, `JG`, `JC`
- Flags: Carry Flag set and cleared with `STC` / `CLC` to report errors
- Arithmetic and logic: `ADD`, `SUB`, `DIV`, `MOVZX`, `XOR`
- Loops: `LOOP`, `JECXZ`
- Strings and pointers: walking a buffer with `[esi]`
- Irvine32: `ReadChar`, `ReadString`, `ReadInt`, `WriteString`, `WriteChar`, `WriteHexB`, `SetTextColor`, `Crlf`

## How to run

1. Install Visual Studio with the C++ desktop development tools.
2. Set up the Irvine32 library for MASM (32-bit, x86).
3. Create an empty project, add `Cipher.asm`, and set the platform to **x86**.
4. Build and run with `Ctrl + F5`.

## Development history

The project was built step by step, one commit for each part:

1. Project skeleton, colored menu and choice handling
2. `GetInput` procedure with key validation using the Carry Flag
3. `ShiftText` procedure for Caesar encrypt and decrypt
4. XOR cipher with hex output and colored results
5. README
