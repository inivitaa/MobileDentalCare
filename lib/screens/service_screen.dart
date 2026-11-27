import 'package:flutter/material.dart';
import 'reservation_screen.dart';

class ServiceScreen extends StatelessWidget {
  final String dokter;

  const ServiceScreen({
    super.key,
    required this.dokter,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),

      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("Pilih Layanan"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          ServiceCard(
            dokter: dokter,
            icon: Icons.medical_services,
            layanan: "Pemeriksaan Gigi",
            deskripsi: "Pemeriksaan kondisi gigi secara umum.",
            harga: "Rp50.000",
          ),

          SizedBox(height: 15),

          ServiceCard(
            dokter: dokter,
            icon: Icons.cleaning_services,
            layanan: "Scaling",
            deskripsi: "Pembersihan karang gigi.",
            harga: "Rp150.000",
          ),

          SizedBox(height: 15),

          ServiceCard(
            dokter: dokter,
            icon: Icons.healing,
            layanan: "Tambal Gigi",
            deskripsi: "Perawatan gigi berlubang.",
            harga: "Rp200.000",
          ),

          SizedBox(height: 15),

          ServiceCard(
            dokter: dokter,
            icon: Icons.remove_circle_outline,
            layanan: "Cabut Gigi",
            deskripsi: "Pencabutan gigi sesuai pemeriksaan dokter.",
            harga: "Rp150.000",
          ),
        ],
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final String dokter;
  final IconData icon;
  final String layanan;
  final String deskripsi;
  final String harga;

  const ServiceCard({
    super.key,
    required this.dokter,
    required this.icon,
    required this.layanan,
    required this.deskripsi,
    required this.harga,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFFFCDD2),
                  child: Icon(
                    icon,
                    color: const Color(0xFFC62828),
                    size: 30,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        layanan,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC62828),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        deskripsi,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Text(
              harga,
              style: const TextStyle(
                color: Color(0xFFC62828),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReservationScreen(
                        dokter: dokter,
                        layanan: layanan,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Pilih"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}