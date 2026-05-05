import '../models/station.dart';
import '../models/booking.dart';

class RecommendationResult {
  final Station station;
  final double score;
  final String reason;

  const RecommendationResult({
    required this.station,
    required this.score,
    required this.reason,
  });
}

class RecommendationService {
  /// Sistem rekomendasi berbasis skor tertimbang.
  /// Faktor: ketersediaan slot, rating, harga, jam ramai/sepi.
  static List<RecommendationResult> recommend({
    required List<Station> stations,
    required List<Booking> userBookings,
    DateTime? preferredTime,
  }) {
    final now = preferredTime ?? DateTime.now();
    final results = <RecommendationResult>[];

    for (final station in stations) {
      if (!station.isAvailable) continue;

      // ─── Skor ketersediaan (0–1) ──────────────────────────
      final availScore = station.availableSlot / station.totalSlot;

      // ─── Skor rating (0–1) ────────────────────────────────
      final ratingScore = (station.rating - 1) / 4; // normalisasi 1–5 → 0–1

      // ─── Skor harga (lebih murah = skor lebih tinggi) ─────
      const maxPrice = 3000.0;
      final priceScore = 1 - (station.pricePerKwh / maxPrice);

      // ─── Skor waktu (jam sepi = bonus) ────────────────────
      final hour = now.hour;
      final double timeScore;
      if (hour >= 7 && hour < 9 || hour >= 17 && hour < 20) {
        timeScore = 0.2; // jam sibuk
      } else if (hour >= 22 || hour < 6) {
        timeScore = 0.9; // tengah malam, sepi
      } else {
        timeScore = 0.6; // normal
      }

      // ─── Bonus: stasiun pernah dipakai user ───────────────
      final everUsed =
          userBookings.any((b) => b.stationId == station.id) ? 0.1 : 0.0;

      // ─── Skor akhir (tertimbang) ──────────────────────────
      final totalScore = (availScore * 0.35) +
          (ratingScore * 0.30) +
          (priceScore * 0.20) +
          (timeScore * 0.10) +
          everUsed;

      // ─── Alasan rekomendasi ───────────────────────────────
      final reasons = <String>[];
      if (availScore >= 0.6) {
        reasons.add('${station.availableSlot} slot tersedia');
      }
      if (station.rating >= 4.7) reasons.add('rating tinggi ${station.rating}');
      if (station.pricePerKwh <= 2000) reasons.add('harga terjangkau');
      if (everUsed > 0) reasons.add('pernah Anda kunjungi');

      final reason =
          reasons.isNotEmpty ? reasons.join(' · ') : 'pilihan terbaik saat ini';

      results.add(RecommendationResult(
        station: station,
        score: totalScore,
        reason: reason,
      ));
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results.take(3).toList();
  }
}
