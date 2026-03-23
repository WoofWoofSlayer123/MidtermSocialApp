import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? bio;
  final String? avatarUrl;
  final int followers;
  final int following;
  final int saves;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.bio,
    this.avatarUrl,
    this.followers = 0,
    this.following = 0,
    this.saves = 0,
  });

  UserModel copyWith({String? name, String? bio, String? avatarUrl}) =>
      UserModel(
        id: id,
        name: name ?? this.name,
        email: email,
        bio: bio ?? this.bio,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        followers: followers,
        following: following,
        saves: saves,
      );
}

class PinModel {
  final String id;
  final String imageUrl;       // network URL OR empty if localImagePath is set
  final String? localImagePath; // local file path for user-posted pins
  final String title;
  final String? description;
  final String authorName;
  final String? authorAvatar;
  final bool isSaved;
  final int saves;
  final bool isUserPost;       // true = posted by the logged-in user
  final String? board;

  PinModel({
    required this.id,
    required this.imageUrl,
    this.localImagePath,
    required this.title,
    this.description,
    required this.authorName,
    this.authorAvatar,
    this.isSaved = false,
    this.saves = 0,
    this.isUserPost = false,
    this.board,
  });

  PinModel copyWith({bool? isSaved}) => PinModel(
        id: id,
        imageUrl: imageUrl,
        localImagePath: localImagePath,
        title: title,
        description: description,
        authorName: authorName,
        authorAvatar: authorAvatar,
        isSaved: isSaved ?? this.isSaved,
        saves: saves,
        isUserPost: isUserPost,
        board: board,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageUrl': imageUrl,
        'localImagePath': localImagePath,
        'title': title,
        'description': description,
        'authorName': authorName,
        'authorAvatar': authorAvatar,
        'saves': saves,
        'board': board,
      };

  factory PinModel.fromJson(Map<String, dynamic> j) => PinModel(
        id: j['id'],
        imageUrl: j['imageUrl'] ?? '',
        localImagePath: j['localImagePath'],
        title: j['title'],
        description: j['description'],
        authorName: j['authorName'],
        authorAvatar: j['authorAvatar'],
        saves: j['saves'] ?? 0,
        isUserPost: true,
        board: j['board'],
      );
}

class NotificationModel {
  final String id;
  final String message;
  final String type;
  final DateTime time;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.message,
    required this.type,
    required this.time,
    this.isRead = false,
  });
}

class AppProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = true;
  UserModel? _currentUser;
  List<PinModel> _pins = [];           // all pins (sample + user)
  List<PinModel> _userPins = [];       // only pins posted by the current user
  List<PinModel> _savedPins = [];
  List<NotificationModel> _notifications = [];
  int _selectedTabIndex = 0;

  static const _kAccounts = 'accounts_v1';
  static const _kLoggedInEmail = 'logged_in_email';
  static const _kUserPinsPrefix = 'user_pins_'; // + email

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  UserModel? get currentUser => _currentUser;
  List<PinModel> get pins => _pins;
  List<PinModel> get userPins => _userPins;
  List<PinModel> get savedPins => _savedPins;
  List<NotificationModel> get notifications => _notifications;
  int get selectedTabIndex => _selectedTabIndex;
  int get unreadNotifications => _notifications.where((n) => !n.isRead).length;

  AppProvider() {
    _init();
  }

  Future<void> _init() async {
    _pins = _samplePins();
    _notifications = _sampleNotifications();
    await _tryAutoLogin();
    _isLoading = false;
    notifyListeners();
  }

  // ── SharedPreferences helpers ─────────────────────────────────────────────

  Future<Map<String, Map<String, String>>> _getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kAccounts);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, Map<String, String>.from(v)));
  }

  Future<void> _saveAccount(String email, String name, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _getAccounts();
    accounts[email.toLowerCase()] = {
      'name': name,
      'password': password,
      'bio': '',
      'avatarUrl':
          'https://i.pravatar.cc/150?img=${(email.codeUnits.first % 10) + 1}',
    };
    await prefs.setString(_kAccounts, jsonEncode(accounts));
  }

  Future<void> _updateAccountProfile(String email, String name, String bio) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _getAccounts();
    final key = email.toLowerCase();
    if (accounts.containsKey(key)) {
      accounts[key]!['name'] = name;
      accounts[key]!['bio'] = bio;
      await prefs.setString(_kAccounts, jsonEncode(accounts));
    }
  }

  Future<void> _persistLogin(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLoggedInEmail, email.toLowerCase());
  }

  Future<void> _clearLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLoggedInEmail);
  }

  /// Load user-posted pins from storage for a given email
  Future<void> _loadUserPins(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_kUserPinsPrefix${email.toLowerCase()}');
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    _userPins = list.map((e) => PinModel.fromJson(e)).toList();
    // Insert user pins at the top of the main feed
    _pins = [..._userPins, ..._samplePins()];
  }

  /// Persist the user's pins list
  Future<void> _persistUserPins(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final list = _userPins.map((p) => p.toJson()).toList();
    await prefs.setString(
        '$_kUserPinsPrefix${email.toLowerCase()}', jsonEncode(list));
  }

  Future<void> _tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_kLoggedInEmail);
    if (email == null) return;
    final accounts = await _getAccounts();
    final data = accounts[email];
    if (data != null) {
      _currentUser = UserModel(
        id: email,
        name: data['name']!,
        email: email,
        bio: data['bio'] ?? '',
        avatarUrl: data['avatarUrl'],
        followers: 1240,
        following: 320,
      );
      _isLoggedIn = true;
      await _loadUserPins(email);
    }
  }

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<String?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (email.isEmpty || password.isEmpty) return 'Please fill in all fields.';
    final accounts = await _getAccounts();
    final data = accounts[email.toLowerCase()];
    if (data == null) return 'No account found with that email.';
    if (data['password'] != password) return 'Incorrect password.';

    _currentUser = UserModel(
      id: email,
      name: data['name']!,
      email: email,
      bio: data['bio'] ?? '',
      avatarUrl: data['avatarUrl'],
      followers: 1240,
      following: 320,
    );
    _isLoggedIn = true;
    await _persistLogin(email);
    await _loadUserPins(email);
    notifyListeners();
    return null;
  }

  Future<String?> signUp(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (name.isEmpty || email.isEmpty || password.isEmpty)
      return 'Please fill in all fields.';
    if (!email.contains('@')) return 'Enter a valid email address.';
    if (password.length < 6) return 'Password must be at least 6 characters.';
    final accounts = await _getAccounts();
    if (accounts.containsKey(email.toLowerCase()))
      return 'An account with this email already exists.';

    await _saveAccount(email, name, password);
    _currentUser = UserModel(
      id: email,
      name: name,
      email: email,
      bio: '',
      avatarUrl:
          'https://i.pravatar.cc/150?img=${(email.codeUnits.first % 10) + 1}',
      followers: 0,
      following: 0,
    );
    _isLoggedIn = true;
    _userPins = [];
    await _persistLogin(email);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _currentUser = null;
    _savedPins.clear();
    _userPins.clear();
    _selectedTabIndex = 0;
    _pins = _samplePins();
    await _clearLogin();
    notifyListeners();
  }

  // ── Post a pin ────────────────────────────────────────────────────────────

  Future<void> postPin({
    required String title,
    String? description,
    String? localImagePath,   // from image_picker
    String? board,
  }) async {
    if (_currentUser == null) return;

    final pin = PinModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      // Use a placeholder network image if no local image was picked
      imageUrl: localImagePath == null
          ? 'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/400/600'
          : '',
      localImagePath: localImagePath,
      title: title,
      description: description,
      authorName: _currentUser!.name,
      authorAvatar: _currentUser!.avatarUrl,
      isUserPost: true,
      board: board,
      saves: 0,
    );

    // Prepend to user pins and full feed
    _userPins = [pin, ..._userPins];
    _pins = [pin, ..._pins];

    await _persistUserPins(_currentUser!.email);
    notifyListeners();
  }

  // ── Features ──────────────────────────────────────────────────────────────

  void toggleSave(String pinId) {
    final index = _pins.indexWhere((p) => p.id == pinId);
    if (index != -1) {
      final pin = _pins[index];
      _pins[index] = pin.copyWith(isSaved: !pin.isSaved);
      if (_pins[index].isSaved) {
        _savedPins.add(_pins[index]);
      } else {
        _savedPins.removeWhere((p) => p.id == pinId);
      }
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map((n) => NotificationModel(
              id: n.id,
              message: n.message,
              type: n.type,
              time: n.time,
              isRead: true,
            ))
        .toList();
    notifyListeners();
  }

  void setTab(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? bio}) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(name: name, bio: bio);
      await _updateAccountProfile(
        _currentUser!.email,
        _currentUser!.name,
        _currentUser!.bio ?? '',
      );
      notifyListeners();
    }
  }

  List<PinModel> search(String query) {
    if (query.isEmpty) return _pins;
    return _pins
        .where((p) =>
            p.title.toLowerCase().contains(query.toLowerCase()) ||
            (p.description?.toLowerCase().contains(query.toLowerCase()) ??
                false))
        .toList();
  }

  // ── Sample data ───────────────────────────────────────────────────────────

  List<PinModel> _samplePins() {
    final data = [
      ('1', 'https://picsum.photos/seed/pin1/400/600', 'Cozy Living Room', 'Interior design inspiration'),
      ('2', 'https://picsum.photos/seed/pin2/400/500', 'Mountain Sunset', 'Nature photography'),
      ('3', 'https://picsum.photos/seed/pin3/400/700', 'Avocado Toast Recipe', 'Quick healthy breakfast'),
      ('4', 'https://picsum.photos/seed/pin4/400/450', 'Minimalist Workspace', 'Work from home setup'),
      ('5', 'https://picsum.photos/seed/pin5/400/600', 'Autumn Leaves', 'Fall vibes'),
      ('6', 'https://picsum.photos/seed/pin6/400/550', 'Lavender Fields', 'Travel goals'),
      ('7', 'https://picsum.photos/seed/pin7/400/650', 'DIY Macrame Wall Art', 'Crafts & DIY'),
      ('8', 'https://picsum.photos/seed/pin8/400/480', 'Street Food Tokyo', 'Foodie adventures'),
      ('9', 'https://picsum.photos/seed/pin9/400/600', 'Vintage Fashion', 'Style inspo'),
      ('10', 'https://picsum.photos/seed/pin10/400/520', 'Succulent Garden', 'Plant parenting'),
      ('11', 'https://picsum.photos/seed/pin11/400/700', 'Yoga Sunrise Session', 'Wellness & mindfulness'),
      ('12', 'https://picsum.photos/seed/pin12/400/460', 'Rainy Cafe Window', 'Cozy aesthetics'),
      ('13', 'https://picsum.photos/seed/pin13/400/580', 'Ocean Waves', 'Beach life'),
      ('14', 'https://picsum.photos/seed/pin14/400/540', 'Chocolate Lava Cake', 'Dessert heaven'),
      ('15', 'https://picsum.photos/seed/pin15/400/620', 'Boho Bedroom', 'Room decor goals'),
      ('16', 'https://picsum.photos/seed/pin16/400/500', 'City Night Lights', 'Urban photography'),
    ];
    final authors = ['Maya Chen', 'Liam Park', 'Sofia R.', 'Noah B.', 'Isla W.'];
    final avatars = [
      'https://i.pravatar.cc/50?img=1',
      'https://i.pravatar.cc/50?img=2',
      'https://i.pravatar.cc/50?img=3',
      'https://i.pravatar.cc/50?img=4',
      'https://i.pravatar.cc/50?img=6',
    ];
    return data.asMap().entries.map((e) {
      final i = e.key;
      final d = e.value;
      return PinModel(
        id: d.$1,
        imageUrl: d.$2,
        title: d.$3,
        description: d.$4,
        authorName: authors[i % authors.length],
        authorAvatar: avatars[i % avatars.length],
        saves: (i + 1) * 17,
      );
    }).toList();
  }

  List<NotificationModel> _sampleNotifications() => [
        NotificationModel(
          id: '1',
          message: 'Maya Chen saved your pin "Cozy Living Room"',
          type: 'save',
          time: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        NotificationModel(
          id: '2',
          message: 'Liam Park started following you',
          type: 'follow',
          time: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        NotificationModel(
          id: '3',
          message: '12 people liked your board "Travel Dreams"',
          type: 'like',
          time: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        NotificationModel(
          id: '4',
          message: 'Sofia R. commented on your pin',
          type: 'comment',
          time: DateTime.now().subtract(const Duration(days: 1)),
        ),
        NotificationModel(
          id: '5',
          message: 'Your pin "Mountain Sunset" is trending!',
          type: 'like',
          time: DateTime.now().subtract(const Duration(days: 2)),
          isRead: true,
        ),
      ];
}
