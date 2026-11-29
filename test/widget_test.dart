import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:queless/models/industry_model.dart';
import 'package:queless/models/provider_model.dart';
import 'package:queless/models/service_model.dart';
import 'package:queless/models/user_model.dart';
import 'package:queless/utils/app_theme.dart';
import 'package:queless/utils/validators.dart';
import 'package:queless/widgets/empty_state_view.dart';
import 'package:queless/widgets/error_banner.dart';
import 'package:queless/widgets/status_badge.dart';

void main() {
  group('UserModel', () {
    test('defaults to customer role when fields are missing', () {
      final user = UserModel.fromMap(<String, dynamic>{
        'name': 'Alex',
        'email': 'alex@example.com',
      }, 'uid-123');

      expect(user.uid, 'uid-123');
      expect(user.roles, contains(UserRoles.customer));
      expect(user.activeRole, UserRoles.customer);
      expect(user.isProviderMode, isFalse);
    });

    test('recognizes provider mode when activeRole is provider', () {
      final user = UserModel.fromMap(<String, dynamic>{
        'name': 'Alex',
        'email': 'alex@example.com',
        'roles': <String>[UserRoles.customer, UserRoles.provider],
        'activeRole': UserRoles.provider,
      }, 'uid-123');

      expect(user.isProviderMode, isTrue);
      expect(user.hasProviderRole, isTrue);
    });
  });

  group('Industries & Provider/Service Models', () {
    test('provides all 3 industries and their categories', () {
      expect(Industries.all.length, 3);
      expect(
        Industries.categoriesFor('Healthcare'),
        <String>['General Physician', 'Dentist', 'Dermatologist'],
      );
      expect(
        Industries.categoriesFor('Beauty & Grooming'),
        <String>['Barber', 'Hair Salon', 'Spa'],
      );
      expect(
        Industries.categoriesFor('Automotive'),
        <String>['Car Repair', 'Bike Repair', 'Car Wash'],
      );
    });

    test('ProviderModel parses verification status and open flag', () {
      final provider = ProviderModel.fromMap(<String, dynamic>{
        'ownerId': 'u1',
        'businessName': 'City Dental',
        'industry': 'Healthcare',
        'category': 'Dentist',
        'description': 'Dental care',
        'phone': '+1234567890',
        'address': '123 Main St',
        'verificationStatus': ProviderVerificationStatus.approved,
        'isOpen': true,
      }, 'u1');

      expect(provider.isApproved, isTrue);
      expect(provider.isPending, isFalse);
      expect(provider.isOpen, isTrue);
    });

    test('ServiceModel parses numeric fields safely', () {
      final service = ServiceModel.fromMap(
        <String, dynamic>{
          'name': 'Checkup',
          'description': 'General dental checkup',
          'price': 45,
          'durationMinutes': 30,
          'isActive': true,
        },
        id: 'svc-1',
        providerId: 'u1',
      );

      expect(service.price, 45.0);
      expect(service.durationMinutes, 30);
      expect(service.isActive, isTrue);
    });
  });

  group('Validators', () {
    test('validates email, password, phone, price, and duration', () {
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('user@queless.app'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);
      expect(Validators.phone('12'), isNotNull);
      expect(Validators.phone('+92 300 1234567'), isNull);
      expect(Validators.positivePrice('-5'), isNotNull);
      expect(Validators.positivePrice('25.50'), isNull);
      expect(Validators.positiveDuration('0'), isNotNull);
      expect(Validators.positiveDuration('20'), isNull);
    });
  });

  testWidgets('Reusable widgets render expected content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Column(
            children: [
              ErrorBanner(message: 'Invalid email or password.'),
              StatusBadge(
                label: 'Approved',
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              Expanded(
                child: EmptyStateView(
                  icon: Icons.storefront_outlined,
                  title: 'No Providers',
                  subtitle: 'Check back later.',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('No Providers'), findsOneWidget);
  });
}
