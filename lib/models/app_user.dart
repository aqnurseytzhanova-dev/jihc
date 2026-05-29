class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.department,
    required this.profileImage,
    required this.bio,
  });

  final String uid;
  final String fullName;
  final String email;
  final String department;
  final String profileImage;
  final String bio;

  factory AppUser.fromMap(Map<String, dynamic> data) => AppUser(
    uid: data['uid'] ?? '',
    fullName: data['fullName'] ?? '',
    email: data['email'] ?? '',
    department: data['department'] ?? '',
    profileImage: data['profileImage'] ?? '',
    bio: data['bio'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'fullName': fullName,
    'email': email,
    'department': department,
    'profileImage': profileImage,
    'bio': bio,
  };
}
