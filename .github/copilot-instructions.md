# Steering: Aplikasi Pencatat Keuangan Harian Pribadi

Berkas ini dibaca otomatis oleh AI di VS Code (GitHub Copilot). Jika memakai agent lain, salin isi berkas ini ke `AGENTS.md` atau `CLAUDE.md`.

## Konteks proyek
- Tugas akhir mata kuliah Pemrograman Berbasis Platform, Informatika UNSIKA, 2026.
- Aplikasi Android offline untuk mencatat pemasukan dan pengeluaran, mengatur budget bulanan, dan mengekspor laporan ke PDF.
- Alasan: data keuangan pribadi harus tetap di HP, jadi tidak ada server, akun, atau sinkronisasi.

## Tech stack (jangan diganti tanpa bertanya)
- Bahasa: Dart. Framework: Flutter (versi stabil terbaru yang mendukung Android minSdk 23).
- Database: SQLite terenkripsi memakai `sqflite_sqlcipher`. Kunci enkripsi disimpan di `flutter_secure_storage`.
- Notifikasi: `flutter_local_notifications` dengan `workmanager` untuk pengingat harian.
- PDF: `pdf` untuk membuat dokumen, `printing` untuk pratinjau, `file_picker` untuk memilih folder simpan.
- Grafik (fitur tambahan): `fl_chart`.
- State management: `provider`. Jangan menambah library lain tanpa bertanya dulu.

## Sumber kebenaran
- Spesifikasi ada di folder `specs/`: `requirements.md`, `design.md`, `tasks.md`.
- Jika kode dan spesifikasi berbeda, ikuti spesifikasi, lalu tanyakan sebelum mengubahnya.
- Sebelum mengerjakan tugas, baca `requirements.md` dan `design.md` yang relevan dengan tugas tersebut.

## Aturan kode
- Satu kelas, satu tanggung jawab. Logika bisnis ada di `services/` atau `repositories/`, bukan di widget.
- Widget tidak boleh memanggil database langsung. Gunakan repository.
- Nama variabel, fungsi, dan kelas dalam bahasa Inggris. Komentar dan teks di UI dalam bahasa Indonesia.
- Nominal selalu `int` dalam Rupiah. Jangan memakai `double` untuk uang.
- Tanggal disimpan sebagai `String` format `YYYY-MM-DD`. Hari ini dihitung dari tanggal lokal perangkat.
- Validasi input di sisi service, tidak hanya di form.
- Setiap teks yang tampil ke pengguna harus bisa dibaca di mode terang dan gelap.
- Tombol utama (+) berada di bagian bawah layar agar bisa dijangkau dengan jempol.

## Yang dilarang
- Jangan menyimpan kunci enkripsi, password, atau token di kode. Gunakan `flutter_secure_storage`.
- Jangan mengirim data keuangan ke server mana pun.
- Jangan menambah fitur di luar `requirements.md` (misalnya login, PIN, backup, sinkronisasi, integrasi bank).
- Jangan mengubah nama tabel atau kolom database tanpa memperbarui `design.md`.
- Jangan membuat file kosong atau placeholder. Jika belum selesai, tulis TODO yang jelas dan sebutkan di jawaban.

## Cara kerja
- Kerjakan satu tugas dari `tasks.md` per sesi chat.
- Setelah selesai, centang tugasnya di `tasks.md` dan tuliskan apa yang sudah dibuat.
- Setelah membuat atau mengubah kode, jelaskan file mana yang berubah dan cara mengujinya di emulator atau HP.
- Jika ada keputusan yang tidak tercantum di spesifikasi, tanyakan dulu. Jangan menebak.
