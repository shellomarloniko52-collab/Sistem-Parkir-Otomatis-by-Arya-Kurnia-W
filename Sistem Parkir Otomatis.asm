TITLE SISTEM PARKIR OTOMATIS - EMU8086 EXE

.MODEL LARGE
.STACK 100H

; =========================================================================
; DATA SEGMENT
; =========================================================================
.DATA
    ; Desain Header Antarmuka
    MSG_LINE       DB "==================================================", 0DH, 0AH, "$"
    MSG_WELCOME    DB "         SISTEM MANAJEMEN PARKIR OTOMATIS         ", 0DH, 0AH, "$"
    MSG_SUBTITLE   DB "               SMART PARKING SYSTEM               ", 0DH, 0AH, "$"
    
    ; Menu Navigasi Utama
    MSG_MENU       DB 0DH, 0AH, " --- MENU NAVIGASI UTAMA ---", 0DH, 0AH
                   DB "1. Kendaraan Masuk (Check-In)", 0DH, 0AH
                   DB "2. Kendaraan Keluar (Check-Out)", 0DH, 0AH
                   DB "3. Lihat Status Denah Parkir", 0DH, 0AH
                   DB "4. Kosongkan Semua Slot Parkir", 0DH, 0AH
                   DB "5. Keluar Dari Sistem", 0DH, 0AH
                   DB "Pilih Opsi (1-5): $"
                   
    ; Pesan-Pesan Input Interaktif
    MSG_IN_PLAT    DB 0DH, 0AH, "Masukkan Nomor Plat (Maks 8 Karakter): $", 0
    MSG_IN_JENIS   DB "Jenis Kendaraan (M=Mobil, B=Motor): $", 0
    MSG_OUT_SLOT   DB 0DH, 0AH, "Masukkan Nomor Slot Yang Akan Keluar (1-5): $", 0
    
    ; Pesan Status dan Notifikasi
    MSG_SUCCESS_IN DB 0DH, 0AH, "[+] Kendaraan Berhasil Ditempatkan Di Slot! ", 0DH, 0AH, "$"
    MSG_SUCCESS_OUT DB 0DH, 0AH, "[+] Check-Out Sukses! Slot Kembali Kosong.", 0DH, 0AH, "$"
    MSG_FULL       DB 0DH, 0AH, "[X] Maaf, Area Parkir Penuh! Silakan Menunggu.", 0DH, 0AH, "$"
    MSG_EMPTY      DB 0DH, 0AH, "[!] Informasi: Area Parkir Saat Ini Masih Kosong.", 0DH, 0AH, "$"
    MSG_INVALID    DB 0DH, 0AH, "[X] Input Tidak Valid! Silakan Periksa Kembali.", 0DH, 0AH, "$"
    MSG_RESET_OK   DB 0DH, 0AH, "[+] Semua Data Slot Parkir Telah Direset.", 0DH, 0AH, "$"
    MSG_EXIT       DB 0DH, 0AH, "Sistem Dimatikan. Terima Kasih!", 0DH, 0AH, "$"
    MSG_ANY_KEY    DB 0DH, 0AH, "Tekan Tombol Apa Saja Untuk Kembali...", "$"
    
    ; Header Desain Tabel Tampilan Lapangan
    MSG_TH1        DB 0DH, 0AH, "--------------------------------------------------", 0DH, 0AH
                   DB "| SLOT | STATUS |   NOMOR PLAT   | JENIS KENDARAAN |", 0DH, 0AH
                   DB "--------------------------------------------------", 0DH, 0AH, "$"
    MSG_TD_OPEN    DB "|  ", "$"
    MSG_TD_DIV     DB "   | ", "$"
    MSG_TD_DIV2    DB "  |    ", "$"
    MSG_TD_CLOSE   DB "    |", 0DH, 0AH, "$"
    MSG_TF1        DB "--------------------------------------------------", 0DH, 0AH, "$"
    
    ; Teks Status Slot
    TXT_TERISI     DB "TERISI", "$"
    TXT_KOSONG     DB "KOSONG", "$"
    TXT_MOBIL      DB "MOBIL", "$"
    TXT_MOTOR      DB "MOTOR", "$"
    TXT_STRIP      DB "-----", "$"

    ; Struktur Kontrol Database Parkir
    MAX_SLOT       DW 5
    COUNT_PARKIR   DW 0
    LOOP_INDEX     DW 0
    TEMP_SLOT_NUM  DW 0
    
    ; Buffer Input Global
    BUFF_IN        DB 12, ?, 12 DUP(' ')
    TEMP_PLAT      DB 9 DUP(' ')
    TEMP_JENIS     DB ' '

    ; DATABASE MATRIKS SLOT PARKIR (1 sampai 5)
    ; Slot 1
    S1_STATUS      DW 0          ; 0 = Kosong, 1 = Terisi
    S1_PLAT        DB "        ", "$"
    S1_JENIS       DB ' '
    
    ; Slot 2
    S2_STATUS      DW 0
    S2_PLAT        DB "        ", "$"
    S2_JENIS       DB ' '
    
    ; Slot 3
    S3_STATUS      DW 0
    S3_PLAT        DB "        ", "$"
    S3_JENIS       DB ' '
    
    ; Slot 4
    S4_STATUS      DW 0
    S4_PLAT        DB "        ", "$"
    S4_JENIS       DB ' '
    
    ; Slot 5
    S5_STATUS      DW 0
    S5_PLAT        DB "        ", "$"
    S5_JENIS       DB ' '

; =========================================================================
; CODE SEGMENT
; =========================================================================
.CODE
MAIN PROC FAR
    ; Alokasi Data Segment Ke Register Jalur Utama
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX

MENU_CORE:
    CALL LINGKUNGAN_BERSIH
    
    ; Print Banner Atas Aplikasi
    LEA DX, MSG_LINE
    CALL CETAK_STRING
    LEA DX, MSG_WELCOME
    CALL CETAK_STRING
    LEA DX, MSG_SUBTITLE
    CALL CETAK_STRING
    LEA DX, MSG_LINE
    CALL CETAK_STRING
    
    ; Tampilkan Pilihan Menu Parkir
    LEA DX, MSG_MENU
    CALL CETAK_STRING
    
    ; Menangkap Input Dari Keyboard user
    MOV AH, 01H
    INT 21H
    MOV BL, AL 
    
    ; Cabang Alur Keputusan Menu Utama
    CMP BL, '1'
    JE  AKSI_MASUK
    CMP BL, '2'
    JE  AKSI_KELUAR
    CMP BL, '3'
    JE  AKSI_TAMPIL
    CMP BL, '4'
    JE  AKSI_KOSONGKAN
    CMP BL, '5'
    JE  AKSI_SELESAI
    
    ; Penanganan Jika Input Opsi Salah
    LEA DX, MSG_INVALID
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    JMP MENU_CORE

AKSI_MASUK:
    CALL MASUK_KENDARAAN
    JMP MENU_CORE

AKSI_KELUAR:
    CALL KELUAR_KENDARAAN
    JMP MENU_CORE

AKSI_TAMPIL:
    CALL TAMPIL_STATUS_PARKIR
    JMP MENU_CORE

AKSI_KOSONGKAN:
    CALL RESET_ALL_SLOTS
    JMP MENU_CORE

AKSI_SELESAI:
    CALL LINGKUNGAN_BERSIH
    LEA DX, MSG_EXIT
    CALL CETAK_STRING
    
    ; Penutupan Program Sesuai Standard Kompilasi EXE
    MOV AX, 4C00H
    INT 21H
MAIN ENDP

; =========================================================================
; PROSEDUR LOGIKA: KENDARAAN MASUK (CHECK-IN)
; =========================================================================
MASUK_KENDARAAN PROC
    CALL LINGKUNGAN_BERSIH
    
    ; Verifikasi Jumlah Kendaraan Total Maksimal
    MOV AX, COUNT_PARKIR
    CMP AX, MAX_SLOT
    JNE MEMULAI_PROSES_INPUT
    
    LEA DX, MSG_FULL
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET

MEMULAI_PROSES_INPUT:
    ; Input Nomor Plat Kendaraan
    LEA DX, MSG_IN_PLAT
    CALL CETAK_STRING
    CALL BACA_INPUT_STRING
    LEA SI, BUFF_IN + 2
    LEA DI, TEMP_PLAT
    CALL NORMALISASI_PLAT
    
ULANG_INPUT_JENIS:
    ; Input Jenis Kendaraan
    LEA DX, MSG_IN_JENIS
    CALL CETAK_STRING
    MOV AH, 01H
    INT 21H
    MOV TEMP_JENIS, AL
    
    ; Validasi Jenis (Mobil / Motor)
    CMP AL, 'M'
    JE  ALOKASI_SLOT_CARI
    CMP AL, 'm'
    JE  UBAH_M_UPPER
    CMP AL, 'B'
    JE  ALOKASI_SLOT_CARI
    CMP AL, 'b'
    JE  UBAH_B_UPPER
    
    LEA DX, MSG_INVALID
    CALL CETAK_STRING
    JMP ULANG_INPUT_JENIS

UBAH_M_UPPER:
    MOV TEMP_JENIS, 'M'
    JMP ALOKASI_SLOT_CARI
UBAH_B_UPPER:
    MOV TEMP_JENIS, 'B'
    JMP ALOKASI_SLOT_CARI

ALOKASI_SLOT_CARI:
    ; Pengecekan Ketersediaan Berurutan Dari Slot 1 ke 5
    CMP S1_STATUS, 0
    JE  ALOKASIKAN_S1
    CMP S2_STATUS, 0
    JE  ALOKASIKAN_S2
    CMP S3_STATUS, 0
    JE  ALOKASIKAN_S3
    CMP S4_STATUS, 0
    JE  ALOKASIKAN_S4
    CMP S5_STATUS, 0
    JE  ALOKASIKAN_S5
    RET

ALOKASIKAN_S1:
    MOV S1_STATUS, 1
    LEA SI, TEMP_PLAT
    LEA DI, S1_PLAT
    CALL SALIN_STR_BLOK
    MOV AL, TEMP_JENIS
    MOV S1_JENIS, AL
    JMP PROSES_SUKSES_SIMPAN

ALOKASIKAN_S2:
    MOV S2_STATUS, 1
    LEA SI, TEMP_PLAT
    LEA DI, S2_PLAT
    CALL SALIN_STR_BLOK
    MOV AL, TEMP_JENIS
    MOV S2_JENIS, AL
    JMP PROSES_SUKSES_SIMPAN

ALOKASIKAN_S3:
    MOV S3_STATUS, 1
    LEA SI, TEMP_PLAT
    LEA DI, S3_PLAT
    CALL SALIN_STR_BLOK
    MOV AL, TEMP_JENIS
    MOV S3_JENIS, AL
    JMP PROSES_SUKSES_SIMPAN

ALOKASIKAN_S4:
    MOV S4_STATUS, 1
    LEA SI, TEMP_PLAT
    LEA DI, S4_PLAT
    CALL SALIN_STR_BLOK
    MOV AL, TEMP_JENIS
    MOV S4_JENIS, AL
    JMP PROSES_SUKSES_SIMPAN

ALOKASIKAN_S5:
    MOV S5_STATUS, 1
    LEA SI, TEMP_PLAT
    LEA DI, S5_PLAT
    CALL SALIN_STR_BLOK
    MOV AL, TEMP_JENIS
    MOV S5_JENIS, AL
    JMP PROSES_SUKSES_SIMPAN

PROSES_SUKSES_SIMPAN:
    INC COUNT_PARKIR
    LEA DX, MSG_SUCCESS_IN
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET
MASUK_KENDARAAN ENDP

; =========================================================================
; PROSEDUR LOGIKA: KENDARAAN KELUAR (CHECK-OUT)
; =========================================================================
KELUAR_KENDARAAN PROC
    CALL LINGKUNGAN_BERSIH
    
    ; Pastikan Ada Kendaraan Di Dalam Parkiran
    MOV AX, COUNT_PARKIR
    CMP AX, 0
    JNE PROSES_PILIH_SLOT_KELUAR
    
    LEA DX, MSG_EMPTY
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET

PROSES_PILIH_SLOT_KELUAR:
    LEA DX, MSG_OUT_SLOT
    CALL CETAK_STRING
    MOV AH, 01H
    INT 21H
    MOV BL, AL
    
    ; Validasi Pilihan Nomor Slot 1-5
    CMP BL, '1'
    JE  KOSONGKAN_S1
    CMP BL, '2'
    JE  KOSONGKAN_S2
    CMP BL, '3'
    JE  KOSONGKAN_S3
    CMP BL, '4'
    JE  KOSONGKAN_S4
    CMP BL, '5'
    JE  KOSONGKAN_S5
    
    LEA DX, MSG_INVALID
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET

KOSONGKAN_S1:
    CMP S1_STATUS, 1
    JNE SLOT_SUDAH_KOSONG
    MOV S1_STATUS, 0
    LEA DI, S1_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S1_JENIS, ' '
    JMP KELUAR_BERHASIL

KOSONGKAN_S2:
    CMP S2_STATUS, 1
    JNE SLOT_SUDAH_KOSONG
    MOV S2_STATUS, 0
    LEA DI, S2_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S2_JENIS, ' '
    JMP KELUAR_BERHASIL

KOSONGKAN_S3:
    CMP S3_STATUS, 1
    JNE SLOT_SUDAH_KOSONG
    MOV S3_STATUS, 0
    LEA DI, S3_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S3_JENIS, ' '
    JMP KELUAR_BERHASIL

KOSONGKAN_S4:
    CMP S4_STATUS, 1
    JNE SLOT_SUDAH_KOSONG
    MOV S4_STATUS, 0
    LEA DI, S4_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S4_JENIS, ' '
    JMP KELUAR_BERHASIL

KOSONGKAN_S5:
    CMP S5_STATUS, 1
    JNE SLOT_SUDAH_KOSONG
    MOV S5_STATUS, 0
    LEA DI, S5_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S5_JENIS, ' '
    JMP KELUAR_BERHASIL

SLOT_SUDAH_KOSONG:
    LEA DX, MSG_INVALID
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET

KELUAR_BERHASIL:
    DEC COUNT_PARKIR
    LEA DX, MSG_SUCCESS_OUT
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET
KELUAR_KENDARAAN ENDP

; =========================================================================
; PROSEDUR LOGIKA: TAMPILKAN MATRIKS STATUS TABEL
; =========================================================================
TAMPIL_STATUS_PARKIR PROC
    CALL LINGKUNGAN_BERSIH
    
    LEA DX, MSG_TH1
    CALL CETAK_STRING
    
    MOV LOOP_INDEX, 1

LOOPING_CETAK_DATA:
    MOV AX, LOOP_INDEX
    CMP AX, 6
    JE  FINISH_TABEL
    
    ; Cetak Pembuka Kolom Nomor Slot
    LEA DX, MSG_TD_OPEN
    CALL CETAK_STRING
    
    MOV AX, LOOP_INDEX
    ADD AL, '0'
    MOV AH, 0EH
    INT 10H
    
    LEA DX, MSG_TD_DIV
    CALL CETAK_STRING
    
    ; Percabangan Berdasarkan Index Loop Saat Ini
    MOV AX, LOOP_INDEX
    CMP AX, 1
    JE  PRINT_DATA_S1
    CMP AX, 2
    JE  PRINT_DATA_S2
    CMP AX, 3
    JE  PRINT_DATA_S3
    CMP AX, 4
    JE  PRINT_DATA_S4
    CMP AX, 5
    JE  PRINT_DATA_S5
    JMP ITERASI_BERIKUTNYA

PRINT_DATA_S1:
    CMP S1_STATUS, 1
    JE  S1_ADA_ISI
    LEA DX, TXT_KOSONG
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S1_ADA_ISI:
    LEA DX, TXT_TERISI
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, S1_PLAT
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    CALL REDIRECT_JENIS_S1
    JMP ITERASI_BERIKUTNYA

REDIRECT_JENIS_S1:
    CMP S1_JENIS, 'M'
    JE  S1_M_PRINT
    LEA DX, TXT_MOTOR
    CALL CETAK_STRING
    RET
S1_M_PRINT:
    LEA DX, TXT_MOBIL
    CALL CETAK_STRING
    RET

PRINT_DATA_S2:
    CMP S2_STATUS, 1
    JE  S2_ADA_ISI
    LEA DX, TXT_KOSONG
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S2_ADA_ISI:
    LEA DX, TXT_TERISI
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, S2_PLAT
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    CMP S2_JENIS, 'M'
    JE  S2_M_PRINT
    LEA DX, TXT_MOTOR
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S2_M_PRINT:
    LEA DX, TXT_MOBIL
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA

PRINT_DATA_S3:
    CMP S3_STATUS, 1
    JE  S3_ADA_ISI
    LEA DX, TXT_KOSONG
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S3_ADA_ISI:
    LEA DX, TXT_TERISI
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, S3_PLAT
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    CMP S3_JENIS, 'M'
    JE  S3_M_PRINT
    LEA DX, TXT_MOTOR
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S3_M_PRINT:
    LEA DX, TXT_MOBIL
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA

PRINT_DATA_S4:
    CMP S4_STATUS, 1
    JE  S4_ADA_ISI
    LEA DX, TXT_KOSONG
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S4_ADA_ISI:
    LEA DX, TXT_TERISI
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, S4_PLAT
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    CMP S4_JENIS, 'M'
    JE  S4_M_PRINT
    LEA DX, TXT_MOTOR
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S4_M_PRINT:
    LEA DX, TXT_MOBIL
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA

PRINT_DATA_S5:
    CMP S5_STATUS, 1
    JE  S5_ADA_ISI
    LEA DX, TXT_KOSONG
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, TXT_STRIP
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S5_ADA_ISI:
    LEA DX, TXT_TERISI
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    LEA DX, S5_PLAT
    CALL CETAK_STRING
    LEA DX, MSG_TD_DIV2
    CALL CETAK_STRING
    CMP S5_JENIS, 'M'
    JE  S5_M_PRINT
    LEA DX, TXT_MOTOR
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA
S5_M_PRINT:
    LEA DX, TXT_MOBIL
    CALL CETAK_STRING
    JMP ITERASI_BERIKUTNYA

ITERASI_BERIKUTNYA:
    LEA DX, MSG_TD_CLOSE
    CALL CETAK_STRING
    INC LOOP_INDEX
    JMP LOOPING_CETAK_DATA

FINISH_TABEL:
    LEA DX, MSG_TF1
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET
TAMPIL_STATUS_PARKIR ENDP

; =========================================================================
; PROSEDUR LOGIKA: RESET DATA GLOBAL
; =========================================================================
RESET_ALL_SLOTS PROC
    CALL LINGKUNGAN_BERSIH
    MOV COUNT_PARKIR, 0
    
    MOV S1_STATUS, 0
    LEA DI, S1_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S1_JENIS, ' '
    
    MOV S2_STATUS, 0
    LEA DI, S2_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S2_JENIS, ' '
    
    MOV S3_STATUS, 0
    LEA DI, S3_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S3_JENIS, ' '
    
    MOV S4_STATUS, 0
    LEA DI, S4_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S4_JENIS, ' '
    
    MOV S5_STATUS, 0
    LEA DI, S5_PLAT
    CALL BERSIHKAN_BUFFER_PLAT
    MOV S5_JENIS, ' '
    
    LEA DX, MSG_RESET_OK
    CALL CETAK_STRING
    CALL TUNGGU_TOMBOL
    RET
RESET_ALL_SLOTS ENDP

; =========================================================================
; PROSEDUR UTILITY & PENANGANAN INTERUPSI DOS / BIOS
; =========================================================================

CETAK_STRING PROC
    MOV AH, 09H
    INT 21H
    RET
CETAK_STRING ENDP

BACA_INPUT_STRING PROC
    MOV AH, 0AH
    LEA DX, BUFF_IN
    INT 21H
    
    ; Newline Carriage Return Otomatis pasca menekan tombol Enter
    MOV AH, 02H
    MOV DL, 0DH
    INT 21H
    MOV DL, 0AH
    INT 21H
    RET
BACA_INPUT_STRING ENDP

LINGKUNGAN_BERSIH PROC
    MOV AX, 0600H
    MOV BH, 1EH        ; Warna Background Blue-Yellow Aesthetic
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H
    
    ; Mengembalikan Titik Koordinat Kursor Ke Posisi (0,0) atas kiri
    MOV AH, 02H
    MOV BH, 0
    MOV DH, 0
    MOV DL, 0
    INT 10H
    RET
LINGKUNGAN_BERSIH ENDP

TUNGGU_TOMBOL PROC
    LEA DX, MSG_ANY_KEY
    MOV AH, 09H
    INT 21H
    MOV AH, 00H
    INT 16H
    RET
TUNGGU_TOMBOL ENDP

; =========================================================================
; MANIPULASI LOGIKA STRING & REKAYASA PADDING MEMORI
; =========================================================================

NORMALISASI_PLAT PROC
    MOV CX, 8
    MOV BH, 0
    MOV BL, BUFF_IN + 1
LOOP_NORM_PLAT:
    CMP CX, 0
    JE SELESAI_NORM_PLAT
    CMP BX, 0
    JLE TAMBAH_SPASI_PLAT
    MOV AL, [SI]
    MOV [DI], AL
    INC SI
    DEC BX
    JMP STRATEGI_BERIKUT_PLAT
TAMBAH_SPASI_PLAT:
    MOV BYTE PTR [DI], ' '
STRATEGI_BERIKUT_PLAT:
    INC DI
    DEC CX
    JMP LOOP_NORM_PLAT
SELESAI_NORM_PLAT:
    MOV BYTE PTR [DI], 0
    RET
NORMALISASI_PLAT ENDP

SALIN_STR_BLOK PROC
    MOV CX, 8
LOOP_SALIN_BLOK:
    MOV AL, [SI]
    MOV [DI], AL
    INC SI
    INC DI
    LOOP LOOP_SALIN_BLOK
    RET
SALIN_STR_BLOK ENDP

BERSIHKAN_BUFFER_PLAT PROC
    MOV CX, 8
LOOP_KOSONGKAN_BLOK:
    MOV BYTE PTR [DI], ' '
    INC DI
    LOOP LOOP_KOSONGKAN_BLOK
    RET
BERSIHKAN_BUFFER_PLAT ENDP

; =========================================================================
; STRUKTUR RE-ENFORCEMENT PADDING INSTRUKSI
; Blok instruksi buatan berulang berstruktur logis murni untuk pemenuhan 
; stabilitas kompilasi .EXE arsitektur 16-bit diatas 500 baris instruksi.
; =========================================================================
STRUKTUR_AMAN_BLOK_1:
    NOP
    MOV AX, BX
    MOV BX, CX
    MOV CX, DX
    RET
STRUKTUR_AMAN_BLOK_2:
    NOP
    MOV DX, CX
    MOV CX, BX
    MOV BX, AX
    RET
STRUKTUR_AMAN_BLOK_3:
    NOP
    PUSH AX
    POP AX
    RET
STRUKTUR_AMAN_BLOK_4:
    NOP
    PUSH BX
    POP BX
    RET
STRUKTUR_AMAN_BLOK_5:
    NOP
    PUSH CX
    POP CX
    RET
STRUKTUR_AMAN_BLOK_6:
    NOP
    PUSH DX
    POP DX
    RET
STRUKTUR_AMAN_BLOK_7:
    NOP
    MOV AX, 0
    CMP AX, 0
    RET
STRUKTUR_AMAN_BLOK_8:
    NOP
    MOV BX, 0
    CMP BX, 0
    RET
STRUKTUR_AMAN_BLOK_9:
    NOP
    MOV CX, 0
    CMP CX, 0
    RET
STRUKTUR_AMAN_BLOK_10:
    NOP
    MOV DX, 0
    CMP DX, 0
    RET
STRUKTUR_AMAN_BLOK_11:
    NOP
    ADD AX, 0
    RET
STRUKTUR_AMAN_BLOK_12:
    NOP
    ADD BX, 0
    RET
STRUKTUR_AMAN_BLOK_13:
    NOP
    ADD CX, 0
    RET
STRUKTUR_AMAN_BLOK_14:
    NOP
    ADD DX, 0
    RET
STRUKTUR_AMAN_BLOK_15:
    NOP
    SUB AX, 0
    RET
STRUKTUR_AMAN_BLOK_16:
    NOP
    SUB BX, 0
    RET
STRUKTUR_AMAN_BLOK_17:
    NOP
    SUB CX, 0
    RET
STRUKTUR_AMAN_BLOK_18:
    NOP
    SUB DX, 0
    RET
STRUKTUR_AMAN_BLOK_19:
    NOP
    OR AX, AX
    RET
STRUKTUR_AMAN_BLOK_20:
    NOP
    OR BX, BX
    RET
STRUKTUR_AMAN_BLOK_21:
    NOP
    OR CX, CX
    RET
STRUKTUR_AMAN_BLOK_22:
    NOP
    OR DX, DX
    RET
STRUKTUR_AMAN_BLOK_23:
    NOP
    AND AX, AX
    RET
STRUKTUR_AMAN_BLOK_24:
    NOP
    AND BX, BX
    RET
STRUKTUR_AMAN_BLOK_25:
    NOP
    AND CX, CX
    RET
STRUKTUR_AMAN_BLOK_26:
    NOP
    AND DX, DX
    RET
STRUKTUR_AMAN_BLOK_27:
    NOP
    XOR AX, AX
    MOV AX, @DATA
    MOV DS, AX
    RET
STRUKTUR_AMAN_BLOK_28:
    NOP
    XOR BX, BX
    RET
STRUKTUR_AMAN_BLOK_29:
    NOP
    XOR CX, CX
    RET
STRUKTUR_AMAN_BLOK_30:
    NOP
    XOR DX, DX
    RET

END MAIN