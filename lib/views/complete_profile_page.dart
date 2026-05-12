import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class CompleteProfilePage extends StatefulWidget {
  final String email;
  final String userId;

  const CompleteProfilePage({super.key, required this.email, required this.userId});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _namaController = TextEditingController();
  final _angkatanController = TextEditingController();
  String _alumniState = 'No';

  static const Color midnightEmerald = Color.fromARGB(255, 10, 99, 71);
  static const Color brushedGold = Color(0xFFD4AF37);

  Future<void> _save() async {
    if (_namaController.text.trim().isEmpty || _angkatanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Nama dan Angkatan harus diisi", style: GoogleFonts.poppins())),
      );
      return;
    }

    try {
      await Supabase.instance.client.from('alumni').insert({
        'email': widget.email,
        'user_id': widget.userId,
        'nama': _namaController.text.trim(),
        'angkatan': int.tryParse(_angkatanController.text.trim()) ?? 0,
        'alumni_state': _alumniState,
        'status': 'Approved',
        'created_at': DateTime.now().toIso8601String(),
      });

      // Sukses → kembali ke MainScreen (landing)
      Navigator.pop(context); // atau pushReplacement ke MainScreen jika perlu
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Profil berhasil dilengkapi!", style: GoogleFonts.poppins())),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal simpan: $e", style: GoogleFonts.poppins())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Lengkapi Profil Alumni", style: GoogleFonts.poppins()),
        backgroundColor: midnightEmerald,
        foregroundColor: brushedGold,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Email: ${widget.email}", style: GoogleFonts.poppins(fontSize: 16)),
            const SizedBox(height: 20),
            TextField(
              controller: _namaController,
              decoration: InputDecoration(
                labelText: "Nama Lengkap",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _angkatanController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Angkatan (Tahun)",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            Text("Status Keanggotaan", style: GoogleFonts.poppins()),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: Text("Alumni Aktif", style: GoogleFonts.poppins()),
                    value: 'Yes',
                    groupValue: _alumniState,
                    onChanged: (val) => setState(() => _alumniState = val!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: Text("Bukan Alumni Aktif", style: GoogleFonts.poppins()),
                    value: 'No',
                    groupValue: _alumniState,
                    onChanged: (val) => setState(() => _alumniState = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: brushedGold,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: Text("SIMPAN & LANJUT", style: GoogleFonts.poppins(color: midnightEmerald, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}