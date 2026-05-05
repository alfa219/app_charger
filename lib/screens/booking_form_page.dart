import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/booking_cubit.dart';
import '../models/booking.dart';
import '../models/station.dart';

class BookingFormPage extends StatefulWidget {
  final Station? station; // untuk booking baru dari stasiun
  final String? userId;
  final String? userName;
  final Booking? existingBooking; // untuk edit booking

  const BookingFormPage({
    super.key,
    this.station,
    this.userId,
    this.userName,
    this.existingBooking,
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;
  String? _selectedConnector;
  DateTime? _startTime;
  DateTime? _endTime;
  bool _isSubmitting = false;

  bool get _isEditing => widget.existingBooking != null;
  Station? get _station => widget.station;
  List<String> get _connectors =>
      _station?.connectorTypes ??
      [widget.existingBooking?.connectorType ?? 'Type 2'];

  @override
  void initState() {
    super.initState();
    final b = widget.existingBooking;
    _startTime = b?.startTime;
    _endTime = b?.endTime;
    _selectedConnector = b?.connectorType ?? _connectors.first;
    _startCtrl = TextEditingController(
        text: _startTime != null ? _fmt(_startTime!) : '');
    _endCtrl =
        TextEditingController(text: _endTime != null ? _fmt(_endTime!) : '');
  }

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.cyanAccent),
        title: Text(
          _isEditing ? 'Edit Booking' : 'Booking Stasiun',
          style: const TextStyle(color: Colors.cyanAccent),
        ),
      ),
      body: BlocListener<BookingCubit, BookingState>(
        listener: (context, state) {
          if (state is BookingLoaded && _isSubmitting) {
            _isSubmitting = false;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Booking berhasil disimpan!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.pop(context);
          }
          if (state is BookingError && _isSubmitting) {
            _isSubmitting = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Info Stasiun (read-only) ──
                if (_station != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2A2A),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.ev_station,
                            color: Colors.cyanAccent, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_station!.name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                              Text(_station!.address,
                                  style: const TextStyle(
                                      color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Rp ${_station!.pricePerKwh.toInt()}/kWh',
                                style: const TextStyle(
                                    color: Colors.cyanAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                            Text('${_station!.availableSlot} slot',
                                style: const TextStyle(
                                    color: Colors.greenAccent, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ── Pilih Konektor ──
                const Text('Tipe Konektor',
                    style: TextStyle(
                        color: Colors.white70, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _connectors
                      .map((c) => ChoiceChip(
                            label: Text(c,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: _selectedConnector == c
                                        ? Colors.black
                                        : Colors.white70)),
                            selected: _selectedConnector == c,
                            onSelected: (_) =>
                                setState(() => _selectedConnector = c),
                            selectedColor: Colors.cyanAccent,
                            backgroundColor: const Color(0xFF1E1E1E),
                            side: BorderSide.none,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),

                // ── Waktu Mulai ──
                _dateTimeField(
                  controller: _startCtrl,
                  label: 'Waktu Mulai',
                  icon: Icons.access_time,
                  onTap: () => _pickDateTime(isStart: true),
                  validator: (_) =>
                      _startTime == null ? 'Pilih waktu mulai' : null,
                ),
                const SizedBox(height: 16),

                // ── Waktu Selesai ──
                _dateTimeField(
                  controller: _endCtrl,
                  label: 'Waktu Selesai',
                  icon: Icons.access_time_filled,
                  onTap: () => _pickDateTime(isStart: false),
                  validator: (_) {
                    if (_endTime == null) return 'Pilih waktu selesai';
                    if (_startTime != null && !_endTime!.isAfter(_startTime!)) {
                      return 'Harus setelah waktu mulai';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // ── Tombol Submit ──
                BlocBuilder<BookingCubit, BookingState>(
                  builder: (context, state) {
                    final loading = state is BookingLoading || _isSubmitting;
                    return SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5, color: Colors.black))
                            : Text(
                                _isEditing
                                    ? 'Simpan Perubahan'
                                    : 'Konfirmasi Booking',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateTimeField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Tap untuk memilih',
        labelStyle: const TextStyle(color: Colors.white54),
        hintStyle: const TextStyle(color: Colors.white24),
        prefixIcon: Icon(icon, color: Colors.cyanAccent, size: 20),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A2A2A))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.cyanAccent)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent)),
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null || !mounted) return;

    final result =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isStart) {
        _startTime = result;
        _startCtrl.text = _fmt(result);
      } else {
        _endTime = result;
        _endCtrl.text = _fmt(result);
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final cubit = context.read<BookingCubit>();

    if (_isEditing) {
      cubit.updateBooking(widget.existingBooking!.copyWith(
        startTime: _startTime,
        endTime: _endTime,
        connectorType: _selectedConnector,
      ));
    } else {
      cubit.addBooking(Booking(
        id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
        stationId: _station!.id,
        stationName: _station!.name,
        userId: widget.userId!,
        userName: widget.userName!,
        startTime: _startTime!,
        endTime: _endTime!,
        connectorType: _selectedConnector!,
      ));
    }
  }

  String _fmt(DateTime dt) => '${dt.day}/${dt.month}/${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
