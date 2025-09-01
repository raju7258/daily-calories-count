import 'dart:convert';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:nourisheye/services/auth/cognito_config.dart';

/// AWS Cognito Authentication Service
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  bool _isInitialized = false;

  /// Initialize Amplify with Cognito configuration
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Add Cognito Auth plugin
      await Amplify.addPlugin(AmplifyAuthCognito());
      
      // Configure Amplify with the configuration
      await Amplify.configure(CognitoConfig.amplifyConfig);
      
      _isInitialized = true;
      safePrint('✅ Amplify Auth configured successfully');
    } catch (e) {
      safePrint('❌ Error configuring Amplify Auth: $e');
      rethrow;
    }
  }

  /// Check if user is currently signed in
  Future<bool> isSignedIn() async {
    try {
      final session = await Amplify.Auth.fetchAuthSession();
      return session.isSignedIn;
    } catch (e) {
      safePrint('Error checking auth status: $e');
      return false;
    }
  }

  /// Get current user information
  Future<AuthUser?> getCurrentUser() async {
    try {
      final user = await Amplify.Auth.getCurrentUser();
      return user;
    } catch (e) {
      safePrint('Error getting current user: $e');
      return null;
    }
  }

  /// Sign up a new user
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final userAttributes = <AuthUserAttributeKey, String>{
        AuthUserAttributeKey.email: email,
        if (fullName != null) AuthUserAttributeKey.name: fullName,
      };

      final result = await Amplify.Auth.signUp(
        username: email,
        password: password,
        options: SignUpOptions(userAttributes: userAttributes),
      );

      safePrint('✅ Sign up result: ${result.isSignUpComplete}');
      return result;
    } on AuthException catch (e) {
      safePrint('❌ Sign up error: ${e.message}');
      rethrow;
    }
  }

  /// Confirm sign up with verification code
  Future<SignUpResult> confirmSignUp({
    required String email,
    required String confirmationCode,
  }) async {
    try {
      final result = await Amplify.Auth.confirmSignUp(
        username: email,
        confirmationCode: confirmationCode,
      );

      safePrint('✅ Confirm sign up result: ${result.isSignUpComplete}');
      return result;
    } on AuthException catch (e) {
      safePrint('❌ Confirm sign up error: ${e.message}');
      rethrow;
    }
  }

  /// Sign in existing user
  Future<SignInResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final result = await Amplify.Auth.signIn(
        username: email,
        password: password,
      );

      safePrint('✅ Sign in result: ${result.isSignedIn}');
      return result;
    } on AuthException catch (e) {
      safePrint('❌ Sign in error: ${e.message}');
      rethrow;
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      await Amplify.Auth.signOut();
      safePrint('✅ Successfully signed out');
    } on AuthException catch (e) {
      safePrint('❌ Sign out error: ${e.message}');
      rethrow;
    }
  }

  /// Reset password
  Future<ResetPasswordResult> resetPassword({
    required String email,
  }) async {
    try {
      final result = await Amplify.Auth.resetPassword(username: email);
      safePrint('✅ Password reset initiated');
      return result;
    } on AuthException catch (e) {
      safePrint('❌ Password reset error: ${e.message}');
      rethrow;
    }
  }

  /// Confirm password reset with new password and confirmation code
  Future<void> confirmResetPassword({
    required String email,
    required String newPassword,
    required String confirmationCode,
  }) async {
    try {
      await Amplify.Auth.confirmResetPassword(
        username: email,
        newPassword: newPassword,
        confirmationCode: confirmationCode,
      );
      safePrint('✅ Password reset confirmed');
    } on AuthException catch (e) {
      safePrint('❌ Confirm password reset error: ${e.message}');
      rethrow;
    }
  }

  /// Resend sign up confirmation code
  Future<ResendSignUpCodeResult> resendSignUpCode({
    required String email,
  }) async {
    try {
      final result = await Amplify.Auth.resendSignUpCode(username: email);
      safePrint('✅ Confirmation code resent');
      return result;
    } on AuthException catch (e) {
      safePrint('❌ Resend confirmation code error: ${e.message}');
      rethrow;
    }
  }

  /// Get user attributes
  Future<List<AuthUserAttribute>> getUserAttributes() async {
    try {
      final attributes = await Amplify.Auth.fetchUserAttributes();
      return attributes;
    } on AuthException catch (e) {
      safePrint('❌ Fetch user attributes error: ${e.message}');
      rethrow;
    }
  }

  /// Update user attribute (simplified - can be extended later)
  Future<void> updateUserAttribute({
    required AuthUserAttributeKey key,
    required String value,
  }) async {
    // This method can be implemented later when needed
    // For now, we'll keep it simple for the basic authentication flow
    safePrint('Update user attribute method - to be implemented');
    throw UnimplementedError('User attribute update not implemented yet');
  }

  /// Helper method to get user's email from attributes
  Future<String?> getUserEmail() async {
    try {
      final attributes = await getUserAttributes();
      for (final attribute in attributes) {
        if (attribute.userAttributeKey == AuthUserAttributeKey.email) {
          return attribute.value.isNotEmpty ? attribute.value : null;
        }
      }
      return null;
    } catch (e) {
      safePrint('Error getting user email: $e');
      return null;
    }
  }

  /// Helper method to get user's name from attributes
  Future<String?> getUserName() async {
    try {
      final attributes = await getUserAttributes();
      for (final attribute in attributes) {
        if (attribute.userAttributeKey == AuthUserAttributeKey.name) {
          return attribute.value.isNotEmpty ? attribute.value : null;
        }
      }
      return null;
    } catch (e) {
      safePrint('Error getting user name: $e');
      return null;
    }
  }
}