import '../../../../l10n/app_localizations.dart';

enum OkuCategory {
  physical('PHYSICAL'),
  vision('VISION'),
  hearing('HEARING'),
  learning('LEARNING'),
  mental('MENTAL'),
  speech('SPEECH'),
  multiple('MULTIPLE');

  const OkuCategory(this.apiValue);
  final String apiValue;

  static OkuCategory? fromApi(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final upper = raw.trim().toUpperCase();
    for (final v in OkuCategory.values) {
      if (v.apiValue == upper) return v;
    }
    return null;
  }

  String localizedLabel(AppLocalizations l10n) => switch (this) {
        OkuCategory.physical => l10n.okuPhysical,
        OkuCategory.vision => l10n.okuVision,
        OkuCategory.hearing => l10n.okuHearing,
        OkuCategory.learning => l10n.okuLearning,
        OkuCategory.mental => l10n.okuMental,
        OkuCategory.speech => l10n.okuSpeech,
        OkuCategory.multiple => l10n.okuMultiple,
      };
}

enum Gender {
  male('Male'),
  female('Female');

  const Gender(this.apiValue);
  final String apiValue;

  static Gender? fromApi(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final lower = raw.trim().toLowerCase();
    for (final v in Gender.values) {
      if (v.apiValue.toLowerCase() == lower) return v;
    }
    return null;
  }

  String localizedLabel(AppLocalizations l10n) => switch (this) {
        Gender.male => l10n.genderMale,
        Gender.female => l10n.genderFemale,
      };
}

enum MembershipStatus {
  pending('Pending'),
  active('Active'),
  expired('Expired'),
  rejected('Rejected'),
  deactivated('Deactivated');

  const MembershipStatus(this.apiValue);
  final String apiValue;

  static MembershipStatus fromApi(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    for (final v in MembershipStatus.values) {
      if (v.apiValue.toLowerCase() == lower) return v;
    }
    return MembershipStatus.pending;
  }

  String localizedLabel(AppLocalizations l10n) => switch (this) {
        MembershipStatus.pending => l10n.statusPending,
        MembershipStatus.active => l10n.statusActive,
        MembershipStatus.expired => l10n.statusExpired,
        MembershipStatus.rejected => l10n.statusRejected,
        MembershipStatus.deactivated => l10n.statusDeactivated,
      };
}

class MembershipType {
  const MembershipType({
    required this.id,
    required this.name,
    required this.code,
    required this.fee,
    this.description,
  });

  final int id;
  final String name;
  final String code;
  final double fee;
  final String? description;

  factory MembershipType.fromJson(Map<String, dynamic> json) {
    return MembershipType(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString(),
    );
  }
}

class IlcklAuthUser {
  const IlcklAuthUser({required this.id, required this.email});

  final String id;
  final String email;

  factory IlcklAuthUser.fromJson(Map<String, dynamic> json) {
    return IlcklAuthUser(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }
}

/// Full member record returned by `/auth/login`, `/me`, and `PATCH /me`.
/// NOTE: `membership_type` here is a nested [MembershipType] object (or null),
/// unlike `/me/card` where it is a plain `String?`.
class Member {
  const Member({
    required this.id,
    this.membershipNo,
    required this.fullName,
    this.icNumber,
    required this.email,
    this.phoneNumber,
    this.address,
    this.okuCategory,
    this.profilePhoto,
    required this.membershipStatus,
    this.membershipType,
    this.registrationDate,
    this.expiryDate,
    this.isExpired = false,
    this.title,
    this.gender,
    this.nationality,
    this.dateOfBirth,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? membershipNo;
  final String fullName;
  final String? icNumber;
  final String email;
  final String? phoneNumber;
  final String? address;
  final OkuCategory? okuCategory;
  final String? profilePhoto;
  final MembershipStatus membershipStatus;
  final MembershipType? membershipType;
  final String? registrationDate;
  final String? expiryDate;
  final bool isExpired;
  final String? title;
  final Gender? gender;
  final String? nationality;
  final String? dateOfBirth;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get canViewDigitalCard =>
      membershipStatus == MembershipStatus.active ||
      membershipStatus == MembershipStatus.expired;

  Member copyWith({
    MembershipStatus? membershipStatus,
    String? membershipNo,
  }) {
    return Member(
      id: id,
      membershipNo: membershipNo ?? this.membershipNo,
      fullName: fullName,
      icNumber: icNumber,
      email: email,
      phoneNumber: phoneNumber,
      address: address,
      okuCategory: okuCategory,
      profilePhoto: profilePhoto,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      membershipType: membershipType,
      registrationDate: registrationDate,
      expiryDate: expiryDate,
      isExpired: isExpired,
      title: title,
      gender: gender,
      nationality: nationality,
      dateOfBirth: dateOfBirth,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    final typeRaw = json['membership_type'];
    final membershipType = typeRaw is Map
        ? MembershipType.fromJson(Map<String, dynamic>.from(typeRaw))
        : null;

    return Member(
      id: (json['id'] ?? '').toString(),
      membershipNo: json['membership_no']?.toString(),
      fullName: (json['full_name'] ?? '').toString(),
      icNumber: json['ic_number']?.toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: json['phone_number']?.toString(),
      address: json['address']?.toString(),
      okuCategory: OkuCategory.fromApi(json['oku_category']?.toString()),
      profilePhoto: json['profile_photo']?.toString(),
      membershipStatus:
          MembershipStatus.fromApi(json['membership_status']?.toString()),
      membershipType: membershipType,
      registrationDate: json['registration_date']?.toString(),
      expiryDate: json['expiry_date']?.toString(),
      isExpired: json['is_expired'] == true,
      title: json['title']?.toString(),
      gender: Gender.fromApi(json['gender']?.toString()),
      nationality: json['nationality']?.toString(),
      dateOfBirth: json['date_of_birth']?.toString(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'].toString()),
    );
  }
}

/// Compact digital membership card returned by `GET /api/v1/me/card`.
/// NOTE: `membership_type` here is a plain `String?` (the type name),
/// intentionally kept separate from [Member] to avoid shape mismatches.
class MembershipCard {
  const MembershipCard({
    required this.membershipNo,
    required this.fullName,
    this.okuCategory,
    this.membershipTypeName,
    required this.membershipStatus,
    this.registrationDate,
    this.expiryDate,
    required this.isActive,
    required this.isExpired,
    this.profilePhoto,
  });

  final String membershipNo;
  final String fullName;
  final OkuCategory? okuCategory;
  final String? membershipTypeName;
  final MembershipStatus membershipStatus;
  final String? registrationDate;
  final String? expiryDate;
  final bool isActive;
  final bool isExpired;
  final String? profilePhoto;

  factory MembershipCard.fromJson(Map<String, dynamic> json) {
    final rawType = json['membership_type'];
    final typeName = rawType is String
        ? rawType
        : (rawType is Map ? rawType['name']?.toString() : null);

    return MembershipCard(
      membershipNo: (json['membership_no'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      okuCategory: OkuCategory.fromApi(json['oku_category']?.toString()),
      membershipTypeName: typeName,
      membershipStatus:
          MembershipStatus.fromApi(json['membership_status']?.toString()),
      registrationDate: json['registration_date']?.toString(),
      expiryDate: json['expiry_date']?.toString(),
      isActive: json['is_active'] == true,
      isExpired: json['is_expired'] == true,
      profilePhoto: json['profile_photo']?.toString(),
    );
  }
}

class IlcklSession {
  const IlcklSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
    this.member,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final IlcklAuthUser user;
  final Member? member;

  factory IlcklSession.fromLoginJson(Map<String, dynamic> json) {
    final memberRaw = json['member'];
    return IlcklSession(
      accessToken: (json['access_token'] ?? '').toString(),
      refreshToken: (json['refresh_token'] ?? '').toString(),
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 3600,
      user: IlcklAuthUser.fromJson(
        Map<String, dynamic>.from((json['user'] as Map?) ?? const {}),
      ),
      member: memberRaw is Map
          ? Member.fromJson(Map<String, dynamic>.from(memberRaw))
          : null,
    );
  }
}

class MemberApplicationRequest {
  const MemberApplicationRequest({
    required this.fullName,
    required this.icNumber,
    required this.email,
    this.phoneNumber,
    this.address,
    this.okuCategory,
    this.membershipTypeId,
    this.title,
    this.gender,
    this.nationality,
    this.dateOfBirth,
  });

  final String fullName;
  final String icNumber;
  final String email;
  final String? phoneNumber;
  final String? address;
  final OkuCategory? okuCategory;
  final int? membershipTypeId;
  final String? title;
  final Gender? gender;
  final String? nationality;
  final String? dateOfBirth;

  Map<String, dynamic> toJson() {
    String? clean(String? v) {
      final t = v?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    return {
      'full_name': fullName.trim(),
      'ic_number': icNumber.trim(),
      'email': email.trim().toLowerCase(),
      if (clean(phoneNumber) != null) 'phone_number': clean(phoneNumber),
      if (clean(address) != null) 'address': clean(address),
      if (okuCategory != null) 'oku_category': okuCategory!.apiValue,
      if (membershipTypeId != null) 'membership_type_id': membershipTypeId,
      if (clean(title) != null) 'title': clean(title),
      if (gender != null) 'gender': gender!.apiValue,
      if (clean(nationality) != null) 'nationality': clean(nationality),
      if (clean(dateOfBirth) != null) 'date_of_birth': clean(dateOfBirth),
    };
  }
}

class MemberProfileUpdateRequest {
  const MemberProfileUpdateRequest({
    this.fullName,
    this.phoneNumber,
    this.address,
    this.okuCategory,
    this.title,
    this.gender,
    this.nationality,
    this.dateOfBirth,
  });

  final String? fullName;
  final String? phoneNumber;
  final String? address;
  final OkuCategory? okuCategory;
  final String? title;
  final Gender? gender;
  final String? nationality;
  final String? dateOfBirth;

  /// Emits strictly the 8 allowlisted fields accepted by `PATCH /api/v1/me`.
  Map<String, dynamic> toAllowlistedJson() {
    String? nullableOrTrim(String? v) {
      if (v == null) return null;
      final t = v.trim();
      return t.isEmpty ? null : t;
    }

    return {
      if (fullName != null && fullName!.trim().isNotEmpty)
        'full_name': fullName!.trim(),
      'phone_number': nullableOrTrim(phoneNumber),
      'address': nullableOrTrim(address),
      'oku_category': okuCategory?.apiValue,
      'title': nullableOrTrim(title),
      'gender': gender?.apiValue,
      'nationality': nullableOrTrim(nationality),
      'date_of_birth': nullableOrTrim(dateOfBirth),
    };
  }
}
