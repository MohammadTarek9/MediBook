// I, Mohammad Tarek Hasan Abdeen (22P0204), did this exam alone, without help from other students, and used AI only as allowed in section 8.1 and declared in my AI chat history.
import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../contract/services.dart';
import 'doctors_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit({required bool register}) async {
    final auth = ServiceScope.of(context).auth;
    final email = _email.text.trim();
    final password = _password.text;

    setState((){
      _busy = true;
      _error = null;
    });

    try{
      if(register){
        await auth.register(email, password);
      }
      else{
        await auth.signIn(email, password);
      }

      if(!mounted) return;

      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const DoctorsScreen()));
    } on AuthFailure catch (e) {
      if(!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    }
  }

  @override
  void dispose(){
    _email.dispose();
    _password.dispose();
    super.dispose(); 
    }

  @override
  Widget build(BuildContext context){
    final auth = ServiceScope.of(context).auth;
    if(!_busy && auth.currentEmail != null){
      return const DoctorsScreen();
    }
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.local_hospital,
                  size: 48,
                  color: theme.colorScheme.primary
                ),
                const SizedBox(height: 8),
                Text(
                  'MediBook',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium
                ),
                Text(
                  'Student ID: 22P0204',
                  textAlign: TextAlign.center
                ),
                const SizedBox(height: 24),
                TextField(
                  key: K.email,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Email')
                ),
                const SizedBox(height: 12),
                TextField(
                  key: K.password,
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  key: K.signIn,
                  onPressed: _busy ? null : () => _submit(register: false),
                  child: const Text('Sign in')
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: K.register,
                  onPressed: _busy ? null : () => _submit(register: true),
                  child: const Text('Create account')
                ),
                if(_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _error!,
                      key: K.loginError,
                      style: TextStyle(color: theme.colorScheme.error)
                    )
                  )
              ]
            )
          )
        )
      )
    );
  }
}