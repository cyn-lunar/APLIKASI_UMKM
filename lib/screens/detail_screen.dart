import 'package:flutter/material.dart';

import '../utils/rupiah_format.dart';
import '../services/api_service.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final bool isAdmin;
  final VoidCallback onEdit;
  final Future<void> Function() onChanged;

  const DetailScreen({
    super.key,
    required this.product,
    required this.isAdmin,
    required this.onEdit,
    required this.onChanged,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int jumlah = 1;
  bool loading = false;

  static const biru = Color(0xFF3977B8);
  static const gelap = Color(0xFF243B53);

  String get imageUrl {
    final image = widget.product['gambar']?.toString() ?? '';

    if (image.isEmpty) return '';
    if (image.startsWith('http')) return image;

    return '${ApiService.baseUrl}$image';
  }

  Future<void> pesan() async {
    setState(() => loading = true);

    try {
      final result = await ApiService.tambahPesanan(
        int.parse(widget.product['id_produk'].toString()),
        jumlah,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Pesanan diproses'),
        ),
      );

      if (result['id_pesanan'] != null) {
        Navigator.pop(context);
        await widget.onChanged();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat pesanan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> hapus() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Hapus Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: gelap,
          ),
        ),
        content: const Text('Yakin ingin menghapus produk ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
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

    final result = await ApiService.hapusProduk(
      int.parse(widget.product['id_produk'].toString()),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'] ?? 'Selesai')),
    );

    if (result['message'] == 'Produk berhasil dihapus.') {
      Navigator.pop(context);
      await widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stok = int.tryParse(
          widget.product['stok'].toString(),
        ) ??
        0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        title: const Text(
          'Detail Produk',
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
        children: [
          // GAMBAR PRODUK
          Container(
            height: 265,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FA),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: gelap.withOpacity(0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl.isEmpty
                ? const Icon(
                    Icons.inventory_2_outlined,
                    size: 90,
                    color: Color(0xFF5B9BD5),
                  )
                : Image.network(
                    imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 70,
                          color: Color(0xFF5B9BD5),
                        ),
                      );
                    },
                  ),
          ),

          const SizedBox(height: 18),

          // INFORMASI PRODUK
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFE8EEF5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product['nama_produk'] ?? '-',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: gelap,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  formatRupiah(widget.product['harga']),
                  style: const TextStyle(
                    fontSize: 23,
                    color: biru,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 17),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 19,
                        color: biru,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Stok tersedia: $stok',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: biru,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Deskripsi Produk',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: gelap,
                  ),
                ),

                const SizedBox(height: 9),

                Text(
                  widget.product['deskripsi'] ?? 'Tidak ada deskripsi.',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // AKSI ADMIN
          if (widget.isAdmin) ...[
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: widget.onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text(
                  'Edit Produk',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: biru,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 11),

            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: hapus,
                icon: const Icon(Icons.delete_outline),
                label: const Text(
                  'Hapus Produk',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ] else ...[
            // JUMLAH PESANAN
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: const Color(0xFFE8EEF5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jumlah Pesanan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: gelap,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pilih jumlah produk',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: jumlah > 1
                            ? () => setState(() => jumlah--)
                            : null,
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: biru,
                        ),
                      ),
                      Text(
                        '$jumlah',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: gelap,
                        ),
                      ),
                      IconButton(
                        onPressed: jumlah < stok
                            ? () => setState(() => jumlah++)
                            : null,
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: biru,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              height: 53,
              child: ElevatedButton.icon(
                onPressed: loading || stok <= 0 ? null : pesan,
                icon: loading
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  loading
                      ? 'Memproses...'
                      : stok <= 0
                          ? 'Stok Habis'
                          : 'Pesan Sekarang',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: biru,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
