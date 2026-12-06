# Setup Admin Dashboard — SAMP Indonesia

Dashboard admin sudah disiapkan pada `admin.html`. Backend menggunakan Supabase Auth + PostgreSQL Row Level Security (RLS).

## 1. Buat project Supabase
Buat project di https://supabase.com/dashboard. Dari **Project Settings → API**, salin Project URL dan **publishable key** (atau anon key lama).

## 2. Buat tabel dan kebijakan keamanan
Buka **SQL Editor**. Untuk instalasi baru, jalankan seluruh isi `supabase/schema.sql`. Jika project sudah memakai versi sebelumnya, jalankan isi `supabase/reviews-migration.sql` saja agar tabel ulasan ditambahkan tanpa mengulang kebijakan lama.

Skema ini membuat:
- `community_servers`: data server komunitas dengan status pending / approved / rejected.
- `server_reports`: laporan dari pengunjung.\n- `server_reviews`: rating 1–5 dan ulasan pemain, disimpan sebagai `pending` sampai admin menyetujuinya.
- Formulir **Daftarkan Server** di halaman utama: pengunjung mengirim nama, IP:port, mode, website, dan Discord; semua pengajuan masuk sebagai `pending` dan tidak tampil sebelum disetujui admin.
- Tombol **Laporkan** pada setiap kartu server: pengunjung dapat mengirim alasan dan detail laporan; laporan muncul di panel Laporan Komunitas pada dashboard admin.\n- Tombol **Beri Ulasan**: pengunjung mengirim rating 1–5 dan komentar; hanya ulasan yang disetujui admin dihitung dan ditampilkan di kartu server. Moderasi dilakukan di panel Ulasan Pemain.
- RLS: publik hanya dapat membaca server yang disetujui; pengajuan publik selalu pending dan tidak terverifikasi; hanya admin dapat melihat semua pengajuan dan memoderasi laporan.

## 3. Buat akun admin
Buat akun melalui **Authentication → Users**. Setelah akun dibuat, berikan role admin pada `app_metadata` melalui mekanisme tepercaya (misalnya Supabase Dashboard / server-side Admin API), dengan nilai:
```json
{"role":"admin"}
```
Jangan menaruh role admin di `user_metadata`, karena metadata tersebut dapat diubah oleh pemilik akun. Setelah mengubah app_metadata, admin perlu keluar lalu masuk kembali agar JWT diperbarui.

## 4. Hubungkan dashboard
Buka `admin.html`, cari dua konstanta ini di bagian script, lalu isi:
```js
const SUPABASE_URL='https://PROJECT-REF.supabase.co';
const SUPABASE_PUBLISHABLE_KEY='sb_publishable_...';
```
Hanya gunakan publishable/anon key pada browser. **Jangan pernah** menggunakan `sb_secret_...` atau `service_role` key di halaman publik.

## 5. Publikasikan
Commit file ke branch `main`. Jika GitHub Pages aktif, halaman admin ada di `/admin.html`.

## Catatan
- Dashboard admin tidak bisa dipakai sebelum project Supabase dibuat, SQL dijalankan, role admin diberikan, dan dua nilai konfigurasi diisi.
- Tombol ekspor menghasilkan CSV yang dapat dibuka di Excel.
- Server yang disetujui dari dashboard tersimpan di tabel Supabase dan akan digabungkan ke daftar publik pada halaman utama setelah konfigurasi Supabase diisi pada kedua file.
- Agar formulir pengajuan, tombol laporan, dan rating berfungsi, isi konfigurasi Supabase pada `index.html` juga, jalankan `supabase/reviews-migration.sql` jika database sebelumnya sudah dibuat; untuk instalasi baru, jalankan `supabase/schema.sql`, dan pastikan kebijakan RLS sudah aktif. Pengunjung tidak dapat menyetujui pengajuannya sendiri. Server komunitas ditandai TERDAFTAR; status pemain live hanya tersedia untuk data yang dipantau samp.directory.
- Kebijakan RLS merupakan lapisan keamanan utama; menyembunyikan elemen UI bukan pengamanan.


## 6. Aktifkan formulir pengajuan akun UCP
Jalankan seluruh isi `supabase/ucp-applications-migration.sql` di **Supabase → SQL Editor → New query → Run**. Migrasi ini membuat tabel `ucp_applications` dengan RLS:
- Pengunjung hanya boleh mengirim permohonan baru dengan status `pending`; pengunjung tidak dapat membaca atau mengubah data pengajuan.
- Admin dengan `app_metadata.role = admin` dapat melihat, menyetujui, menolak, dan menghapus pengajuan dari `admin.html`.
- Formulir meminta server tujuan, username, email, nama karakter, jenis kelamin karakter, dan cerita latar. Formulir tidak meminta password.

**Penting:** fitur ini adalah penerimaan dan moderasi permohonan UCP di direktori. Menyetujui permohonan tidak otomatis membuat akun di dalam game atau UCP server tujuan. Otomatisasi tersebut baru bisa dibuat setelah pemilik tiap server menyediakan API/integrasi resmi dan menyetujui alur pengiriman data. Jangan meminta atau menyimpan password pemain.
