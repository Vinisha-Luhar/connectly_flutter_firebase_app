
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/app_user.dart';
import '../providers/auth_controller.dart';
import '../providers/auth_providers.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() =>
      _VerifyEmailScreenState();
}

class _VerifyEmailScreenState
    extends ConsumerState<VerifyEmailScreen> {
  Timer? _resendTimer;

  int _remainingSeconds = 0;

  bool _isRefreshing = false;
  bool _isSending = false;

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();

    setState(() {
      _remainingSeconds = 60;
    });

    _resendTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_remainingSeconds <= 1) {
          timer.cancel();

          setState(() {
            _remainingSeconds = 0;
          });
        } else {
          setState(() {
            _remainingSeconds--;
          });
        }
      },
    );
  }

  Future<void> _resendVerificationEmail() async {
    if (_isSending || _remainingSeconds > 0) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendEmailVerification();

      if (!mounted) return;

      final authState = ref.read(authControllerProvider);

      if (authState.hasError) {
        throw authState.error!;
      }

      _startResendCooldown();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email sent successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _checkVerificationStatus() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    try {

      final controllerState = ref.read(authControllerProvider);

      if (controllerState.hasError) {
        throw controllerState.error!;
      }

      final user = await ref.read(authControllerProvider.notifier).reloadCurrentUser();

      if (!mounted) return;

      if (user == null) {
        throw Exception('No authenticated user found.');
      }

      if (user.isEmailVerified) {
        context.go('/');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your email is not verified yet. Please check your inbox.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    await ref
        .read(authControllerProvider.notifier)
        .signOut();

    if (!mounted) return;

    final authState = ref.read(authControllerProvider);

    if (authState.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authState.error.toString()),
        ),
      );
      return;
    }

    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your email'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: userState.when(
              loading: () => const CircularProgressIndicator(),
              error: (error, stackTrace) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 56,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to load your account information.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(authStateProvider);
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
              data: (user) {
                if (user == null) {
                  return const Text(
                    'No authenticated user found. Please sign in again.',
                    textAlign: TextAlign.center,
                  );
                }

                return _buildVerificationContent(user);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationContent(AppUser user) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.mark_email_unread_outlined,
          size: 88,
          color: Color(0xFF5B5FEF),
        ),
        const SizedBox(height: 24),

        const Text(
          'Check your inbox',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          'We have sent a verification link to:',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),

        Text(
          user.email ?? 'Unknown email address',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Open the email and click the verification link. '
              'After verifying your email, return here and refresh '
              'your verification status.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        ElevatedButton(
          onPressed:
          _isRefreshing ? null : _checkVerificationStatus,
          child: _isRefreshing
              ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          )
              : const Text('I have verified my email'),
        ),
        const SizedBox(height: 12),

        OutlinedButton(
          onPressed: _isSending || _remainingSeconds > 0
              ? null
              : _resendVerificationEmail,
          child: _isSending
              ? const CircularProgressIndicator()
              : Text(
            _remainingSeconds > 0
                ? 'Resend email in ${_remainingSeconds}s'
                : 'Resend verification email',
          ),
        ),
        const SizedBox(height: 24),

        TextButton(
          onPressed: _signOut,
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}
