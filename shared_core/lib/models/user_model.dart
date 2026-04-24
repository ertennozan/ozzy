class UserModel {
  final String id;
  final String email;
  final String role; // 'admin' veya 'user' olabilir
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  // Firebase'den (Firestore) gelen veriyi Dart objesine çevirir
  factory UserModel.fromJson(Map<String, dynamic> json, String documentId) {
    return UserModel(
      id: documentId,
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }

  // Dart objesini Firebase'e (Firestore) kaydetmek için Map'e çevirir
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}