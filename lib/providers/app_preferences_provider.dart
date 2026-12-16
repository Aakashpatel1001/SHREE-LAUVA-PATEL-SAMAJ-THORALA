import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileData {
  const UserProfileData({
    required this.fullName,
    required this.mobile,
    required this.village,
    this.bloodGroup = '',
    this.email = '',
    this.photoUrl = '',
  });

  final String fullName;
  final String mobile;
  final String village;
  final String bloodGroup;
  final String email;
  final String photoUrl;

  factory UserProfileData.defaults({bool isEnglish = false}) {
    return UserProfileData(
      fullName: isEnglish ? 'Samaj Member' : 'સમાજ સભ્ય',
      mobile: '+91 98000 00000',
      village: isEnglish ? 'Thorala' : 'થોરાળા',
      bloodGroup: 'O+',
      email: '',
      photoUrl: '',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fullName': fullName,
        'mobile': mobile,
        'village': village,
        'bloodGroup': bloodGroup,
        'email': email,
        'photoUrl': photoUrl,
      };

  factory UserProfileData.fromJson(Map<String, dynamic> map) {
    return UserProfileData(
      fullName: (map['fullName'] as String?) ?? '',
      mobile: (map['mobile'] as String?) ?? '',
      village: (map['village'] as String?) ?? '',
      bloodGroup: (map['bloodGroup'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      photoUrl: (map['photoUrl'] as String?) ?? '',
    );
  }

  UserProfileData copyWith({
    String? fullName,
    String? mobile,
    String? village,
    String? bloodGroup,
    String? email,
    String? photoUrl,
  }) {
    return UserProfileData(
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      village: village ?? this.village,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class FamilyMemberItem {
  const FamilyMemberItem({
    required this.id,
    required this.name,
    required this.relation,
    this.mobile = '',
    this.bloodGroup = '',
  });

  final String id;
  final String name;
  final String relation;
  final String mobile;
  final String bloodGroup;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'relation': relation,
        'mobile': mobile,
        'bloodGroup': bloodGroup,
      };

  factory FamilyMemberItem.fromJson(Map<String, dynamic> map) {
    return FamilyMemberItem(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      relation: (map['relation'] as String?) ?? '',
      mobile: (map['mobile'] as String?) ?? '',
      bloodGroup: (map['bloodGroup'] as String?) ?? '',
    );
  }
}

class UserBookingItem {
  const UserBookingItem({
    required this.id,
    required this.purpose,
    required this.dateIso,
    required this.hallSection,
    required this.status,
    this.notes = '',
  });

  final String id;
  final String purpose;
  final String dateIso;
  final String hallSection;
  final String status; // 'confirmed' | 'pending'
  final String notes;

  DateTime get date => DateTime.tryParse(dateIso) ?? DateTime.now();

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'purpose': purpose,
        'dateIso': dateIso,
        'hallSection': hallSection,
        'status': status,
        'notes': notes,
      };

  factory UserBookingItem.fromJson(Map<String, dynamic> map) {
    return UserBookingItem(
      id: (map['id'] as String?) ?? '',
      purpose: (map['purpose'] as String?) ?? '',
      dateIso: (map['dateIso'] as String?) ?? DateTime.now().toIso8601String(),
      hallSection: (map['hallSection'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'pending',
      notes: (map['notes'] as String?) ?? '',
    );
  }
}

/// Persists user profile details, family members, my bookings,
/// notification toggles, and font scaling locally in SharedPreferences.
class AppPreferencesProvider extends ChangeNotifier {
  static const String _profileKey = 'samaj_user_profile_v1';
  static const String _familyKey = 'samaj_family_members_v1';
  static const String _bookingsKey = 'samaj_user_bookings_v1';
  static const String _notifAllKey = 'samaj_notif_all';
  static const String _notifEventsKey = 'samaj_notif_events';
  static const String _notifNoticesKey = 'samaj_notif_notices';
  static const String _notifBookingsKey = 'samaj_notif_bookings';
  static const String _fontScaleKey = 'samaj_font_scale';
  static const String _readNoticeIdsKey = 'samaj_read_notice_ids_v1';

  static const List<double> supportedScales = <double>[0.9, 1.0, 1.15, 1.3];

  UserProfileData _profile = UserProfileData.defaults();
  List<FamilyMemberItem> _familyMembers = <FamilyMemberItem>[];
  List<UserBookingItem> _bookings = <UserBookingItem>[];
  Set<String> _readNoticeIds = <String>{};

  bool _allNotifications = true;
  bool _eventNotifications = true;
  bool _noticeNotifications = true;
  bool _bookingNotifications = true;
  double _fontScale = 1.0;

  UserProfileData get profile => _profile;
  List<FamilyMemberItem> get familyMembers =>
      List<FamilyMemberItem>.unmodifiable(_familyMembers);
  List<UserBookingItem> get bookings =>
      List<UserBookingItem>.unmodifiable(_bookings);
  Set<String> get readNoticeIds => Set<String>.unmodifiable(_readNoticeIds);

  bool isNoticeRead(String id) => _readNoticeIds.contains(id);

  int unreadCount(Iterable<String> ids) =>
      ids.where((id) => !_readNoticeIds.contains(id)).length;

  bool get allNotifications => _allNotifications;
  bool get eventNotifications => _allNotifications && _eventNotifications;
  bool get noticeNotifications => _allNotifications && _noticeNotifications;
  bool get bookingNotifications => _allNotifications && _bookingNotifications;
  double get fontScale => _fontScale;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final profileRaw = prefs.getString(_profileKey);
    if (profileRaw != null && profileRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(profileRaw) as Map<String, dynamic>;
        _profile = UserProfileData.fromJson(decoded);
      } catch (_) {
        _profile = UserProfileData.defaults();
      }
    }

    final familyRaw = prefs.getString(_familyKey);
    if (familyRaw != null && familyRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(familyRaw) as List<dynamic>;
        _familyMembers = decoded
            .whereType<Map<String, dynamic>>()
            .map(FamilyMemberItem.fromJson)
            .toList();
      } catch (_) {
        _familyMembers = <FamilyMemberItem>[];
      }
    }

    final bookingsRaw = prefs.getString(_bookingsKey);
    if (bookingsRaw != null && bookingsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(bookingsRaw) as List<dynamic>;
        _bookings = decoded
            .whereType<Map<String, dynamic>>()
            .map(UserBookingItem.fromJson)
            .toList();
      } catch (_) {
        _bookings = <UserBookingItem>[];
      }
    } else {
      // Seed one sample upcoming booking so first-time users see how it works.
      _bookings = <UserBookingItem>[
        UserBookingItem(
          id: 'sample_b1',
          purpose: 'કૌટુંબિક શુભ પ્રસંગ',
          dateIso: DateTime(2027, 1, 24).toIso8601String(),
          hallSection: 'સમાજ વાડી મુખ્ય હોલ',
          status: 'confirmed',
          notes: 'સવારે ૮:૦૦ થી રાત્રે ૧૦:૦૦ વાગ્યા સુધી',
        ),
      ];
    }

    _allNotifications = prefs.getBool(_notifAllKey) ?? true;
    _eventNotifications = prefs.getBool(_notifEventsKey) ?? true;
    _noticeNotifications = prefs.getBool(_notifNoticesKey) ?? true;
    _bookingNotifications = prefs.getBool(_notifBookingsKey) ?? true;

    final savedScale = prefs.getDouble(_fontScaleKey) ?? 1.0;
    _fontScale = supportedScales.contains(savedScale) ? savedScale : 1.0;

    final savedReadIds = prefs.getStringList(_readNoticeIdsKey);
    if (savedReadIds != null) {
      _readNoticeIds = savedReadIds.toSet();
    }

    notifyListeners();
  }

  Future<void> updateProfile(UserProfileData updated) async {
    _profile = updated;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(updated.toJson()));
  }

  Future<void> addOrUpdateFamilyMember(FamilyMemberItem member) async {
    final index = _familyMembers.indexWhere((m) => m.id == member.id);
    if (index >= 0) {
      _familyMembers[index] = member;
    } else {
      _familyMembers.add(member);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _familyKey,
      jsonEncode(_familyMembers.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> removeFamilyMember(String id) async {
    _familyMembers.removeWhere((m) => m.id == id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _familyKey,
      jsonEncode(_familyMembers.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addBooking(UserBookingItem booking) async {
    _bookings.insert(0, booking);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _bookingsKey,
      jsonEncode(_bookings.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> removeBooking(String id) async {
    _bookings.removeWhere((b) => b.id == id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _bookingsKey,
      jsonEncode(_bookings.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> setAllNotifications(bool value) async {
    _allNotifications = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifAllKey, value);
  }

  Future<void> setEventNotifications(bool value) async {
    _eventNotifications = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifEventsKey, value);
  }

  Future<void> setNoticeNotifications(bool value) async {
    _noticeNotifications = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifNoticesKey, value);
  }

  Future<void> setBookingNotifications(bool value) async {
    _bookingNotifications = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifBookingsKey, value);
  }

  Future<void> setFontScale(double scale) async {
    if (!supportedScales.contains(scale) || _fontScale == scale) return;
    _fontScale = scale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontScaleKey, scale);
  }

  Future<void> increaseFontScale() async {
    final idx = supportedScales.indexOf(_fontScale);
    if (idx < supportedScales.length - 1) {
      await setFontScale(supportedScales[idx + 1]);
    }
  }

  Future<void> decreaseFontScale() async {
    final idx = supportedScales.indexOf(_fontScale);
    if (idx > 0) {
      await setFontScale(supportedScales[idx - 1]);
    }
  }

  Future<void> markNoticeRead(String id) async {
    if (_readNoticeIds.contains(id)) return;
    _readNoticeIds = <String>{..._readNoticeIds, id};
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readNoticeIdsKey, _readNoticeIds.toList());
  }

  Future<void> markAllNoticesRead(Iterable<String> ids) async {
    final updated = <String>{..._readNoticeIds, ...ids};
    if (updated.length == _readNoticeIds.length) return;
    _readNoticeIds = updated;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readNoticeIdsKey, _readNoticeIds.toList());
  }
}
