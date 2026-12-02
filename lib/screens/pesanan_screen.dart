import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/rupiah_format.dart';
import '../services/api_service.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  List<dynamic> orders = [];
  bool loading = true;
  String role = 'pelanggan';

  final statuses = [
    'Menunggu',
    'Diproses',
    'Selesai',
    'Dibatalkan',
  ];

  static const Color biru = Color(0xFF3977B8);
  static const Color gelap = Color(0xFF243B53);

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    if (mounted) setState(() => loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      role = prefs.getString('role') ?? 'pelanggan';

      final data = await ApiService.getPesanan();

      if (!mounted) return;

      setState(() {
        orders = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil pesanan: $e')),
      );
    }
  }

  Future<void> ubahStatus(int id, String status) async {
    try {
      final result = await ApiService.updateStatus(id, status);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Status diperbarui'),
        ),
      );

      await loadOrders();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  Future<void> hapus(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Hapus Pesanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: gelap,
          ),
        ),
        content: const Text('Yakin ingin menghapus pesanan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final result = await ApiService.hapusPesanan(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Selesai')),
      );

      await loadOrders();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus pesanan: $e')),
      );
    }
  }

  Color warnaStatus(String status) {
    switch (status) {
      case 'Menunggu':
        return Colors.orange;
      case 'Diproses':
        return biru;
      case 'Selesai':
        return Colors.green;
      case 'Dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        title: const Text(
          'Daftar Pesanan',
          style: TextStyle(
            color: gelap,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: gelap,
        elevation: 0,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: biru),
            )
          : RefreshIndicator(
              color: biru,
              onRefresh: loadOrders,
              child: orders.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 130),
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 65,
                          color: Color(0xFF8BA5BC),
                        ),
                        SizedBox(height: 16),
                        Center(
                          child: Text(
                            'Belum Ada Pesanan',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: gelap,
                            ),
                          ),
                        ),
                        SizedBox(height: 7),
                        Center(
                          child: Text(
                            'Daftar pesanan akan muncul di sini.',
                            style: TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // BANNER INFORMASI
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF3977B8),
                                Color(0xFF65A2D8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Riwayat Pesanan',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Pantau informasi dan status pesananmu.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Daftar Pesanan',
                                style: TextStyle(
                                  color: gelap,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${orders.length} Pesanan',
                              style: const TextStyle(
                                color: biru,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        ...orders.map((item) {
                          final order =
                              Map<String, dynamic>.from(item);

                          final id = int.parse(
                            order['id_pesanan'].toString(),
                          );

                          final status =
                              order['status'].toString();

                          final warna = warnaStatus(status);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(17),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFE8EEF5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: gelap.withOpacity(0.035),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                // PRODUK DAN STATUS
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(11),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAF2FA),
                                        borderRadius:
                                            BorderRadius.circular(13),
                                      ),
                                      child: const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: biru,
                                        size: 25,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            order['nama_produk'] ??
                                                'Produk',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: gelap,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 11,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: warna.withOpacity(0.12),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                color: warna,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 17),
                                const Divider(height: 1),
                                const SizedBox(height: 15),

                                _infoRow(
                                  Icons.person_outline,
                                  'Pelanggan',
                                  order['username'] ?? '-',
                                ),

                                const SizedBox(height: 13),

                                _infoRow(
                                  Icons.shopping_cart_outlined,
                                  'Jumlah',
                                  '${order['jumlah']}',
                                ),

                                const SizedBox(height: 13),

                                _infoRow(
                                  Icons.payments_outlined,
                                  'Total Pesanan',
                                  formatRupiah(order['total_harga']),
                                  highlight: true,
                                ),

                                // FITUR ADMIN
                                if (isAdmin &&
                                    status != 'Dibatalkan') ...[
                                  const SizedBox(height: 17),
                                  const Divider(height: 1),
                                  const SizedBox(height: 13),

                                  const Text(
                                    'Ubah Status Pesanan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: gelap,
                                      fontSize: 13,
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  DropdownButtonFormField<String>(
                                    value: statuses.contains(status)
                                        ? status
                                        : null,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor:
                                          const Color(0xFFF4F8FC),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 13,
                                        vertical: 11,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(11),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    items: statuses.map((item) {
                                      return DropdownMenuItem(
                                        value: item,
                                        child: Text(item),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      if (value != null &&
                                          value != status) {
                                        ubahStatus(id, value);
                                      }
                                    },
                                  ),
                                ],

                                if (isAdmin) ...[
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => hapus(id),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 19,
                                      ),
                                      label: const Text('Hapus Pesanan'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
            ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.blueGrey,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.blueGrey,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: highlight ? biru : gelap,
              fontWeight: FontWeight.bold,
              fontSize: highlight ? 14 : 12,
            ),
          ),
        ),
      ],
    );
  }
}
