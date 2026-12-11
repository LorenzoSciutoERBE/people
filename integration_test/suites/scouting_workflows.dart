import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people/app.dart';
import 'package:people/core/l10n/locale_controller.dart';
import 'package:people/features/auth/domain/entities/auth_session.dart';
import 'package:people/features/auth/presentation/providers/auth_providers.dart';
import 'package:people/features/candidate_management/domain/entities/recruiting_data.dart';
import 'package:people/features/candidate_management/presentation/providers/candidate_management_providers.dart';
import 'package:people/features/talent_scouting/presentation/providers/scouting_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ScoutingTestAuthNotifier extends AuthNotifier {
  @override
  Future<AuthSession?> build() async => const AuthSession(
    username: 'test-recruiter',
    accessToken: 'test-token',
    profileUrl: 'https://github.com/test-recruiter',
  );
}

class _ScoutingTestCandidateController extends CandidateManagementController {
  @override
  Future<RecruitingData> build() async => RecruitingData.initial();
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
}

void registerScoutingWorkflowTests() {
  testWidgets('filters across pages and opens the LinkedIn link', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();
    const linkedInUrl = 'https://www.linkedin.com/in/linked-developer';
    const launchChannel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.url_launcher_windows.UrlLauncherApi.launchUrl',
      StandardMessageCodec(),
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    final launchedUrls = <Object?>[];
    messenger.setMockDecodedMessageHandler(launchChannel, (message) async {
      launchedUrls.add((message! as List<Object?>).single);
      return <Object?>[true];
    });
    addTearDown(
      () => messenger.setMockDecodedMessageHandler(launchChannel, null),
    );

    final pages = <String?>[];
    final client = MockClient((request) async {
      final path = request.url.pathSegments;
      if (request.url.path == '/search/users') {
        final page = request.url.queryParameters['page'];
        pages.add(page);
        return http.Response(
          jsonEncode({
            'total_count': 13,
            'items': [
              {'login': page == '1' ? 'other-developer' : 'linked-developer'},
            ],
          }),
          200,
        );
      }
      if (path.length == 2 && path.first == 'users') {
        final login = path[1];
        return http.Response(
          jsonEncode({
            'login': login,
            'html_url': 'https://github.com/$login',
            'avatar_url': '',
            'public_repos': 4,
            'followers': 2,
            if (login == 'linked-developer')
              'blog': 'www.linkedin.com/in/$login',
          }),
          200,
        );
      }
      if (path.length == 3 && path.first == 'users') {
        if (path.last == 'social_accounts') {
          return http.Response(
            '[{"url":"https://mastodon.social/@developer"}]',
            200,
          );
        }
        if (path.last == 'repos') return http.Response('[]', 200);
      }
      return http.Response('', 404);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_ScoutingTestAuthNotifier.new),
          candidateManagementControllerProvider.overrideWith(
            _ScoutingTestCandidateController.new,
          ),
          scoutingHttpClientProvider.overrideWithValue(client),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navigation-search')));
    await tester.pumpAndSettle();
    final filter = find.byKey(const Key('scouting-require-linkedin'));
    await tester.ensureVisible(filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(find.text('Set another search filter to start.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Flutter');
    await tester.pumpAndSettle();
    final search = find.widgetWithText(FilledButton, 'Start scouting');
    expect(tester.widget<FilledButton>(search).onPressed, isNotNull);
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();
    await tester.tap(search);
    await _waitFor(tester, find.text('No profiles with LinkedIn found yet'));
    expect(pages, ['1']);
    expect(find.text('@other-developer'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Load more'));
    await _waitFor(tester, find.text('@linked-developer'));
    expect(pages, ['1', '2']);
    expect(find.text('mastodon.social'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);

    final linkedIn = find.widgetWithText(FilledButton, 'LinkedIn');
    expect(linkedIn, findsOneWidget);
    expect(
      tester.getTopLeft(linkedIn).dx,
      lessThan(tester.getTopLeft(find.text('mastodon.social')).dx),
    );
    await tester.tap(linkedIn);
    await tester.pumpAndSettle();
    expect(launchedUrls, [linkedInUrl]);
  });
}
