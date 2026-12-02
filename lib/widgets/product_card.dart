import 'package:flutter/material.dart';
import '../utils/rupiah_format.dart';

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final String imageBaseUrl;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.imageBaseUrl,
  });

  String get imageUrl {
    final image = product['gambar']?.toString() ?? '';

    if (image.isEmpty) return '';
    if (image.startsWith('http')) return image;

    return '$imageBaseUrl$image';
  }

  @override
  Widget build(BuildContext context) {
    final nama = product['nama_produk']?.toString() ?? '-';
    final stok = int.tryParse(
          product['stok']?.toString() ?? '0',
        ) ??
        0;

    final stokHabis = stok <= 0;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: const Color(0xFFEAF0F6),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3977B8)
                    .withOpacity(0.07),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: imageUrl.isEmpty
                          ? Container(
                              color: const Color(0xFFEAF2FA),
                              child: const Icon(
                                Icons.inventory_2_outlined,
                                size: 55,
                                color: Color(0xFF5B9BD5),
                              ),
                            )
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                  color: const Color(0xFFEAF2FA),
                                  child: const Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      size: 45,
                                      color: Color(0xFF5B9BD5),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    Positioned(
                      top: 9,
                      right: 9,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: stokHabis
                              ? const Color(0xFFFFE8E8)
                              : const Color(0xFFE4F5EA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          stokHabis ? 'Habis' : 'Tersedia',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: stokHabis
                                ? Colors.red
                                : Colors.green.shade700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  11,
                  10,
                  11,
                  11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF243B53),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      formatRupiah(product['harga']),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF3977B8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 14,
                          color: Colors.blueGrey,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Stok: $stok',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: Color(0xFF3977B8),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
