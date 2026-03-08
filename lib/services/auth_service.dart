import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  
  User? get currentUser => _auth.currentUser;

  
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  
  Future<UserCredential> signUp(String email, String password) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    
    await _firestore.collection('users').doc(cred.user!.uid).set({
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
      'role': 'user', 
    });

    return cred;
  }

  
  Future<UserCredential> signInAnonymously() async {
    return await _auth.signInAnonymously();
  }

  
  Future<void> signOut() async {
    await _auth.signOut();
  }

  
  Future<String> getUserRole() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data()?['role'] ?? 'user';
      }
    }
    return 'user';
  }
}
