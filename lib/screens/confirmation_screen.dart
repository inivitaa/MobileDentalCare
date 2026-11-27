import 'package:flutter/material.dart';
import 'success_screen.dart';
import '../data/reservation_data.dart';
import '../database/database_helper.dart';

class ConfirmationScreen extends StatelessWidget {
  final String dokter;
  final String layanan;
  final String tanggal;
  final String jam;

  const ConfirmationScreen({
    super.key,
    required this.dokter,
    required this.layanan,
    required this.tanggal,
    required this.jam,
  });

  String getHarga() {
    switch (layanan) {
      case "Pemeriksaan Gigi":
        return "Rp50.000";
      case "Scaling":
        return "Rp150.000";
      case "Tambal Gigi":
        return "Rp200.000";
      case "Cabut Gigi":
        return "Rp150.000";
      default:
        return "Rp0";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),

      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("Konfirmasi Reservasi"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Ringkasan Reservasi",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC62828),
                      ),
                    ),

                    const SizedBox(height: 20),

                    ListTile(
                      leading: const Icon(
                        Icons.person, 
                        color: Color(0xFFC62828)
                        ),
                      title: const Text("Dokter"),
                      subtitle: Text(dokter),
                    ),

                    const Divider(),

                    ListTile(
                      leading: const Icon(
                        Icons.medical_services,
                          color: Color(0xFFC62828)
                          ),
                      title: const Text("Layanan"),
                      subtitle: Text(layanan),
                    ),

                    const Divider(),

                    ListTile(
                      leading: const Icon(Icons.calendar_today,
                          color: Color(0xFFC62828)),
                      title: const Text("Tanggal"),
                      subtitle: Text(tanggal),
                    ),

                    const Divider(),

                    ListTile(
                      leading: const Icon(Icons.access_time,
                          color: Color(0xFFC62828)),
                      title: const Text("Jam"),
                      subtitle: Text(jam),
                    ),

                    const Divider(),

                    ListTile(
                      leading: Icon(Icons.payments,
                          color: Color(0xFFC62828)),
                      title: Text("Biaya"),
                      subtitle: Text(getHarga()),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(                   
              onPressed: () async {
                try {
                  final db = await DatabaseHelper.instance.database;
              
                  final jadwalSudahDipakai = await db.query(
                    'reservations',
                    columns: ['id'],
                    where: 'dokter = ? AND tanggal = ? AND jam = ? AND status = ?',
                    whereArgs: [
                      dokter,
                      tanggal,
                      jam,
                      'Dikonfirmasi',
                    ],
                    limit: 1,
                  );

                  if (jadwalSudahDipakai.isNotEmpty) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Jadwal ini sudah dipesan. Silakan pilih jam lain.',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );

                    return;
                  }


                  // Buat nomor antrean berdasarkan jumlah reservasi di database.
                  final hasil = await db.rawQuery(
                    'SELECT MAX(id) AS nomor FROM reservations',
                  );

                  final nomorTerakhir = hasil.first['nomor'] as int? ?? 0;
                  final nomorAntrian = 'A-${11 + nomorTerakhir}';

                  await db.insert('reservations', {
                    'dokter': dokter,
                    'layanan': layanan,
                    'tanggal': tanggal,
                    'jam': jam,
                    'status': 'Dikonfirmasi',
                    'nomor_antrian': nomorAntrian,
                    'harga': getHarga(),
                  });

                  if (!context.mounted) return;

                  ReservationData.reservations.add(
                    Reservation(
                      dokter: dokter,
                      layanan: layanan,
                      tanggal: tanggal,
                      jam: jam,
                      status: 'Dikonfirmasi',
                    ),
                  );

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SuccessScreen(
                        nomorAntrian: nomorAntrian,
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reservasi gagal disimpan. Silakan coba lagi.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },


                icon: const Icon(Icons.check_circle),
                label: const Text("Konfirmasi Reservasi"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}