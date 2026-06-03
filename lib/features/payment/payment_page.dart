import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/services/payment_service.dart';
import 'payment_status_page.dart';

/// Opens Midtrans Snap payment URL in a WebView.
/// Auto-polls order status and navigates to PaymentStatusPage on completion.
class PaymentPage extends StatefulWidget {
  final String orderId;
  final String redirectUrl;
  final String packageName;
  final int amount;

  const PaymentPage({
    super.key,
    required this.orderId,
    required this.redirectUrl,
    required this.packageName,
    required this.amount,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  late final WebViewController _controller;
  final _paymentService = PaymentService();
  Timer? _pollTimer;
  bool _isLoading = true;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
    // Start polling after 5s (give user time to pay), then every 3s
    Future.delayed(const Duration(seconds: 5), _startPolling);
  }

  void _initWebView() {
    if (kIsWeb) {
      // Flutter Web: open Midtrans in new tab, poll for status
      launchUrl(Uri.parse(widget.redirectUrl), mode: LaunchMode.externalApplication);
      _isLoading = false;
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _isLoading = true),
        onPageFinished: (url) {
          setState(() => _isLoading = false);
          _checkUrlForCompletion(url);
        },
        onNavigationRequest: (req) {
          _checkUrlForCompletion(req.url);
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.redirectUrl));
  }

  void _checkUrlForCompletion(String url) {
    if (url.contains('/payment/finish') ||
        url.contains('/payment/error') ||
        url.contains('/payment/pending') ||
        url.contains('transaction_status=settlement') ||
        url.contains('transaction_status=capture')) {
      _stopPolling();
      Future.delayed(const Duration(milliseconds: 500), _checkStatus);
    }
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _checkStatus());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _checkStatus() async {
    if (_navigated) return;
    final order = await _paymentService.getOrderStatus(widget.orderId);
    if (order == null) return;

    if (order.isPaid || order.isFailed) {
      _stopPolling();
      if (!mounted || _navigated) return;
      _navigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PaymentStatusPage(order: order)),
      );
    }
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        // ── Header gradient ──
        Positioned(
          left: 0, right: 0, top: 0, height: sy(99),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.00, 0.37),
                end: Alignment(1.00, 0.63),
                colors: [_navy, _teal],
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

        // ── Back + Title ──
        Positioned(
          left: sx(13), top: sy(111),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back_ios_new, size: sx(20), color: _navy),
            ),
            SizedBox(width: sx(8)),
            Text('Pembayaran',
                style: TextStyle(color: _navy, fontSize: sx(16),
                    fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
          ]),
        ),

        // ── Order info bar ──
        Positioned(
          left: sx(20), right: sx(20), top: sy(142),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(10)),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FCFF),
              borderRadius: BorderRadius.circular(sx(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(widget.packageName,
                      style: TextStyle(color: _navy, fontSize: sx(12),
                          fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                ),
                Text(
                  'Rp ${widget.amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                  style: TextStyle(color: _teal, fontSize: sx(12),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),

        // ── WebView (mobile) / Polling UI (web) ──
        Positioned(
          left: 0, right: 0, top: sy(185), bottom: 0,
          child: kIsWeb
              ? _buildWebFallback(sx, sy)
              : Stack(children: [
                  WebViewWidget(controller: _controller),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator(
                        color: Color(0xFF016178))),
                ]),
        ),
      ]),
    );
  }

  Widget _buildWebFallback(
      double Function(double) sx, double Function(double) sy) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sx(32)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFF016178)),
            SizedBox(height: sy(24)),
            Text(
              'Halaman pembayaran telah dibuka di tab baru.\nSelesaikan pembayaran di sana, lalu kembali ke sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF132440),
                fontSize: sx(12),
                fontFamily: 'Poppins',
                height: 1.6,
              ),
            ),
            SizedBox(height: sy(24)),
            GestureDetector(
              onTap: _checkStatus,
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: sx(24), vertical: sy(12)),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF132440), Color(0xFF016178)],
                  ),
                  borderRadius: BorderRadius.circular(sx(12)),
                ),
                child: Text('Cek Status Pembayaran',
                  style: TextStyle(color: Colors.white, fontSize: sx(12),
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
