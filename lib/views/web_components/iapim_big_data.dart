import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:html' as html;
import 'dart:convert';
import 'bigdatadetail_pdf.dart';
import 'bigdatadetail_alumni.dart';
import 'bigdatadetail_news.dart';

class IapimBigData extends StatefulWidget {
  final dynamic user;
  final VoidCallback? onBack;

  const IapimBigData({super.key, this.user, this.onBack});

  @override
  State<IapimBigData> createState() => _IapimBigDataState();
}

class _IapimBigDataState extends State<IapimBigData> {
  final _supabase = Supabase.instance.client;
  final ScrollController _mainScrollController = ScrollController();

  List<dynamic> _pdfData = [];
  List<dynamic> _alumniData = [];
  List<dynamic> _newsData = [];

  int _totalPdfCount = 0;
  int _totalAlumniCount = 0;
  int _totalNewsCount = 0;

  List<Map<String, dynamic>> _footerSponsors = [];
  bool _isLoading = true;

  static const Color midnightEmerald = Color.fromARGB(255, 10, 99, 71);
  static const Color ivoryWhite = Color(0xFFF9F9F7);
  static const Color deepBlack = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    _fetchHybridBigData();
    _fetchSponsors();
  }

  // --- LOGIKA URL & SNACKBAR ---
  void _launchURL(dynamic urlString) {
    if (urlString == null || urlString.toString().isEmpty) {
      _showSnackBar("Tautan tidak tersedia untuk item ini.", isError: true);
      return;
    }
    try {
      String cleanUrl = urlString.toString().trim();
      if (!cleanUrl.startsWith('http')) cleanUrl = 'https://$cleanUrl';
      html.window.open(Uri.encodeFull(cleanUrl), '_blank');
    } catch (e) {
      _showSnackBar("Gagal membuka tautan.", isError: true);
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: isError ? Colors.redAccent : midnightEmerald,
        behavior: SnackBarBehavior.floating,
        width: 400,
      ),
    );
  }

  // --- FETCH & DATA PROCESSING ---
  Future<void> _fetchHybridBigData() async {
    try {
      setState(() => _isLoading = true);
      final response = await _supabase.functions.invoke(
        'get-discovery-summary',
        method: HttpMethod.get,
      );

      if (response.status == 200 && response.data != null) {
        final data = response.data;

        // --- 1. FILTERING & DEDUPLIKASI ALUMNI ---
        List<dynamic> rawAlumni = data['alumni_list'] ?? [];
        Map<String, dynamic> uniqueAlumniMap = {};

        for (var item in rawAlumni) {
          var meta = item['metadata'] is String
              ? jsonDecode(item['metadata'])
              : item['metadata'];
          var subjek = meta['subjek_utama'] ?? {};

          String nama =
              (subjek['nama_lengkap'] ??
                      meta['nama_lengkap'] ??
                      item['title'] ??
                      "")
                  .toString()
                  .toLowerCase()
                  .trim();
          String klas = (subjek['klasifikasi'] ?? "")
              .toString()
              .toLowerCase()
              .trim();
          String desc = (subjek['deskripsi_pendek'] ?? "")
              .toString()
              .toLowerCase()
              .trim();

          String descFingerprint = desc.length > 30
              ? desc.substring(0, 30)
              : desc;
          String identityKey = "${nama}_${klas}_$descFingerprint".replaceAll(
            RegExp(r'\s+'),
            "",
          );

          if (!uniqueAlumniMap.containsKey(identityKey)) {
            uniqueAlumniMap[identityKey] = item;
          } else {
            String existingDesc =
                (uniqueAlumniMap[identityKey]['metadata']?['subjek_utama']?['deskripsi_pendek'] ??
                        "")
                    .toString();
            if (existingDesc.isEmpty && desc.isNotEmpty) {
              uniqueAlumniMap[identityKey] = item;
            }
          }
        }

        // --- 2. SORTING ALUMNI (ALUMNI > AFILIASI > LAINNYA) ---
        List<dynamic> finalAlumniList = uniqueAlumniMap.values.toList();
        finalAlumniList.sort((a, b) {
          var metaA = a['metadata'] is String
              ? jsonDecode(a['metadata'])
              : a['metadata'];
          var metaB = b['metadata'] is String
              ? jsonDecode(b['metadata'])
              : b['metadata'];

          String hA = (metaA['subjek_utama']?['ring_hierarki'] ?? "")
              .toString()
              .toLowerCase();
          String hB = (metaB['subjek_utama']?['ring_hierarki'] ?? "")
              .toString()
              .toLowerCase();

          int getWeight(String h) {
            if (h.contains('alumni')) return 1;
            if (h.contains('afiliasi')) return 2;
            return 3;
          }

          return getWeight(hA).compareTo(getWeight(hB));
        });

        // --- 3. FILTERING PDF ---
        List<dynamic> rawPdf = data['pdf_list'] ?? [];
        Map<String, dynamic> uniquePdfMap = {};
        for (var item in rawPdf) {
          var meta = item['metadata'] is String
              ? jsonDecode(item['metadata'])
              : item['metadata'];
          String judul = (meta['judul'] ?? item['title'] ?? "")
              .toString()
              .toLowerCase()
              .trim();
          String penulis = (meta['nama_lengkap'] ?? "")
              .toString()
              .toLowerCase()
              .trim();
          String pdfKey = "${judul}_$penulis".replaceAll(RegExp(r'\s+'), "");
          if (!uniquePdfMap.containsKey(pdfKey)) uniquePdfMap[pdfKey] = item;
        }

        setState(() {
          _pdfData = uniquePdfMap.values.toList();
          _totalPdfCount = data['total_pdf'] ?? 0;
          _alumniData = finalAlumniList;
          _totalAlumniCount = data['total_alumni'] ?? 0;
          _newsData = data['news_list'] ?? [];
          _totalNewsCount = data['total_news'] ?? 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar("Gagal memuat Big Data.", isError: true);
    }
  }

  Future<void> _fetchSponsors() async {
    try {
      final sponsorData = await _supabase
          .from('app_sponsors')
          .select()
          .eq('is_active', true)
          .order('priority', ascending: true);
      setState(
        () => _footerSponsors = (sponsorData as List)
            .cast<Map<String, dynamic>>(),
      );
    } catch (_) {}
  }

  // --- UI BUILDERS ---
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double sidePadding = screenWidth > 1200 ? 100 : 20;
    double columnFixedHeight = screenHeight * 0.55;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        controller: _mainScrollController,
        slivers: [
          SliverToBoxAdapter(child: _buildWebHeader(sidePadding)),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: sidePadding,
              vertical: 40,
            ),
            sliver: _isLoading
                ? const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(color: midnightEmerald),
                    ),
                  )
                : SliverToBoxAdapter(
                    child: screenWidth < 1100
                        ? _buildMobileLayout(columnFixedHeight)
                        : _buildDesktopLayout(columnFixedHeight),
                  ),
          ),
          SliverToBoxAdapter(child: _buildFooterSponsors(sidePadding)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(double height) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildColumn(
            "DIGITAL LIBRARY",
            "hunter_pdf",
            _pdfData,
            true,
            "PERPUSTAKAAN PDF (jurnal ilmiah, skripsi, thesis, disertasi) yang berhubungan dengan IMMIM or IAPIM - Google Indexing Otomatis, Deep Crawling & Validasi AI.",
            _totalPdfCount,
            height,
          ),
        ),
        const SizedBox(width: 30),
        Expanded(
          child: _buildColumn(
            "PERSON IN TOUCH",
            "hunter_alumni",
            _alumniData,
            false,
            "DATABASE TOKOH & ALUMNI (Profil Profesional, Jabatan Strategis & Karya Intelektual) - Hasil Deep Mining AI dari berbagai sumber terbuka.",
            _totalAlumniCount,
            height,
          ),
        ),
        const SizedBox(width: 30),
        Expanded(
          child: _buildColumn(
            "ARCHIVE",
            "hunter_news",
            _newsData,
            false,
            "ARSIP DIGITAL (Berita, Kliping, & Dokumen Publik) - Pemindaian otomatis mesin pencari untuk melacak jejak digital entitas terkait.",
            _totalNewsCount,
            height,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(double height) {
    return Column(
      children: [
        _buildColumn(
          "DIGITAL LIBRARY",
          "hunter_pdf",
          _pdfData,
          true,
          "Arsip PDF tervalidasi.",
          _totalPdfCount,
          height,
        ),
        const SizedBox(height: 40),
        _buildColumn(
          "PERSON IN TOUCH",
          "hunter_alumni",
          _alumniData,
          false,
          "Profil tokoh & alumni.",
          _totalAlumniCount,
          height,
        ),
        const SizedBox(height: 40),
        _buildColumn(
          "ARCHIVE",
          "hunter_news",
          _newsData,
          false,
          "Arsip berita eksternal.",
          _totalNewsCount,
          height,
        ),
      ],
    );
  }

  Widget _buildColumn(
    String title,
    String label,
    List<dynamic> data,
    bool isPdf,
    String description,
    int totalCount,
    double height,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title, label),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 214, 223, 92).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: midnightEmerald.withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (description.isNotEmpty)
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: deepBlack.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 12,
                    color: midnightEmerald,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Total $totalCount Data Terdeteksi AI",
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: midnightEmerald,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black.withOpacity(0.05)),
          ),
          child: data.isEmpty
              ? const Center(
                  child: Text(
                    "Data tidak tersedia",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                )
              : Scrollbar(
                  thumbVisibility: true,
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final item = data[index];
                      if (label == 'hunter_pdf') return _buildPdfTile(item);
                      if (label == 'hunter_alumni')
                        return _buildAlumniTile(item);
                      return _buildSimpleTile(item);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String label) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: deepBlack,
              ),
            ),
            TextButton(
              onPressed: () {
                // Logika navigasi 3 cabang
                Widget destination;
                if (label == 'hunter_pdf') {
                  destination = BigDataDetailPdf(
                    title: title,
                    hunterTag: label,
                  );
                } else if (label == 'hunter_alumni') {
                  destination = BigDataDetailAlumni(
                    title: title,
                    hunterTag: label,
                  );
                } else {
                  // Ini untuk label 'hunter_news' atau archive lainnya
                  destination = BigDataDetailNews(
                    title: title,
                    hunterTag: label,
                  );
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => destination),
                );
              },
              child: Text(
                "VIEW ALL →",
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: midnightEmerald,
                ),
              ),
            ),
          ],
        ),
        const Divider(thickness: 2, color: deepBlack),
      ],
    );
  }

Widget _buildAlumniTile(dynamic item) {
  Map<String, dynamic> metadata = {};
  try {
    if (item['metadata'] != null) {
      metadata = (item['metadata'] is String)
          ? jsonDecode(item['metadata'])
          : item['metadata'];
    }
  } catch (_) {}

  var subjekUtama = metadata['subjek_utama'] ?? {};
  String nama = (subjekUtama['nama_lengkap'] ??
          metadata['nama_lengkap'] ??
          item['title'] ??
          'Alumni')
      .toString()
      .toUpperCase();
  
  String hierarki = (subjekUtama['ring_hierarki'] ?? "").toString().toLowerCase();
  String klasifikasi = (subjekUtama['klasifikasi'] ?? "Profil Profesional").toString();
  if (klasifikasi.toLowerCase() == "tidak ada") klasifikasi = "Profil Profesional";

  String deskripsi = (subjekUtama['deskripsi_pendek'] ?? "").toString();
  bool showDeskripsi = deskripsi.isNotEmpty && deskripsi.toLowerCase() != "tidak ada";

  bool isVerifiedAlumni = hierarki.contains("alumni");
  String tahunLulus = "";
  String statusAlumni = "";

  var riwayatEdu = metadata['riwayat_pendidikan_detil'] ?? metadata['pendidikan'] ?? [];
  if (riwayatEdu is List) {
    for (var edu in riwayatEdu) {
      if (edu['is_immim'] == true || (edu['institusi'] ?? "").toString().toLowerCase().contains("immim")) {
        isVerifiedAlumni = true;
        String rawTahun = (edu['tahun'] ?? "").toString().replaceAll(RegExp(r'[^0-9\-]'), '').trim();
        if (rawTahun.isNotEmpty) {
          tahunLulus = rawTahun.contains('-') ? rawTahun.split('-').last : rawTahun;
        }
      }
    }
  }

  if (isVerifiedAlumni) {
    statusAlumni = "ALUMNI IMMIM${tahunLulus.isNotEmpty ? ' ($tahunLulus)' : ''}";
  } else {
    var jaringan = metadata['jaringan_entitas_lain'] ?? [];
    if (jaringan is List) {
      for (var entitas in jaringan) {
        if ((entitas['kaitan_dengan_immim'] ?? "").toString().toLowerCase().contains('alumni')) {
          statusAlumni = "AFILIASI IMMIM (${(entitas['hubungan_dengan_subjek'] ?? 'Keluarga').toString().toUpperCase()})";
          break;
        }
      }
    }
  }

  // --- PERBAIKAN LOGIKA LOGO (KHUSUS LINK WIKIPEDIA & SOSMED) ---
  String contentUrl = item['content_url'] ?? '';
  String domainOnly = "";
  if (contentUrl.isNotEmpty) {
    try {
      // Mengambil host saja (misal: id.wikipedia.org) agar Google Favicon lebih akurat
      domainOnly = Uri.parse(contentUrl).host;
    } catch (_) {}
  }

  // Menggunakan Proxy Weserv + Google Favicon Service dengan parameter domain murni
  String proxyLogoUrl = "https://images.weserv.nl/?url=https://icons.duckduckgo.com/ip3/$domainOnly.ico";

  return InkWell(
    onTap: () => _launchURL(contentUrl),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KIRI: LOGO/FAVICON
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white, // Latar putih agar logo transparan terlihat jelas
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.black12, width: 0.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                proxyLogoUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 12, 
                      height: 12, 
                      child: CircularProgressIndicator(strokeWidth: 1)
                    )
                  );
                },
                // Fallback jika logo gagal dimuat (tampilkan icon Toga/Orang)
                errorBuilder: (context, error, stackTrace) => CircleAvatar(
                  radius: 16,
                  backgroundColor: isVerifiedAlumni ? midnightEmerald : Colors.blueGrey[700],
                  child: Icon(
                    isVerifiedAlumni ? Icons.school : Icons.person_3_sharp,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // KANAN: DETAIL TEKS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: deepBlack,
                  ),
                ),
                if (statusAlumni.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isVerifiedAlumni ? midnightEmerald.withOpacity(0.1) : Colors.blueGrey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusAlumni,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: isVerifiedAlumni ? midnightEmerald : Colors.blueGrey[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                Text(
                  klasifikasi,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color.fromARGB(255, 6, 150, 1),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (showDeskripsi)
                  Text(
                    deskripsi,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey[700],
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          
          // ICON VERIFIED (Jika ada)
          if (isVerifiedAlumni)
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Icons.verified, size: 16, color: midnightEmerald),
            ),
        ],
      ),
    ),
  );
}

  Widget _buildPdfTile(dynamic item) {
    Map<String, dynamic> metadata = {};
    try {
      if (item['metadata'] != null) {
        metadata = (item['metadata'] is String)
            ? jsonDecode(item['metadata'])
            : item['metadata'];
      }
    } catch (_) {}

    String displayTitle =
        (metadata['judul'] != null && metadata['judul'] != "N/A")
        ? metadata['judul']
        : (item['title'] ?? 'Judul tidak terdeteksi');
    String subtitle =
        "${metadata['nama_lengkap'] ?? 'Anonim'} — ${metadata['kampus'] ?? 'Repository'} (${metadata['tahun'] ?? '-'})"
            .toUpperCase();

    return InkWell(
      onTap: () => _launchURL(item['content_url']),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black12, width: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  size: 16,
                  color: Color.fromARGB(255, 3, 78, 32),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    displayTitle,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: const Color.fromARGB(255, 10, 10, 10),
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.open_in_new, size: 8, color: midnightEmerald),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: midnightEmerald,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

 
  Widget _buildSimpleTile(dynamic item) {
  Map<String, dynamic> metadata = {};
  try {
    if (item['metadata'] != null) {
      metadata = (item['metadata'] is String)
          ? jsonDecode(item['metadata'])
          : item['metadata'];
    }
  } catch (_) {}

  String displayTitle = item['title'] ?? 'Tanpa Judul';
  String datePublished = item['published_date'] ?? '';
  String contentUrl = item['content_url'] ?? '';

  // 1. Ambil Summary dari metadata
  String summary = 'Klik untuk membaca detail berita selengkapnya...';
  if (metadata['kesimpulan_intelijen'] != null &&
      metadata['kesimpulan_intelijen']['summary_eksekutif'] != null) {
    summary = metadata['kesimpulan_intelijen']['summary_eksekutif'].toString();
  } else if (metadata['description'] != null) {
    summary = metadata['description'].toString();
  }

  // 2. Ekstraksi Domain untuk Label
  String domain = "";
  if (contentUrl.isNotEmpty) {
    try {
      domain = Uri.parse(contentUrl).host.replaceFirst('www.', '');
    } catch (_) {}
  }

  // 3. PERBAIKAN LOGIKA GAMBAR:
  // Kita gunakan Microlink untuk mencari 'screenshot' atau 'og:image' dari artikel secara otomatis.
  // Microlink bertindak sebagai proxy sehingga aman dari CORS di Flutter Web.
  String articlePreviewUrl = "https://api.microlink.io?url=${Uri.encodeComponent(contentUrl)}&embed=image.url";

  return InkWell(
    onTap: () => _launchURL(contentUrl),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KIRI: KONTEN TEKS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  domain.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: midnightEmerald, // Pastikan variabel ini terdefinisi
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A0DAB),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  summary,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  datePublished,
                  style: GoogleFonts.poppins(fontSize: 9, color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // KANAN: GAMBAR PREVIEW ARTIKEL (CORS Friendly)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border.all(color: Colors.black12, width: 0.5),
              ),
              child: Image.network(
                articlePreviewUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: midnightEmerald),
                    ),
                  );
                },
                // BACKUP: Jika Microlink gagal mengambil gambar artikel, tampilkan Favicon High-Res
                errorBuilder: (context, error, stackTrace) => Image.network(
                  "https://images.weserv.nl/?url=https://www.google.com/s2/favicons?sz=256&domain=$domain",
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => const Icon(Icons.newspaper, size: 40, color: Colors.grey),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildWebHeader(double padding) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 10),
      child: Row(
        children: [
          InkWell(
            onTap: widget.onBack,
            child: Row(
              children: [
                const Icon(
                  Icons.arrow_back_ios_new,
                  color: midnightEmerald,
                  size: 20,
                ),
                const SizedBox(width: 25),
                Image.asset('assets/image/logoiapim.png', height: 60),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "IAPIM BIG DATA",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "GATEWAY DISCOVERY",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: deepBlack,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh, color: midnightEmerald),
            onPressed: _fetchHybridBigData,
          ),
        ],
      ),
    );
  }

  Widget _buildFooterSponsors(double padding) {
    if (_footerSponsors.isEmpty) return const SizedBox(height: 100);
    return Container(
      color: ivoryWhite,
      padding: EdgeInsets.symmetric(vertical: 80, horizontal: padding),
      child: Column(
        children: [
          Text(
            "TRUSTED PARTNERS",
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey,
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 50),
          Wrap(
            spacing: 60,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: _footerSponsors
                .map(
                  (s) => Opacity(
                    opacity: 0.6,
                    child: Image.network(
                      s['logo_url'],
                      height: 45,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
