import 'package:flutter/material.dart';

import '../data/user_data.dart';
import '../data/reservation_data.dart';
import '../database/database_helper.dart';
import 'doctor_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
  }

  class _DashboardScreenState extends State<DashboardScreen> {
    Map<String, Object?>? reservasiTerdekat;
    bool isLoadingReservasi = true;

    @override
    void initState() {
      super.initState();
      loadReservasiTerdekat();
    }

    Future<void> loadReservasiTerdekat() async {
      try {
        final db = await DatabaseHelper.instance.database;

        final data = await db.query(
          'reservations',
          where: 'status = ?',
          whereArgs: ['Dikonfirmasi'],
          orderBy: 'id DESC',
          limit: 1,
        );
        
        if (!mounted) return;

        setState(() {
          reservasiTerdekat = data.isEmpty ? null : data.first;
          isLoadingReservasi = false;
        });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          isLoadingReservasi = false;
        });
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(

      backgroundColor: const Color(0xFFFFF5F5),

      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("DentalCare"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            padding: const EdgeInsets.only(right: 16),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  if (ReservationData.reservations.isEmpty) {
                    return AlertDialog(
                      title: const Text("Notifikasi"),
                      content: const Text(
                        "Belum ada notifikasi.",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Tutup",
                            style: TextStyle(
                              color: Color(0xFFC62828),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final reservasi = ReservationData.reservations.last;

                  return AlertDialog(
                    title: const Text("Notifikasi"),
                    content: Text(
                      "Reservasi Anda dengan ${reservasi.dokter} "
                      "untuk ${reservasi.layanan} telah dikonfirmasi.\n\n"
                      "Tanggal: ${reservasi.tanggal}\n"
                      "Jam: ${reservasi.jam}",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Tutup",
                          style: TextStyle(
                            color: Color(0xFFC62828),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Halo, ${UserData.nama} 👋",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFFC62828),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              "Mau melakukan apa hari ini?",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_month),
                label: const Text("Buat Reservasi"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Layanan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: const [
                ServiceCard(
                  icon: Icons.medical_services,
                  title: "Pemeriksaan",
                  description:
                      "Pemeriksaan kondisi gigi dan mulut untuk mengetahui kesehatan gigi.",
                ),
                ServiceCard(
                  icon: Icons.cleaning_services,
                  title: "Scaling",
                  description:
                      "Pembersihan plak dan karang gigi untuk membantu menjaga kebersihan gigi.",
                ),
                ServiceCard(
                  icon: Icons.healing,
                  title: "Tambal Gigi",
                  description:
                      "Perawatan gigi berlubang dengan menutup bagian gigi yang rusak.",
                ),
                ServiceCard(
                  icon: Icons.remove_circle_outline,
                  title: "Cabut Gigi",
                  description:
                      "Tindakan pencabutan gigi yang sudah tidak dapat dipertahankan.",
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Reservasi Terdekat",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),
            isLoadingReservasi
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFC62828),
                    ),
                  )
                : reservasiTerdekat == null
                    ? const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            "Belum ada reservasi.",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      )
                    : Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reservasiTerdekat!['dokter'] as String,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                reservasiTerdekat!['layanan'] as String,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "${reservasiTerdekat!['tanggal']} • "
                                "${reservasiTerdekat!['jam']}",
                              ),
                              const SizedBox(height: 10),
                              Chip(
                                label: Text(
                                  reservasiTerdekat!['status'] as String,
                                ),
                                backgroundColor: const Color(0xFFFFCDD2),
                              ),
                            ],
                          ),
                        ),
                      ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFFC62828),

        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HistoryScreen(),
              ),
            );
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Reservasi",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Row(
                  children: [
                    Icon(
                      icon,
                      color: const Color(0xFFC62828),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(title),
                    ),
                  ],
                ),
                content: Text(description),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Tutup",
                      style: TextStyle(
                        color: Color(0xFFC62828),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: const Color(0xFFC62828),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}