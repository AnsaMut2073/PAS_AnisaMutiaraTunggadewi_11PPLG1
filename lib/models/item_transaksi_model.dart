import 'package:get/get.dart';
import 'makanan_model.dart';

class ItemTransaksiModel {
  final MakananModel makanan;
  RxInt qty;

  ItemTransaksiModel({
    required this.makanan,
    int initialQty = 1,
  }) : qty = initialQty.obs;

  // Mengubah String "25.000" menjadi int 25000 agar bisa dihitung
  int get hargaSatuan {
    final bersih = makanan.hargaMakanan.replaceAll('.', '').trim();
    return int.tryParse(bersih) ?? 0;
  }

  // Menghitung total harga untuk menu ini saja (harga × qty)
  int get totalPerItem => hargaSatuan * qty.value;
}