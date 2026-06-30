class Post {
  final int? id;
  final String title;
  final String location;
  final String description;
  final String status;
  final String station;
  final String date;
  final String imageUrl;
  final String? imagePath;

  const Post({
    this.id,
    required this.title,
    required this.location,
    required this.description,
    required this.status,
    this.station = '',
    this.date = 'Hari ini',
    this.imageUrl =
        'https://images.unsplash.com/photo-1529101091764-c3526daf38fe?auto=format&fit=crop&w=800&q=80',
    this.imagePath,
  });

  Post copyWith({
    int? id,
    String? title,
    String? location,
    String? description,
    String? status,
    String? station,
    String? date,
    String? imageUrl,
    String? imagePath,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      description: description ?? this.description,
      status: status ?? this.status,
      station: station ?? this.station,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'location': location,
      'description': description,
      'status': status,
      'imagePath': imagePath,
    };
  }

  factory Post.fromMap(Map<String, dynamic> map) {
    final locationValue = map['location'] as String;
    return Post(
      id: map['id'] as int?,
      title: map['title'] as String,
      location: locationValue,
      description: map['description'] as String,
      status: map['status'] as String,
      station: locationValue,
      date: 'Hari ini',
      imageUrl:
          'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?auto=format&fit=crop&w=800&q=80',
      imagePath: map['imagePath'] as String?,
    );
  }

  bool get isFound => status.toLowerCase() == 'ditemukan';
}
