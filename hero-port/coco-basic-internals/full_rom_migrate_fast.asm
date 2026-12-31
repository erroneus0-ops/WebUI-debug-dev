* full_rom_migrate_fast.asm -- the same ROM-to-RAM sweep, S as its own tracker
*
* 64K MACHINES ONLY, like full_rom_migrate.asm. See romcopy_proof.asm for a
* way to detect a 32K machine first.
*
* STATUS: checked in a generic 6809 emulator only. NOT yet assembled with
* lwasm or run in XRoar or on a real CoCo.
*
* Register lists are written in the order the CPU handles them, so the code
* shows which way S is moving:
*   PULS D,X,Y,U   S climbs:  $8000 -> $8008   D first (lowest), U last
*   PSHS U,Y,X,D   S falls:   $8008 -> $8000   U first (highest), D last
* The assembler ignores the written order; both postbytes are $76.
        ORG $7000
START   ORCC  #$50        ; IRQ+FIRQ off
        STS   REALS       ; save BASIC's real stack pointer
        LDS   #$8000      ; start of ROM, set fresh on every run
LOOP1   STA   $FFDE       ; ROM in
        PULS  D,X,Y,U     ; read 8 bytes going up,    S = chunk + 8
        STA   $FFDF       ; RAM in
        PSHS  U,Y,X,D     ; write them going down,    S = chunk
        LEAS  8,S         ; step to the next chunk
        CMPS  #ENDPOS
        BNE   LOOP1
        LDS   REALS       ; restore BASIC's real stack pointer
        ANDCC #$AF        ; IRQ+FIRQ on
        RTS

REALS   FDB   0
ENDPOS  EQU   $FF00       ; hardware I/O starts here -- must NOT go past this
