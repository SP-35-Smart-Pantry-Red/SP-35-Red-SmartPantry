// Stand-in for FlutterFlow's /auth/firebase_auth/auth_util.dart. Sign up and
// sign in are simulated; the account details are only kept in memory.
import 'package:flutter/foundation.dart';

/// Lets pages that show the name (Dashboard) update when it's edited.
final displayNameNotifier = ValueNotifier('');

String get currentUserDisplayName => displayNameNotifier.value;
set currentUserDisplayName(String value) => displayNameNotifier.value = value;

String currentUserEmail = '';
String currentUserPassword = '';
