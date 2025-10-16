class Barcode {
  final String id; // row id
  final String value; // raw barcode string
  final String? imageUrl;
  final DateTime createdAt;

  Barcode({
    required this.id,
    required this.value,
    required this.createdAt,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
        'value': value,
        'created_at': createdAt.toUtc().toIso8601String(),
        if (imageUrl != null) 'image_url': imageUrl,
      };

  static Barcode fromSupabase(Map<String, dynamic> data) {
    return Barcode(
      id: (data['id'] ?? '').toString(),
      value: data['value'] as String? ?? '',
      createdAt: DateTime.tryParse(data['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      imageUrl: data['image_url'] as String?,
    );
  }
}


