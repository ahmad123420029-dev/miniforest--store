# MiniForest Hair Balm — paket persiapan produksi

## Yang sudah disesuaikan
- Harga semua varian: **Rp20.000 / 15 gram**.
- Varian: Sakura, Orange, Vanilla.
- Formulir menghitung jumlah, subtotal, ongkos kirim demonstrasi, dan total.
- Tombol pemesanan WhatsApp tersedia, tetapi nomor admin sengaja dibiarkan kosong karena belum diberikan.
- Generator QR Code menerima URL HTTPS yang sudah online.

## Isi paket
- `index.html`: website front-end responsif yang dapat dicoba di browser.
- `supabase/schema.sql`: rancangan tabel database dan kebijakan RLS awal.
- `.env.example`: daftar konfigurasi yang diperlukan saat backend dihubungkan.

## Status saat ini — belum layak menerima transaksi produksi
Paket ini **belum merupakan sistem e-commerce produksi yang selesai**. Front-end dapat dicoba, tetapi belum dihubungkan ke database Supabase, belum ada autentikasi dashboard admin yang berfungsi, belum ada API server untuk validasi stok/harga dan penyimpanan order, serta belum ada payment gateway. Skema SQL adalah fondasi awal dan perlu ditinjau serta dilengkapi bersama implementasi server-side sebelum dipakai untuk transaksi nyata.

## Cara mencoba sekarang
1. Ekstrak ZIP.
2. Buka `index.html` di browser.
3. Harga produk sudah Rp20.000.
4. Untuk mengaktifkan tombol WhatsApp, edit baris `const CONFIG` di bagian akhir `index.html`, lalu isi `whatsapp` dengan nomor admin format internasional tanpa `+`, contoh format `62812xxxxxxxx`.

## Langkah menuju online
1. Buat project Supabase.
2. Jalankan `supabase/schema.sql` di SQL Editor.
3. Implementasikan API/Edge Function untuk membuat order secara aman (cek stok, ambil harga dari database, hitung total di server, simpan snapshot harga, dan kurangi stok secara atomik).
4. Implementasikan Supabase Auth dan dashboard admin; ubah role admin melalui proses aman.
5. Hubungkan frontend ke Supabase dengan anon key saja; service-role key hanya di server.
6. Deploy ke hosting (misalnya Vercel/Netlify untuk aplikasi yang sesuai) dan hubungkan domain.
7. Setelah URL HTTPS permanen aktif, buat QR Code yang mengarah ke `https://domain-anda/pemesanan?source=qrcode`.
8. Uji transaksi, privasi/RLS, stok, dan QR pada Android/iPhone sebelum dipakai pelanggan.

## Data yang masih diperlukan
- Nomor WhatsApp resmi admin.
- Domain (belum ada; dapat memakai subdomain hosting sementara untuk uji coba).
- Stok awal Sakura, Orange, Vanilla.
- Pilihan biaya pengiriman final dan informasi pembayaran.
- Kredensial project Supabase dan akun hosting (jangan kirim secret key di chat).

## Konfigurasi WhatsApp admin
Nomor admin yang digunakan untuk tombol pemesanan: `+62 858-9622-6685` (format tautan WhatsApp: `6285896226685`).
