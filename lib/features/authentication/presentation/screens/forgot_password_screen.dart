import 'package:connectly/features/authentication/presentation/providers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async{
    if(!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).sendPasswordResetEmail(email: _emailController.text.trim());
    if(!mounted) return;
    final authState = ref.read(authControllerProvider);
    if(authState.hasError){
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authState.error.toString()))
      );
      return;
    }
    setState(() {
      _emailSent = true;
    });
  }



  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password'),
      ),
      body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _emailSent ? _buildSuccessContent() : _buildForm(isLoading),
            ),
          )
      ),
    );
  }

  Widget _buildForm(bool isLoading){
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_reset_outlined, size: 80, color: Color(0xFF5B5FEF)),
          const SizedBox(height: 24,),
          const Text('Reset Your Password',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text(
            'Enter the email address associated with your '
                'account. If an account exists, we will send '
                'you a password reset link.',
            textAlign: TextAlign.center,),
          const SizedBox(height: 32),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value){
              final email = value?.trim() ?? '';
              if(email.isEmpty){
                return "Please Enter Your Email Address";
              }
              if (!RegExp(
                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
              ).hasMatch(email)) {
                return 'Please enter a valid email address.';
              }
              return null;
            },
            onFieldSubmitted: (_){
              if(!isLoading) _submit();
            },
          ),
          const SizedBox(height: 24,),
          ElevatedButton(
              onPressed: isLoading ? null : _submit,
              child: isLoading ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeAlign: 2,
                ),
              ) : Text("Send Reset Link")
          ),
          const SizedBox(height: 12),
          TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Back to Login')
          )
        ],
      ),
    );
  }

  Widget _buildSuccessContent(){
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.mark_email_read_outlined, size: 80, color: Color(0xFF5B5FEF)),
        const SizedBox(height: 24),
        const Text("Check Your Inbox",style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold
        )),
        const SizedBox(height: 12),
        const Text(
            'If an account exist for this email address,'
                'you will receive a password reset link.',
            textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: ()=>context.go('/login'),
          child: const Text('Back to Login')
        ),
      ],
    );
  }
}

