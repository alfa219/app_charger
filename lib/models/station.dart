class Station {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final int totalSlot;
  final int availableSlot;
  final List<String> connectorTypes;
  final double pricePerKwh;

  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.totalSlot,
    required this.availableSlot,
    required this.connectorTypes,
    required this.pricePerKwh,
  });

  bool get isAvailable => availableSlot > 0;

  double get occupancyRate =>
      totalSlot == 0 ? 0 : (totalSlot - availableSlot) / totalSlot;
}
