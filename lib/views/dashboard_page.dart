// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../models/alumni_model.dart';
// import 'alumni_detail_page.dart';
// import 'login_page.dart';

// class DashboardPage extends StatefulWidget {
//   final User? user;
//   final VoidCallback? onLogoutSuccess;
//   final VoidCallback? onBack;

//   const DashboardPage({
//     super.key,
//     this.user,
//     this.onLogoutSuccess,
//     this.onBack,
//   });

//   @override
//   State<DashboardPage> createState() => _DashboardPageState();
// }

// class _DashboardPageState extends State<DashboardPage> {
//   final _supabase = Supabase.instance.client;
//   bool _isLoading = true;
//   List<Alumni> _allAlumni = [];
//   List<Alumni> _filteredAlumni = [];

//   String _queryNama = "";
//   String _queryAngkatan = "";
//   String _selectedProfesi = "Semua";

//   // --- PALET WARNA IAPIM PREMIUM ---
//   static const Color deepEmerald = Color(0xFF064439);
//   static const Color royalGold = Color(0xFFC5A059);
//   static const Color warmCream = Color(0xFFF9F8F4);
//   static const Color surfaceWhite = Colors.white;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAlumniData();
//   }

//   Future<void> _fetchAlumniData() async {
//     try {
//       // Logic: Urutkan dari angkatan paling lama, kemudian berdasarkan nomor_alumni (ID Alumni)
//       final data = await _supabase
//           .from('alumni')
//           .select()
//           .order('angkatan', ascending: true)
//           .order('nomor_alumni', ascending: true);

//       final list = (data as List).map((e) => Alumni.fromMap(e)).toList();

//       if (!mounted) return;
//       setState(() {
//         _allAlumni = list;
//         _filteredAlumni = list;
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   void _runFilter() {
//     setState(() {
//       _filteredAlumni = _allAlumni.where((alumni) {
//         final matchesNama = alumni.nama.toLowerCase().contains(
//           _queryNama.toLowerCase(),
//         );
//         final matchesAngkatan =
//             _queryAngkatan.isEmpty ||
//             alumni.angkatan.toString().contains(_queryAngkatan);
//         final matchesProfesi =
//             _selectedProfesi == "Semua" ||
//             alumni.kategoriprofesi == _selectedProfesi;
//         return matchesNama && matchesAngkatan && matchesProfesi;
//       }).toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     bool isWide = MediaQuery.of(context).size.width > 900;

//     return Scaffold(
//       backgroundColor: warmCream,
//       appBar: AppBar(
//         backgroundColor: surfaceWhite,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios_new,
//             color: deepEmerald,
//             size: 20,
//           ),
//           onPressed: widget.onBack ?? () => Navigator.pop(context),
//         ),
//         title: Row(
//           children: [
//             Image.asset(
//               'assets/image/logoiapim.png',
//               height: 40,
//               errorBuilder: (c, e, s) =>
//                   const Icon(Icons.account_balance, color: royalGold),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 "DASHBOARD DATABASE ALUMNI",
//                 overflow: TextOverflow.ellipsis,
//                 style: GoogleFonts.poppins(
//                   color: const Color.fromARGB(255, 22, 22, 22),
//                   fontWeight: FontWeight.bold,
//                   fontSize: isWide ? 18 : 14,
//                   letterSpacing: 1.1,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           if (widget.user != null)
//             IconButton(
//               icon: const Icon(
//                 Icons.logout_rounded,
//                 color: Color.fromARGB(255, 78, 78, 78),
//                 size: 22,
//               ),
//               onPressed: widget.onLogoutSuccess,
//             ),
//           const SizedBox(width: 10),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: deepEmerald))
//           : CustomScrollView(
//               slivers: [
//                 SliverToBoxAdapter(child: _buildHeroStats(isWide)),
//                 SliverToBoxAdapter(child: _buildFilterPanel(isWide)),
//                 SliverPadding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: isWide ? 40 : 15,
//                     vertical: 25,
//                   ),
//                   sliver: _buildResponsiveData(isWide),
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _buildHeroStats(bool isWide) {
//     return Container(
//       padding: EdgeInsets.all(isWide ? 40 : 20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "SEBARAN ANGKATAN",
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.w700,
//               color: deepEmerald.withOpacity(0.6),
//               fontSize: 10,
//               letterSpacing: 2,
//             ),
//           ),
//           const SizedBox(height: 15),
//           Container(
//             height: 220,
//             decoration: BoxDecoration(
//               color: const Color.fromARGB(255, 230, 230, 230),
//               borderRadius: BorderRadius.circular(24),
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color.fromARGB(255, 0, 57, 80).withOpacity(0.06),
//                   blurRadius: 30,
//                   offset: const Offset(0, 10),
//                 ),
//               ],
//             ),
//             padding: const EdgeInsets.fromLTRB(15, 25, 15, 15),
//             child: BarChart(
//               BarChartData(
//                 barGroups: _buildChartGroups(),
//                 borderData: FlBorderData(show: false),
//                 gridData: const FlGridData(show: false),
//                 titlesData: FlTitlesData(
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (value, meta) {
//                         String yearStr = value.toInt().toString();
//                         String label = yearStr.length >= 4
//                             ? yearStr.substring(2)
//                             : yearStr;
//                         return SideTitleWidget(
//                           meta: meta,
//                           space: 10,
//                           child: Text(
//                             label,
//                             style: GoogleFonts.poppins(
//                               fontSize: 9,
//                               color: const Color.fromARGB(
//                                 255,
//                                 1,
//                                 29,
//                                 24,
//                               ).withOpacity(0.3),
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   leftTitles: const AxisTitles(
//                     sideTitles: SideTitles(showTitles: false),
//                   ),
//                   topTitles: const AxisTitles(
//                     sideTitles: SideTitles(showTitles: false),
//                   ),
//                   rightTitles: const AxisTitles(
//                     sideTitles: SideTitles(showTitles: false),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFilterPanel(bool isWide) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20),
//       child: Container(
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: surfaceWhite,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: const Color.fromARGB(255, 0, 56, 3).withOpacity(0.15),
//           ),
//         ),
//         child: Wrap(
//           spacing: 12,
//           runSpacing: 12,
//           children: [
//             SizedBox(
//               width: isWide ? 250 : double.infinity,
//               child: _buildField("Nama Lengkap", (v) {
//                 _queryNama = v;
//                 _runFilter();
//               }, Icons.search),
//             ),
//             SizedBox(
//               width: isWide
//                   ? 140
//                   : (MediaQuery.of(context).size.width / 2) - 32,
//               child: _buildField(
//                 "Angkatan",
//                 (v) {
//                   _queryAngkatan = v;
//                   _runFilter();
//                 },
//                 Icons.school_outlined,
//                 isNumber: true,
//               ),
//             ),
//             SizedBox(
//               width: isWide ? 200 : double.infinity,
//               child: _buildKategoriDropdown(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildField(
//     String hint,
//     Function(String) onChanged,
//     IconData icon, {
//     bool isNumber = false,
//   }) {
//     return TextField(
//       keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//       style: GoogleFonts.poppins(fontSize: 13, color: deepEmerald),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: TextStyle(color: deepEmerald.withOpacity(0.3)),
//         prefixIcon: Icon(
//           icon,
//           size: 18,
//           color: const Color.fromARGB(255, 1, 3, 97),
//         ),
//         filled: true,
//         fillColor: warmCream,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: royalGold, width: 0.5),
//         ),
//       ),
//       onChanged: onChanged,
//     );
//   }

// Widget _buildKategoriDropdown() {
//     List<String> categories = [
//       "Semua",
//       ..._allAlumni.map((e) => e.kategoriprofesi ?? "-").toSet().toList(),
//     ];
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 15),
//           decoration: BoxDecoration(
//             color: warmCream,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: DropdownButtonHideUnderline(
//             child: DropdownButton<String>(
//               value: _selectedProfesi,
//               isExpanded: true,
//               icon: const Icon(
//                 Icons.expand_more_rounded,
//                 color: Color.fromARGB(255, 0, 46, 36),
//               ),
//               style: GoogleFonts.poppins(color: deepEmerald, fontSize: 13),
//               items: categories
//                   .map((c) => DropdownMenuItem(value: c, child: Text(c)))
//                   .toList(),
//               onChanged: (v) {
//                 setState(() {
//                   _selectedProfesi = v!;
//                   _runFilter();
//                 });
//               },
//             ),
//           ),
//         ),
//         // Label kecil di bawah kotak
//         Padding(
//           padding: const EdgeInsets.only(left: 8, top: 4),
//           child: Text(
//             "Kategori Profesi",
//             style: GoogleFonts.poppins(
//               fontSize: 10,
//               fontWeight: FontWeight.w500,
//               color: deepEmerald.withOpacity(0.4), // Warna lebih soft
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildResponsiveData(bool isWide) {
//     if (isWide) {
//       return SliverToBoxAdapter(
//         child: Container(
//           decoration: BoxDecoration(
//             color: surfaceWhite,
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 20),
//             ],
//           ),
//           child: DataTable(
//             headingRowColor: MaterialStateProperty.all(warmCream),
//             columns: _dataColumns(),
//             rows: _filteredAlumni.map((a) => _dataRow(a)).toList(),
//           ),
//         ),
//       );
//     } else {
//       return SliverList(
//         delegate: SliverChildBuilderDelegate(
//           (context, index) => _buildMobileCard(_filteredAlumni[index]),
//           childCount: _filteredAlumni.length,
//         ),
//       );
//     }
//   }

//   List<DataColumn> _dataColumns() {
//     return [
//       DataColumn(
//         label: Text(
//           "ID ALUMNI",
//           style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12),
//         ),
//       ),
//       DataColumn(
//         label: Text(
//           "ANGK.",
//           style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12),
//         ),
//       ),
//       DataColumn(
//         label: Text(
//           "NAMA",
//           style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12),
//         ),
//       ),
//       DataColumn(
//         label: Text(
//           "KATEGORI PROFESI",
//           style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12),
//         ),
//       ),
//       DataColumn(
//         label: Text(
//           "LIHAT DETAIL",
//           style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12),
//         ),
//       ),
//     ];
//   }

//   DataRow _dataRow(Alumni a) {
//     return DataRow(
//       cells: [
//         DataCell(
//           Text(
//             a.nomorAlumni ?? '-',
//             style: GoogleFonts.poppins(
//               // Ganti dari TextStyle(fontFamily: 'Courier') ke Poppins
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//               color: deepEmerald,
//             ),
//           ),
//         ),
//         DataCell(Text(a.angkatan.toString())),
//         DataCell(
//           Text(
//             a.namaLengkap,
//             style: const TextStyle(fontWeight: FontWeight.w600),
//           ),
//         ),
//         DataCell(Text(a.kategoriprofesi ?? '-')),
//         DataCell(
//           TextButton(
//             onPressed: () => _handleDetailAccess(a),
//             child: const Text(
//               "BIODATA",
//               style: TextStyle(
//                 color: royalGold,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 11,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMobileCard(Alumni a) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: surfaceWhite,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//         border: Border.all(color: royalGold.withOpacity(0.05)),
//       ),
//       child: ListTile(
//         contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
//         leading: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               a.angkatan.toString(),
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 10,
//                 color: royalGold,
//               ),
//             ),
//             const Icon(Icons.badge_outlined, color: deepEmerald, size: 20),
//           ],
//         ),
//         title: Text(
//           a.namaLengkap.toUpperCase(),
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w700,
//             fontSize: 10,
//             color: const Color.fromARGB(255, 44, 44, 44),
//           ),
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "ID: ${a.nomorAlumni ?? '-'}",
//               style: GoogleFonts.poppins(
//                 // Menggunakan Poppins agar seragam
//                 fontSize: 10,
//                 fontWeight: FontWeight.w600,
//                 color: const Color.fromARGB(255, 25, 26, 25).withOpacity(
//                   0.7,
//                 ), // Memberi warna hijau transparan agar elegan
//               ),
//             ),
//             Text(
//               "${a.kategoriprofesi ?? '-'}",
//               style: const TextStyle(fontSize: 10),
//             ),
//           ],
//         ),
//         trailing: const Icon(
//           Icons.arrow_forward_ios_rounded,
//           color: Color.fromARGB(255, 4, 2, 122),
//           size: 14,
//         ),
//         onTap: () => _handleDetailAccess(a),
//       ),
//     );
//   }

//   Future<void> _handleDetailAccess(Alumni targetAlumni) async {
//     final user = widget.user;
//     if (user == null) {
//       _showLoginDialog();
//       return;
//     }

//     try {
//       final res = await _supabase
//           .from('alumni')
//           .select('alumni_state, privilege')
//           .eq('user_id', user.id)
//           .maybeSingle();

//       if (res != null) {
//         String state = res['alumni_state'].toString().toLowerCase().trim();
//         String priv = res['privilege'].toString().toLowerCase().trim();

//         if (state != 'yes') {
//           _showWarning("Akun Anda belum diverifikasi oleh Admin.");
//           return;
//         }

//         if (priv != 'true') {
//           _showWarning(
//             "Anda belum memiliki izin untuk melihat biodata alumni lain. Hubungi Admin atau Pengurus.",
//           );
//           return;
//         }

//         if (!mounted) return;
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => AlumniDetailPage(alumni: targetAlumni),
//           ),
//         );
//       } else {
//         _showWarning("Data profil Anda tidak ditemukan.");
//       }
//     } catch (e) {
//       _showWarning("Terjadi kesalahan koneksi database.");
//     }
//   }

//   void _showLoginDialog() {
//     showDialog(
//       context: context,
//       builder: (c) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Text(
//           "Pintu Terkunci",
//           style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
//         ),
//         content: const Text(
//           "Silakan masuk menggunakan akun Anda untuk melihat detail lengkap alumni.",
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(c),
//             child: const Text("Batal", style: TextStyle(color: Colors.grey)),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: deepEmerald,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             onPressed: () {
//               Navigator.pop(c);
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => const LoginPage()),
//               );
//             },
//             child: const Text("Masuk", style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showWarning(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: deepEmerald,
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   List<BarChartGroupData> _buildChartGroups() {
//     Map<int, int> counts = {};
//     for (var a in _allAlumni) {
//       if (a.angkatan != null && a.angkatan! > 1900) {
//         counts[a.angkatan!] = (counts[a.angkatan!] ?? 0) + 1;
//       }
//     }
//     var keys = counts.keys.toList()..sort();
//     return keys
//         .map(
//           (year) => BarChartGroupData(
//             x: year,
//             barRods: [
//               BarChartRodData(
//                 toY: counts[year]!.toDouble(),
//                 color: const Color.fromARGB(255, 0, 36, 30),
//                 width: 14,
//                 borderRadius: const BorderRadius.vertical(
//                   top: Radius.circular(4),
//                 ),
//                 backDrawRodData: BackgroundBarChartRodData(
//                   show: true,
//                   toY: 40,
//                   color: warmCream,
//                 ),
//               ),
//             ],
//           ),
//         )
//         .toList();
//   }
// }
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../models/alumni_model.dart';
import 'alumni_detail_page.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  final User? user;
  final VoidCallback? onLogoutSuccess;
  final VoidCallback? onBack;

  const DashboardPage({
    super.key,
    this.user,
    this.onLogoutSuccess,
    this.onBack,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Alumni> _allAlumni = [];
  List<Alumni> _filteredAlumni = [];

  final _searchController = TextEditingController();
  String _selectedProfesi = "Semua";

  // Warna premium IAPIM
  static const Color deepEmerald = Color(0xFF064439);
  static const Color emeraldAccent = Color(0xFF0A6B5A);
  static const Color royalGold = Color(0xFFC5A059);
  static const Color warmCream = Color(0xFFF9F8F4);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color shadowColor = Color(0x1A000000);

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_runFilter);
    _fetchAlumniData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAlumniData() async {
    try {
      // Urutan sesuai kode aslimu: angkatan lama dulu, lalu nomor_alumni (paling awal mendaftar per angkatan)
      final data = await _supabase
          .from('alumni')
          .select()
          .order('angkatan', ascending: true)
          .order('nomor_alumni', ascending: true);

      final list = (data as List).map((e) => Alumni.fromMap(e)).toList();

      if (mounted) {
        setState(() {
          _allAlumni = list;
          _filteredAlumni = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _runFilter() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      _filteredAlumni = _allAlumni.where((alumni) {
        final matchesSearch =
            alumni.nama.toLowerCase().contains(query) ||
            (alumni.nomorAlumni?.toLowerCase().contains(query) ?? false) ||
            alumni.angkatan.toString().contains(query);

        final matchesProfesi =
            _selectedProfesi == "Semua" ||
            alumni.kategoriprofesi == _selectedProfesi;

        return matchesSearch && matchesProfesi;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 1100;
    final isTablet = size.width > 600 && size.width <= 1100;

    return Scaffold(
      backgroundColor: warmCream,
      appBar: _buildModernAppBar(isWide),
      body: _isLoading
          ? _buildShimmerLoading()
          : RefreshIndicator(
              onRefresh: _fetchAlumniData,
              color: deepEmerald,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildHeroSection(size)),
                  SliverToBoxAdapter(child: _buildFilterSection(size)),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide
                          ? 32
                          : isTablet
                          ? 20
                          : 12, // dikurangi agar tidak terlalu dempet & memanfaatkan lebar layar
                      vertical: 24,
                    ),
                    sliver: isWide
                        ? _buildDesktopDataTable()
                        : _buildMobileCardList(),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }

  PreferredSizeWidget _buildModernAppBar(bool isWide) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: AppBar(
        backgroundColor: surfaceWhite,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [surfaceWhite, warmCream.withValues(alpha: 0.7)],
            ),
          ),
        ),
        leadingWidth: isWide ? 180 : 100,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: deepEmerald,
                ),
                onPressed: widget.onBack ?? () => Navigator.pop(context),
              ),
              if (isWide) ...[
                const SizedBox(width: 12),
                Image.asset('assets/image/logoiapim.png', height: 42),
              ],
            ],
          ),
        ),
        title: isWide
            ? null
            : Image.asset('assets/image/logoiapim.png', height: 38),
        centerTitle: !isWide,
        actions: [
          if (widget.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: IconButton(
                icon: Icon(Icons.logout_rounded, color: deepEmerald),
                tooltip: "Logout",
                onPressed: widget.onLogoutSuccess,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 32, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            deepEmerald.withValues(alpha: 0.06),
            emeraldAccent.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Column(
        children: [
          Text(
            "Database Alumni IAPIM",
            style: GoogleFonts.poppins(
              fontSize: size.width > 900 ? 32 : 26,
              fontWeight: FontWeight.w800,
              color: deepEmerald,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Jelajahi jejaring alumni IAPIM dengan mudah dan profesional",
            style: GoogleFonts.poppins(
              fontSize: size.width > 900 ? 15 : 13,
              color: Colors.black87.withValues(alpha: 0.75),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          _buildStatsCards(size),
        ],
      ),
    );
  }

  Widget _buildStatsCards(Size size) {
    final alumniCount = _allAlumni.length;
    final profesiCount = _allAlumni
        .map((e) => e.kategoriprofesi)
        .toSet()
        .length;

    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: [
        _buildStatCard(
          "Total Alumni",
          alumniCount.toString(),
          Icons.people_alt_rounded,
        ),
        _buildStatCard(
          "Kategori Profesi",
          profesiCount.toString(),
          Icons.category_rounded,
        ),
        _buildStatCard(
          "Rentang Angkatan",
          "${_allAlumni.isNotEmpty ? _allAlumni.first.angkatan : '-'} – ${_allAlumni.isNotEmpty ? _allAlumni.last.angkatan : '-'}",
          Icons.school_rounded,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 3,
      shadowColor: shadowColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 36, color: royalGold),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: deepEmerald,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(Size size) {
    final isWide = size.width > 1100;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 60 : 24, vertical: 16),
      child: Card(
        elevation: 4,
        shadowColor: shadowColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Filter Pencarian",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: deepEmerald,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Cari nama, ID alumni, atau angkatan...",
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: royalGold,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: warmCream,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: _buildProfesiDropdown()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfesiDropdown() {
    final categories = [
      "Semua",
      ..._allAlumni.map((e) => e.kategoriprofesi ?? "Lainnya").toSet().toList(),
    ];

    return DropdownButtonFormField<String>(
      initialValue: _selectedProfesi,
      decoration: InputDecoration(
        labelText: "Kategori Profesi",
        labelStyle: GoogleFonts.poppins(color: deepEmerald.withValues(alpha: 0.7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: warmCream,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
      items: categories.map((cat) {
        return DropdownMenuItem(value: cat, child: Text(cat));
      }).toList(),
      onChanged: (val) {
        setState(() {
          _selectedProfesi = val!;
          _runFilter();
        });
      },
      icon: Icon(Icons.arrow_drop_down_rounded, color: royalGold),
      style: GoogleFonts.poppins(color: deepEmerald, fontSize: 14),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: 8,
        itemBuilder: (_, __) => Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Colors.white, radius: 30),
            title: Container(width: 180, height: 16, color: Colors.white),
            subtitle: Container(width: 120, height: 12, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopDataTable() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch, // agar mengisi lebar penuh
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
            child: Text(
              "Menampilkan ${_filteredAlumni.length} dari ${_allAlumni.length} alumni",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
              textAlign: TextAlign.right,
            ),
          ),
          Card(
            elevation: 3,
            shadowColor: shadowColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            margin: const EdgeInsets.symmetric(
              horizontal: 0,
            ), // margin 0 agar full width
            child: SingleChildScrollView(
              // agar bisa scroll horizontal jika kolom banyak
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth:
                      MediaQuery.of(context).size.width -
                      64, // memaksa minimal lebar layar - padding
                ),
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(warmCream),
                  headingRowHeight: 56,
                  dataRowHeight: 64,
                  horizontalMargin: 24,
                  columnSpacing: 32,
                  columns: [
                    DataColumn(label: _tableHeader("No.")),
                    DataColumn(label: _tableHeader("ID Alumni")),
                    DataColumn(label: _tableHeader("Angkatan")),
                    DataColumn(label: _tableHeader("Nama Lengkap")),
                    DataColumn(label: _tableHeader("Profesi")),
                    DataColumn(label: _tableHeader("Aksi")),
                  ],
                  rows: _filteredAlumni.asMap().entries.map((entry) {
                    final index = entry.key + 1;
                    final a = entry.value;
                    return _buildDataRow(a, index);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontWeight: FontWeight.w700,
        fontSize: 13,
        color: deepEmerald,
      ),
    );
  }

  DataRow _buildDataRow(Alumni a, int index) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            index.toString(),
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
        DataCell(
          Text(
            a.nomorAlumni ?? '-',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(Text(a.angkatan.toString())),
        DataCell(
          Text(
            a.namaLengkap,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(
          Text(
            a.kategoriprofesi ?? '-',
            style: TextStyle(color: Colors.black87),
          ),
        ),
        DataCell(
          TextButton.icon(
            icon: Icon(Icons.visibility_rounded, size: 18, color: royalGold),
            label: Text("Detail", style: TextStyle(color: royalGold)),
            onPressed: () => _handleDetailAccess(a),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCardList() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12, right: 16),
            child: Text(
              "Menampilkan ${_filteredAlumni.length} dari ${_allAlumni.length} alumni",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _filteredAlumni.length,
            itemBuilder: (context, index) {
              final alumni = _filteredAlumni[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                shadowColor: shadowColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: royalGold.withOpacity(0.1),
                    child: Text(
                      alumni.angkatan.toString().substring(
                        alumni.angkatan.toString().length - 2,
                      ),
                      style: GoogleFonts.poppins(
                        color: royalGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  title: Text(
                    alumni.namaLengkap,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        "ID: ${alumni.nomorAlumni ?? '-'} • ${alumni.kategoriprofesi ?? 'Lainnya'}",
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: royalGold,
                      size: 20,
                    ),
                    onPressed: () => _handleDetailAccess(alumni),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handleDetailAccess(Alumni targetAlumni) async {
    final user = widget.user;
    if (user == null) {
      _showLoginDialog();
      return;
    }

    try {
      final res = await _supabase
          .from('alumni')
          .select('alumni_state, privilege')
          .eq('user_id', user.id)
          .maybeSingle();

      if (res != null) {
        String state =
            res['alumni_state']?.toString().toLowerCase().trim() ?? '';
        String priv = res['privilege']?.toString().toLowerCase().trim() ?? '';

        if (state != 'yes') {
          _showWarning("Akun Anda belum diverifikasi oleh Admin.");
          return;
        }

        if (priv != 'true') {
          _showWarning(
            "Anda belum memiliki izin untuk melihat biodata alumni lain. Hubungi Admin atau Pengurus.",
          );
          return;
        }

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AlumniDetailPage(alumni: targetAlumni),
          ),
        );
      } else {
        _showWarning("Data profil Anda tidak ditemukan.");
      }
    } catch (e) {
      _showWarning("Terjadi kesalahan koneksi database.");
    }
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Pintu Terkunci",
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Silakan masuk menggunakan akun Anda untuk melihat detail lengkap alumni.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: deepEmerald,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(c);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            child: const Text("Masuk", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showWarning(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: deepEmerald,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
