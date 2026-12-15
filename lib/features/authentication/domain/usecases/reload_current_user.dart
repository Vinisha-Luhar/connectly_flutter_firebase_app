

import 'package:connectly/features/authentication/domain/entities/app_user.dart';
import 'package:connectly/features/authentication/domain/repositories/auth_repository.dart';

class ReloadCurrentUser {
  final AuthRepository _authRepository;
  ReloadCurrentUser(this._authRepository);

  Future<AppUser?> call(){
    return _authRepository.reloadCurrentUser();
  }
}