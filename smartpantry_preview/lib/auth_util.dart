import 'package:flutter/foundation.dart';

// Notifies the UI when the user's display name changes.
final displayNameNotifier = ValueNotifier<String>('');

// Display name getter and setter.
String get currentUserDisplayName => displayNameNotifier.value;

set currentUserDisplayName(String value) =>
    displayNameNotifier.value = value;

// User information.
String currentUserEmail = '';
String currentUserPassword = '';

// Backend authentication session.
int? currentUserId;
int? currentPantryId;
String? currentUserToken;