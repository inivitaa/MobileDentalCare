class Reservation {
  final String dokter;
  final String layanan;
  final String tanggal;
  final String jam;
  final String status;

  Reservation({
    required this.dokter,
    required this.layanan,
    required this.tanggal,
    required this.jam,
    required this.status,
  });
}

class ReservationData {
  static List<Reservation> reservations = [];
}