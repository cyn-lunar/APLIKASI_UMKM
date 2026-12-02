import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

class FormProdukScreen extends StatefulWidget {
  final Map<String, dynamic>? product;

  const FormProdukScreen({
    super.key,
    this.product,
  });

  @override
  State<FormProdukScreen> createState() => _FormProdukScreenState();
}

class _FormProdukScreenState extends State<FormProdukScreen> {
  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();
  final deskripsiController = TextEditingController();

  Uint8List? gambar;
  String? namaFileGambar;
  bool loading = false;

  static const Color biru = Color(0xFF3977B8);
  static const Color gelap = Color(0xFF243B53);
  static const Color latar = Color(0xFFF4F8FC);

  bool get isEdit => widget.product != null;

  String get gambarLama {
    final image = widget.product?['gambar']?.toString() ?? '';

    if (image.isEmpty) return '';
    if (image.startsWith('http')) return image;

    return '${ApiService.baseUrl}$image';
  }

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      namaController.text =
          widget.product!['nama_produk'].toString();
      hargaController.text =
          widget.product!['harga'].toString();
      stokController.text =
          widget.product!['stok'].toString();
      deskripsiController.text =
          widget.product!['deskripsi']?.toString() ?? '';
    }
  }

  Future<void> pilihGambar() async {
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (!mounted) return;

    setState(() {
      gambar = bytes;
      namaFileGambar = image.name;
    });
  }

  Future<void> simpanProduk() async {
    if (namaController.text.trim().isEmpty ||
        hargaController.text.trim().isEmpty ||
        stokController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama, harga, dan stok wajib diisi.'),
        ),
      );
      return;
    }

    final hargaText = hargaController.text
        .trim()
        .replaceAll('.', '')
        .replaceAll(',', '.');

    final harga = double.tryParse(hargaText);
    final stok = int.tryParse(stokController.text.trim());

    if (harga == null ||
        harga < 0 ||
        stok == null ||
        stok < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga atau stok tidak valid.'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      Map<String, dynamic> result;

      if (isEdit) {
        result = await ApiService.updateProduk(
          id: int.parse(
            widget.product!['id_produk'].toString(),
          ),
          nama: namaController.text.trim(),
          harga: harga.toString(),
          stok: stok.toString(),
          deskripsi: deskripsiController.text.trim(),
          gambar: gambar,
          namaFileGambar: namaFileGambar,
        );
      } else {
        result = await ApiService.tambahProduk(
          nama: namaController.text.trim(),
          harga: harga.toString(),
          stok: stok.toString(),
          deskripsi: deskripsiController.text.trim(),
          gambar: gambar,
          namaFileGambar: namaFileGambar,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Proses selesai',
          ),
        ),
      );

      if (result['id_produk'] != null ||
          result['message'] == 'Produk berhasil diperbarui.') {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan produk: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  InputDecoration dekorasiInput({
    required String hint,
    IconData? icon,
    String? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: biru, size: 21),
      prefixText: prefix,
      filled: true,
      fillColor: const Color(0xFFF6F9FC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE3ECF5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: biru,
          width: 1.4,
        ),
      ),
    );
  }

  Widget judulInput(String judul, {bool wajib = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: gelap,
              fontSize: 13,
            ),
          ),
          if (wajib)
            const Text(
              ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget bagianForm({
    required String judul,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEAF0F6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: gelap,
            ),
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget previewGambar() {
    Widget isi;

    if (gambar != null) {
      isi = Image.memory(
        gambar!,
        width: double.infinity,
        height: 190,
        fit: BoxFit.contain,
      );
    } else if (gambarLama.isNotEmpty) {
      isi = Image.network(
        gambarLama,
        width: double.infinity,
        height: 190,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return const Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: biru,
            ),
          );
        },
      );
    } else {
      isi = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 48,
            color: biru,
          ),
          SizedBox(height: 10),
          Text(
            'Pilih gambar produk',
            style: TextStyle(
              color: gelap,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Ketuk untuk mengambil gambar dari galeri',
            style: TextStyle(
              fontSize: 11,
              color: Colors.blueGrey,
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: loading ? null : pilihGambar,
      child: Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F6FC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFD7E6F5),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Positioned.fill(
                child: Center(child: isi),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: biru,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Produk' : 'Tambah Produk',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: gelap,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: gelap,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFDDEEFF),
                    Color(0xFFF0F7FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: biru,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit
                              ? 'Perbarui Produk'
                              : 'Produk Baru',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: gelap,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Lengkapi informasi produk toko.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF526B82),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            bagianForm(
              judul: 'Foto Produk',
              children: [
                previewGambar(),
                if (namaFileGambar != null) ...[
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 17,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          namaFileGambar!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            bagianForm(
              judul: 'Informasi Produk',
              children: [
                judulInput('Nama Produk', wajib: true),
                TextField(
                  controller: namaController,
                  decoration: dekorasiInput(
                    hint: 'Masukkan nama produk',
                    icon: Icons.inventory_2_outlined,
                  ),
                ),

                const SizedBox(height: 17),

                judulInput('Harga Produk', wajib: true),
                TextField(
                  controller: hargaController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: dekorasiInput(
                    hint: 'Contoh: 5000',
                    icon: Icons.payments_outlined,
                    prefix: 'Rp ',
                  ),
                ),

                const SizedBox(height: 17),

                judulInput('Stok Produk', wajib: true),
                TextField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: dekorasiInput(
                    hint: 'Masukkan jumlah stok',
                    icon: Icons.warehouse_outlined,
                  ),
                ),

                const SizedBox(height: 17),

                judulInput('Deskripsi Produk'),
                TextField(
                  controller: deskripsiController,
                  maxLines: 4,
                  decoration: dekorasiInput(
                    hint: 'Tuliskan deskripsi produk...',
                    icon: Icons.description_outlined,
                  ).copyWith(
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            SizedBox(
              height: 53,
              child: ElevatedButton.icon(
                onPressed: loading ? null : simpanProduk,
                icon: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        isEdit
                            ? Icons.save_outlined
                            : Icons.add,
                      ),
                label: Text(
                  loading
                      ? 'Menyimpan...'
                      : isEdit
                          ? 'Simpan Perubahan'
                          : 'Tambah Produk',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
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

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
