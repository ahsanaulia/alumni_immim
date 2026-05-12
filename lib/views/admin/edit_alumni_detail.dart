import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HalamanEditAlumniDetail extends StatefulWidget {
  final Map<String, dynamic> alumniData;
  const HalamanEditAlumniDetail({super.key, required this.alumniData});

  @override
  State<HalamanEditAlumniDetail> createState() => _HalamanEditAlumniDetailState();
}

class _HalamanEditAlumniDetailState extends State<HalamanEditAlumniDetail> {
  final _supabase = Supabase.instance.client;
  late Map<String, TextEditingController> _controllers;
  
  // Variabel untuk menyimpan nilai dropdown/status yang tidak pakai TextField
  late String _selectedStatus;
  late String _selectedAlumniState;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi Status dan Alumni State
    _selectedStatus = (widget.alumniData['status'] ?? 'Pending').toString();
    _selectedAlumniState = (widget.alumniData['alumni_state'] ?? 'yes').toString().toLowerCase();

    _controllers = {
      'nama': TextEditingController(text: (widget.alumniData['nama'] ?? '').toString()),
      'gelar': TextEditingController(text: (widget.alumniData['gelar'] ?? '').toString()),
      'panggilan': TextEditingController(text: (widget.alumniData['panggilan'] ?? '').toString()),
      'whatsapp': TextEditingController(text: (widget.alumniData['whatsapp'] ?? '').toString()),
      'email': TextEditingController(text: (widget.alumniData['email'] ?? '').toString()),
      'hobi': TextEditingController(text: (widget.alumniData['hobi'] ?? '').toString()),
      'kategoriprofesi': TextEditingController(text: (widget.alumniData['kategoriprofesi'] ?? '').toString()),
      'profesi': TextEditingController(text: (widget.alumniData['profesi'] ?? '').toString()),
      'kota': TextEditingController(text: (widget.alumniData['kota'] ?? '').toString()),
      'kabupatenasal': TextEditingController(text: (widget.alumniData['kabupatenasal'] ?? '').toString()),
      'negara': TextEditingController(text: (widget.alumniData['negara'] ?? '').toString()),
      'alamat': TextEditingController(text: (widget.alumniData['alamat'] ?? '').toString()),
    };
  }

  Future<void> _save() async {
    try {
      // 1. Ambil data dari controllers
      final Map<String, dynamic> updates = _controllers.map((key, ctrl) => MapEntry(key, ctrl.text.trim()));
      
      // 2. Tambahkan data validasi admin ke dalam map updates
      updates['status'] = _selectedStatus;
      updates['alumni_state'] = _selectedAlumniState;
      // is_admin sengaja tidak dimasukkan di sini agar tidak bisa diubah lewat form ini

      await _supabase.from('alumni').update(updates).eq('id', widget.alumniData['id']);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data Berhasil Disimpan")));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 26, 11),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 10, 99, 71),
        title: Text("EDIT DETAIL ALUMNI", style: GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save, color: Color(0xFFD4AF37)))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionTitle("Status Validasi Admin"),
          _buildDropdownField("Status Approval", _selectedStatus, ['Pending', 'Approved', 'Rejected'], (val) {
            setState(() => _selectedStatus = val!);
          }),
          _buildDropdownField("Alumni State", _selectedAlumniState, ['yes', 'no'], (val) {
            setState(() => _selectedAlumniState = val!);
          }),
          
          const SizedBox(height: 20),
          _buildSectionTitle("Biodata Lengkap"),
          _buildField("Nama Lengkap", 'nama'),
          _buildField("Gelar", 'gelar'),
          _buildField("Panggilan", 'panggilan'),
          _buildField("WhatsApp", 'whatsapp'),
          _buildField("Email", 'email'),
          _buildField("Kategori Profesi", 'kategoriprofesi'),
          _buildField("Pekerjaan", 'profesi'),
          _buildField("Kota Sekarang", 'kota'),
          _buildField("Asal Kota Santri", 'kabupatenasal'),
          _buildField("Hobi", 'hobi'),
          _buildField("Alamat Lengkap", 'alamat', maxLines: 3),
          
          const SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37), 
              padding: const EdgeInsets.all(15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: _save,
            child: const Text("SIMPAN SEMUA PERUBAHAN", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  Widget _buildField(String label, String key, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: _controllers[key],
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white10)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD4AF37))),
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items, Function(String?) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color.fromARGB(255, 10, 99, 71),
          style: const TextStyle(color: Colors.white),
          items: items.map((String val) {
            return DropdownMenuItem<String>(
              value: val,
              child: Text("$label: ${val.toUpperCase()}"),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}