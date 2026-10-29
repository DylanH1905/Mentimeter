import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/storage/token_storage.dart';
import 'package:mentimeter/core/storage/token_storage_provider.dart';
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';
import 'package:mentimeter/features/authentication/presentation/pages/login_page.dart';
import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/authentication/presentation/providers/login_provider.dart';

void main() {
  Future<void> pumpLoginPage(WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginPage())),
    );
  }

  group('LoginPage', () {
    testWidgets('Shows the login form and its controls', (tester) async {
      await pumpLoginPage(tester);

      expect(find.text('Sign in to your account'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('Validates required and malformed credentials', (tester) async {
      await pumpLoginPage(tester);
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
      await tester.enterText(find.byType(TextFormField).at(1), 'password');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsNothing);
    });

    testWidgets('Shows entered credentials in their fields', (tester) async {
      await pumpLoginPage(tester);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      const password = '123456';
      await tester.enterText(find.byType(TextFormField).at(1), password);

      expect(find.text('user@example.com'), findsOneWidget);
      final passwordField = tester.widget<TextField>(
        find.descendant(
          of: find.byType(TextFormField).at(1),
          matching: find.byType(TextField),
        ),
      );
      expect(passwordField.controller?.text, password);
      expect(passwordField.obscureText, isTrue);
    });    
  });

  group('LoginController authentication', () {
    test('submits credentials and authenticates on success', () async {
      final fakeApi = _FakeAuthApi(
        response: const AuthModel(
          id: 'user-1',
          email: 'user@example.com',
          displayName: 'Test User',
          role: 'Participant',
          token: 'test-token',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          loginAuthApiProvider.overrideWithValue(fakeApi),
          tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        ],
      );

      addTearDown(container.dispose);

      final login = container.read(loginControllerProvider.notifier);
      login.setEmail('user@example.com');
      login.setPassword('correct-password');

      final result = await login.submit();

      expect(result, isTrue);
      expect(fakeApi.receivedEmail, 'user@example.com');
      expect(fakeApi.receivedPassword, 'correct-password');
      expect(container.read(authControllerProvider).isAuthenticated, isTrue);
      expect(container.read(loginControllerProvider).isSubmitting, isFalse);
      expect(container.read(loginControllerProvider).errorMessage, isNull);
    });

    test('shows an authentication error when credentials are rejected', () async {
      final container = ProviderContainer(
        overrides: [
          loginAuthApiProvider.overrideWithValue(
            _FakeAuthApi(error: const ApiException('Invalid credentials')),
          ),
          tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        ],
      );
      addTearDown(container.dispose);
      final login = container.read(loginControllerProvider.notifier);
      login.setEmail('user@example.com');
      login.setPassword('wrong-password');

      final result = await login.submit();

      expect(result, isFalse);
      expect(container.read(authControllerProvider).isAuthenticated, isFalse);
      expect(container.read(loginControllerProvider).isSubmitting, isFalse);
      expect(
        container.read(loginControllerProvider).errorMessage,
        'Invalid credentials',
      );
    });
  });
}

class _FakeAuthApi extends AuthApi {
  _FakeAuthApi({this.response, this.error});

  final AuthModel? response;
  final ApiException? error;
  String? receivedEmail;
  String? receivedPassword;

  @override
  Future<AuthModel> login(String email, String password) async {
    receivedEmail = email;
    receivedPassword = password;
    if (error != null) throw error!;
    return response!;
  }
}

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<void> saveSession({
    required String token,
    required DateTime expiresAt,
  }) async {}
}
