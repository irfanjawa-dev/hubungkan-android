# Hubungkan Perangkat Android

Tampilkan layar HP atau tablet Android di komputer Windows, lalu kendalikan dengan mouse dan keyboard. Cukup satu klik dari Desktop, dengan dialog berbahasa Indonesia.

Dibangun di atas [scrcpy](https://github.com/Genymobile/scrcpy) (gratis dan sumber terbuka, lisensi Apache 2.0).

## Fitur

- Daftar semua HP/tablet yang tersambung, lewat USB atau Wi-Fi
- Centang satu atau beberapa; tiap perangkat dibuka di jendelanya sendiri
- Pilihan untuk langsung terhubung bila hanya ada satu perangkat
- Emulator otomatis dilewati
- Pesan petunjuk bila perangkat belum siap

## Cara pasang

1. Unduh repository ini (tombol **Code → Download ZIP**), lalu ekstrak.
2. Unduh scrcpy untuk Windows 64-bit dari [halaman rilisnya](https://github.com/Genymobile/scrcpy/releases).
3. Buat folder bernama `app` di sebelah `Pasang.bat`, lalu salin semua isi ZIP scrcpy ke dalamnya.
4. Jalankan `Pasang.bat`. Tombol **Hubungkan Perangkat Android** muncul di Desktop.

## Siapkan HP (sekali saja)

1. **Pengaturan → Tentang ponsel**, ketuk **Nomor build** 7 kali.
2. **Pengaturan → Opsi pengembang**, aktifkan **Debugging USB**.
3. Sambungkan dengan kabel data, lalu setujui dialog **Izinkan debugging USB?** di HP.

## Masalah umum

| Masalah | Solusi |
|---|---|
| Perangkat tidak terdeteksi | Ganti kabel atau port USB, cek dialog debugging di HP, lalu klik **Segarkan** |
| Layar hitam di aplikasi tertentu | Aplikasi itu (misalnya m-banking) memang melarang tampilan layar |
| Jendela tidak muncul | Cabut dan colok lagi kabelnya, lalu coba lagi |

## Hapus

Jalankan `Hapus.bat` di folder `%LOCALAPPDATA%\HubungkanAndroid`.

---

Dibuat oleh [Irfan Jawa](https://irfan.jastipdd.com).
