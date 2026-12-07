import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpantry_preview/auth_util.dart';
import 'package:smartpantry_preview/grocery_store.dart';
import 'package:smartpantry_preview/main.dart';
import 'package:smartpantry_preview/nav.dart';

void main() {
  setUp(() {
    currentUserDisplayName = '';
    currentUserEmail = '';
    currentUserPassword = '';
    // The grocery store is a singleton, so empty it between tests.
    final store = GroceryStore.instance;
    for (final item in store.items) {
      store.setDone(item, true);
    }
    store.clearCompleted();
    router.go('/');
  });

  Future<void> start(WidgetTester tester, {String? at}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const NavPreviewApp());
    if (at != null) router.go(at);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final back = find.byIcon(Icons.arrow_back_rounded);
  final signInLink = find.text(
    'Already a member?  Sign In',
    findRichText: true,
  );

  testWidgets(
    'Get Started -> sign up, then back arrows return to the previous page',
    (tester) async {
      await start(tester);

      // Splash -> Sign Up -> Dashboard
      await tapAndSettle(tester, find.text('Get Started'));
      await tester.enterText(find.byType(TextFormField).at(0), 'Peyton');
      await tester.enterText(find.byType(TextFormField).at(1), 'p@example.com');
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await tapAndSettle(tester, find.text('Create Account'));
      expect(find.text('Hello,'), findsOneWidget);
      expect(find.text('Peyton'), findsOneWidget);

      // Dashboard -> Inventory -> Manual Add -> swap to Scanner
      await tapAndSettle(tester, find.text('View Inventory'));
      await tapAndSettle(tester, find.text('Manual Add Item'));
      await tapAndSettle(tester, find.text('Switch to Barcode Scanner'));
      expect(find.text('Scan Pantry Item'), findsOneWidget);

      // Back from Scanner skips the replaced Manual Add page -> Inventory
      await tapAndSettle(tester, back);
      expect(find.text('My Pantry'), findsOneWidget);

      // Back -> Dashboard; it is the stack root (splash and sign up were cleared)
      await tapAndSettle(tester, back);
      expect(find.text('Peyton'), findsOneWidget);
      expect(router.canPop(), isFalse);
    },
  );

  testWidgets(
    'Sign In link -> sign in page -> Dashboard; back returns to splash',
    (tester) async {
      await start(tester);

      await tapAndSettle(tester, signInLink);
      expect(find.text('I don\'t remember my password'), findsOneWidget);

      // Back from Sign In -> Splash
      await tapAndSettle(tester, back);
      expect(find.text('Get Started'), findsOneWidget);

      // Splash -> Sign In -> Dashboard
      await tapAndSettle(tester, signInLink);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'tsmith@email.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password');
      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Sign In'));
      expect(find.text('tsmith'), findsOneWidget);
      expect(router.canPop(), isFalse);
    },
  );

  testWidgets('Sign In validates before leaving the page', (tester) async {
    await start(tester, at: '/sign-in');

    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Sign In'));
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets(
    'Support Center opens the help screen; back returns to Dashboard',
    (tester) async {
      await start(tester, at: '/dashboard');

      await tapAndSettle(tester, find.text('Support Center'));
      expect(find.text('Smart Pantry Help'), findsOneWidget);

      await tapAndSettle(tester, find.text('Getting Started'));
      expect(find.textContaining('keep track of food'), findsOneWidget);

      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.text('Support Center'), findsOneWidget);
    },
  );

  testWidgets(
    'Inventory scan button opens the scanner; back returns to Inventory',
    (tester) async {
      await start(tester, at: '/dashboard');

      await tapAndSettle(tester, find.text('View Inventory'));
      expect(find.text('Your pantry is empty'), findsOneWidget);

      await tapAndSettle(tester, find.byTooltip('Scan Pantry Item'));
      expect(find.text('Add Item Manually'), findsOneWidget);

      await tapAndSettle(tester, back);
      expect(find.text('My Pantry'), findsOneWidget);
    },
  );

  testWidgets('Scanner "Searching" pill swaps to manual entry', (tester) async {
    await start(tester, at: '/dashboard');

    await tapAndSettle(tester, find.text('Scan Pantry Item'));
    await tapAndSettle(tester, find.text('Searching for barcode...'));
    expect(find.text('Pantry Details'), findsOneWidget);

    await tapAndSettle(tester, back);
    expect(find.text('Hello,'), findsOneWidget);
  });

  testWidgets('every page renders at phone size without layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const NavPreviewApp());

    for (final route in router.configuration.routes.cast<GoRoute>()) {
      router.go(route.path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route.path);
    }
  });

  testWidgets('Grocery list adds, checks off and clears items', (tester) async {
    await start(tester, at: '/dashboard');
    await tapAndSettle(tester, find.text('Grocery List'));
    expect(find.text('0 items'), findsOneWidget);
    expect(find.text('Your list is empty'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Eggs');
    await tapAndSettle(tester, find.byTooltip('Add item'));
    expect(find.text('Eggs'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Your list is empty'), findsNothing);

    await tapAndSettle(tester, find.text('Eggs'));
    await tester.ensureVisible(find.text('Clear Completed Items'));
    await tapAndSettle(tester, find.text('Clear Completed Items'));
    expect(find.text('Eggs'), findsNothing);
    expect(find.text('0 items'), findsOneWidget);
  });

  testWidgets('Manual Add puts the item on the Grocery List', (tester) async {
    await start(tester, at: '/dashboard');
    await tapAndSettle(tester, find.text('Manual Add Item'));
    final addToPantry = find.text('Add to Pantry');

    // A blank name is rejected.
    await tester.ensureVisible(addToPantry);
    await tapAndSettle(tester, addToPantry);
    expect(find.text('Please enter an item name'), findsOneWidget);

    // Item Name, Quantity, Unit (then the read-only expiry field).
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Milk');
    await tester.enterText(fields.at(1), '2');
    await tester.enterText(fields.at(2), 'Gallon');
    await tester.ensureVisible(addToPantry);
    await tapAndSettle(tester, addToPantry);
    expect(find.text('Added Milk to your grocery list'), findsOneWidget);

    await tapAndSettle(tester, find.text('View'));
    expect(find.text('Grocery List'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('2 Gallon'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
  });

  testWidgets('Tapping the page dismisses the "Added" notification', (
    tester,
  ) async {
    await start(tester, at: '/dashboard');
    await tapAndSettle(tester, find.text('Manual Add Item'));
    final addToPantry = find.text('Add to Pantry');
    await tester.enterText(find.byType(TextField).at(0), 'Bread');
    await tester.ensureVisible(addToPantry);
    await tapAndSettle(tester, addToPantry);
    expect(find.text('Added Bread to your grocery list'), findsOneWidget);

    // Tap a text field, which handles the tap itself.
    await tapAndSettle(tester, find.byType(TextField).at(0));
    expect(find.text('Added Bread to your grocery list'), findsNothing);
  });

  testWidgets('Edit Profile shows the signed-up name and email', (
    tester,
  ) async {
    await start(tester, at: '/create-account');
    await tester.enterText(find.byType(TextFormField).at(0), 'Peyton');
    await tester.enterText(find.byType(TextFormField).at(1), 'p@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tapAndSettle(tester, find.text('Create Account'));

    await tapAndSettle(tester, find.text('Edit Profile'));
    expect(find.text('p@example.com'), findsOneWidget);
    expect(find.text('Peyton'), findsNWidgets(2)); // heading + Full Name row
    expect(find.text('John Doe'), findsNothing);
  });

  testWidgets('Edit Profile changes the name, email and password', (
    tester,
  ) async {
    await start(tester, at: '/create-account');
    await tester.enterText(find.byType(TextFormField).at(0), 'Peyton');
    await tester.enterText(find.byType(TextFormField).at(1), 'p@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tapAndSettle(tester, find.text('Create Account'));
    await tapAndSettle(tester, find.text('Edit Profile'));
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    final dialogSave = find.widgetWithText(FilledButton, 'Save');

    // Full Name: blank is rejected, then a new name is accepted.
    await tapAndSettle(tester, find.text('Full Name'));
    await tester.enterText(dialogFields, '');
    await tapAndSettle(tester, dialogSave);
    expect(find.text('Full name is required'), findsOneWidget);
    await tester.enterText(dialogFields, 'Jordan Lee');
    await tapAndSettle(tester, dialogSave);
    expect(find.text('Jordan Lee'), findsNWidgets(2)); // heading + row

    // Email: invalid is rejected, then a new email is accepted.
    await tapAndSettle(tester, find.text('Email Address'));
    await tester.enterText(dialogFields, 'not-an-email');
    await tapAndSettle(tester, dialogSave);
    expect(find.text('Enter a valid email'), findsOneWidget);
    await tester.enterText(dialogFields, 'jordan@example.com');
    await tapAndSettle(tester, dialogSave);
    expect(find.text('jordan@example.com'), findsOneWidget);

    // Password: wrong current password and mismatched confirm are rejected.
    await tapAndSettle(tester, find.text('Password'));
    await tester.enterText(dialogFields.at(0), 'wrong');
    await tester.enterText(dialogFields.at(1), 'newpass1');
    await tester.enterText(dialogFields.at(2), 'newpass2');
    await tapAndSettle(tester, dialogSave);
    expect(find.text('Current password is incorrect'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
    await tester.enterText(dialogFields.at(0), 'secret123');
    await tester.enterText(dialogFields.at(2), 'newpass1');
    await tapAndSettle(tester, dialogSave);
    expect(find.text('Changed (not saved yet)'), findsOneWidget);

    // Nothing is applied until Save Changes.
    expect(currentUserDisplayName, 'Peyton');
    await tester.ensureVisible(find.text('Save Changes'));
    await tapAndSettle(tester, find.text('Save Changes'));
    expect(find.text('Profile updated'), findsOneWidget);
    expect(currentUserDisplayName, 'Jordan Lee');
    expect(currentUserEmail, 'jordan@example.com');
    expect(currentUserPassword, 'newpass1');

    await tapAndSettle(tester, back);
    expect(find.text('Jordan Lee'), findsOneWidget);
  });

  testWidgets('Log Out returns to the opening screen and clears the user', (
    tester,
  ) async {
    await start(tester, at: '/create-account');
    await tester.enterText(find.byType(TextFormField).at(0), 'Peyton');
    await tester.enterText(find.byType(TextFormField).at(1), 'p@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tapAndSettle(tester, find.text('Create Account'));
    await tapAndSettle(tester, find.text('Edit Profile'));

    await tester.ensureVisible(find.text('Log Out'));
    await tapAndSettle(tester, find.text('Log Out'));
    expect(find.text('Get Started'), findsOneWidget);
    expect(router.canPop(), isFalse);
    expect(currentUserDisplayName, isEmpty);
    expect(currentUserEmail, isEmpty);
  });
}
