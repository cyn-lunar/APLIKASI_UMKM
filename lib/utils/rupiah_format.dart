String formatRupiah(dynamic value) {
  final harga = num.tryParse(value.toString()) ?? 0;

  final angka = harga.round().toString();

  final hasil = angka.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp $hasil';
}
