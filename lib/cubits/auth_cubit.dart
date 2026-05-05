import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/app_user.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      await Future.delayed(const Duration(seconds: 1)); // simulasi API

      // Validasi sederhana — ganti dengan API call di produksi
      if (email.trim().isEmpty || password.trim().isEmpty) {
        emit(const AuthError('Email dan password tidak boleh kosong.'));
        return;
      }
      if (password.length < 6) {
        emit(const AuthError('Password minimal 6 karakter.'));
        return;
      }

      final user = AppUser(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@').first,
        email: email,
      );
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError('Login gagal: ${e.toString()}'));
    }
  }

  void logout() {
    emit(const AuthInitial());
  }
}
