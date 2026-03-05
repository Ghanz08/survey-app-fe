import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _users = [];
  UserModel? _selectedUser;
  bool _isLoading = false;
  String? _error;

  // Pagination state
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalUsers = 0;
  bool _hasMore = true;

  // Getters
  List<UserModel> get users => _users;
  UserModel? get selectedUser => _selectedUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalUsers => _totalUsers;
  bool get hasMore => _hasMore;

  List<UserModel> get admins => _users.where((u) => u.isAdmin).toList();
  List<UserModel> get surveyors => _users.where((u) => u.isSurveyor).toList();

  // Fetch users
  Future<void> fetchUsers({
    String? search,
    int? roleUser,
    int page = 1,
    int limit = 10,
    bool append = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _userService.getUsers(
        search: search,
        roleUser: roleUser,
        page: page,
        limit: limit,
      );

      final List<UserModel> fetchedUsers = response['users'] ?? [];
      final pagination = response['pagination'];

      if (append) {
        _users.addAll(fetchedUsers);
      } else {
        _users = fetchedUsers;
      }

      if (pagination != null) {
        _currentPage = pagination['page'] ?? 1;
        _totalPages = pagination['totalPages'] ?? 1;
        _totalUsers = pagination['total'] ?? 0;
        _hasMore = _currentPage < _totalPages;
      } else {
        _currentPage = 1;
        _totalPages = 1;
        _totalUsers = _users.length;
        _hasMore = false;
      }

      if (kDebugMode) {
        print(
          '📊 Users loaded: ${_users.length}/$_totalUsers (page $_currentPage/$_totalPages)',
        );
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load more users (for pagination)
  Future<void> loadMoreUsers({String? search, int? roleUser}) async {
    if (!_hasMore || _isLoading) return;

    await fetchUsers(
      search: search,
      roleUser: roleUser,
      page: _currentPage + 1,
      append: true,
    );
  }

  // Fetch user detail
  Future<void> fetchUserDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedUser = await _userService.getUserDetail(id);
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Create user
  Future<bool> createUser({
    required String username,
    required String password,
    required String noHp,
    required String ktp,
    required int roleUser,
    String? alamat,
    String? keterangan,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _userService.createUser(
        username: username,
        password: password,
        noHp: noHp,
        ktp: ktp,
        roleUser: roleUser,
        alamat: alamat,
        keterangan: keterangan,
      );

      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update user
  Future<bool> updateUser({
    required int id,
    required String username,
    String? password,
    required String noHp,
    required String ktp,
    required int roleUser,
    String? alamat,
    String? keterangan,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _userService.updateUser(
        id: id,
        username: username,
        password: password,
        noHp: noHp,
        ktp: ktp,
        roleUser: roleUser,
        alamat: alamat,
        keterangan: keterangan,
      );

      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _userService.deleteUser(id);

      if (response['success'] == true) {
        _users.removeWhere((u) => u.id == id);
      }

      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear selected user
  void clearSelectedUser() {
    _selectedUser = null;
    notifyListeners();
  }
}
