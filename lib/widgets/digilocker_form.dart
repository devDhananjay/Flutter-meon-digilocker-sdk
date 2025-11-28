import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/models.dart';
import '../services/meon_digilocker_sdk.dart';
import 'dynamic_form_fields.dart';

/// Main DigiLocker form widget that handles the complete document verification flow
class DigilockerForm extends StatefulWidget {
  /// Company name for authentication
  final String companyName;

  /// Secret token for authentication
  final String secretToken;

  /// Redirect URL after DigiLocker verification (optional)
  final String? redirectUrl;

  /// Callback when verification is successful
  final void Function(SendEntireDataResponse)? onSuccess;

  /// Callback when an error occurs
  final void Function(String)? onError;

  /// Loading indicator color
  final Color? loadingColor;

  /// Primary color for buttons and highlights
  final Color? primaryColor;

  /// Background color
  final Color? backgroundColor;

  const DigilockerForm({
    super.key,
    required this.companyName,
    required this.secretToken,
    this.redirectUrl = 'https://digilocker.meon.co.in/digilocker/thank-you-page',
    this.onSuccess,
    this.onError,
    this.loadingColor,
    this.primaryColor = Colors.blue,
    this.backgroundColor = Colors.white,
  });

  @override
  State<DigilockerForm> createState() => _DigilockerFormState();
}

class _DigilockerFormState extends State<DigilockerForm> {
  late final MeonDigilockerSDK _sdk;

  // State variables
  String _searchTerm = '';
  List<IssuerDetail> _issuers = [];
  IssuerDetail? _selectedIssuer;
  DocumentInfo? _selectedDocument;
  List<DocumentField> _fields = [];
  Map<String, String> _fieldValues = {};
  bool _loading = false;
  String? _error;
  String? _webviewUrl;
  bool _webviewVisible = false;
  String? _clientToken;
  String? _state;
  bool _dataFetched = false; // Prevent multiple calls

  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _sdk = MeonDigilockerSDK(
      companyName: widget.companyName,
      secretToken: widget.secretToken,
    );
    _initializeSDK();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// Initialize SDK and get access token
  Future<void> _initializeSDK() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final tokenResponse = await _sdk.getAccessToken();
      setState(() {
        _clientToken = tokenResponse.clientToken;
        _state = tokenResponse.state;
      });
    } catch (e) {
      final errorMessage = 'Failed to initialize SDK: $e';
      setState(() {
        _error = errorMessage;
      });
      widget.onError?.call(errorMessage);
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  /// Search issuers with debouncing
  void _searchIssuers(String search) async {
    if (_clientToken == null || _state == null) return;

    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final response = await _sdk.getListOfIssuersInDetail(
        GetListOfIssuersInDetailParams(
          clientToken: _clientToken!,
          state: _state!,
          page: 1,
          allData: false,
          search: search,
        ),
      );

      setState(() {
        _issuers = response.results;
      });
    } catch (e) {
      final errorMessage = 'Failed to search issuers: $e';
      setState(() {
        _error = errorMessage;
      });
      widget.onError?.call(errorMessage);
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  /// Handle search term changes with debouncing
  void _onSearchChanged(String value) {
    setState(() {
      _searchTerm = value;
    });

    _debounceTimer?.cancel();

    if (value.trim().length >= 2) {
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        _searchIssuers(value.trim());
      });
    } else {
      setState(() {
        _issuers = [];
        _selectedIssuer = null;
        _selectedDocument = null;
        _fields = [];
        _fieldValues = {};
      });
    }
  }

  /// Handle issuer selection
  void _onIssuerSelect(IssuerDetail issuer) {
    setState(() {
      _selectedIssuer = issuer;
      _selectedDocument = null;
      _fields = [];
      _fieldValues = {};
    });
  }

  /// Handle document selection
  void _onDocumentSelect(DocumentInfo document) {
    setState(() {
      _selectedDocument = document;
      _fields = document.requiredParameters;
      _fieldValues = {};
    });

    // Initialize field values
    for (final field in document.requiredParameters) {
      _fieldValues[field.paramname] = '';
    }
  }

  /// Handle form submission
  Future<void> _onSubmit() async {
    if (_selectedDocument == null || _selectedIssuer == null) {
      const errorMessage = 'Please fill all required fields';
      setState(() {
        _error = errorMessage;
      });
      widget.onError?.call(errorMessage);
      return;
    }

    // Validate all required fields are filled
    final missingFields = _fields.where((field) {
      final value = _fieldValues[field.paramname];
      return value == null || value.trim().isEmpty;
    });

    if (missingFields.isNotEmpty) {
      const errorMessage = 'Please fill all required fields';
      setState(() {
        _error = errorMessage;
      });
      widget.onError?.call(errorMessage);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Ensure we have valid token and state before generating URL
      String currentClientToken = _clientToken!;
      String currentState = _state!;

      // If token/state are missing, get new ones
      if (currentClientToken.isEmpty || currentState.isEmpty) {
        print('[DigilockerForm] Getting new access token before digi_url');
        final tokenResponse = await _sdk.getAccessToken();
        currentClientToken = tokenResponse.clientToken;
        currentState = tokenResponse.state;
        setState(() {
          _clientToken = currentClientToken;
          _state = currentState;
        });
      }

      // Prepare other_documents array
      final otherDocument = <String, dynamic>{
        'doctype': _selectedDocument!.doctype,
        'orgid': _selectedIssuer!.orgid,
        'consent': 'Y',
      };

      // Add all dynamic field values to other_document
      _fieldValues.forEach((key, value) {
        if (value.isNotEmpty) {
          otherDocument[key] = value;
        }
      });

      print('[DigilockerForm] Generating digi_url with token: ${currentClientToken.substring(0, 10)}...');
      print('[DigilockerForm] Generating digi_url with state: ${currentState.substring(0, 10)}...');

      // Generate DigiLocker URL
      final urlResponse = await _sdk.generateDigiUrl(
        GenerateDigiUrlParams(
          clientToken: currentClientToken,
          redirectUrl: widget.redirectUrl!,
          companyName: widget.companyName,
          otherDocuments: [otherDocument],
        ),
      );

      // Store the token/state used for digi_url so we can use the same for send_entire_data
      setState(() {
        _clientToken = currentClientToken;
        _state = currentState;
      });

      print('[DigilockerForm] digi_url generated successfully, stored token/state for later use');

      // Reset flags when opening new webview
      setState(() {
        _dataFetched = false;
      });

      print('[DigilockerForm] 🌐 Opening WebView with DigiLocker URL');
      print('[DigilockerForm] URL: ${urlResponse.url}');
      print('[DigilockerForm] Expected redirect URL: ${widget.redirectUrl}');

      // Open webview with the URL
      setState(() {
        _webviewUrl = urlResponse.url;
        _webviewVisible = true;
      });
    } catch (e) {
      final errorMessage = 'Failed to generate DigiLocker URL: $e';
      setState(() {
        _error = errorMessage;
        _loading = false;
      });
      widget.onError?.call(errorMessage);
    }
  }

  /// Handle WebView navigation state changes
  NavigationDecision _onWebViewNavigationChanged(NavigationRequest request) {
    // Prevent multiple calls
    if (_dataFetched) {
      debugPrint('[DigilockerForm] ⚠️ Already fetched data, skipping...');
      return NavigationDecision.navigate;
    }

    final currentUrl = request.url;

    // ============================================
    // COMPLETION DETECTION LOGIC - DETAILED LOGS
    // ============================================
    debugPrint('\n========== WebView Navigation Event ==========');
    debugPrint('[DigilockerForm] 📍 Current URL: $currentUrl');

    // ============================================
    // COMPLETION DETECTION CRITERIA
    // ============================================
    // We detect completion based on TWO conditions:
    // 1. Success/Callback URL detected (DigiLocker consent completed)
    // 2. Page has finished loading (!navState.loading)
    // NOTE: We don't check for redirect URL or thank-you page here
    // because we wait for DigiLocker to automatically redirect to thank-you page

    final isSuccessUrl = currentUrl.contains('success') || currentUrl.contains('callback');

    // Log detection criteria
    debugPrint('\n========== Completion Detection Criteria ==========');
    debugPrint('[DigilockerForm] 🔍 Checking completion criteria...');
    debugPrint('[DigilockerForm]   1. Success/Callback URL: ${isSuccessUrl ? '✅ YES' : '❌ NO'}');

    if (isSuccessUrl) {
      debugPrint('[DigilockerForm] 🎯 Completion detected from navigation');
    }

    debugPrint('==================================================\n');

    return NavigationDecision.navigate;
  }

  /// Handle WebView load completion
  void _onWebViewPageFinished(String url) async {
    print('\n========== WebView Load End ==========');
    print('[DigilockerForm] ✅ WebView page loaded completely');
    print('[DigilockerForm] 📍 Loaded URL: $url');

    // Check if it's the thank-you page (redirect URL)
    // This will be triggered after DigiLocker automatically redirects to thank-you page
    final isRedirectUrl = widget.redirectUrl != null && url.contains(widget.redirectUrl!);
    final isThankYouPage = url.contains('thank-you') ||
                          url.contains('thankyou') ||
                          url.contains('Thank-You') ||
                          url.contains('thank-you-page') ||
                          url.contains('thank');

    print('[DigilockerForm] 🔍 Checking for thank-you page...');
    print('[DigilockerForm]   URL contains redirectUrl: $isRedirectUrl');
    print('[DigilockerForm]   URL contains thank-you keywords: $isThankYouPage');

    // If thank-you page detected and not already fetched
    if ((isRedirectUrl || isThankYouPage) && !_dataFetched) {
      print('[DigilockerForm] 🎉🎉🎉 THANK-YOU PAGE DETECTED IN onLoadEnd 🎉🎉🎉');
      print('[DigilockerForm] ✅ Thank-you page is now visible to user');
      print('[DigilockerForm] ⏰ Starting 5 second timer before calling send_entire_data...');
      print('[DigilockerForm] 💡 Reason: Server needs time to process the verification data');

      setState(() {
        _dataFetched = true; // Prevent multiple calls
      });

      // Wait 5 seconds for the redirect URL to fully process on the server side
      // User will see the thank-you page during this time
      Timer(const Duration(seconds: 5), () async {
        try {
          // CRITICAL: Use the SAME client_token and state that were used in digi_url API
          if (_clientToken == null || _state == null) {
            print('[DigilockerForm] ERROR: client_token or state is missing! Cannot fetch data.');
            throw Exception('Missing authentication token. Please try again.');
          }

          print('[DigilockerForm] ⏰ 5 seconds passed, thank-you page was visible to user');
          print('[DigilockerForm] Now calling send_entire_data API...');
          print('[DigilockerForm] Using token: ${_clientToken!.substring(0, 10)}...');
          print('[DigilockerForm] Using state: ${_state!.substring(0, 10)}...');

          // Use the SAME token and state that were used for digi_url
          final finalResponse = await _sdk.sendEntireData(
            SendEntireDataParams(
              clientToken: _clientToken!,
              state: _state!,
              status: true,
            ),
          );

          print('[DigilockerForm] ✅ send_entire_data response received');
          print('[DigilockerForm] Response success: ${finalResponse.success}');
          print('[DigilockerForm] Response code: ${finalResponse.code}');
          print('[DigilockerForm] Response data: ✅ Data received');

          // Close WebView after successful data fetch
          setState(() {
            _webviewVisible = false;
            _webviewUrl = null;
            _loading = false;
            _dataFetched = false; // Reset for next time
          });

          // Return entire response to frontend
          widget.onSuccess?.call(finalResponse);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Document verification completed successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          print('[DigilockerForm] ❌ Error in send_entire_data: $e');
          final errorMessage = 'Failed to complete verification: $e';
          setState(() {
            _error = errorMessage;
            _webviewVisible = false;
            _webviewUrl = null;
            _loading = false;
            _dataFetched = false; // Reset on error
          });
          widget.onError?.call(errorMessage);
        }
      });
    } else if (isThankYouPage || isRedirectUrl) {
      print('[DigilockerForm] ℹ️ Thank-you page detected but already processing or fetched');
    } else {
      print('[DigilockerForm] ℹ️ Not a thank-you page (yet)');
      print('[DigilockerForm]   Current URL: $url');
      print('[DigilockerForm]   Expected redirect URL: ${widget.redirectUrl}');
    }
    print('========================================\n');
  }

  /// Close WebView
  void _closeWebView() {
    setState(() {
      _webviewVisible = false;
      _webviewUrl = null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_webviewVisible && _webviewUrl != null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: widget.primaryColor,
          title: const Text('DigiLocker Verification'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _closeWebView,
          ),
        ),
        body: WebViewWidget(
          controller: WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..setNavigationDelegate(
              NavigationDelegate(
                onNavigationRequest: _onWebViewNavigationChanged,
                onPageFinished: _onWebViewPageFinished,
              ),
            )
            ..loadRequest(Uri.parse(_webviewUrl!)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: AppBar(
        backgroundColor: widget.primaryColor,
        title: const Text('DigiLocker Document Verification'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error display
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: Colors.red.shade600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Search Box
            const Text(
              'Search Issuer *',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                hintText: 'Search for issuer (e.g., Bajaj Allianz)',
                hintStyle: TextStyle(color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              onChanged: _onSearchChanged,
              enabled: !_loading && _clientToken != null && _state != null,
            ),
            if (_searchTerm.isNotEmpty && _searchTerm.length < 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Type at least 2 characters to search',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),

            // Issuer Selection
            if (_issuers.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Select Issuer *',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<IssuerDetail>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                value: _selectedIssuer,
                hint: const Text('Select Issuer'),
                items: _issuers.map((issuer) {
                  return DropdownMenuItem(
                    value: issuer,
                    child: Text(issuer.name),
                  );
                }).toList(),
                onChanged: !_loading ? (value) => value != null ? _onIssuerSelect(value) : null : null,
              ),
            ],

            // Document Selection
            if (_selectedIssuer != null && _selectedIssuer!.documentsInfo.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Select Document *',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<DocumentInfo>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                value: _selectedDocument,
                hint: const Text('Select Document'),
                items: _selectedIssuer!.documentsInfo.map((doc) {
                  return DropdownMenuItem(
                    value: doc,
                    child: Text(doc.description),
                  );
                }).toList(),
                onChanged: !_loading ? (value) => value != null ? _onDocumentSelect(value) : null : null,
              ),
            ],

            // Dynamic Form Fields
            if (_selectedDocument != null && _fields.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Document Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              DynamicFormFields(
                fields: _fields,
                values: _fieldValues,
                onChanged: (values) {
                  setState(() {
                    _fieldValues = values;
                  });
                },
              ),
            ],

            // Submit Button
            if (_selectedDocument != null && _fields.isNotEmpty) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _loading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              widget.backgroundColor ?? Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Submit & Verify',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                ),
              ),
            ],

            // Loading indicator
            if (_loading && !_webviewVisible) ...[
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.loadingColor ?? widget.primaryColor ?? Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Loading...',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
