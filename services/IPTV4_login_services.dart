import 'package:firebase_auth/firebase_auth.dart';

class Iptv4LoginServices {
  FirebaseAuth _auth=FirebaseAuth.instance;
  User? get Currentuser =>_auth.currentUser;
  Stream<User?> get authStateChanges=>_auth.authStateChanges();


  Future<void>Register({required String email,required String password})async{
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void>signIn({required String email,required String password})async{
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void>signOut()async{
    await _auth.signOut();
  }
}