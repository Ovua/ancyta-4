bits 16
cpu 386
org 0x9D4C
        db 'SAMPLE RAM - DEEP MEMORY TEST',0
        db 'CLEARS ALL SAMPLE RAM. RESTART NEEDED.',0
        db 'Remove loaded sounds before this test.',0
        db '<Once>    <Loop>               <Cancel>',0
        db 'TEST ENDED. POWER OFF / ON TO RESTART.',0
        db 'PATTERN: ',0
        db 'PHASE (0-3): ',0
        db 'MiB COMPLETED THIS PHASE: ',0
        db 'FAIL WORD ADDRESS: ',0
        db 'EXPECTED / READ: ',0
        db 'FAIL: SAMPLE DMA TIMEOUT',0
        db 'ABORTED - TEST INCOMPLETE',0
        db 'PASS - ALL DETECTED SAMPLE RAM',0
        db '                              <Abort>',0
        db 'CYCLE / ERRORS: ',0
        db 'RETENTION: 600 OS TICKS; F4 ABORT        ',0
        db '41 PATTERNS / INVERT / REVERSE / MOVE'
