import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Main SDK class for Meon DigiLocker integration
class MeonDigilockerSDK {
  final String companyName;
  final String secretToken;
  String? _clientToken;
  String? _state;
  final Duration _timeout;

  /// Constructor
  /// [companyName] - Your company name (required)
  /// [secretToken] - Your secret token (required)
  /// [timeout] - Request timeout duration (default: 30 seconds)
  MeonDigilockerSDK({
    required this.companyName,
    required this.secretToken,
    Duration timeout = const Duration(seconds: 30),
  }) : _timeout = timeout {
    _validateCredentials();
  }

  /// Validate credentials
  void _validateCredentials() {
    if (companyName.isEmpty) {
      throw ArgumentError('company_name is required and must be a non-empty string');
    }
    if (secretToken.isEmpty) {
      throw ArgumentError('secret_token is required and must be a non-empty string');
    }
  }

  /// Make HTTP request with error handling and logging
  Future<Map<String, dynamic>> _makeRequest(
    String url,
    Map<String, dynamic> body, {
    String method = 'POST',
  }) async {
    developer.log('=== ${method.toUpperCase()} $url ===');
    developer.log('Payload: ${jsonEncode(body)}');
    developer.log('===================================');

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      print('[makeRequest] Response Status: ${response.statusCode}');
      print('[makeRequest] Response OK: ${response.statusCode >= 200 && response.statusCode < 300}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String errorMessage = 'HTTP Error: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body);
          print('[makeRequest] Error Response: ${jsonEncode(errorData)}');
          errorMessage = errorData['message'] ?? errorMessage;
        } catch (e) {
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage;
        }
        throw Exception(errorMessage);
      }

      final responseBody = response.body;
      print('[makeRequest] Raw Response Text: $responseBody');

      Map<String, dynamic> data;
      try {
        data = jsonDecode(responseBody);
        print('[makeRequest] Parsed Response: ${jsonEncode(data)}');
      } catch (e) {
        print('[makeRequest] JSON Parse Error: $e');
        throw Exception('Failed to parse response as JSON: $e');
      }

      return data;
    } on http.ClientException catch (e) {
      throw Exception('Network error: $e');
    } on FormatException catch (e) {
      throw Exception('Invalid response format: $e');
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Request timeout');
      }
      rethrow;
    }
  }

  /// API 1: Get Access Token (Digilocker API)
  /// Returns client_token and state for authentication
  Future<GetAccessTokenResponse> getAccessToken() async {
    final requestBody = GetAccessTokenParams(
      companyName: companyName,
      secretToken: secretToken,
    );

    print('=== get_access_token API Request ===');
    print('URL: https://digilocker.meon.co.in/get_access_token');
    print('Method: POST');
    print('Payload: ${jsonEncode(requestBody.toJson())}');
    print('===================================');

    try {
      final response = await _makeRequest(
        'https://digilocker.meon.co.in/get_access_token',
        requestBody.toJson(),
      );

      final result = GetAccessTokenResponse.fromJson(response);

      if (!result.status || result.clientToken.isEmpty || result.state.isEmpty) {
        throw Exception('Invalid response from get_access_token API');
      }

      _clientToken = result.clientToken;
      _state = result.state;

      return result;
    } catch (e) {
      throw Exception('Failed to get access token: ${e.toString()}');
    }
  }

  /// API 2: Send Entire Data
  /// Retrieves final document data after verification
  Future<SendEntireDataResponse> sendEntireData(
    SendEntireDataParams params,
  ) async {
    if (params.clientToken.isEmpty) {
      throw ArgumentError('client_token is required');
    }
    if (params.state.isEmpty) {
      throw ArgumentError('state is required');
    }

    print('=== send_entire_data API Request ===');
    print('URL: https://digilocker.meon.co.in/v2/send_entire_data');
    print('Method: POST');
    print('Payload: ${jsonEncode(params.toJson())}');
    print('===================================');

    try {
      final response = await _makeRequest(
        'https://digilocker.meon.co.in/v2/send_entire_data',
        params.toJson(),
      );

      final result = SendEntireDataResponse.fromJson(response);

      print('=== send_entire_data API Response ===');
      print('Full Response: ${jsonEncode(response)}');
      print('Response Code: ${result.code}');
      print('Response Success: ${result.success}');
      print('Response Status: ${result.status}');
      print('Response Message: ${result.msg}');
      print('Response Data: ${jsonEncode(result.data)}');
      print('=====================================');

      if (!result.success) {
        throw Exception('API returned unsuccessful status: ${result.msg}');
      }

      return result;
    } catch (e) {
      throw Exception('Failed to send entire data: ${e.toString()}');
    }
  }

  /// API 3: Get List of Issuers in Detail (Search API - Digilocker API)
  /// Searches for available document issuers
  Future<GetListOfIssuersInDetailResponse> getListOfIssuersInDetail(
    GetListOfIssuersInDetailParams params,
  ) async {
    if (params.clientToken.isEmpty) {
      throw ArgumentError('client_token is required');
    }
    if (params.state.isEmpty) {
      throw ArgumentError('state is required');
    }

    print('=== get_list_of_issuers_in_detail API Request ===');
    print('URL: https://digilocker.meon.co.in/get_list_of_issuers_in_detail');
    print('Method: POST');
    print('Payload: ${jsonEncode(params.toJson())}');
    print('==================================================');

    try {
      final response = await _makeRequest(
        'https://digilocker.meon.co.in/get_list_of_issuers_in_detail',
        params.toJson(),
      );

      final result = GetListOfIssuersInDetailResponse.fromJson(response);

      if (result.results.isEmpty) {
        throw Exception('Invalid response from get_list_of_issuers_in_detail API');
      }

      return result;
    } catch (e) {
      throw Exception('Failed to get list of issuers: ${e.toString()}');
    }
  }

  /// API 4: Generate DigiLocker URL (Digilocker API)
  /// Creates URL for DigiLocker document verification flow
  Future<GenerateDigiUrlResponse> generateDigiUrl(
    GenerateDigiUrlParams params,
  ) async {
    if (params.clientToken.isEmpty) {
      throw ArgumentError('client_token is required');
    }
    if (params.redirectUrl.isEmpty) {
      throw ArgumentError('redirect_url is required');
    }
    if (params.companyName.isEmpty) {
      throw ArgumentError('company_name is required');
    }

    final requestBody = params.toJson();

    print('=== digi_url API Request ===');
    print('URL: https://digilocker.meon.co.in/digi_url');
    print('Method: POST');
    print('Payload: ${jsonEncode(requestBody)}');
    print('============================');

    try {
      final response = await _makeRequest(
        'https://digilocker.meon.co.in/digi_url',
        requestBody,
      );

      final result = GenerateDigiUrlResponse.fromJson(response);

      if (!result.success || result.url.isEmpty) {
        throw Exception('API returned unsuccessful status: ${result.msg}');
      }

      return result;
    } catch (e) {
      throw Exception('Failed to generate DigiLocker URL: ${e.toString()}');
    }
  }

  /// Get stored client token
  String? getClientToken() => _clientToken;

  /// Get stored state
  String? getState() => _state;

  /// Check if SDK is authenticated (has valid tokens)
  bool get isAuthenticated => _clientToken != null && _state != null;

  /// Clear stored tokens (logout)
  void clearTokens() {
    _clientToken = null;
    _state = null;
  }
}
