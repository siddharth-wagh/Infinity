import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:advisor_360/services/auth_service.dart';

import 'auth_service_test.mocks.dart';

@GenerateMocks([SupabaseClient, GoTrueClient])
void main() {
  group('AuthService', () {
    late AuthService authService;
    late MockSupabaseClient mockSupabaseClient;
    late MockGoTrueClient mockGoTrueClient;

    setUp(() {
      mockSupabaseClient = MockSupabaseClient();
      mockGoTrueClient = MockGoTrueClient();
      when(mockSupabaseClient.auth).thenReturn(mockGoTrueClient);
      
      // Create AuthService with mocked dependencies
      authService = AuthService();
    });

    group('signInWithEmailAndPassword', () {
      test('should return AuthResponse on successful login', () async {
        // Arrange
        const email = 'test@example.com';
        const password = 'password123';
        final mockUser = User(
          id: 'user123',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        );
        final mockSession = Session(
          accessToken: 'access_token',
          tokenType: 'bearer',
          user: mockUser,
          expiresAt: DateTime.now().add(Duration(hours: 1)).millisecondsSinceEpoch,
          refreshToken: 'refresh_token',
        );
        final mockResponse = AuthResponse(
          user: mockUser,
          session: mockSession,
        );

        when(mockGoTrueClient.signInWithPassword(
          email: email,
          password: password,
        )).thenAnswer((_) async => mockResponse);

        // Act
        final result = await authService.signInWithEmailAndPassword(email, password);

        // Assert
        expect(result, equals(mockResponse));
        verify(mockGoTrueClient.signInWithPassword(
          email: email,
          password: password,
        )).called(1);
      });

      test('should throw exception on failed login', () async {
        // Arrange
        const email = 'test@example.com';
        const password = 'wrongpassword';

        when(mockGoTrueClient.signInWithPassword(
          email: email,
          password: password,
        )).thenThrow(Exception('Invalid credentials'));

        // Act & Assert
        expect(
          () => authService.signInWithEmailAndPassword(email, password),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('registerWithEmailAndPassword', () {
      test('should return AuthResponse on successful registration', () async {
        // Arrange
        const email = 'newuser@example.com';
        const password = 'password123';
        const displayName = 'New User';
        const phone = '+1234567890';
        const address = 'Test Address';

        final mockUser = User(
          id: 'newuser123',
          appMetadata: {},
          userMetadata: {
            'display_name': displayName,
            'phone': phone,
            'address': address,
          },
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        );
        final mockSession = Session(
          accessToken: 'access_token',
          tokenType: 'bearer',
          user: mockUser,
          expiresAt: DateTime.now().add(Duration(hours: 1)).millisecondsSinceEpoch,
          refreshToken: 'refresh_token',
        );
        final mockResponse = AuthResponse(
          user: mockUser,
          session: mockSession,
        );

        when(mockGoTrueClient.signUp(
          email: email,
          password: password,
          data: {
            'display_name': displayName,
            'phone': phone,
            'address': address,
          },
        )).thenAnswer((_) async => mockResponse);

        // Act
        final result = await authService.registerWithEmailAndPassword(
          email: email,
          password: password,
          displayName: displayName,
          phone: phone,
          address: address,
        );

        // Assert
        expect(result, equals(mockResponse));
        verify(mockGoTrueClient.signUp(
          email: email,
          password: password,
          data: {
            'display_name': displayName,
            'phone': phone,
            'address': address,
          },
        )).called(1);
      });

      test('should throw exception on failed registration', () async {
        // Arrange
        const email = 'invalid-email';
        const password = 'password123';

        when(mockGoTrueClient.signUp(
          email: email,
          password: password,
          data: any,
        )).thenThrow(Exception('Invalid email format'));

        // Act & Assert
        expect(
          () => authService.registerWithEmailAndPassword(
            email: email,
            password: password,
          ),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('fetchMfdProfile', () {
      test('should return MFD profile when user is authenticated', () async {
        // Arrange
        final mockUser = User(
          id: 'user123',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        );
        when(mockGoTrueClient.currentUser).thenReturn(mockUser);

        final mockProfile = {
          'id': 'mfd123',
          'user_id': 'user123',
          'name': 'Test MFD',
          'email': 'test@example.com',
          'phone': '+1234567890',
          'address': 'Test Address',
        };

        when(mockSupabaseClient.from('mfds')).thenReturn(mockSupabaseClient);
        when(mockSupabaseClient.select('*')).thenReturn(mockSupabaseClient);
        when(mockSupabaseClient.eq('user_id', 'user123')).thenReturn(mockSupabaseClient);
        when(mockSupabaseClient.single()).thenAnswer((_) async => mockProfile);

        // Act
        final result = await authService.fetchMfdProfile();

        // Assert
        expect(result, equals(mockProfile));
      });

      test('should return null when user is not authenticated', () async {
        // Arrange
        when(mockGoTrueClient.currentUser).thenReturn(null);

        // Act
        final result = await authService.fetchMfdProfile();

        // Assert
        expect(result, isNull);
      });
    });
  });
}

