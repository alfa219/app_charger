import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/booking_cubit.dart';
import '../models/station.dart';
import 'booking_form_page.dart';

class StationDetailPage extends StatelessWidget {
  final Station station;
  const StationDetailPage({super.key, required this.station});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.cyanAccent),
        title: const Text('Detail Stasiun',
            style: TextStyle(color: Colors.cyanAccent)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: const Color(0xFF1E1E1E),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(station.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      ),
                      _statusBadge(station.isAvailable),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.white38, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(station.address,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _infoChip(Icons.star, '${station.rating}', Colors.amber),
                      const SizedBox(width: 12),
                      _infoChip(
                          Icons.bolt,
                          '${station.availableSlot}/${station.totalSlot} slot',
                          Colors.cyanAccent),
                      const SizedBox(width: 12),
                      _infoChip(
                          Icons.attach_money,
                          'Rp ${station.pricePerKwh.toInt()}/kWh',
                          Colors.greenAccent),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Tipe Konektor ──
            _section(
              title: 'Tipe Konektor',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: station.connectorTypes
                    .map((c) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Text(c,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 8),

            // ── Tingkat Kepadatan ──
            _section(
              title: 'Tingkat Kepadatan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${((station.occupancyRate) * 100).toInt()}% terpakai',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                      ),
                      Text(
                        '${station.totalSlot - station.availableSlot} / ${station.totalSlot}',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: station.occupancyRate,
                      backgroundColor: Colors.white12,
                      color: station.occupancyRate > 0.7
                          ? Colors.redAccent
                          : station.occupancyRate > 0.4
                              ? Colors.amber
                              : Colors.greenAccent,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── Tombol Booking ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: station.isAvailable
                        ? Colors.cyanAccent
                        : Colors.white12,
                    foregroundColor:
                        station.isAvailable ? Colors.black : Colors.white38,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: Icon(
                    station.isAvailable ? Icons.flash_on : Icons.block,
                    size: 20,
                  ),
                  label: Text(
                    station.isAvailable ? 'Booking Sekarang' : 'Stasiun Penuh',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  onPressed:
                      station.isAvailable ? () => _goToBooking(context) : null,
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _goToBooking(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<BookingCubit>(),
          child: BookingFormPage(
            station: station,
            userId: user.id,
            userName: user.name,
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(bool available) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: available
            ? Colors.green.withOpacity(0.15)
            : Colors.red.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: available ? Colors.greenAccent : Colors.redAccent,
            width: 0.5),
      ),
      child: Text(
        available ? 'Tersedia' : 'Penuh',
        style: TextStyle(
          color: available ? Colors.greenAccent : Colors.redAccent,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
