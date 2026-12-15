
import 'package:connectly/app/router/auth_refresh_notifier.dart';
import 'package:connectly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:connectly/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:connectly/features/authentication/presentation/screens/login_screen.dart';
import 'package:connectly/features/authentication/presentation/screens/register_screen.dart';
import 'package:connectly/features/authentication/presentation/screens/splash_screen.dart';
import 'package:connectly/features/authentication/presentation/screens/verify_email_screen.dart';
import 'package:connectly/features/conversations/presentation/screens/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref){

  final authRefreshNotifier = AuthRefreshNotifier(ref);

  final router = GoRouter(
      initialLocation: "/splash",
      debugLogDiagnostics: true,
      refreshListenable: authRefreshNotifier,

      redirect: (context, state){
        final authState = ref.read(authStateProvider);
        final location = state.matchedLocation;
        final isSplash = location == '/splash';
        final isLogin = location == '/login';
        final isRegister = location == '/register';
        final isVerifyEmail = location == '/verify-email';
        final isForgotPassword = location == '/forgot-password';

        // wait until firebase resolves the authentication state
        if(authState.isLoading){
          return isSplash ? null : '/splash';
        }

        // Handle Authentication stream errors
        if(authState.hasError){
          return isLogin ? null : '/login';
        }

        final user = authState.asData?.value;

        // Handle signed-out users
        if(user == null){
          if(isLogin || isRegister || isForgotPassword){
            return null;
          }
          return '/login';
        }

        // Handle Authenticated users whose email is not verified
        if(!user.isEmailVerified){
          return isVerifyEmail ? null : '/verify-email';
        }

        // Handle authenticated users with verified email
        if(isSplash || isLogin || isRegister || isVerifyEmail || isForgotPassword){
          return '/';
        }

        // No redirect is necessary
        return null;

      },
      routes: [
        GoRoute(
            name: 'splash',
            path: '/splash',
            builder: (context, state) {
              return const SplashScreen();
            }
        ),
        GoRoute(
            name: "home",
            path: '/',
            builder: (context,state){
              return const HomeScreen();
            }
        ),
        GoRoute(
            name: "login",
            path: '/login',
            builder: (context,state){
              return const LoginScreen();
            }
        ),
        GoRoute(
            name: "register",
            path: '/register',
            builder: (context,state){
              return const RegisterScreen();
            }
        ),
        GoRoute(
          name: "verify-email",
          path: "/verify-email",
          builder: (context,state){
            return const VerifyEmailScreen();
          }
        ),
        GoRoute(
          name: "forgot-password",
            path: '/forgot-password',
          builder: (context, state){
            return const ForgotPasswordScreen();
          }
        )
      ]
  );

  ref.onDispose(() {
    router.dispose();
    authRefreshNotifier.dispose();
  });
  return router;
});