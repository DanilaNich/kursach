class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  int? _userId;
  String? _userLogin;
  String? _userType;

  void setUser(int userId, String login, String userType) {
    _userId = userId;
    _userLogin = login;
    _userType = userType;
  }

  int? get userId => _userId;
  String? get userLogin => _userLogin;
  String? get userType => _userType;
  bool get isAdmin {
    if (_userType == null) return false;
    const defaultClientType = 'Клиент';
    return _userType != defaultClientType;
  }

  void clearUser() {
    _userId = null;
    _userLogin = null;
    _userType = null;
  }
}

