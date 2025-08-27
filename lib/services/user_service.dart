import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class UserService {
  static const Uuid _uuid = Uuid();
  static final ImagePicker _imagePicker = ImagePicker();

  // ========== AUTHENTICATION ==========

  /// Register a new user
  static Future<UserRegistrationResult> registerUser({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
    String? bio,
    String? phoneNumber,
  }) async {
    try {
      // Validate input
      final validation = _validateUserInput(
        email: email,
        username: username,
        firstName: firstName,
        lastName: lastName,
      );
      
      if (!validation.isValid) {
        return UserRegistrationResult.failure(validation.error!);
      }

      // Check if user already exists
      if (DatabaseService.getUserByEmail(email) != null) {
        return UserRegistrationResult.failure('Email already registered');
      }

      if (DatabaseService.getUserByUsername(username) != null) {
        return UserRegistrationResult.failure('Username already taken');
      }

      // Create new user
      final user = User(
        id: _uuid.v4(),
        email: email.toLowerCase().trim(),
        username: username.toLowerCase().trim(),
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        bio: bio?.trim(),
        phoneNumber: phoneNumber?.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        settings: _getDefaultUserSettings(),
      );

      // Save user to database
      await DatabaseService.saveUser(user);

      // Set as current user
      await DatabaseService.setCurrentUserId(user.id);

      return UserRegistrationResult.success(user);
    } catch (e) {
      return UserRegistrationResult.failure('Registration failed: ${e.toString()}');
    }
  }

  /// Login user by email or username
  static Future<UserLoginResult> loginUser(String emailOrUsername) async {
    try {
      final input = emailOrUsername.toLowerCase().trim();
      
      if (input.isEmpty) {
        return UserLoginResult.failure('Email or username is required');
      }

      // Try to find user by email first, then by username
      User? user = DatabaseService.getUserByEmail(input) ?? 
                   DatabaseService.getUserByUsername(input);

      if (user == null) {
        return UserLoginResult.failure('User not found');
      }

      if (!user.isActive) {
        return UserLoginResult.failure('Account is disabled');
      }

      // Set as current user
      await DatabaseService.setCurrentUserId(user.id);

      return UserLoginResult.success(user);
    } catch (e) {
      return UserLoginResult.failure('Login failed: ${e.toString()}');
    }
  }

  /// Logout current user
  static Future<void> logoutUser() async {
    await DatabaseService.setCurrentUserId(null);
  }

  /// Get current logged-in user
  static User? getCurrentUser() {
    return DatabaseService.getCurrentUser();
  }

  /// Check if user is logged in
  static bool isUserLoggedIn() {
    return getCurrentUser() != null;
  }

  // ========== PROFILE MANAGEMENT ==========

  /// Update user profile
  static Future<UserUpdateResult> updateUserProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? bio,
    String? phoneNumber,
    Map<String, dynamic>? settings,
  }) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user == null) {
        return UserUpdateResult.failure('User not found');
      }

      final updatedUser = user.copyWith(
        firstName: firstName,
        lastName: lastName,
        bio: bio,
        phoneNumber: phoneNumber,
        settings: settings,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateUser(updatedUser);
      return UserUpdateResult.success(updatedUser);
    } catch (e) {
      return UserUpdateResult.failure('Update failed: ${e.toString()}');
    }
  }

  /// Update user email
  static Future<UserUpdateResult> updateUserEmail(String userId, String newEmail) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user == null) {
        return UserUpdateResult.failure('User not found');
      }

      final email = newEmail.toLowerCase().trim();
      if (!_isValidEmail(email)) {
        return UserUpdateResult.failure('Invalid email format');
      }

      // Check if email is already taken by another user
      final existingUser = DatabaseService.getUserByEmail(email);
      if (existingUser != null && existingUser.id != userId) {
        return UserUpdateResult.failure('Email already registered');
      }

      final updatedUser = user.copyWith(
        email: email,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateUser(updatedUser);
      return UserUpdateResult.success(updatedUser);
    } catch (e) {
      return UserUpdateResult.failure('Email update failed: ${e.toString()}');
    }
  }

  /// Update username
  static Future<UserUpdateResult> updateUsername(String userId, String newUsername) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user == null) {
        return UserUpdateResult.failure('User not found');
      }

      final username = newUsername.toLowerCase().trim();
      if (!_isValidUsername(username)) {
        return UserUpdateResult.failure('Invalid username format');
      }

      // Check if username is already taken by another user
      final existingUser = DatabaseService.getUserByUsername(username);
      if (existingUser != null && existingUser.id != userId) {
        return UserUpdateResult.failure('Username already taken');
      }

      final updatedUser = user.copyWith(
        username: username,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateUser(updatedUser);
      return UserUpdateResult.success(updatedUser);
    } catch (e) {
      return UserUpdateResult.failure('Username update failed: ${e.toString()}');
    }
  }

  // ========== PROFILE PICTURE MANAGEMENT ==========

  /// Pick profile picture from gallery
  static Future<ProfilePictureResult> pickProfilePictureFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        return ProfilePictureResult.cancelled();
      }

      return ProfilePictureResult.success(pickedFile.path);
    } catch (e) {
      return ProfilePictureResult.failure('Failed to pick image: ${e.toString()}');
    }
  }

  /// Take profile picture with camera
  static Future<ProfilePictureResult> takeProfilePictureWithCamera() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        return ProfilePictureResult.cancelled();
      }

      return ProfilePictureResult.success(pickedFile.path);
    } catch (e) {
      return ProfilePictureResult.failure('Failed to take picture: ${e.toString()}');
    }
  }

  /// Save profile picture and update user
  static Future<UserUpdateResult> updateProfilePicture(String userId, String imagePath) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user == null) {
        return UserUpdateResult.failure('User not found');
      }

      // Save image to app directory
      final savedPath = await _saveImageToAppDirectory(imagePath, userId);
      
      // Delete old profile picture if exists
      if (user.profilePicturePath != null) {
        await _deleteImageFile(user.profilePicturePath!);
      }

      final updatedUser = user.copyWith(
        profilePicturePath: savedPath,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateUser(updatedUser);
      return UserUpdateResult.success(updatedUser);
    } catch (e) {
      return UserUpdateResult.failure('Profile picture update failed: ${e.toString()}');
    }
  }

  /// Remove profile picture
  static Future<UserUpdateResult> removeProfilePicture(String userId) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user == null) {
        return UserUpdateResult.failure('User not found');
      }

      // Delete old profile picture if exists
      if (user.profilePicturePath != null) {
        await _deleteImageFile(user.profilePicturePath!);
      }

      final updatedUser = user.copyWith(
        profilePicturePath: null,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateUser(updatedUser);
      return UserUpdateResult.success(updatedUser);
    } catch (e) {
      return UserUpdateResult.failure('Profile picture removal failed: ${e.toString()}');
    }
  }

  // ========== USER MANAGEMENT ==========

  /// Delete user account
  static Future<bool> deleteUserAccount(String userId) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user?.profilePicturePath != null) {
        await _deleteImageFile(user!.profilePicturePath!);
      }
      
      await DatabaseService.deleteUser(userId);
      await DatabaseService.setCurrentUserId(null);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Deactivate user account
  static Future<bool> deactivateUser(String userId) async {
    try {
      final user = DatabaseService.getUserById(userId);
      if (user == null) return false;

      final updatedUser = user.copyWith(
        isActive: false,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateUser(updatedUser);
      await DatabaseService.setCurrentUserId(null);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ========== PRIVATE HELPER METHODS ==========

  static ValidationResult _validateUserInput({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
  }) {
    if (email.trim().isEmpty) {
      return ValidationResult(false, 'Email is required');
    }
    if (!_isValidEmail(email)) {
      return ValidationResult(false, 'Invalid email format');
    }
    if (username.trim().isEmpty) {
      return ValidationResult(false, 'Username is required');
    }
    if (!_isValidUsername(username)) {
      return ValidationResult(false, 'Username must be 3-20 characters, letters/numbers/underscore only');
    }
    if (firstName.trim().isEmpty) {
      return ValidationResult(false, 'First name is required');
    }
    if (lastName.trim().isEmpty) {
      return ValidationResult(false, 'Last name is required');
    }
    return ValidationResult(true, null);
  }

  static bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  static bool _isValidUsername(String username) {
    return RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(username);
  }

  static Map<String, dynamic> _getDefaultUserSettings() {
    return {
      'theme': 'dark',
      'notifications': true,
      'autoSave': true,
      'hapticFeedback': true,
    };
  }

  static Future<String> _saveImageToAppDirectory(String sourcePath, String userId) async {
    final appDir = await getApplicationDocumentsDirectory();
    final profilePicturesDir = Directory('${appDir.path}/profile_pictures');
    
    if (!profilePicturesDir.existsSync()) {
      profilePicturesDir.createSync(recursive: true);
    }

    final fileName = 'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final destinationPath = '${profilePicturesDir.path}/$fileName';
    
    final sourceFile = File(sourcePath);
    await sourceFile.copy(destinationPath);
    
    return destinationPath;
  }

  static Future<void> _deleteImageFile(String imagePath) async {
    try {
      final file = File(imagePath);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (e) {
      // Ignore deletion errors
    }
  }
}

// ========== RESULT CLASSES ==========

class ValidationResult {
  final bool isValid;
  final String? error;
  
  ValidationResult(this.isValid, this.error);
}

class UserRegistrationResult {
  final bool success;
  final User? user;
  final String? error;
  
  UserRegistrationResult._(this.success, this.user, this.error);
  
  factory UserRegistrationResult.success(User user) {
    return UserRegistrationResult._(true, user, null);
  }
  
  factory UserRegistrationResult.failure(String error) {
    return UserRegistrationResult._(false, null, error);
  }
}

class UserLoginResult {
  final bool success;
  final User? user;
  final String? error;
  
  UserLoginResult._(this.success, this.user, this.error);
  
  factory UserLoginResult.success(User user) {
    return UserLoginResult._(true, user, null);
  }
  
  factory UserLoginResult.failure(String error) {
    return UserLoginResult._(false, null, error);
  }
}

class UserUpdateResult {
  final bool success;
  final User? user;
  final String? error;
  
  UserUpdateResult._(this.success, this.user, this.error);
  
  factory UserUpdateResult.success(User user) {
    return UserUpdateResult._(true, user, null);
  }
  
  factory UserUpdateResult.failure(String error) {
    return UserUpdateResult._(false, null, error);
  }
}

class ProfilePictureResult {
  final bool success;
  final bool cancelled;
  final String? imagePath;
  final String? error;
  
  ProfilePictureResult._(this.success, this.cancelled, this.imagePath, this.error);
  
  factory ProfilePictureResult.success(String imagePath) {
    return ProfilePictureResult._(true, false, imagePath, null);
  }
  
  factory ProfilePictureResult.cancelled() {
    return ProfilePictureResult._(false, true, null, null);
  }
  
  factory ProfilePictureResult.failure(String error) {
    return ProfilePictureResult._(false, false, null, error);
  }
}
