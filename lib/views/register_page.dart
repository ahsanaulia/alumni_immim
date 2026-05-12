import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _namaController = TextEditingController();
  final _angkatanController = TextEditingController();
  
  String _alumniState = 'No'; // Default bukan alumni / Umum
  bool _isLoading = false;
  // State untuk kontrol visibilitas password
  bool _obscurePassword = true;

  static const Color darkGreenIAPIM = Color.fromARGB(255, 9, 26, 11);

  Future<void> _handleRegister() async {
    if (_emailController.text.isEmpty || 
        _passwordController.text.isEmpty || 
        _namaController.text.isEmpty) {
      _showSnackBar("Mohon isi semua bidang utama", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final AuthResponse res = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final String? uid = res.user?.id;

      if (uid != null) {
        await Supabase.instance.client.from('alumni').insert({
          'user_id': uid, 
          'email': _emailController.text.trim(),
          'nama': _namaController.text.trim(),
          'angkatan': int.tryParse(_angkatanController.text.trim()) ?? 0,
          'alumni_state': _alumniState,
          'status': 'Pending', 
        });

        if (mounted) {
          _showSuccessDialog(Theme.of(context).primaryColor);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar("Registrasi Gagal: ${e.toString()}", Colors.red);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()), 
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog(Color themeColor) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: darkGreenIAPIM,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Pendaftaran Terkirim", 
          style: GoogleFonts.poppins(color: themeColor, fontWeight: FontWeight.bold)
        ),
        content: Text(
          "Akun Anda berhasil dibuat dengan status 'Pending'.\n\nAdmin akan memverifikasi data Anda. Mohon cek secara berkala.",
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: themeColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text("Mengerti", style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: darkGreenIAPIM,
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        iconTheme: const IconThemeData(color: Colors.white)
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            Center(
              child: Image.asset(
                'assets/image/logoiapim.png',
                width: 180,
                height: 180,
                fit: BoxFit.contain,
              ),
            ),

            Text(
              "Daftar Akun Baru", 
              style: GoogleFonts.poppins(
                color: Colors.white, 
                fontSize: 24, 
                fontWeight: FontWeight.bold
              )
            ),
            
            const SizedBox(height: 30),
            _buildTextField(_namaController, "Nama Lengkap", Icons.person, themeColor),
            const SizedBox(height: 15),
            _buildTextField(_emailController, "Email", Icons.email, themeColor),
            const SizedBox(height: 15),
            _buildTextField(_angkatanController, "Tahun Lulus (Contoh: 2010)", Icons.calendar_today, themeColor, isNumber: true),
            
            const SizedBox(height: 20),
            
            // --- BAGIAN RADIO BUTTON STATUS ---
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  "Status Keanggotaan",
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildRadioOption("Alumni", "Yes", themeColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildRadioOption("Umum", "No", themeColor),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            // Menggunakan state _obscurePassword untuk kolom Password
            _buildTextField(
              _passwordController, 
              "Password", 
              Icons.lock, 
              themeColor, 
              isObscure: _obscurePassword,
              showToggle: true, // Menampilkan tombol mata
            ),
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor, 
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.black) 
                : Text(
                    "DAFTAR SEKARANG", 
                    style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold)
                  ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk Radio Button kustom
  Widget _buildRadioOption(String label, String value, Color themeColor) {
    bool isSelected = _alumniState == value;
    return GestureDetector(
      onTap: () => setState(() => _alumniState = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? themeColor.withValues(alpha:0.15) : Colors.white.withValues(alpha:0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? themeColor : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected ? themeColor : Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper diperbarui dengan parameter showToggle
  Widget _buildTextField(
    TextEditingController controller, 
    String label, 
    IconData icon, 
    Color themeColor, {
    bool isNumber = false, 
    bool isObscure = false,
    bool showToggle = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      obscureText: isObscure,
      style: GoogleFonts.poppins(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
        prefixIcon: Icon(icon, color: themeColor),
        // Tambahkan suffixIcon jika showToggle true
        suffixIcon: showToggle ? IconButton(
          icon: Icon(
            isObscure ? Icons.visibility_off : Icons.visibility,
            color: Colors.white70,
            size: 20,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ) : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha:0.05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), 
          borderSide: const BorderSide(color: Colors.white24)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), 
          borderSide: BorderSide(color: themeColor)
        ),
      ),
    );
  }
}