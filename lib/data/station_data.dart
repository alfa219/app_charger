import '../models/station.dart';

class StationData {
  static List<Station> getSampleStations() {
    return const [
      Station(
        id: 'st_001',
        name: 'EV Hub Malioboro',
        address: 'Jl. Malioboro No. 12, Yogyakarta',
        latitude: -7.7928,
        longitude: 110.3653,
        rating: 4.8,
        totalSlot: 6,
        availableSlot: 3,
        connectorTypes: ['CCS2', 'CHAdeMO', 'Type 2'],
        pricePerKwh: 2500,
      ),
      Station(
        id: 'st_002',
        name: 'Charge Point Sleman',
        address: 'Jl. Magelang KM 7, Sleman',
        latitude: -7.7264,
        longitude: 110.3586,
        rating: 4.5,
        totalSlot: 4,
        availableSlot: 4,
        connectorTypes: ['CCS2', 'Type 2'],
        pricePerKwh: 2200,
      ),
      Station(
        id: 'st_003',
        name: 'Green Volt Bantul',
        address: 'Jl. Parangtritis KM 5, Bantul',
        latitude: -7.8744,
        longitude: 110.3284,
        rating: 4.3,
        totalSlot: 3,
        availableSlot: 0,
        connectorTypes: ['Type 2'],
        pricePerKwh: 2000,
      ),
      Station(
        id: 'st_004',
        name: 'FastCharge UGM',
        address: 'Jl. Kaliurang KM 3, Yogyakarta',
        latitude: -7.7700,
        longitude: 110.3773,
        rating: 4.9,
        totalSlot: 8,
        availableSlot: 5,
        connectorTypes: ['CCS2', 'CHAdeMO', 'Type 2', 'GB/T'],
        pricePerKwh: 2800,
      ),
      Station(
        id: 'st_005',
        name: 'EV Station Kotagede',
        address: 'Jl. Kemasan No. 3, Kotagede',
        latitude: -7.8290,
        longitude: 110.4064,
        rating: 4.1,
        totalSlot: 2,
        availableSlot: 1,
        connectorTypes: ['Type 2'],
        pricePerKwh: 1900,
      ),
    ];
  }
}
