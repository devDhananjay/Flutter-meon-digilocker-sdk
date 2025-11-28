/// Meon DigiLocker SDK for Flutter
///
/// A Flutter package for integrating Meon DigiLocker APIs with dynamic form fields and validation.
/// This SDK provides a complete document verification flow with WebView integration.
///
/// ## Features
///
/// - ✅ 6 Complete API integrations
/// - ✅ Dynamic form fields based on document selection
/// - ✅ Searchable document dropdown
/// - ✅ Comprehensive validation
/// - ✅ Complete document verification flow with WebView
/// - ✅ All API calls handled internally
/// - ✅ Dynamic client credentials support
///
/// ## Quick Start
///
/// ```dart
/// import 'package:meon_digilocker_sdk/meon_digilocker_sdk.dart';
///
/// void main() {
///   runApp(MyApp());
/// }
///
/// class MyApp extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return MaterialApp(
///       home: DigilockerForm(
///         companyName: 'your-company-name',
///         secretToken: 'your-secret-token',
///         onSuccess: (data) {
///           print('Document verification successful!');
///           // Handle the verified document data here
///         },
///         onError: (error) {
///           print('Error: $error');
///         },
///       ),
///     );
///   }
/// }
/// ```
library meon_digilocker_sdk;

// Export models
export 'models/models.dart';

// Export services
export 'services/meon_digilocker_sdk.dart';

// Export widgets
export 'widgets/digilocker_form.dart';
export 'widgets/document_dropdown.dart';
export 'widgets/dynamic_form_fields.dart';
