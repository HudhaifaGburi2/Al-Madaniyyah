// "Ask the tutor" (Hg, 2026-12-23): grown-ups only, the book's own words, and nothing
// from outside the Qaida whatever comes back.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/screens/ask_tutor_screen.dart';
import 'package:madaniyyah/tutor/tutor_answers.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TutorAnswers answers;
  setUpAll(() async => answers = await TutorAnswers.load(rootBundle));

  Future<void> open(WidgetTester tester, AskTutor? ask, {Locale locale = ar, bool test = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(mdApp(AskTutorScreen(answers: answers, ask: ask, test: test), locale: locale));
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester, String question) async {
    await tester.enterText(find.byKey(AskTutorScreen.fieldKey), question);
    await tester.tap(find.byKey(AskTutorScreen.sendKey));
    await tester.pumpAndSettle();
  }

  testWidgets('a typed question gets the book\'s words and the page', (tester) async {
    final asked = <String>[];
    await open(tester, (q) async {
      asked.add(q);
      return 'letters';
    });
    await send(tester, '  كم حرف عندنا؟ ');
    expect(asked, ['كم حرف عندنا؟']);
    expect(find.text(answers['letters']!.arabic), findsOneWidget);
    expect(find.text('من الكتاب، ص 11'), findsOneWidget);
  });

  // Update with: flutter test --update-goldens test/ask_tutor_test.dart
  testWidgets('how it looks after an answer', skip: !Platform.isLinux, (tester) async {
    await loadMdFonts();
    for (final locale in [ar, en]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, (_) async => 'letters', locale: locale);
      tester.view.physicalSize = const Size(392, 873);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ask_tutor_${locale.languageCode}.png'));
      await send(tester, 'كم عدد حروف الهجاء؟');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ask_tutor_answer_${locale.languageCode}.png'));
    }
  });

  testWidgets('a ready question needs no server', (tester) async {
    await open(tester, (_) => throw StateError('asked the server'));
    await tester.tap(find.text(answers['lesson1']!.question('ar')));
    await tester.pumpAndSettle();
    expect(find.text(answers['lesson1']!.arabic), findsOneWidget);
  });

  testWidgets('built without a server, only the ready questions are offered', (tester) async {
    await open(tester, null);
    expect(find.byKey(AskTutorScreen.fieldKey), findsNothing);
    await tester.tap(find.text(answers['letters']!.question('ar')));
    await tester.pumpAndSettle();
    expect(find.text(answers['letters']!.arabic), findsOneWidget);
  });

  testWidgets('a test build lets a tester type the address, a normal one does not', (tester) async {
    addTearDown(() => testTutorUrl = tutorUrl);
    await open(tester, (_) async => 'letters');
    expect(find.byKey(AskTutorScreen.addressKey), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, null, test: true);
    await tester.enterText(find.byKey(AskTutorScreen.addressKey), ' tutor.example.com ');
    expect(tutorAddress(testTutorUrl), 'https://tutor.example.com');
    expect(find.byKey(AskTutorScreen.fieldKey), findsOneWidget);
    expect(tutorTest, isFalse);
  });

  testWidgets('words from the server are never shown', (tester) async {
    await open(tester, (_) async => 'باريس عاصمة فرنسا');
    await send(tester, 'ما عاصمة فرنسا؟');
    expect(find.textContaining('باريس'), findsNothing);
    expect(find.textContaining('لم أفهم السؤال'), findsOneWidget);
  });

  testWidgets('an outside question is turned down', (tester) async {
    await open(tester, (_) async => 'outside');
    await send(tester, 'ما عاصمة فرنسا؟');
    expect(find.textContaining('هذا خارج ما أعلّمه'), findsOneWidget);
  });

  testWidgets('with no connection the parent is told what still works', (tester) async {
    await open(tester, (_) async => throw const TutorAway(), locale: en);
    await send(tester, 'How many letters?');
    expect(find.textContaining("can't be reached"), findsOneWidget);
  });

  testWidgets('a second question waits for the first', (tester) async {
    final first = Completer<String>();
    var asked = 0;
    await open(tester, (_) {
      asked++;
      return first.future;
    });
    await tester.enterText(find.byKey(AskTutorScreen.fieldKey), 'سؤال');
    await tester.tap(find.byKey(AskTutorScreen.sendKey));
    await tester.pump();
    await tester.enterText(find.byKey(AskTutorScreen.fieldKey), 'سؤال ثان');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(asked, 1);
    first.complete('letters');
    await tester.pumpAndSettle();
    expect(find.text(answers['letters']!.arabic), findsOneWidget);
  });

  test('without a safe address the tutor is away', () {
    expect(askTutorServer('x', url: ''), throwsA(isA<TutorAway>()));
    expect(askTutorServer('x', url: 'http://tutor.example'), throwsA(isA<TutorAway>()));
  });

  test('a test build may use plain http, any other never does', () async {
    // The test binding blocks the network; this one server is on this computer.
    await HttpOverrides.runZoned(() async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final paths = <String>[];
      server.listen((r) {
        paths.add(r.uri.path);
        r.response
          ..write('{"answer": "letters"}')
          ..close();
      });
      final url = 'http://127.0.0.1:${server.port}';
      expect(await askTutorServer('x', url: url, plainHttp: true), 'letters');
      await expectLater(askTutorServer('x', url: url), throwsA(isA<TutorAway>()));
      expect(paths, ['/v1/parent/ask']);
    }, createHttpClient: (c) => _RealHttp().createHttpClient(c));
  });
}

class _RealHttp extends HttpOverrides {}
