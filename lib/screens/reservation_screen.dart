import 'package:flutter/material.dart';
import 'confirmation_screen.dart';
import '../database/database_helper.dart';

class ReservationScreen extends StatefulWidget {
  final String dokter;
  final String layanan;

  const ReservationScreen({
    super.key,
    required this.dokter,
    required this.layanan,
  });

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {

  DateTime getInitialDate() {
    DateTime date = DateTime.now();

    while (true) {
      final hari = date.weekday;

      if (widget.dokter == "drg. Aulia Putri" &&
          hari >= 1 &&
          hari <= 4) {
        return date;
      }

      if (widget.dokter == "drg. Budi Santoso" &&
          hari >= 2 &&
          hari <= 5) {
        return date;
      }

      if (widget.dokter == "drg. Citra Lestari" &&
          hari >= 1 &&
          hari <= 3) {
        return date;
      }

      date = date.add(const Duration(days: 1));
    }
  }

  
  String selectedDate = "";
  String selectedTime = "";

  Set<String> bookedTimeSlots = {};
  bool isLoadingSlots = false;

  
  Future<void> loadBookedTimeSlots(String date) async {
    setState(() {
      isLoadingSlots = true;
      bookedTimeSlots = {};
      selectedTime = "";
    });

    try {
      final db = await DatabaseHelper.instance.database;

      final data = await db.query(
        'reservations',
        columns: ['jam'],
        where: 'dokter = ? AND tanggal = ? AND status = ?',
        whereArgs: [widget.dokter, date, 'Dikonfirmasi'],
      );

      if (!mounted) return;

      setState(() {
        bookedTimeSlots = data
            .map((row) => row['jam'] as String)
            .toSet();
        isLoadingSlots = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingSlots = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat jadwal reservasi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  List<String> getTimeSlots() {
    if (widget.dokter == "drg. Aulia Putri") {
      return [
        "09:00",
        "10:00",
        "11:00",
        "13:00",
        "14:00",
        "15:00",
      ];
    }

    if (widget.dokter == "drg. Budi Santoso") {
      return [
        "10:00",
        "11:00",
        "13:00",
        "14:00",
        "15:00",
        "16:00",
      ];
    }

    if (widget.dokter == "drg. Citra Lestari") {
      return [
        "09:00",
        "10:00",
        "11:00",
        "13:00",
        "14:00",
      ];
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("Reservasi"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Pilih Tanggal",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: getInitialDate(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                    selectableDayPredicate: (date) {
                      // Senin = 1, Selasa = 2, ... Minggu = 7
                      final hari = date.weekday;

                      if (widget.dokter == "drg. Aulia Putri") {
                        // Senin - Kamis
                        return hari >= 1 && hari <= 4;
                      }

                      if (widget.dokter == "drg. Budi Santoso") {
                        // Selasa - Jumat
                        return hari >= 2 && hari <= 5;
                      }

                      if (widget.dokter == "drg. Citra Lestari") {
                        // Senin - Rabu
                        return hari >= 1 && hari <= 3;
                      }

                      return false;
                    },
                  );
        
                  if (pickedDate != null) {
                    final date =
                        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";

                    setState(() {
                      selectedDate = date;
                    });

                    await loadBookedTimeSlots(date);
                  }

                },
                child: Text(
                  selectedDate.isEmpty
                      ? "Pilih Tanggal"
                      : selectedDate,
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Pilih Jam",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (selectedDate.isEmpty)
              const Text(
                "Pilih tanggal terlebih dahulu untuk melihat jam tersedia.",
                style: TextStyle(color: Colors.black54),
              )
            else if (isLoadingSlots)
              const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFC62828),
                ),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: getTimeSlots().map((time) {
                  final isBooked = bookedTimeSlots.contains(time);

                  return ChoiceChip(
                    label: Text(
                      isBooked ? "$time (Penuh)" : time,
                    ),
                    selected: selectedTime == time,
                    onSelected: isBooked
                        ? null
                        : (value) {
                            setState(() {
                              selectedTime = value ? time : "";
                            });
                          },
                  );
                }).toList(),
              ),


            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: (selectedDate.isEmpty || selectedTime.isEmpty)
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ConfirmationScreen(
                              dokter: widget.dokter,
                              layanan: widget.layanan,
                              tanggal: selectedDate,
                              jam: selectedTime,
                            ),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                ),
                child: const Text(
                  "Lanjut",
                  style: TextStyle(
                    color: Colors.white,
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