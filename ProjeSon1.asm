.MODEL SMALL
.STACK 100h

.DATA
    ; --- Sepet ---
    SepetX      DB 38
    SepetY      DB 24

    ; --- Hedef Harf ---
    HedefX      DB 10
    HedefY      DB 0

    ; --- Yanlis Harf ---
    YanlisX     DB 50
    YanlisY     DB 0

    ; --- Zamanlama ---
    son_zaman   DW 0
    esik        DW 3

    ; --- Oyun Durumu ---
    Skor        DB 0
    Can         DB 3        ; 3 haktan basla

    ; --- Opening Metinleri ---
    ; Her satir 40 karakter, ekran ortasina yazilacak (sutun 20'den)
    Msg1        DB '  == DUSEN HARF YAKALAMA OYUNU ==  '
    Msg2        DB ' A harfini sepete dusur: +10 puan '
    Msg3        DB ' X yakalarsan: -2 can, -5 puan    '
    Msg4        DB ' A harfini kacirirsan: -1 can     '
    Msg5        DB ' 3 cani bitince oyun sona erer    '
    Msg6        DB ' Sepet: A/D veya Sol/Sag ok tusu  '
    Msg7        DB '   ENTER: Baslat    ESC: Cik       '

    ; --- Game Over Metinleri ---
    MsgOver1    DB '         === OYUN BITTI ===        '
    MsgOver2    DB '           SKORUNUZ:               '
    MsgOver3    DB '      ENTER: Tekrar   ESC: Cik     '

.CODE

; ============================================================
; YARDIMCI: Belirli satir/sutuna 32 karakter yaz
; SI = metin adresi, DH = satir, DL = baslangic sutun
; ============================================================
MetinYaz PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DI
    PUSH ES
    PUSH SI

    MOV AX, 0B800h
    MOV ES, AX

    ; Video adresi hesapla
    MOV AL, DH
    MOV AH, 0
    MOV BL, 160
    MUL BL
    MOV DI, AX
    MOV AL, DL
    MOV AH, 0
    SHL AX, 1
    ADD DI, AX

    MOV CX, 34              ; Her mesaj 34 karakter
METIN_DONGU:
    MOV AL, [SI]
    MOV ES:[DI], AL
    MOV BYTE PTR ES:[DI+1], 0Fh
    INC SI
    ADD DI, 2
    LOOP METIN_DONGU

    POP SI
    POP ES
    POP DI
    POP CX
    POP BX
    POP AX
    RET
MetinYaz ENDP

; ============================================================
; OPENING EKRANI
; ============================================================
OpeningEkrani PROC
    ; Ekrani temizle
    MOV AH, 00h
    MOV AL, 03h
    INT 10h

    MOV DH, 7
    MOV DL, 23
    LEA SI, Msg1
    CALL MetinYaz

    MOV DH, 9
    MOV DL, 23
    LEA SI, Msg2
    CALL MetinYaz

    MOV DH, 10
    MOV DL, 23
    LEA SI, Msg3
    CALL MetinYaz

    MOV DH, 11
    MOV DL, 23
    LEA SI, Msg4
    CALL MetinYaz

    MOV DH, 12
    MOV DL, 23
    LEA SI, Msg5
    CALL MetinYaz

    MOV DH, 14
    MOV DL, 23
    LEA SI, Msg6
    CALL MetinYaz

    MOV DH, 16
    MOV DL, 23
    LEA SI, Msg7
    CALL MetinYaz

OPENING_BEKLE:
    MOV AH, 00h
    INT 16h
    CMP AL, 13          ; ENTER
    JE OPENING_BITTI
    CMP AL, 27          ; ESC
    JE OPENING_CIKIS
    JMP OPENING_BEKLE

OPENING_CIKIS:
    MOV AH, 4CH
    INT 21H

OPENING_BITTI:
    RET
OpeningEkrani ENDP

; ============================================================
; GAME OVER EKRANI
; Dondu mu? AX=1 -> tekrar oyna, AX=0 -> cik
; ============================================================
GameOverEkrani PROC
    MOV AH, 00h
    MOV AL, 03h
    INT 10h

    MOV DH, 9
    MOV DL, 23
    LEA SI, MsgOver1
    CALL MetinYaz

    MOV DH, 11
    MOV DL, 23
    LEA SI, MsgOver2
    CALL MetinYaz

    ; Skoru ekrana yaz (satir 11, ortada)
    MOV AL, Skor
    MOV AH, 0
    MOV BL, 10
    DIV BL
    MOV BH, AH

    ADD AL, 30h
    ADD BH, 30h

    ; Onlar basamagi
    MOV DL, 45        ; 39 yerine 45 yaptik
    MOV DH, 11
    MOV CL, AL
    CALL KarakterYaz

    ; Birler basamagi
    MOV DL, 46        ; 40 yerine 46 yaptik
    MOV DH, 11
    MOV CL, BH
    CALL KarakterYaz

    MOV DH, 13
    MOV DL, 23
    LEA SI, MsgOver3
    CALL MetinYaz

GAMEOVER_BEKLE:
    MOV AH, 00h
    INT 16h
    CMP AL, 13
    JE GAMEOVER_TEKRAR
    CMP AL, 27
    JE GAMEOVER_CIK
    JMP GAMEOVER_BEKLE

GAMEOVER_TEKRAR:
    MOV AX, 1
    RET

GAMEOVER_CIK:
    MOV AX, 0
    RET
GameOverEkrani ENDP

; ============================================================
; OYUNU SIFIRLA
; ============================================================
OyunuSifirla PROC
    MOV Skor, 0
    MOV Can, 3
    MOV esik, 3
    MOV HedefY, 2
    MOV HedefX, 10
    MOV YanlisY, 2
    MOV YanlisX, 50
    MOV SepetX, 38

    MOV AH, 00h
    INT 1Ah
    MOV son_zaman, DX
    RET
OyunuSifirla ENDP

; ============================================================
; CAN YAZICI (satir 0, sutun 74-76)
; ============================================================
CanYaz PROC
    PUSH AX
    PUSH CX
    PUSH DX

    MOV AL, Can
    ADD AL, 30h
    MOV DH, 0
    
    ; "Can : " metni
    MOV DL, 68
    MOV CL, 'C'
    CALL KarakterYaz
    INC DL
    MOV CL, 'a'
    CALL KarakterYaz
    INC DL
    MOV CL, 'n'
    CALL KarakterYaz
    INC DL
    MOV CL, ' '
    CALL KarakterYaz
    INC DL
    MOV CL, ':'
    CALL KarakterYaz
    INC DL
    MOV CL, ' '
    CALL KarakterYaz
    
    ; Sayiyi bas
    INC DL 
    MOV CL, AL
    CALL KarakterYaz

    POP DX
    POP CX
    POP AX
    RET
CanYaz ENDP

; ============================================================
; MAIN
; ============================================================
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

YENIDEN_BASLAT:
    CALL OpeningEkrani

    ; Oyunu hazirla
    CALL OyunuSifirla

    ; Ekrani temizle ve baslangic cizimi
    MOV AH, 00h
    MOV AL, 03h
    INT 10h

    CALL RastgeleX
    CALL RastgeleYanlisX
    CALL EkranSusle
    CALL SepetCiz
    CALL SkorYaz
    CALL CanYaz

    MOV DL, HedefX
    MOV DH, HedefY
    MOV CL, 'A'
    CALL KarakterYaz

    MOV DL, YanlisX
    MOV DH, YanlisY
    MOV CL, 'X'
    CALL KarakterYazKirmizi

; ============================================================
; ANA OYUN DONGUSU
; ============================================================
GAME_LOOP:

    MOV AH, 01h
    INT 16h
    JZ ZAMAN_KONTROL

    MOV AH, 00h
    INT 16h

    CMP AL, 27
    JE EXIT_PROG

    CMP AH, 4Bh
    JE SOLA
    CMP AL, 'a'
    JE SOLA
    CMP AL, 'A'
    JE SOLA

    CMP AH, 4Dh
    JE SAGA
    CMP AL, 'd'
    JE SAGA
    CMP AL, 'D'
    JE SAGA
    JMP ZAMAN_KONTROL

SOLA:
    CMP SepetX, 0
    JE ESIK_KONTROL
    CALL SepetSil
    DEC SepetX
    CALL SepetCiz
    JMP ESIK_KONTROL

SAGA:
    CMP SepetX, 77
    JE ESIK_KONTROL
    CALL SepetSil
    INC SepetX
    CALL SepetCiz
    JMP ESIK_KONTROL

ZAMAN_KONTROL:
    MOV AH, 00h
    INT 1Ah
    ; DX = guncel tick

ESIK_KONTROL:
    MOV BX, DX
    SUB BX, son_zaman
    CMP BX, esik
    JB GAME_LOOP

    MOV son_zaman, DX

    ; --- Hedef 'A' ---
    MOV DL, HedefX
    MOV DH, HedefY
    CALL KarakterSil

    INC HedefY
    CMP HedefY, 24
    JB HEDEF_CIZ

    ; Yere ulasti: carpisme yok = can kaybi
    CALL CarpismaKontrolHedef
    MOV HedefY, 2
    CALL RastgeleX

    ; Can bitti mi?
    CMP Can, 0
    JE OYUN_BITTI

HEDEF_CIZ:
    MOV DL, HedefX
    MOV DH, HedefY
    MOV CL, 'A'
    CALL KarakterYaz

    ; --- Yanlis 'X' ---
    MOV DL, YanlisX
    MOV DH, YanlisY
    CALL KarakterSil

    INC YanlisY
    CMP YanlisY, 24
    JB YANLIS_CIZ

    CALL CarpismaKontrolYanlis
    MOV YanlisY, 2
    CALL RastgeleYanlisX

    CMP Can, 0
    JE OYUN_BITTI

YANLIS_CIZ:
    MOV DL, YanlisX
    MOV DH, YanlisY
    MOV CL, 'X'
    CALL KarakterYazKirmizi

    JMP GAME_LOOP

OYUN_BITTI:
    CALL GameOverEkrani
    CMP AX, 1
    JE YENIDEN_BASLAT   ; ENTER'a basildiysa basa don

EXIT_PROG:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; ============================================================
; CARPISME KONTROL
; ============================================================

; Hedef 'A' yere ulasti
CarpismaKontrolHedef PROC
    PUSH AX
    PUSH BX

    MOV AL, HedefX
    CMP AL, SepetX
    JB KACTI            ; Sepete girmediyse can kaybi
    MOV BL, SepetX
    ADD BL, 2
    CMP AL, BL
    JA KACTI

    ; Yakalandi: +10 puan
    MOV AL, Skor
    ADD AL, 10
    CMP AL, 99
    JBE SKH
    MOV AL, 99
SKH:
    MOV Skor, AL

    ; Hizlan
    CMP esik, 1
    JBE GOSTER_H
    DEC esik
GOSTER_H:
    CALL SkorYaz
    JMP HEDEF_BITTI

KACTI:
    ; Can kaybi
    CMP Can, 0
    JE HEDEF_BITTI
    DEC Can
    CALL CanYaz

HEDEF_BITTI:
    POP BX
    POP AX
    RET
CarpismaKontrolHedef ENDP

; Yanlis 'X' yere ulasti
CarpismaKontrolYanlis PROC
    PUSH AX
    PUSH BX

    MOV AL, YanlisX
    CMP AL, SepetX
    JB YANLIS_MISS
    MOV BL, SepetX
    ADD BL, 2
    CMP AL, BL
    JA YANLIS_MISS

    ; Yakalandi: can kaybi
    CMP Can, 0
    JE YANLIS_MISS
    DEC Can
    CALL CanYaz

    ; Skordan 5 Puan Dusur (Eksiye dusmeyi engelle)
    MOV AL, Skor
    CMP AL, 5
    JAE SKOR_DUSUR    ; Skor 5 veya daha fazlaysa 5 cikar
    MOV AL, 0         ; Skor 5'ten kucukse direkt 0 yap
    JMP SKOR_KAYDET

SKOR_DUSUR:
    SUB AL, 5

SKOR_KAYDET:
    MOV Skor, AL
    CALL SkorYaz      ; Guncel skor

YANLIS_MISS:
    POP BX
    POP AX
    RET
CarpismaKontrolYanlis ENDP

; ============================================================
; SKOR YAZICI
; ============================================================
SkorYaz PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    ; "Skor : " metni
    MOV DH, 0
    MOV DL, 52
    MOV CL, 'S'
    CALL KarakterYaz
    INC DL
    MOV CL, 'k'
    CALL KarakterYaz
    INC DL
    MOV CL, 'o'
    CALL KarakterYaz
    INC DL
    MOV CL, 'r'
    CALL KarakterYaz
    INC DL
    MOV CL, ' '
    CALL KarakterYaz
    INC DL
    MOV CL, ':'
    CALL KarakterYaz
    INC DL
    MOV CL, ' '
    CALL KarakterYaz
    
    ; Sayilari Hesapla
    MOV AL, Skor
    MOV AH, 0
    MOV BL, 10
    DIV BL
    MOV BH, AH

    ADD AL, 30h
    ADD BH, 30h

    ; Onlar basamagi
    INC DL
    MOV CL, AL
    CALL KarakterYaz

    ; Birler basamagi
    INC DL
    MOV CL, BH
    CALL KarakterYaz

    POP DX
    POP CX
    POP BX
    POP AX
    RET
SkorYaz ENDP

; ============================================================
; RASTGELE X
; ============================================================
RastgeleX PROC
    PUSH AX
    PUSH BX
    PUSH DX

    MOV AH, 00h
    INT 1Ah
    MOV AL, DL
    ADD AL, SepetX
    MOV AH, 0
    MOV BX, 75
    MOV DX, 0
    DIV BX
    MOV HedefX, DL

    POP DX
    POP BX
    POP AX
    RET
RastgeleX ENDP

RastgeleYanlisX PROC
    PUSH AX
    PUSH BX
    PUSH DX

    MOV AH, 00h
    INT 1Ah
    MOV AL, DL
    ADD AL, SepetX
    ADD AL, 41
    MOV AH, 0
    MOV BX, 75
    MOV DX, 0
    DIV BX
    MOV YanlisX, DL

    POP DX
    POP BX
    POP AX
    RET
RastgeleYanlisX ENDP

; ============================================================
; SEPET
; ============================================================
SepetCiz PROC
    PUSH CX
    PUSH DX
    MOV DH, SepetY
    MOV DL, SepetX
    MOV CL, '['
    CALL KarakterYaz
    INC DL
    MOV CL, '='
    CALL KarakterYaz
    INC DL
    MOV CL, ']'
    CALL KarakterYaz
    POP DX
    POP CX
    RET
SepetCiz ENDP

SepetSil PROC
    PUSH CX
    PUSH DX
    MOV DH, SepetY
    MOV CL, ' '
    MOV DL, SepetX
    CALL KarakterYaz
    INC DL
    CALL KarakterYaz
    INC DL
    CALL KarakterYaz
    POP DX
    POP CX
    RET
SepetSil ENDP

; ============================================================
; KARAKTER YAZICI
; ============================================================
KarakterSil PROC
    PUSH CX
    MOV CL, ' '
    CALL KarakterYaz
    POP CX
    RET
KarakterSil ENDP

KarakterYaz PROC
    PUSH AX
    PUSH BX
    PUSH DI
    PUSH ES

    MOV AX, 0B800h
    MOV ES, AX

    MOV AL, DH
    MOV AH, 0
    MOV BL, 160
    MUL BL
    MOV DI, AX

    MOV AL, DL
    MOV AH, 0
    SHL AX, 1
    ADD DI, AX

    MOV ES:[DI],   CL
    MOV BYTE PTR ES:[DI+1], 0Fh

    POP ES
    POP DI
    POP BX
    POP AX
    RET
KarakterYaz ENDP

KarakterYazKirmizi PROC
    PUSH AX
    PUSH BX
    PUSH DI
    PUSH ES

    MOV AX, 0B800h
    MOV ES, AX

    MOV AL, DH
    MOV AH, 0
    MOV BL, 160
    MUL BL
    MOV DI, AX

    MOV AL, DL
    MOV AH, 0
    SHL AX, 1
    ADD DI, AX

    MOV ES:[DI],   CL
    MOV BYTE PTR ES:[DI+1], 0Ch

    POP ES
    POP DI
    POP BX
    POP AX
    RET
KarakterYazKirmizi ENDP

; ============================================================
; EKRAN SUSLEME (Cizgi ve Baslik)
; ============================================================
EkranSusle PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH ES

    ; 1. Satira yatay cift cizgi (=) cekelim
    MOV AX, 0B800h
    MOV ES, AX
    MOV CX, 80
    MOV DI, 160          ; 1. satirin baslangici
CIZGI_DONGU:
    MOV BYTE PTR ES:[DI], 0CDh   
    MOV BYTE PTR ES:[DI+1], 0Bh  
    ADD DI, 2
    LOOP CIZGI_DONGU

    ; Sol uste oyunun ismi
    MOV DH, 0
    MOV DL, 2
    
    MOV CL, 'D'
    CALL KarakterYaz
    INC DL
    MOV CL, 'U'
    CALL KarakterYaz
    INC DL
    MOV CL, 'S'
    CALL KarakterYaz
    INC DL
    MOV CL, 'E'
    CALL KarakterYaz
    INC DL
    MOV CL, 'N'
    CALL KarakterYaz
    INC DL
    MOV CL, ' '
    CALL KarakterYaz
    INC DL
    MOV CL, 'H'
    CALL KarakterYaz
    INC DL
    MOV CL, 'A'
    CALL KarakterYaz
    INC DL
    MOV CL, 'R'
    CALL KarakterYaz
    INC DL
    MOV CL, 'F'
    CALL KarakterYaz
    INC DL
    MOV CL, ' '
    CALL KarakterYaz
    INC DL
    MOV CL, 'Y'
    CALL KarakterYaz
    INC DL
    MOV CL, 'A'
    CALL KarakterYaz
    INC DL
    MOV CL, 'K'
    CALL KarakterYaz
    INC DL
    MOV CL, 'A'
    CALL KarakterYaz
    INC DL
    MOV CL, 'L'
    CALL KarakterYaz
    INC DL
    MOV CL, 'A'
    CALL KarakterYaz
    INC DL
    MOV CL, 'M'
    CALL KarakterYaz
    INC DL
    MOV CL, 'A'
    CALL KarakterYaz
    POP ES
    POP DI
    POP DX
    POP CX
    POP AX
    RET
EkranSusle ENDP

END MAIN