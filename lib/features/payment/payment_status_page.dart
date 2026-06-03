import 'package:flutter/material.dart';
import '../../core/services/payment_service.dart';
import '../home/home_screen.dart';

/// Shown after Midtrans payment completes (success / failed / pending).
class PaymentStatusPage extends StatelessWidget {
  final OrderModel order;

  const PaymentStatusPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    const navy = Color(0xFF132440);
    const teal = Color(0xFF016178);

    final isPaid   = order.isPaid;
    final isFailed = order.isFailed;

    final icon  = isPaid   ? Icons.check_circle_rounded
                : isFailed ? Icons.cancel_rounded
                : Icons.access_time_rounded;

    final color = isPaid   ? const Color(0xFF22C55E)
                : isFailed ? const Color(0xFFEF4444)
                : const Color(0xFFF59E0B);

    final title    = isPaid   ? 'Pembayaran Berhasil!'
                   : isFailed ? 'Pembayaran Gagal'
                   : 'Menunggu Pembayaran';

    final subtitle = isPaid
        ? 'Selamat! Akses ke paket ${order.packageName ?? ''} sudah aktif.'
        : isFailed
            ? 'Transaksi dibatalkan atau kedaluwarsa. Silakan coba lagi.'
            : 'Pembayaran sedang diverifikasi. Cek kembali beberapa saat lagi.';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        Positioned(
          left: 0, right: 0, top: 0, height: sy(99),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.00, 0.37),
                end: Alignment(1.00, 0.63),
                colors: [navy, teal],
              ),
            ),
            child: Image.asset('assets/images/backgroundBaru.png',
                fit: BoxFit.cover, alignment: Alignment.topCenter),
          ),
        ),
        Positioned(left: 0, right: 0, top: sy(99), bottom: 0,
            child: Container(color: Colors.white)),
        Positioned(
          left: sx(20), top: sy(55),
          child: Image.asset('assets/images/logoBaru.png',
              width: sx(84), height: sy(28.33), fit: BoxFit.contain),
        ),

        // ── Content ──
        Positioned(
          left: sx(20), right: sx(20),
          top: sy(120), bottom: sy(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status icon
              Container(
                width: sx(100), height: sx(100),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: sx(58), color: color),
              ),
              SizedBox(height: sy(24)),

              Text(title, textAlign: TextAlign.center,
                style: TextStyle(color: navy, fontSize: sx(20),
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
              SizedBox(height: sy(10)),

              Text(subtitle, textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.55),
                  fontSize: sx(12), fontFamily: 'Poppins', height: 1.6,
                )),
              SizedBox(height: sy(28)),

              // Order summary card
              Container(
                padding: EdgeInsets.all(sx(16)),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(sx(16)),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(children: [
                  _row(sx, 'Order ID', order.orderId, monospace: true),
                  _row(sx, 'Paket',    order.packageName ?? '-'),
                  _row(sx, 'Total',    order.amountFormatted, bold: true),
                  _row(sx, 'Status',   order.status.toUpperCase(),
                      color: color),
                ]),
              ),
              SizedBox(height: sy(28)),

              // CTA
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: sy(48),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [navy, teal],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(sx(16)),
                  ),
                  child: Center(
                    child: Text(
                      isPaid ? 'Ke Dashboard' : 'Kembali ke Beranda',
                      style: TextStyle(color: Colors.white, fontSize: sx(14),
                          fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _row(double Function(double) sx, String label, String value,
      {bool monospace = false, bool bold = false, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: sx(5)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            color: Colors.black.withValues(alpha: 0.45),
            fontSize: sx(11), fontFamily: 'Poppins',
          )),
          Flexible(
            child: Text(value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color ?? const Color(0xFF132440),
                fontSize: sx(11),
                fontFamily: monospace ? 'monospace' : 'Poppins',
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              )),
          ),
        ],
      ),
    );
  }
}
