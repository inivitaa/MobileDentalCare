import 'package:flutter/material.dart';
import '../data/user_data.dart';
import '../database/database_helper.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController hpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController konfirmasiPasswordController =
      TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: const Text("Registrasi"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFC62828),
                child: Icon(
                  Icons.medical_services,
                  color: Colors.white,
                  size: 40,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                "Buat Akun DentalCare",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFC62828),
                ),
              ),

              const SizedBox(height: 30),

              // Nama
              TextField(
                controller: namaController,
                decoration: inputDecoration(
                  "Nama Lengkap",
                  Icons.person_outline,
                ),
              ),

              const SizedBox(height: 18),

              // Email
              TextField(
                controller: emailController,
                decoration: inputDecoration(
                  "Email",
                  Icons.email_outlined,
                ),
              ),

              const SizedBox(height: 18),

              // Nomor HP
              TextField(
                controller: hpController,
                keyboardType: TextInputType.phone,
                decoration: inputDecoration(
                  "Nomor HP",
                  Icons.phone_outlined,
                ),
              ),

              const SizedBox(height: 18),

              // Password
              TextField(
                controller: passwordController,
                obscureText: hidePassword,
                decoration: inputDecoration(
                  "Password",
                  Icons.lock_outline,
                ).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Konfirmasi Password
              TextField(
                controller: konfirmasiPasswordController,
                obscureText: hideConfirmPassword,
                decoration: inputDecoration(
                  "Konfirmasi Password",
                  Icons.lock_outline,
                ).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        hideConfirmPassword = !hideConfirmPassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (namaController.text.trim().isEmpty ||
                        emailController.text.trim().isEmpty ||
                        hpController.text.trim().isEmpty ||
                        passwordController.text.isEmpty ||
                        konfirmasiPasswordController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Semua data harus diisi."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    if (passwordController.text !=
                        konfirmasiPasswordController.text) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Konfirmasi password tidak sama."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(context);

                    try {
                      final db = await DatabaseHelper.instance.database;

                      await db.insert('users', {
                        'nama': namaController.text.trim(),
                        'email': emailController.text.trim(),
                        'noHp': hpController.text.trim(),
                        'password': passwordController.text,
                      });

                      if (!mounted) return;

                      // Tetap simpan di UserData agar alur lama tidak langsung berubah.
                      UserData.nama = namaController.text.trim();
                      UserData.email = emailController.text.trim();
                      UserData.noHp = hpController.text.trim();
                      UserData.password = passwordController.text;

                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text("Registrasi berhasil!"),
                          backgroundColor: Color(0xFFC62828),
                        ),
                      );

                      navigator.pop();
                    } catch (e) {
                      if (!mounted) return;

                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Registrasi gagal. Email mungkin sudah terdaftar.",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Daftar",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFFC62828)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }
}