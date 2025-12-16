class UserModel {
  final String phoneNumber;
  final String? name;
  final String? profileImagePath;
  final String? businessName;
  final String? logoPath;
  final UserPurpose purpose;
  final bool isPremium;
  final bool showDate;

  UserModel({
    required this.phoneNumber,
    this.name,
    this.profileImagePath,
    this.businessName,
    this.logoPath,
    this.purpose = UserPurpose.personal,
    this.isPremium = false,
    this.showDate = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'name': name,
      'profileImagePath': profileImagePath,
      'businessName': businessName,
      'logoPath': logoPath,
      'purpose': purpose.toString().split('.').last,
      'isPremium': isPremium,
      'showDate': showDate,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      phoneNumber: json['phoneNumber'] ?? '',
      name: json['name'],
      profileImagePath: json['profileImagePath'],
      businessName: json['businessName'],
      logoPath: json['logoPath'],
      purpose: UserPurpose.values.firstWhere(
        (e) => e.toString().split('.').last == json['purpose'],
        orElse: () => UserPurpose.personal,
      ),
      isPremium: json['isPremium'] ?? false,
      showDate: json['showDate'] ?? true,
    );
  }

  UserModel copyWith({
    String? phoneNumber,
    String? name,
    String? profileImagePath,
    String? businessName,
    String? logoPath,
    UserPurpose? purpose,
    bool? isPremium,
    bool? showDate,
  }) {
    return UserModel(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      businessName: businessName ?? this.businessName,
      logoPath: logoPath ?? this.logoPath,
      purpose: purpose ?? this.purpose,
      isPremium: isPremium ?? this.isPremium,
      showDate: showDate ?? this.showDate,
    );
  }
}

enum UserPurpose { personal, business }
