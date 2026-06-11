class User {
  final String? id;
  final String email;
  final String password;
  final String role; // 'admin' atau 'kasir'
  final String businessName;
  final String businessAddress;
  final DateTime? createdAt;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.businessName,
    this.businessAddress = '',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'role': role,
      'business_name': businessName,
      'business_address': businessAddress,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toString(),
      email: map['email'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
      businessName: map['business_name'] as String? ?? 'Kalkulator Menu',
      businessAddress: map['business_address'] as String? ?? '',
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(map['created_at'].toString()),
    );
  }
}
