# Flutter Biometric Authentication Application

Aplikasi Flutter ini merupakan aplikasi autentikasi biometrik yang menggunakan fitur keamanan perangkat seperti Fingerprint untuk melakukan proses login pengguna.
Aplikasi memanfaatkan package `local_auth` untuk mengakses sensor biometrik pada perangkat Android.

## Fitur Utama

- Login menggunakan biometrik
- Support Face ID (jika tersedia)
- Deteksi ketersediaan biometrik
- Error handling biometrik

## Struktur Project

```bash
lib/
│
├── main.dart
│
├── screens/
│   └── login_screen.dart
│
└── services/
   ├── biometric_service.dart
   └── biometric_exception.dart 
```

## Preview
<p align="center">
  <img width="300"  src="https://github.com/user-attachments/assets/8b08d7d7-4324-4a13-99d2-dad3c520560b" />
  <img width="300"  src="https://github.com/user-attachments/assets/e739c5f2-0978-48cd-982e-45b78077d683" />
</p>
