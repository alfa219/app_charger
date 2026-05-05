#  Flutter Booking App — Eksperimen Aplikasi Mobile

Project Flutter ini merupakan aplikasi eksperimen untuk mata kuliah **Aplikasi Mobile (Pertemuan 3)**. Aplikasi ini mensimulasikan sistem pemesanan tiket kereta sederhana dengan manajemen data stasiun, booking, dan rekomendasi.

---

## Screens / Halaman

| Halaman | File | Keterangan |
|---|---|---|
| Login | `login_page.dart` | Halaman masuk pengguna |
| Home | `home_page.dart` | Halaman utama setelah login |
| Station Detail | `station_detail_page.dart` | Detail informasi stasiun |
| Booking Form | `booking_form_page.dart` | Form input pemesanan tiket |
| Booking List | `booking_list_page.dart` | Daftar riwayat pemesanan |

---

##  Struktur Project

```
lib/
├── cubits/
│   ├── booking_cubit.dart       # State management untuk booking (Cubit)
│   ├── booking_state.dart       # Definisi state booking
│   └── test.dart                # File testing cubit
├── data/
│   └── station_data.dart        # Data statis daftar stasiun
├── database/
│   ├── booking_datasource.dart  # Sumber data booking (lokal)
│   └── task_database.dart       # Manajemen database lokal
├── models/
│   ├── app_user.dart            # Model data pengguna
│   ├── booking.dart             # Model data pemesanan
│   └── station.dart             # Model data stasiun
├── screens/
│   ├── login_page.dart          # UI halaman login
│   ├── home_page.dart           # UI halaman utama
│   ├── station_detail_page.dart # UI detail stasiun
│   ├── booking_form_page.dart   # UI form booking
│   └── booking_list_page.dart   # UI daftar booking
├── services/
│   └── recommendation_service.dart  # Logika rekomendasi stasiun/perjalanan
└── main.dart                    # Entry point aplikasi
```

---

##  Teknologi yang Digunakan

- **Flutter** — Framework UI utama
- **Dart** — Bahasa pemrograman
- **Flutter Bloc / Cubit** — State management
- **SQLite (lokal)** — Penyimpanan data booking

---

##  Cara Menjalankan Project

### Prasyarat
Pastikan sudah terinstall:
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (versi stabil terbaru)
- [Android Studio](https://developer.android.com/studio) atau [VS Code](https://code.visualstudio.com/)
- Emulator Android / iOS atau device fisik

### Langkah-langkah

1. **Clone repository ini**
   ```bash
   git clone https://github.com/USERNAME/flutter_application_1.git
   cd flutter_application_1
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

> Ganti `USERNAME` dengan username GitHub pemilik repo.

---

##  Developer

| Nama | Peran |
|---|---|
| ditoto | Developer |

---

##  Catatan

- Project ini bersifat eksperimen dan dibuat untuk keperluan pembelajaran mata kuliah Aplikasi Mobile.
- Data yang digunakan bersifat statis / lokal, belum terhubung ke backend/server.
- Fitur rekomendasi masih dalam tahap pengembangan awal.
