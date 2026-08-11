# Percetakan Ikky Share — Online Store

Toko online untuk Percetakan Ikky Share dengan fitur pemesanan, pembayaran DP/Lunas, upload desain, invoice otomatis, dan manajemen admin.

## Fitur

- Katalog produk dengan varian (ukuran, bahan, harga)
- Sistem desain: upload file atau jasa desain
- Keranjang belanja realtime (localStorage + PHP)
- Pembayaran DP (min. 70%) atau Lunas
- Verifikasi pembayaran oleh admin
- Invoice otomatis (2 template: classic/modern)
- Upload hasil desain oleh admin, download oleh customer
- Cek pesanan via kode (tanpa login)
- Email notifikasi via SendGrid API
- Batas waktu pembayaran 5 menit (auto-failed via cron)
- Dashboard admin dengan statistik

## One-Click Install

```bash
curl -sSL https://raw.githubusercontent.com/csrainbow/percetakan-online/main/install.sh | bash
```

Install di direktori kustom dan port berbeda:

```bash
curl -sSL https://raw.githubusercontent.com/csrainbow/percetakan-online/main/install.sh | bash -s -- /root/toko 8080
```

## Manual Install

### Prasyarat
- PHP 8.1+ dengan ekstensi: `sqlite3`, `curl`, `mbstring`, `xml`
- Git
- Systemd (opsional, untuk service)

### Langkah

```bash
# Clone repositori
git clone https://github.com/csrainbow/percetakan-online.git
cd percetakan-online

# Inisialisasi database
php init.php

# Jalankan development server
php -S 0.0.0.0:8000 -t .

# Opsional: pasang systemd service
cat > /etc/systemd/system/percetakan-online.service <<EOF
[Unit]
Description=Percetakan Ikky Share Online Store
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root/percetakan-online
ExecStart=/usr/bin/php -S 0.0.0.0:8000 -t /root/percetakan-online
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now percetakan-online
```

### Login Default

| Role    | URL                          | Username | Password |
|---------|------------------------------|----------|----------|
| Admin   | `/admin/login.php`           | admin    | admin123 |
| User    | `/register.php`              | (daftar) | (daftar) |

> ⚠️ Segera ganti password admin setelah login pertama!

## Teknologi

- **Backend:** PHP 8.3 (built-in server)
- **Database:** SQLite
- **Frontend:** HTML, CSS, JavaScript (vanilla)
- **Email:** SendGrid API
- **Deploy:** Cloudflare Tunnel, STB Armbian

## Struktur Direktori

```
percetakan-online/
├── admin/              # Halaman admin
├── css/                # Stylesheet
├── customer/           # Halaman customer (dashboard, order)
├── includes/           # Header, footer, konfigurasi
├── js/                 # JavaScript
├── logs/               # Log aplikasi
├── payment/            # Halaman konfirmasi pembayaran
├── uploads/            # Upload file desain & bukti transfer
├── confirm.php         # Konfirmasi pembayaran
├── invoice.php         # Invoice generator
├── cart.php            # Keranjang belanja
├── checkout.php        # Checkout
├── product.php         # Detail produk
├── products.php        # Katalog produk
├── script.js           # JavaScript utama
├── install.sh          # One-click install
└── init.php            # Inisialisasi database
```

## Lisensi

MIT
