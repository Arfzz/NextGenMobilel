class PackageModel {
  final String id;
  final String title;
  final String deadlineDate;
  final double price;
  final double oldPrice;
  final List<String> features;
  final List<String> requirements;
  final List<String> checkpoints;
  final String? url;
  final String? coverImage;

  const PackageModel({
    required this.id,
    required this.title,
    required this.deadlineDate,
    required this.price,
    required this.oldPrice,
    required this.features,
    this.requirements = const [],
    this.checkpoints = const [],
    this.url,
    this.coverImage,
  });

  static List<String> _parseList(dynamic value) {
    if (value is Iterable) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  factory PackageModel.fromJson(Map<String, dynamic> json) => PackageModel(
        id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
        title: json['nama_beasiswa'] ?? json['title'] ?? '',
        deadlineDate: json['deadline'] ?? json['deadline_date'] ?? '',
        price: (json['harga'] as num?)?.toDouble() ?? (json['price'] as num?)?.toDouble() ?? 0,
        oldPrice: (json['old_price'] as num?)?.toDouble() ?? 0,
        features: _parseList(json['benefit'] ?? json['features']),
        requirements: _parseList(json['persyaratan']),
        checkpoints: _parseList(json['fase_checkpoint']),
        url: json['url'],
        coverImage: json['cover_image'] ?? json['gambar'],
      );

  /// Format price to Rupiah string (e.g. "Rp 49.000")
  String get priceFormatted {
    final val = price.toInt();
    final str = val.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $str';
  }

  String get oldPriceFormatted {
    final val = oldPrice.toInt();
    final str = val.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $str';
  }

  /// Format deadline to readable (e.g. "Ditutup 03 Juni 2026")
  String get deadlineFormatted {
    if (deadlineDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(deadlineDate);
      const months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return 'Ditutup ${dt.day.toString().padLeft(2, '0')} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return deadlineDate;
    }
  }

  int get daysUntilDeadline {
    if (deadlineDate.isEmpty) return 0;
    try {
      final deadline = DateTime.parse(deadlineDate);
      return deadline.difference(DateTime.now()).inDays;
    } catch (_) {
      return 0;
    }
  }
}
