import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/payment_profile.dart';

class CloudService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Logs in a user by email. Returns null if not found.
  static Future<AppUser?> login(String email) async {
    try {
      final existingUsers = await _supabase
          .from('users')
          .select()
          .eq('email', email)
          .limit(1);

      if (existingUsers.isNotEmpty) {
        final data = existingUsers.first;
        return AppUser(
          name: data['name'],
          email: data['email'] ?? email,
          phone: data['phone'],
          handle: data['handle'],
          password: '',
          isVerified: true,
          avatarBase64: data['avatar_base64'],
        );
      }
      return null;
    } catch (e) {
      print('Cloud login error: $e');
      return null;
    }
  }

  /// Registers a new user. Throws exception if handle or phone is taken.
  static Future<AppUser?> register(AppUser user) async {
    try {
      await _supabase.from('users').insert({
        'phone': user.phone,
        'email': user.email,
        'name': user.name,
        'handle': user.handle,
        'avatar_base64': user.avatarBase64,
      });
      return user;
    } catch (e) {
      if (e.toString().contains('users_handle_key') || e.toString().contains('handle')) {
        throw Exception('HANDLE_TAKEN');
      }
      if (e.toString().contains('users_phone_key') || e.toString().contains('phone')) {
        throw Exception('PHONE_TAKEN');
      }
      throw Exception('DB_ERROR: ${e.toString()}');
    }
  }

  /// Updates an existing user's name, handle, or avatar
  static Future<bool> updateUser(AppUser user) async {
    try {
      if (user.phone == null) return false;
      await _supabase.from('users').update({
        'name': user.name,
        'handle': user.handle,
        'avatar_base64': user.avatarBase64,
      }).eq('phone', user.phone!);
      return true;
    } catch (e) {
      if (e.toString().contains('unique constraint') || e.toString().contains('users_handle_key')) {
        throw Exception('HANDLE_TAKEN');
      }
      print('Cloud update user error: $e');
      return false;
    }
  }

  /// Syncs a single profile to Supabase
  static Future<bool> syncProfile(PaymentProfile profile, String userHandle) async {
    try {
      // Upsert profile
      await _supabase.from('payment_profiles').upsert({
        'id': profile.id,
        'user_id': userHandle,
        'bank_id': profile.bankId,
        'account_title': profile.accountTitle,
        'account_number': profile.accountNumber,
        'iban': profile.iban,
        'nickname': profile.nickname,
        'profile_type': profile.profileType,
        'is_default': profile.isDefault,
        'created_at': profile.createdAt,
        'updated_at': profile.updatedAt,
      });
      return true;
    } catch (e) {
      print('Cloud sync profile error: $e');
      return false;
    }
  }

  /// Fetch all profiles for a given handle
  static Future<List<PaymentProfile>> getProfiles(String userHandle) async {
    try {

      final data = await _supabase
          .from('payment_profiles')
          .select()
          .eq('user_id', userHandle);

      return data.map((json) => PaymentProfile(
        id: json['id'],
        bankId: json['bank_id'],
        accountTitle: json['account_title'],
        accountNumber: json['account_number'],
        iban: json['iban'],
        nickname: json['nickname'],
        profileType: json['profile_type'],
        isDefault: json['is_default'] ?? false,
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
      )).toList();
    } catch (e) {
      print('Cloud get profiles error: $e');
      return [];
    }
  }

  /// Delete a profile from Supabase
  static Future<bool> deleteProfile(String profileId) async {
    try {
      await _supabase.from('payment_profiles').delete().eq('id', profileId);
      return true;
    } catch (e) {
      print('Cloud delete profile error: $e');
      return false;
    }
  }

  /// Sends a 6-digit OTP to the provided email
  static Future<void> sendEmailOtp(String email) async {
    await _supabase.auth.signInWithOtp(
      email: email,
      shouldCreateUser: true, // Creates an auth.users record if new
    );
  }

  /// Verifies the 6-digit or 8-digit OTP
  static Future<AuthResponse> verifyEmailOtp(String email, String otp) async {
    try {
      // Modern Supabase (gotrue) uses email type for signInWithOtp
      return await _supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.email,
      );
    } catch (e1) {
      try {
        // Fallback to magiclink for legacy existing users
        return await _supabase.auth.verifyOTP(
          email: email,
          token: otp,
          type: OtpType.magiclink,
        );
      } catch (e2) {
        // Fallback to signup for legacy new users
        return await _supabase.auth.verifyOTP(
          email: email,
          token: otp,
          type: OtpType.signup,
        );
      }
    }
  }
}
