import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';

class OrderModel {
  final String orderId;
  final String snapToken;
  final String redirectUrl;
  final int amount;
  final String status;
  final String? packageName;
  final String? paidAt;

  const OrderModel({
    required this.orderId,
    required this.snapToken,
    required this.redirectUrl,
    required this.amount,
    required this.status,
    this.packageName,
    this.paidAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        orderId:     json['order_id']?.toString()     ?? '',
        snapToken:   json['snap_token']?.toString()   ?? '',
        redirectUrl: json['redirect_url']?.toString() ?? '',
        amount:      (json['amount'] as num?)?.toInt() ?? 0,
        status:      json['status']?.toString()        ?? 'pending',
        packageName: json['package_name']?.toString(),
        paidAt:      json['paid_at']?.toString(),
      );

  bool get isPaid    => status == 'paid';
  bool get isPending => status == 'pending';
  bool get isFailed  => status == 'failed' || status == 'expired';

  String get amountFormatted {
    final s = amount.toString();
    final reversed = s.split('').reversed.toList();
    final buf = <String>[];
    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.add('.');
      buf.add(reversed[i]);
    }
    return 'Rp ${buf.reversed.join()}';
  }
}

class PaymentService {
  final _client = ApiClient();

  /// POST /api/v1/orders — create order and get Snap token.
  /// Returns (OrderModel, null) on success, or (null, errorMessage) on failure.
  Future<(OrderModel?, String?)> createOrder(String packageId) async {
    try {
      final res = await _client.post(
        '${ApiConstants.baseUrl}/orders',
        data: {'package_id': packageId},
      );
      return (OrderModel.fromJson(res.data as Map<String, dynamic>), null);
    } on DioException catch (e) {
      final msg = (e.response?.data as Map<String, dynamic>?)?['message']?.toString();
      return (null, msg ?? 'Gagal membuat transaksi. Silakan coba lagi.');
    } catch (_) {
      return (null, 'Gagal membuat transaksi. Silakan coba lagi.');
    }
  }

  /// GET /api/v1/orders/{orderId}/status
  Future<OrderModel?> getOrderStatus(String orderId) async {
    try {
      final res = await _client.get(
          '${ApiConstants.baseUrl}/orders/$orderId/status');
      return OrderModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      return null;
    }
  }
}
