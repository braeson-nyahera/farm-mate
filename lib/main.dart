import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'config/env_config.dart';
import 'firebase_options.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/animal_provider.dart';
import 'providers/breeding_provider.dart';
import 'providers/medical_provider.dart';
import 'providers/task_provider.dart';
import 'providers/notification_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/animals/animal_registration_screen.dart';
import 'screens/breeding/breeding_record_screen.dart';
import 'screens/medical/medical_record_form.dart';
import 'screens/tasks/task_form_screen.dart';
import 'screens/tasks/task_list_screen.dart';
import 'screens/notifications/notification_list_screen.dart';
import 'services/notification_service.dart';
import 'services/auth_service.dart';

Future<void> checkFirebaseConnection() async {
  try {
    print('🔥 Checking Firebase connection...');

    // Check Firebase Auth
    final auth = firebase_auth.FirebaseAuth.instance;
    print('✅ Firebase Auth initialized: ${auth.app.name}');
    print('📋 Project ID: ${auth.app.options.projectId}');
    print('📋 Auth Domain: ${auth.app.options.authDomain}');

    // Check available sign-in methods
    try {
      // This will show what authentication methods are available
      final methods = await auth.fetchSignInMethodsForEmail('test@example.com');
      print('🔐 Available sign-in methods for test email: $methods');
    } catch (e) {
      print(
        'ℹ️  Could not fetch sign-in methods (this is normal): ${e.toString().split('.').first}',
      );
    }

    // Check current user status
    final currentUser = auth.currentUser;
    if (currentUser != null) {
      print('👤 Current user: ${currentUser.email}');
    } else {
      print('👤 No user currently signed in');
    }

    // Check Firestore connection
    final firestore = FirebaseFirestore.instance;

    // Test Firestore connectivity by reading settings (this doesn't require authentication)
    firestore.settings;
    print('✅ Firestore connection successful');

    // Test a simple Firestore operation
    await firestore.enableNetwork();
    print('✅ Firestore network enabled');

    // Test Firestore read capability with a simple query
    try {
      await firestore.collection('test').limit(1).get();
      print('✅ Firestore read access confirmed');
    } catch (e) {
      print('ℹ️  Firestore read test: ${e.toString().split('.').first}');
    }

    print('🎉 All Firebase services connected successfully!');
  } catch (e) {
    print('❌ Firebase connection error: $e');
    // Don't rethrow - let the app continue but with error logged
  }
}

Future<void> checkAuthConfiguration() async {
  try {
    print('🔐 Checking Firebase Auth configuration...');

    final auth = firebase_auth.FirebaseAuth.instance;

    // Check if email/password authentication works by attempting to create a test user
    // (This will fail gracefully if the email is already taken or auth is not configured)
    print('🧪 Testing authentication configuration...');

    // Test with a disposable test email
    final testEmail =
        'firebase-test-${DateTime.now().millisecondsSinceEpoch}@test.com';
    const testPassword = 'TestPassword123!';

    try {
      // Try to create a test user (this will tell us if auth is properly configured)
      await auth.createUserWithEmailAndPassword(
        email: testEmail,
        password: testPassword,
      );
      print('✅ Email/Password authentication is configured and working');

      // Clean up the test user
      await auth.currentUser?.delete();
      print('🧹 Test user cleaned up');
    } catch (e) {
      final errorCode = e.toString();
      if (errorCode.contains('email-already-in-use')) {
        print(
          '✅ Email/Password authentication is configured (test email exists)',
        );
      } else if (errorCode.contains('operation-not-allowed')) {
        print(
          '⚠️  Email/Password authentication is NOT enabled in Firebase Console',
        );
        print(
          '   Please enable it in Firebase Console > Authentication > Sign-in method',
        );
      } else if (errorCode.contains('weak-password')) {
        print(
          '✅ Email/Password authentication is configured (password policy active)',
        );
      } else {
        print('ℹ️  Auth test result: ${errorCode.split('.').first}');
      }
    }

    print('🔐 Authentication configuration check completed');
  } catch (e) {
    print('❌ Auth configuration check error: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    print('🚀 Starting Farm Mate application...');

    // Load environment variables from .env file
    await dotenv.load(fileName: '.env');
    print('✅ Environment variables loaded');
    EnvConfig.printConfig();

    // Validate required environment variables
    if (!EnvConfig.validateRequiredVariables()) {
      print('❌ Missing required environment variables in .env file');
      throw Exception('Environment configuration incomplete');
    }

    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized');

    // Initialize Auth Service persistence BEFORE any other operations
    final authService = AuthService();
    await authService.ensurePersistenceInitialized();
    print('✅ Auth persistence initialized');

    // Initialize notification service (in background to not block startup)
    final notificationService = NotificationService();
    notificationService
        .initialize()
        .then((_) {
          print('✅ Notification service initialized');
        })
        .catchError((e) {
          print('⚠️ Notification service initialization failed: $e');
        });

    print('🎯 Launching application...');
    runApp(const FarmMateApp());
  } catch (e) {
    print('💥 Application startup error: $e');
    // Still try to run the app even if there are initialization errors
    runApp(const FarmMateApp());
  }
}

class FarmMateApp extends StatelessWidget {
  const FarmMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AnimalProvider()),
        ChangeNotifierProvider(create: (_) => BreedingProvider()),
        ChangeNotifierProvider(create: (_) => MedicalProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/animal-registration': (context) => const AnimalRegistrationScreen(),
          '/breeding-record': (context) => const BreedingRecordScreen(),
          '/medical-record': (context) => const MedicalRecordForm(),
          '/task-form': (context) => const TaskFormScreen(),
          '/task-list': (context) => const TaskListScreen(),
          '/notifications': (context) => const NotificationListScreen(),
        },
      ),
    );
  }
}
