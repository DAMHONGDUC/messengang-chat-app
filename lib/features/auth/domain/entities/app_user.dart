class AppUser {
  final String uid;
  final String? email;
  final String? name;
  final String? photoUrl;

  const AppUser({required this.uid, this.email, this.name, this.photoUrl});

  AppUser copyWith({String? name, String? photoUrl}) {
    return AppUser(
      uid: uid,
      email: email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
