class PetModel {
  final int petId;
  final String name;
  final int age;
  final String breed;
  final String gender;
  final String type;
  final String ownerName;
  final String email;
  final String password;
  final String phone;
  final double suitableWeight;
  final String? profilePic; // new field

  PetModel({
    required this.petId,
    required this.name,
    required this.age,
    required this.breed,
    required this.gender,
    required this.type,
    required this.ownerName,
    required this.email,
    required this.password,
    required this.phone,
    required this.suitableWeight,
    this.profilePic,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) {
    return PetModel(
      petId: json['petId'] ?? json['petid'] ?? json['petID'] ?? 0,
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      breed: json['breed'] ?? '',
      gender: json['gender'] ?? '',
      type: json['type'] ?? '',
      ownerName: json['ownerName'] ?? json['ownername'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      phone: json['phone'] ?? '',
      suitableWeight: (json['suitableWeight'] is double)
          ? json['suitableWeight']
          : (json['suitableWeight'] is int)
              ? (json['suitableWeight'] as int).toDouble()
              : double.tryParse(json['suitableWeight'].toString()) ?? 0.0,
      profilePic: json['profilePic'] != null
          ? json['profilePic'].toString()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'petId': petId,
      'name': name,
      'age': age,
      'breed': breed,
      'gender': gender,
      'type': type,
      'ownerName': ownerName,
      'email': email,
      'password': password,
      'phone': phone,
      'suitableWeight': suitableWeight,
    };
    if (profilePic != null) {
      map['profilePic'] = profilePic;
    }
    return map;
  }
}
