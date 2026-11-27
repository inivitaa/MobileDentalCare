import 'package:flutter/material.dart';
import 'service_screen.dart';

class DoctorScreen extends StatelessWidget {
  const DoctorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),

      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("Daftar Dokter"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          DoctorCard(
            nama: "drg. Aulia Putri",
            spesialis: "Dokter Gigi Umum",
            jadwal: "Senin - Kamis • 09.00 - 15.00",
          ),

          SizedBox(height: 15),

          DoctorCard(
            nama: "drg. Budi Santoso",
            spesialis: "Dokter Gigi Umum",
            jadwal: "Selasa - Jumat • 10.00 - 16.00",
          ),

          SizedBox(height: 15),

          DoctorCard(
            nama: "drg. Citra Lestari",
            spesialis: "Dokter Gigi Anak",
            jadwal: "Senin - Rabu • 09.00 - 14.00",
          ),
        ],
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  final String nama;
  final String spesialis;
  final String jadwal;

  const DoctorCard({
    super.key,
    required this.nama,
    required this.spesialis,
    required this.jadwal,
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
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFFFCDD2),
                  child: Icon(
                    Icons.person,
                    color: Color(0xFFC62828),
                    size: 30,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC62828),
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        spesialis,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: Color(0xFFC62828),
                  size: 20,
                ),

                const SizedBox(width: 8),

                Text(jadwal),
              ],
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ServiceScreen(
                        dokter: nama,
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