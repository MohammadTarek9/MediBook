import 'package:firebase_auth/firebase_auth.dart';
import '../contract/services.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth}) 
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
}