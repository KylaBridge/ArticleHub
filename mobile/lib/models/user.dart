class User {
  final String id;
  final String uid;
  final String firstName;
  final String lastName;
  final String age;
  final String gender;
  final String contactNumber;
  final String email;
  final String username;
  final String address;
  final bool isActive;
  final String type;
  final String? profileImage;
  final String? bio;
  final DateTime createdAt;

  User({
    required this.id,
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.gender,
    required this.contactNumber,
    required this.email,
    required this.username,
    required this.address,
    required this.isActive,
    required this.type,
    this.profileImage,
    this.bio,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      uid: json['uid'] ?? json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      age: json['age']?.toString() ?? '',
      gender: json['gender'] ?? '',
      contactNumber: json['contactNumber'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      address: json['address'] ?? '',
      isActive: json['isActive'] ?? true,
      type: json['type'] ?? 'user',
      profileImage: json['profileImage'],
      bio: json['bio'],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'age': age,
      'gender': gender,
      'contactNumber': contactNumber,
      'email': email,
      'username': username,
      'address': address,
      'isActive': isActive,
      'type': type,
      'profileImage': profileImage,
      'bio': bio,
    };
  }

  String get fullName => '$firstName $lastName';

  String get displayName => username.isNotEmpty ? username : fullName;

  bool get isAdmin => type.toLowerCase() == 'admin';

  bool get isUser => type.toLowerCase() == 'user';
}
