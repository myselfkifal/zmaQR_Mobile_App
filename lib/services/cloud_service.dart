import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../models/payment_profile.dart';

class CloudService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Registers a new user or logs them in if phone matches.
  /// Note: In a production app, we would use Supabase Auth (OTP or Email).
  /// For this MVP, we are directly querying the 'users' table using phone number.
  static Future<AppUser?> loginOrRegister(AppUser user) async {
    try {
      // Check if user exists by phone
      final existingUsers = await _supabase
          .from('users')
          .select()
          .eq('phone', user.phone)
          .limit(1);

      if (existingUsers.isNotEmpty) {
        // User exists, return the cloud version
        final data = existingUsers.first;
        return AppUser(
          name: data['name'],
          email: user.email, // Email isn't in our schema, keep local
          phone: data['phone'],
          handle: data['handle'],
          pin: user.pin, // Keep local pin
          avatarBase64: data['avatar_base64'],
        );
      } else {
        // User doesn't exist, insert them
        await _supabase.from('users').insert({
          'phone': user.phone,
          'name': user.name,
          'handle': user.handle,
          'avatar_base64': user.avatarBase64,
        });
        return user;
      }
    } catch (e) {
      if (e.toString().contains('unique constraint') || e.toString().contains('users_handle_key')) {
        throw Exception('HANDLE_TAKEN');
      }
      print('Cloud login error: $e');
      return null;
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
  static Future<bool> syncProfile(PaymentProfile profile, String userPhone) async {
    try {
      // First get the user id
      final users = await _supabase
          .from('users')
          .select('id')
          .eq('phone', userPhone)
          .limit(1);
          
      if (users.isEmpty) return false;
      final userId = users.first['id'];

      // Upsert profile
      await _supabase.from('payment_profiles').upsert({
        'id': profile.id,
        'user_id': userId,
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

  /// Fetch all profiles for a given phone number
  static Future<List<PaymentProfile>> getProfiles(String userPhone) async {
    try {
      // First get user id
      final users = await _supabase
          .from('users')
          .select('id')
          .eq('phone', userPhone)
          .limit(1);
          
      if (users.isEmpty) return [];
      final userId = users.first['id'];

      final data = await _supabase
          .from('payment_profiles')
          .select()
          .eq('user_id', userId);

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
}
