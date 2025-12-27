import 'dart:async' show Future;
import 'dart:io';

import 'package:dio/dio.dart';

import 'wingman_exceptions.dart';

/// Reply bundle returned by the generator.
class ReplyModel {
  const ReplyModel({
    required this.safe,
    required this.playful,
    required this.bold,
  });

  final String safe;
  final String playful;
  final String bold;

  factory ReplyModel.fromJson(Map<String, dynamic> json) {
    return ReplyModel(
      safe: json['safe'] as String? ?? '',
      playful: json['playful'] as String? ?? '',
      bold: json['bold'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'safe': safe,
        'playful': playful,
        'bold': bold,
      };
}

class WingmanService {
  WingmanService({Dio? httpClient})
      : _http = httpClient ?? Dio(BaseOptions(connectTimeout: const Duration(milliseconds: 3500)));

  final Dio _http;

  Future<ReplyModel> generateReplies({
    required String input,
    required String sexualTone,
    required String teasingLevel,
    required String languageIntensity,
    required String emojiUsage,
  }) async {
    final trimmed = input.trim();

    if (trimmed.isEmpty) {
      throw const InputTooShortException();
    }

    String sanitized = trimmed;
    if (sanitized.length > 500) {
      sanitized = sanitized.substring(0, 500);
      // No logging to preserve privacy.
    }

    final lower = sanitized.toLowerCase();
    if (lower.contains('hate') || lower.contains('kill')) {
      throw const SafetyException();
    }

    final baseUrl = Platform.isIOS ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

    try {
      final response = await _http
          .post(
            '$baseUrl/api/v1/generate',
            data: {
              'text': sanitized,
              'sexual_tone': sexualTone,
              'teasing_level': teasingLevel,
              'language': languageIntensity,
              'emoji': emojiUsage,
            },
            options: Options(
              sendTimeout: const Duration(milliseconds: 3500),
              receiveTimeout: const Duration(milliseconds: 3500),
              responseType: ResponseType.json,
            ),
          )
          .timeout(const Duration(milliseconds: 3500), onTimeout: () => throw const TimeoutException());

      if (response.statusCode != 200 || response.data == null) {
        throw const ServerException();
      }

      final data = response.data as Map<String, dynamic>;
      return ReplyModel.fromJson(data);
    } on TimeoutException {
      rethrow;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const TimeoutException();
      }
      if (e.type == DioExceptionType.badResponse) {
        if (e.response?.statusCode == 400 || e.response?.statusCode == 422) {
          throw const SafetyException();
        }
        throw const ServerException();
      }
      throw const NetworkException();
    } on SocketException {
      throw const NetworkException();
    } catch (_) {
      throw const UnexpectedException();
    }
  }
}
