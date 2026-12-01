import 'package:get/get.dart';
import '../models/item_transaksi_model.dart';
import '../models/makanan_model.dart';

class TransaksiController extends GetxController {
  // Daftar item yang masuk ke transaksi saat ini
  final RxList<ItemTransaksiModel> keranjang = <ItemTransaksiModel>[].obs;

  // 1. Tambah menu ke keranjang (jika sudah ada, Qty otomatis bertambah)
  void tambahMenu(MakananModel makanan) {
    final index = keranjang.indexWhere(
          (item) => item.makanan.namaMakanan == makanan.namaMakanan,
    );

    if (index != -1) {
      keranjang[index].qty.value++;
      keranjang.refresh();
    } else {
      keranjang.add(ItemTransaksiModel(makanan: makanan, initialQty: 1));
    }
  }

  // 2. Tambah Qty berdasarkan index item di keranjang
  void tambahQty(int index) {
    keranjang[index].qty.value++;
    keranjang.refresh();
  }

  // 3. Kurangi Qty (jika Qty jadi 0, item otomatis dihapus dari keranjang)
  void kurangiQty(int index) {
    if (keranjang[index].qty.value > 1) {
      keranjang[index].qty.value--;
      keranjang.refresh();
    } else {
      keranjang.removeAt(index);
    }
  }

  // 4. Hapus satu jenis menu langsung dari keranjang
  void hapusItem(int index) {
    keranjang.removeAt(index);
  }

  // 5. Kosongkan keranjang setelah transaksi selesai
  void resetTransaksi() {
    keranjang.clear();
  }

  // --- KALKULASI OTOMATIS SESUAI KETENTUAN ---

  // Total harga seluruh item sebelum diskon dan pajak
  int get subtotal {
    return keranjang.fold(0, (total, item) => total + item.totalPerItem);
  }

  // Ketentuan 1: Jika total belanja lebih dari 100.000, maka diskon 9%
  double get diskon {
    if (subtotal > 100000) {
      return subtotal * 0.09;
    }
    return 0.0;
  }

  // Ketentuan 2: PPN 5% (Subtotal × 0.05)
  double get ppn {
    return subtotal * 0.05;
  }

  // Ketentuan 3: Total Bayar = (Subtotal - Diskon) + PPN (5%)
  double get totalBayar {
    return (subtotal - diskon) + ppn;
  }

  // Helper format angka menjadi format Rupiah tanpa perlu package tambahan
  String formatRupiah(num nominal) {
    final angkaBulat = nominal.round().toString();
    final hasil = angkaBulat.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
    return 'Rp $hasil';
  }
}