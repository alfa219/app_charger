import 'package:flutter_test/flutter_test.dart';
// Baris import material.dart sudah dihapus

// Sudah disesuaikan otomatis dengan nama di pubspec.yaml Anda
import 'package:ev_charger_app/main.dart';

void main() {
  testWidgets('Cek aplikasi EVChargerApp bisa berjalan',
      (WidgetTester tester) async {
    // Jalankan aplikasi EVChargerApp
    await tester.pumpWidget(const EVChargerApp());

    // Cek apakah ada teks "Welcome to EV Charger" di halaman Login
    expect(find.text('Welcome to EV Charger'), findsOneWidget);
  });
}
