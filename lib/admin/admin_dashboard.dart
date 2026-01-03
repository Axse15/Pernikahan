// lib/admin_dashboard.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'print_preview_page.dart';

// optional: jika kamu punya file admin terpisah
import 'package:tamu_kondangan/admin/souvenir_admin.dart';
import 'package:tamu_kondangan/admin/photobox_admin.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool isDark = false;

  /// Ambil value dari beberapa key yang mungkin digunakan
  String? _firstNonEmpty(Map<String, dynamic> data, List<String> keys) {
    for (final k in keys) {
      if (data.containsKey(k)) {
        final v = data[k];
        if (v != null) {
          final s = v.toString().trim();
          if (s.isNotEmpty) return s;
        }
      }
    }
    return null;
  }

  /// ===============================
  /// FIXED: BACA DATA PHOTOBOX DENGAN BENAR
  /// ===============================
  String? _readPhotoboxDisplay(Map<String, dynamic> data) {
    // Firestore menyimpan ini sebagai STRING dari registerTamuGabungan()
    final stringKeys = [
      'photobox_time',
      'photoboxTime',
      'photobox_time_string',
      'photobox_slot',
      'photobox',
    ];

    for (final k in stringKeys) {
      if (data.containsKey(k)) {
        final v = data[k];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString();
        }
      }
    }

    // Jika ada sisa data lama sebagai Timestamp
    if (data['photoboxTimestamp'] is Timestamp) {
      final dt = (data['photoboxTimestamp'] as Timestamp).toDate();
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tamuCollection = FirebaseFirestore.instance.collection(
      'tamu_kondangan',
    );

    final theme = isDark ? _darkTheme : _light_theme;
    final screenWidth = MediaQuery.of(context).size.width;

    return Theme(
      data: theme,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,

        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: AppBar(
                elevation: 0,
                backgroundColor: theme.appBarTheme.backgroundColor!.withOpacity(
                  0.92,
                ),
                title: Row(
                  children: [
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '💌 Dashboard',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: theme.appBarTheme.foregroundColor,
                            ),
                          ),
                          Text(
                            'Admin',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: theme.appBarTheme.foregroundColor
                                  ?.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                actions: [
                  IconButton(
                    icon: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode_rounded,
                    ),
                    onPressed: () {
                      setState(() => isDark = !isDark);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.card_giftcard),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => SouvenirAdmin()),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PhotoboxAdmin()),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrintPreviewPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),

        // BODY
        body: StreamBuilder<QuerySnapshot>(
          stream: tamuCollection
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Terjadi kesalahan 😢',
                  style: TextStyle(color: Colors.redAccent),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.pinkAccent),
              );
            }

            final data = snapshot.data!.docs;

            if (data.isEmpty) {
              return const Center(
                child: Text(
                  'Belum ada tamu 💐',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            final totalTamu = data.length;
            final totalPesan = data
                .where(
                  (doc) =>
                      doc['pesan'] != null &&
                      doc['pesan'].toString().trim().isNotEmpty,
                )
                .length;

            return Column(
              children: [
                // Summary
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _GlassStatCard(
                          child: Row(
                            children: [
                              _iconBox(Icons.people_alt_rounded),
                              const SizedBox(width: 10),
                              _statText(
                                'Total Tamu',
                                totalTamu.toString(),
                                theme.primaryColorDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _GlassStatCard(
                          child: Row(
                            children: [
                              _iconBox(Icons.message_rounded),
                              const SizedBox(width: 10),
                              _statText(
                                'Ucapan Masuk',
                                totalPesan.toString(),
                                theme.primaryColorDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Grid Tamu
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 8,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width < 800 ? 1 : 2;
                        final aspect = width < 800 ? 1.45 : 1.90;

                        return GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 14,
                                childAspectRatio: aspect,
                              ),
                          itemCount: data.length,
                          itemBuilder: (context, i) {
                            final tamu = data[i];
                            final map = tamu.data() as Map<String, dynamic>;

                            final nama =
                                _firstNonEmpty(map, ['nama', 'name']) ?? '-';
                            final email = _firstNonEmpty(map, ['email']) ?? '-';
                            final hubungan =
                                _firstNonEmpty(map, [
                                  'hubungan',
                                  'relationship',
                                ]) ??
                                '';
                            final pesan = _firstNonEmpty(map, ['pesan']) ?? '';

                            // souvenir
                            final souvenirName = map['souvenir_name'];

                            // PHOTBOX — sudah diperbaiki
                            final photoboxTime = _readPhotoboxDisplay(map);

                            // waktu
                            DateTime waktuDate;
                            if (map['timestamp'] is Timestamp) {
                              waktuDate = (map['timestamp'] as Timestamp)
                                  .toDate();
                            } else {
                              waktuDate = DateTime.now();
                            }
                            final formattedDate = DateFormat(
                              'dd MMM yyyy, HH:mm',
                              'id_ID',
                            ).format(waktuDate);

                            return _GlassInfoCard(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor:
                                              Colors.pinkAccent.shade100,
                                          child: const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            nama,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: theme.primaryColorDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    Text(
                                      email,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.hintColor,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    if (hubungan.isNotEmpty)
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.favorite_rounded,
                                            color: Colors.pinkAccent,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              hubungan,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.pinkAccent,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.card_giftcard,
                                          size: 14,
                                          color: souvenirName != null
                                              ? Colors.pinkAccent
                                              : Colors.grey,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            souvenirName != null
                                                ? "Souvenir: $souvenirName"
                                                : "Souvenir: -",
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: theme.primaryColorDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 6),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.camera_alt,
                                          size: 14,
                                          color: photoboxTime != null
                                              ? Colors.pink
                                              : Colors.grey,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            photoboxTime != null
                                                ? "Photobox: $photoboxTime"
                                                : "Photobox: -",
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: theme.primaryColorDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    if (pesan.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.pink.shade50,
                                              Colors.pink.shade100.withOpacity(
                                                0.38,
                                              ),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          pesan,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.35,
                                            color: theme.primaryColorDark,
                                          ),
                                        ),
                                      ),
                                    ],

                                    const Spacer(),

                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.access_time_rounded,
                                          size: 13,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            formattedDate,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: theme.hintColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.pinkAccent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.pinkAccent, size: 24),
    );
  }

  Widget _statText(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

// =====================================================
// GLASS COMPONENTS
// =====================================================

class _GlassStatCard extends StatelessWidget {
  final Widget child;
  const _GlassStatCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return _glass(child: child, blur: 8, radius: 14, opacity: 0.25);
  }
}

class _GlassInfoCard extends StatelessWidget {
  final Widget child;
  const _GlassInfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return _glass(child: child, blur: 8, radius: 16, opacity: 0.18);
  }
}

Widget _glass({
  required Widget child,
  required double blur,
  required double radius,
  required double opacity,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(opacity),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
          boxShadow: [
            BoxShadow(
              color: Colors.pinkAccent.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    ),
  );
}

// =====================================================
// THEMES
// =====================================================

final _light_theme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Colors.pinkAccent,
  scaffoldBackgroundColor: const Color(0xFFFDF6F9),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.pinkAccent,
    foregroundColor: Colors.white,
  ),
  cardColor: Colors.white,
  primaryColorDark: Colors.black87,
  hintColor: Colors.grey,
);

final _darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.pinkAccent,
  scaffoldBackgroundColor: const Color(0xFF1A1A1A),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF2B2B2B),
    foregroundColor: Colors.pinkAccent,
  ),
  cardColor: const Color(0xFF2C2C2C),
  primaryColorDark: Colors.white,
  hintColor: Colors.grey,
);
