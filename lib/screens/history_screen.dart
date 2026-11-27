
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, Object?>> reservations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> loadReservations() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final data = await db.query(
        'reservations',
        orderBy: 'id DESC',
      );

      if (!mounted) return;

      setState(() {
        reservations = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat riwayat reservasi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  Future<void> cancelReservation(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Reservasi?'),
        content: const Text(
          'Apakah kamu yakin ingin membatalkan reservasi ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      final db = await DatabaseHelper.instance.database;

      await db.update(
        'reservations',
        {'status': 'Dibatalkan'},
        where: 'id = ?',
        whereArgs: [id],
      );

      await loadReservations();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservasi berhasil dibatalkan.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membatalkan reservasi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  Future<void> completeReservation(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Selesaikan Reservasi?'),
        content: const Text(
          'Apakah kamu yakin ingin menandai reservasi ini sebagai selesai?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Selesai'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      final db = await DatabaseHelper.instance.database;

      await db.update(
        'reservations',
        {'status': 'Selesai'},
        where: 'id = ? AND status = ?',
        whereArgs: [id, 'Dikonfirmasi'],
      );

      await loadReservations();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservasi berhasil ditandai selesai.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyelesaikan reservasi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("Riwayat Reservasi"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFC62828),
              ),
            )
          : reservations.isEmpty
              ? const Center(
                  child: Text(
                    "Belum ada reservasi.",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: reservations.length,
                  itemBuilder: (context, index) {
                    final reservasi = reservations[index];
                    
                    return ReservationCard(
                      id: reservasi['id'] as int,
                      dokter: reservasi['dokter'] as String,
                      layanan: reservasi['layanan'] as String,
                      tanggal: reservasi['tanggal'] as String,
                      jam: reservasi['jam'] as String,
                      status: reservasi['status'] as String,
                      nomorAntrian: reservasi['nomor_antrian'] as String? ?? '-',
                      harga: reservasi['harga'] as String? ?? '-',
                      onCancel: () => cancelReservation(reservasi['id'] as int),
                      onComplete: () => completeReservation(reservasi['id'] as int),
                      statusColor: reservasi['status'] == 'Selesai'
                          ? Colors.green
                          : reservasi['status'] == 'Dibatalkan'
                              ? Colors.red
                              : Colors.blue,
                    );

                  },
                ),
    );
  }
}

class ReservationCard extends StatelessWidget {
  final int id;
  final VoidCallback onCancel;
  final VoidCallback onComplete;
  final String dokter;
  final String layanan;
  final String tanggal;
  final String jam;
  final String status;
  final String nomorAntrian;
  final String harga;
  final Color statusColor;


  const ReservationCard({
    super.key,
    required this.id,
    required this.onCancel,
    required this.onComplete,
    required this.dokter,
    required this.layanan,
    required this.tanggal,
    required this.jam,
    required this.status,
    required this.nomorAntrian,
    required this.harga,
    required this.statusColor,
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
                  radius: 25,
                  backgroundColor: Color(0xFFFFCDD2),
                  child: Icon(
                    Icons.medical_services,
                    color: Color(0xFFC62828),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dokter,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC62828),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              layanan,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: Color(0xFFC62828),
                ),
                const SizedBox(width: 8),
                Text(tanggal),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 18,
                  color: Color(0xFFC62828),
                ),
                const SizedBox(width: 8),
                Text(jam),
              ],
            ),
            
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.confirmation_number,
                  size: 18,
                  color: Color(0xFFC62828),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Nomor Antrean: ',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  nomorAntrian,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFC62828),
                  ),
                ),
              ],
            ),

            
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.payments,
                  size: 18,
                  color: Color(0xFFC62828),
                ),
                const SizedBox(width: 8),
                const Text('Total Harga: '),
                Text(
                  harga,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFC62828),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Align(
              alignment: Alignment.centerRight,
              child: Chip(
                backgroundColor: statusColor.withValues(alpha: 0.15),
                label: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            
            if (status == 'Dikonfirmasi') ...[
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => onComplete(),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Tandai Selesai'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Batalkan Reservasi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC62828),
                    side: const BorderSide(
                      color: Color(0xFFC62828),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],

          ],
        ),
      ),
    );
  }
}
