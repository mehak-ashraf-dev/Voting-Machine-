; Voting Machine - EMU8086
.MODEL SMALL
.STACK 100H

.DATA
MENU    DB 13,10,13,10,'===== VOTING MACHINE =====',13,10
        DB '1. Vote for Mehak Ashraf',13,10
        DB '2. Vote for Amna Farooq',13,10
        DB '3. Vote for Laveeza Munir',13,10
        DB '4. Show Result and Exit',13,10
        DB 'Enter choice: $'
DONEM   DB 13,10,'Vote recorded!$'
BADCH   DB 13,10,'Invalid choice!$'
FULLM   DB 13,10,'Voting closed (limit reached)!$'
M1      DB 13,10,13,10,'Mehak Ashraf  : $'
M2      DB 13,10,'Amna Farooq   : $'
M3      DB 13,10,'Laveeza Munir : $'
MT      DB 13,10,'Total Votes   : $'
W1      DB 13,10,'Winner: Mehak Ashraf$'
W2      DB 13,10,'Winner: Amna Farooq$'
W3      DB 13,10,'Winner: Laveeza Munir$'
TIEM    DB 13,10,'Result: Tie$'
NOVOTE  DB 13,10,'No votes were cast$'

V1      DB 0
V2      DB 0
V3      DB 0
TOTAL   DB 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

SHOW_MENU:
    LEA DX, MENU
    CALL PRINT
    MOV AH, 01H          ; read choice
    INT 21H

    CMP AL, '4'
    JE  RESULT
    CMP AL, '1'
    JB  WRONG
    CMP AL, '3'
    JA  WRONG

    CMP TOTAL, 99        ; keep counts to 2 digits
    JE  FULL

    CMP AL, '1'
    JNE NOT_ONE
    INC V1
    JMP COUNTED
NOT_ONE:
    CMP AL, '2'
    JNE NOT_TWO
    INC V2
    JMP COUNTED
NOT_TWO:
    INC V3
COUNTED:
    INC TOTAL
    LEA DX, DONEM
    CALL PRINT
    JMP SHOW_MENU

WRONG:
    LEA DX, BADCH
    CALL PRINT
    JMP SHOW_MENU
FULL:
    LEA DX, FULLM
    CALL PRINT
    JMP SHOW_MENU

RESULT:
    LEA DX, M1
    CALL PRINT
    MOV AL, V1
    CALL PRINT_NUM
    LEA DX, M2
    CALL PRINT
    MOV AL, V2
    CALL PRINT_NUM
    LEA DX, M3
    CALL PRINT
    MOV AL, V3
    CALL PRINT_NUM
    LEA DX, MT
    CALL PRINT
    MOV AL, TOTAL
    CALL PRINT_NUM

    CMP TOTAL, 0
    JNE FIND
    LEA DX, NOVOTE
    JMP SHOW_WIN

FIND:
    MOV AL, V1           ; Mehak highest?
    CMP AL, V2
    JBE CHECK_2
    CMP AL, V3
    JBE CHECK_2
    LEA DX, W1
    JMP SHOW_WIN
CHECK_2:
    MOV AL, V2           ; Amna highest?
    CMP AL, V1
    JBE CHECK_3
    CMP AL, V3
    JBE CHECK_3
    LEA DX, W2
    JMP SHOW_WIN
CHECK_3:
    MOV AL, V3           ; Laveeza highest?
    CMP AL, V1
    JBE IS_TIE
    CMP AL, V2
    JBE IS_TIE
    LEA DX, W3
    JMP SHOW_WIN
IS_TIE:
    LEA DX, TIEM
SHOW_WIN:
    CALL PRINT

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; print string whose address is in DX
PRINT PROC
    MOV AH, 09H
    INT 21H
    RET
PRINT ENDP

; print number 0-99 given in AL
PRINT_NUM PROC
    MOV AH, 0
    MOV BL, 10
    DIV BL               ; AL = tens, AH = ones
    MOV BH, AH
    CMP AL, 0
    JE  ONES
    MOV DL, AL
    ADD DL, 30H
    MOV AH, 02H
    INT 21H
ONES:
    MOV DL, BH
    ADD DL, 30H
    MOV AH, 02H
    INT 21H
    RET
PRINT_NUM ENDP

END MAIN
