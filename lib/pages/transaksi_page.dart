import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/list_makanan_controller.dart';
import '../controllers/transaksi_controller.dart';

class TransaksiPage extends StatelessWidget {
  TransaksiPage({super.key});

  // Inisialisasi controller (pakai Get.put agar aman meski halaman dibuka langsung)
  final TransaksiController transaksiC = Get.put(TransaksiController());
  final ListMakananController makananC = Get.put(ListMakananController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          'Transaksi Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: () => _tampilkanBottomSheetMenu(context),
            icon: Icon(Icons.add_circle_outline, color: Colors.white),
            label: Text(
              'Tambah Menu',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (transaksiC.keranjang.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_rounded,
                      size: 80, color: Colors.grey.shade400),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada menu di transaksi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tekan tombol di bawah untuk mulai menambahkan makanan atau minuman ke pesanan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _tampilkanBottomSheetMenu(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.restaurant_menu),
                    label: Text('Pilih Menu Sekarang'),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            // Banner info promo diskon 9%
            _buildBannerDiskon(),

            // Daftar menu yang dipesan
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: transaksiC.keranjang.length,
                itemBuilder: (context, index) {
                  final item = transaksiC.keranjang[index];
                  return Card(
                    margin: EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              item.makanan.gambarUrl,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 64,
                                height: 64,
                                color: Colors.grey.shade300,
                                child: Icon(Icons.fastfood),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.makanan.namaMakanan} (Qty: ${item.qty.value})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Rp ${item.makanan.hargaMakanan} / porsi',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  transaksiC.formatRupiah(item.totalPerItem),
                                  style: TextStyle(
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Kontrol tombol - Qty +
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => transaksiC.kurangiQty(index),
                                icon: Icon(Icons.remove_circle_outline),
                                color: Colors.red.shade400,
                              ),
                              Text(
                                '${item.qty.value}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                onPressed: () => transaksiC.tambahQty(index),
                                icon: Icon(Icons.add_circle_outline),
                                color: Colors.green.shade600,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bagian Rincian Pembayaran & Tombol Bayar
            _buildRingkasanPembayaran(context),
          ],
        );
      }),
    );
  }

  // Banner otomatis memberi tahu status diskon 9%
  Widget _buildBannerDiskon() {
    final dapatDiskon = transaksiC.subtotal > 100000;
    final sisaBelanja = 100001 - transaksiC.subtotal;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: dapatDiskon ? Colors.green.shade100 : Colors.amber.shade100,
      child: Row(
        children: [
          Icon(
            dapatDiskon ? Icons.discount_rounded : Icons.info_outline,
            color: dapatDiskon ? Colors.green.shade800 : Colors.amber.shade900,
            size: 20,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              dapatDiskon
                  ? 'Yeay! Total belanja di atas Rp 100.000, kamu dapat Diskon 9%.'
                  : 'Tambah belanja ${transaksiC.formatRupiah(sisaBelanja)} lagi untuk dapat Diskon 9%!',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: dapatDiskon
                    ? Colors.green.shade900
                    : Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Card Rincian Subtotal, Diskon 9%, PPN 5%, dan Total Bayar
  Widget _buildRingkasanPembayaran(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _barisRincian(
              'Subtotal',
              transaksiC.formatRupiah(transaksiC.subtotal),
            ),
            SizedBox(height: 8),
            _barisRincian(
              'Diskon (9% jika > Rp 100.000)',
              transaksiC.diskon > 0
                  ? '- ${transaksiC.formatRupiah(transaksiC.diskon)}'
                  : 'Rp 0',
              warnaNilai:
              transaksiC.diskon > 0 ? Colors.green.shade700 : Colors.grey,
            ),
            SizedBox(height: 8),
            _barisRincian(
              'PPN (5%)',
              transaksiC.formatRupiah(transaksiC.ppn),
            ),
            Divider(height: 24, thickness: 1),
            _barisRincian(
              'Total Bayar',
              transaksiC.formatRupiah(transaksiC.totalBayar),
              isTotal: true,
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.defaultDialog(
                    title: 'Pembayaran Berhasil',
                    middleText:
                    'Total pembayaran sebesar ${transaksiC.formatRupiah(transaksiC.totalBayar)} telah diproses.',
                    textConfirm: 'Selesai',
                    confirmTextColor: Colors.white,
                    buttonColor: Colors.green.shade700,
                    onConfirm: () {
                      transaksiC.resetTransaksi();
                      Get.back();
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Proses Pembayaran',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barisRincian(
      String label,
      String nilai, {
        bool isTotal = false,
        Color? warnaNilai,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey.shade700,
          ),
        ),
        Text(
          nilai,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: warnaNilai ??
                (isTotal ? Colors.green.shade800 : Colors.black87),
          ),
        ),
      ],
    );
  }

  // Modal Bottom Sheet untuk memilih & menambah menu dari ListMakananController
  void _tampilkanBottomSheetMenu(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.65,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Text(
              'Pilih Menu Tambahan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: makananC.listMakanan.length,
                separatorBuilder: (_, __) => Divider(),
                itemBuilder: (context, index) {
                  final makanan = makananC.listMakanan[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        makanan.gambarUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      makanan.namaMakanan,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Rp ${makanan.hargaMakanan}'),
                    trailing: ElevatedButton(
                      onPressed: () {
                        transaksiC.tambahMenu(makanan);
                        Get.snackbar(
                          'Menu Ditambahkan',
                          '${makanan.namaMakanan} masuk ke transaksi',
                          snackPosition: SnackPosition.TOP,
                          duration: Duration(seconds: 1),
                          backgroundColor: Colors.green.shade400,
                          colorText: Colors.white,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text('+ Tambah'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}