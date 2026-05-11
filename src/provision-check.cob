       *> DevSecAI COBOL test app — mirrors Delphi sister project logic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROVISION-CHECK.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMMAND-LINE       PIC X(512).
       01  WS-ARG-VALUE          PIC X(256).
       01  WS-ENV-VAL            PIC X(256).
       01  WS-OK                 PIC X VALUE "N".
       01  WS-IDX                PIC 9(4) COMP.
       01  WS-ARG-LEN            PIC 9(4) COMP.

       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
           ACCEPT WS-COMMAND-LINE FROM COMMAND-LINE
           UNSTRING WS-COMMAND-LINE DELIMITED BY SPACE
               INTO WS-ARG-VALUE
           END-UNSTRING

           IF WS-ARG-VALUE = SPACES OR WS-ARG-VALUE = LOW-VALUE
               DISPLAY "devsecai-provision-check: missing device/tenant id"
               MOVE 2 TO RETURN-CODE
               STOP RUN
           END-IF

           MOVE 0 TO WS-ARG-LEN
           PERFORM VARYING WS-IDX FROM LENGTH OF WS-ARG-VALUE BY -1
               UNTIL WS-IDX < 1
               IF WS-ARG-VALUE(WS-IDX:1) NOT = SPACE
                   MOVE WS-IDX TO WS-ARG-LEN
                   EXIT PERFORM
               END-IF
           END-PERFORM

           IF WS-ARG-LEN < 4
               DISPLAY "devsecai-provision-check: id too short"
               MOVE 3 TO RETURN-CODE
               STOP RUN
           END-IF

           ACCEPT WS-ENV-VAL FROM ENVIRONMENT "DEVSECAI_API_KEY"

           IF WS-ENV-VAL = SPACES
               DISPLAY "devsecai-provision-check: DEVSECAI_API_KEY not set"
               MOVE 4 TO RETURN-CODE
               STOP RUN
           END-IF

           IF WS-ARG-VALUE(1:5) = "RING-"
               MOVE "Y" TO WS-OK
           END-IF
           IF WS-ENV-VAL(1:4) = "demo"
               MOVE "Y" TO WS-OK
           END-IF

           IF WS-OK = "Y"
               DISPLAY "PROVISION_OK id=" FUNCTION TRIM (WS-ARG-VALUE)
               MOVE 0 TO RETURN-CODE
           ELSE
               DISPLAY "PROVISION_DENIED id=" FUNCTION TRIM (WS-ARG-VALUE)
               MOVE 1 TO RETURN-CODE
           END-IF
           STOP RUN.

       END PROGRAM PROVISION-CHECK.
