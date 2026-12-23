// Runs before every test file: the grove's wind never settles, so tests switch it
// off. The opening walk is off too, so tests start inside the field; its own test
// switches both back on.
import 'dart:async';

import 'package:madaniyyah/design/grove/breeze.dart';
import 'package:madaniyyah/screens/opening_screen.dart';
import 'package:madaniyyah/screens/welcome_screen.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Breeze.enabled = false;
  OpeningScreen.enabled = false;
  WelcomeScreen.enabled = false;
  await testMain();
}
