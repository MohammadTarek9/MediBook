import 'package:firebase_auth/firebase_auth.dart';
import '../contract/services.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth}) 
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> signIn(String email, String password) async {
    try{
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch(e){
      throw AuthFailure(e.message ?? e.code);
    }
  }

  @override
  Future<void> register(String email, String password) async{
    try{
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch(e){
      throw AuthFailure(e.message ?? e.code);
    }
  }

  @override
  Future<void> signOut() async{
    try{
      await _auth.signOut();
    }on FirebaseAuthException catch(e){
      throw AuthFailure(e.message ?? e.code);
    }
  }
}