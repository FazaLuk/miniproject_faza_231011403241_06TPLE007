import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final _databaseService = DatabaseService.instance;
  final _authService = AuthService();

  Future<void> checkLoginStatus() async {
    emit(AuthLoading());

    final loggedIn = await _authService.isLoggedIn();
    if (!loggedIn) {
      emit(AuthUnauthenticated());
      return;
    }

    final userId = await _authService.getUserId();
    if (userId == null) {
      emit(AuthUnauthenticated());
      return;
    }

    final user = await _databaseService.getUserById(userId);
    if (user == null) {
      await _authService.logout();
      emit(AuthUnauthenticated());
      return;
    }

    emit(AuthAuthenticated(user));
  }

  Future<void> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    emit(AuthLoading());

    final exists = await _databaseService.emailExists(email);
    if (exists) {
      emit(AuthError('Email sudah terdaftar'));
      return;
    }

    final user = UserModel(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );

    try {
      final id = await _databaseService.registerUser(user);
      final registeredUser = user.copyWith(id: id);
      await _authService.saveLoginSession(registeredUser);
      emit(AuthAuthenticated(registeredUser));
    } catch (e) {
      emit(AuthError('Gagal mendaftar. Coba lagi.'));
    }
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoading());

    final user = await _databaseService.loginUser(email, password);
    if (user == null) {
      emit(AuthError('Email atau password salah'));
      return;
    }

    await _authService.saveLoginSession(user);
    emit(AuthAuthenticated(user));
  }

  Future<void> logout() async {
    emit(AuthLoading());
    await _authService.logout();
    emit(AuthUnauthenticated());
  }
}
