class Pegawai {
  final String id;
  final String name;
  final String position;
  final String phone;
  final String email;
  final String address;

  Pegawai({
    required this.id,
    required this.name,
    required this.position,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory Pegawai.fromJson(Map<String, dynamic> json) {
    return Pegawai(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
    );
  }
}
