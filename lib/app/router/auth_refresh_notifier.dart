

import 'package:connectly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthRefreshNotifier extends ChangeNotifier{

  AuthRefreshNotifier(Ref ref){
    _subscription = ref.listen(authStateProvider, (previous, next){
      notifyListeners();
    });
  }

  late final ProviderSubscription _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }

}
