import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/booking_cubit.dart';
import '../data/station_data.dart';
import '../models/booking.dart';
import '../models/station.dart';
import '../services/recommendation_service.dart';
import 'login_page.dart';
import 'station_detail_page.dart';
import 'booking_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _stations = StationData.getSampleStations();
  String _filter = 'semua';

  List<Station> get _filtered {
    if (_filter == 'tersedia') {
      return _stations.where((s) => s.isAvailable).toList();
    }
    if (_filter == 'penuh') {
      return _stations.where((s) => !s.isAvailable).toList();
    }
    return _stations;
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final userName =
        authState is AuthAuthenticated ? authState.user.name : 'Pengguna';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'EV Charger',
              style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              'Halo, $userName',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.cyanAccent),
            tooltip: 'Riwayat Booking',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BookingListPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white54),
            tooltip: 'Keluar',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          _RecommendationSection(stations: _stations),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                const Text(
                  'Stasiun',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                ...[
                  ('semua', 'Semua'),
                  ('tersedia', 'Tersedia'),
                  ('penuh', 'Penuh'),
                ].map((e) => Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: FilterChip(
                        label: Text(
                          e.$2,
                          style: TextStyle(
                            fontSize: 11,
                            color:
                                _filter == e.$1 ? Colors.black : Colors.white70,
                          ),
                        ),
                        selected: _filter == e.$1,
                        onSelected: (_) => setState(() => _filter = e.$1),
                        selectedColor: Colors.cyanAccent,
                        backgroundColor: const Color(0xFF1E1E1E),
                        checkmarkColor: Colors.black,
                        side: BorderSide.none,
                        padding: EdgeInsets.zero,
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ..._filtered.map((station) => _StationCard(station: station)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    context.read<AuthCubit>().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<AuthCubit>()),
            BlocProvider.value(value: context.read<BookingCubit>()),
          ],
          child: const LoginPage(),
        ),
      ),
      (_) => false,
    );
  }
}

// ─── Section Rekomendasi ──────────────────────────────────────
class _RecommendationSection extends StatelessWidget {
  final List<Station> stations;
  const _RecommendationSection({required this.stations});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, state) {
        // FIX: cast eksplisit ke List<Booking>
        final List<Booking> bookings =
            state is BookingLoaded ? state.bookings.toList() : <Booking>[];

        final recs = RecommendationService.recommend(
          stations: stations,
          userBookings: bookings,
        );

        if (recs.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.cyanAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.cyanAccent.withOpacity(0.4)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome,
                        color: Colors.cyanAccent, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Rekomendasi Sistem',
                      style: TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: recs.length,
                itemBuilder: (_, i) => _RecommendCard(
                  result: recs[i],
                  rank: i + 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Card Rekomendasi ─────────────────────────────────────────
class _RecommendCard extends StatelessWidget {
  final RecommendationResult result;
  final int rank;
  const _RecommendCard({required this.result, required this.rank});

  @override
  Widget build(BuildContext context) {
    final s = result.station;
    final scorePercent = (result.score * 100).toInt();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StationDetailPage(station: s)),
      ),
      child: Container(
        width: 220,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2A2A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                rank == 1 ? Colors.cyanAccent.withOpacity(0.5) : Colors.white12,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (rank == 1)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Terbaik',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  )
                else
                  Text('#$rank',
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 11)),
                const Spacer(),
                Text(
                  '$scorePercent%',
                  style: TextStyle(
                      color: rank == 1 ? Colors.cyanAccent : Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              s.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              result.reason,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.bolt, color: Colors.cyanAccent, size: 14),
                const SizedBox(width: 3),
                Text(
                  '${s.availableSlot} slot',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const Spacer(),
                Text(
                  'Rp ${s.pricePerKwh.toInt()}/kWh',
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card Stasiun (list utama) ────────────────────────────────
class _StationCard extends StatelessWidget {
  final Station station;
  const _StationCard({required this.station});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => StationDetailPage(station: station)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: station.isAvailable
                      ? Colors.cyanAccent.withOpacity(0.12)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.ev_station,
                  color:
                      station.isAvailable ? Colors.cyanAccent : Colors.white24,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      station.address,
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _pill(
                          station.isAvailable
                              ? '${station.availableSlot} slot'
                              : 'Penuh',
                          station.isAvailable
                              ? Colors.green.shade700
                              : Colors.red.shade900,
                          station.isAvailable
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '${station.rating}',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp ${station.pricePerKwh.toInt()}',
                    style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                  const Text(
                    '/kWh',
                    style: TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}
