import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Auth methods
  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  static Future<UserCredential?> signUp(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth error: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      print('Sign up error: $e');
      return null;
    }
  }

  // Sign in with email and password
  static Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth error: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      print('Sign in error: $e');
      return null;
    }
  }

  // Sign out
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // Firestore methods
  static CollectionReference get users => _firestore.collection('users');
  static CollectionReference get emergencyContacts => _firestore.collection('emergency_contacts');
  static CollectionReference get locations => _firestore.collection('locations');

  // Save user data to Firestore
  static Future<bool> saveUserData({
    required String uid,
    required String email,
    String? name,
    String? phone,
    String? profilePicture,
  }) async {
    try {
      final Map<String, dynamic> userData = {
        'email': email,
        'name': name ?? '',
        'phone': phone ?? '',
        'profilePicture': profilePicture ?? '',
        'profileCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      await _firestore.collection('users').doc(uid).set(userData);
      print('User data saved successfully for UID: $uid');
      return true;
    } catch (e) {
      print('Error saving user data: $e');
      return false;
    }
  }

  // Save complete user profile with all details
  static Future<bool> saveCompleteUserProfile({
    required String uid,
    required String name,
    required String age,
    required String gender,
    required String dob,
    required String height,
    required String weight,
    required String aadhar,
    required String bloodGroup,
    required String mobile,
    required String parentMobile,
    required String address,
    required String pincode,
    required String emergencyContact1,
    required String emergencyContact2,
    required String medicalInfo,
  }) async {
    try {
      // Use direct Firestore instance to avoid type casting issues
      final Map<String, dynamic> userData = {
        'name': name,
        'age': age,
        'gender': gender,
        'dateOfBirth': dob,
        'height': height,
        'weight': weight,
        'aadharNumber': aadhar,
        'bloodGroup': bloodGroup,
        'mobile': mobile,
        'parentMobile': parentMobile,
        'address': address,
        'pincode': pincode,
        'emergencyContact1': emergencyContact1,
        'emergencyContact2': emergencyContact2,
        'medicalInformation': medicalInfo,
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      await _firestore.collection('users').doc(uid).update(userData);
      print('User profile updated successfully for UID: $uid');
      return true;
    } catch (e) {
      print('Error saving complete user profile: $e');
      // Try with set instead of update if document doesn't exist
      try {
        final Map<String, dynamic> userData = {
          'name': name,
          'age': age,
          'gender': gender,
          'dateOfBirth': dob,
          'height': height,
          'weight': weight,
          'aadharNumber': aadhar,
          'bloodGroup': bloodGroup,
          'mobile': mobile,
          'parentMobile': parentMobile,
          'address': address,
          'pincode': pincode,
          'emergencyContact1': emergencyContact1,
          'emergencyContact2': emergencyContact2,
          'medicalInformation': medicalInfo,
          'profileCompleted': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        
        await _firestore.collection('users').doc(uid).set(userData, SetOptions(merge: true));
        print('User profile created successfully for UID: $uid');
        return true;
      } catch (e2) {
        print('Error creating user profile: $e2');
        return false;
      }
    }
  }

  // Get user profile data
  static Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await users.doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Storage reference
  static Reference get storage => _storage.ref();

  // Check if user profile is complete
  static Future<bool> isProfileComplete(String uid) async {
    try {
      final doc = await users.doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['profileCompleted'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error checking profile completion: $e');
      return false;
    }
  }

  // Guardian methods
  static Future<bool> addGuardian(String uid, String name, String phone) async {
    try {
      await _firestore.collection('users').doc(uid).collection('guardians').add({
        'name': name,
        'phone': phone,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error adding guardian: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getGuardians(String uid) async {
    try {
      final snapshot = await _firestore.collection('users').doc(uid).collection('guardians').get();
      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>
      }).toList();
    } catch (e) {
      print('Error getting guardians: $e');
      return [];
    }
  }

  static Future<bool> removeGuardian(String uid, String guardianId) async {
    try {
      await _firestore.collection('users').doc(uid).collection('guardians').doc(guardianId).delete();
      return true;
    } catch (e) {
      print('Error removing guardian: $e');
      return false;
    }
  }

  // Location methods
  static Future<bool> updateUserLocation(String uid, Map<String, dynamic> locationData) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'currentLocation': locationData,
        'lastLocationUpdate': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating location: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getUserLocation(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['currentLocation'];
      }
      return null;
    } catch (e) {
      print('Error getting user location: $e');
      return null;
    }
  }
}