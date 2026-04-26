# 🎮 Dusen Harf Yakalama Oyunu

> **x86 Real-Mode Assembly ile yazilmis, DOS tabanli konsol oyunu.**  
> Dusen `A` harflerini sepete yakala, kirmizi `X` harflerinden kac!

---

## 📺 Oyun Gorunusu

```
DUSEN HARF YAKALAMA           Skor : 30        Can : 2
════════════════════════════════════════════════════════════════════════════════
          A                                   X




                        A




                                                    X


                                    [=]
```

---

## 🕹️ Oynanış

| Olay | Sonuc |
|------|-------|
| `A` harfini sepete yakalarsan | **+10 puan** ve oyun hizlanir |
| `X` harfini sepete alirsaniz | **-1 can** ve **-5 puan** |
| `A` harfini kacirirsan | **-1 can** |
| 3 can biter | **Oyun Sona Erer** |

### Kontroller

| Tus | Eylem |
|-----|-------|
| `A` veya `←` Sol Ok | Sepeti sola tasi |
| `D` veya `→` Sag Ok | Sepeti saga tasi |
| `ESC` | Oyundan cik |
| `ENTER` (Game Over) | Tekrar oyna |

---

## ⚙️ Teknik Detaylar

Bu proje, hic bir yuksek seviyeli kutuphane veya C runtime kullanmadan tamamen **x86 16-bit Real-Mode Assembly** ile yazilmistir.

### Kullanilan Teknolojiler

| Katman | Yontem |
|--------|--------|
| Ekran cizimi | Dogrudan VRAM (`0B800h`) erisimi |
| Klavye girisi | `INT 16h` BIOS kesmesi |
| Zamanlama | `INT 1Ah` sistem saat sayaci (tick) |
| Program cikisi | `INT 21h / AH=4Ch` DOS kesmesi |
| Bellek modeli | `.MODEL SMALL` (tek segment) |

### Video Bellek Adresleme

Metin modunda her ekran hucresi **2 bayt**:
```
offset = (satir × 160) + (sutun × 2)

[karakter_byte][renk_byte]
  0Fh → parlak beyaz
  0Ch → parlak kirmizi (X harfi icin)
  0Bh → turkuaz (ayrac cizgisi icin)
```

### Zamanlama Mekanizmasi

```asm
; Her frame: sistem saatini oku
MOV AH, 00h
INT 1Ah           ; DX = guncel tick

; Yeterli sure gecti mi?
SUB BX, son_zaman
CMP BX, esik      ; esik: 3 → 2 → 1 (hizlaniyor)
JB  GAME_LOOP
```

### Carpisme Algilama

Sepet 3 karakter genisliginde (`[=]`), `HedefX` hem `SepetX` hem de `SepetX+2` araliginda olmalidir:

```asm
CMP AL, SepetX    ; Sol sinir
JB  KACTI
MOV BL, SepetX
ADD BL, 2
CMP AL, BL        ; Sag sinir
JA  KACTI
; Yakalandi!
```

---

## 📁 Proje Yapisi

```
📦 proje/
 ┣ 📄 ProjeSon.asm      ← Tek dosya, tum kaynak kod (814 satir)
 ┗ 📄 README.md
```

### Prosedur Listesi

| Prosedur | Gorev |
|----------|-------|
| `MetinYaz` | VRAM'e 34 karakterlik metin satirı yazar |
| `KarakterYaz` | Tek karakter + renk yazar (beyaz) |
| `KarakterYazKirmizi` | Tek karakter + renk yazar (kirmizi) |
| `KarakterSil` | Koordinattaki karakteri boslukla siler |
| `SepetCiz` | `[=]` sepetini mevcut konuma cizer |
| `SepetSil` | Sepetin uzerindeki karakterleri temizler |
| `EkranSusle` | Baslik ve yatay ayrac cizgisini cizer |
| `SkorYaz` | Ust satirda skoru gunceller |
| `CanYaz` | Ust satirda can sayisini gunceller |
| `RastgeleX` | `INT 1Ah` tick'i ile sahte-rastgele X koordinati uretir |
| `RastgeleYanlisX` | X harfi icin farkli rastgele konum uretir |
| `OyunuSifirla` | Tum degiskenleri baslangic degerine sifirlar |
| `CarpismaKontrolHedef` | A harfinin sepete girip girmedigini kontrol eder |
| `CarpismaKontrolYanlis` | X harfinin sepete girip girmedigini kontrol eder |
| `OpeningEkrani` | Acilis ekranini gosterir, ENTER/ESC bekler |
| `GameOverEkrani` | Bitis ekranini ve skoru gosterir |

---

## 🚀 Calistirma

### Gereksinimler

- **MASM** veya **TASM** assembler
- **DOSBox** (modern sistemlerde calistirmak icin)

### Derleme ve Calistirma (MASM + DOSBox)

```bash
# 1. DOSBox icinde proje klasorunu mount edin
mount c /path/to/project
c:

# 2. MASM ile derleyin
masm ProjeSon.asm;

# 3. Link edin
link ProjeSon;

# 4. Calistirin
ProjeSon.exe
```

### TASM ile Derleme

```bash
tasm ProjeSon.asm
tlink ProjeSon
ProjeSon.exe
```

---

## 🏗️ Program Akisi

```
MAIN baslar
    │
    ▼
OpeningEkrani → ESC: Cikis
    │ ENTER
    ▼
OyunuSifirla (Skor=0, Can=3, esik=3)
    │
    ▼
Ekrani hazirla + A ve X ilk konuma yerlestir
    │
    ▼
┌─────────────────────────────────────────┐
│             GAME_LOOP                   │
│                                         │
│  INT 16h → Tus var mi?                  │
│    ├─ Sol/A → Sepeti sola tasi          │
│    ├─ Sag/D → Sepeti saga tasi          │
│    └─ ESC  → Cikis                      │
│                                         │
│  INT 1Ah → Yeterli tick gecti mi?       │
│    ├─ Hayir → Donguye don               │
│    └─ Evet → Harfleri bir adim asagi    │
│               kaydir                    │
│                                         │
│  Harf yere ulasti mi?                   │
│    ├─ A → CarpismaKontrolHedef          │
│    └─ X → CarpismaKontrolYanlis         │
│                                         │
│  Can == 0?                              │
│    └─ Evet → GameOverEkrani             │
└─────────────────────────────────────────┘
         │ Can > 0
         └─────────────────────┐
                               │ (dongu devam eder)

GameOverEkrani
    ├─ ENTER → OyunuSifirla → GAME_LOOP
    └─ ESC   → INT 21h/4Ch → Cikis
```

---

## 📝 Lisans

Bu proje egitim amacli hazirlanmistir. Serbestce kullanabilir ve gelistirebilirsiniz.
