import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people/app.dart';
import 'package:people/core/l10n/locale_controller.dart';
import 'package:people/features/auth/domain/entities/auth_session.dart';
import 'package:people/features/auth/domain/failures/auth_failure.dart';
import 'package:people/features/auth/presentation/providers/auth_providers.dart';
import 'package:people/features/candidate_management/domain/entities/recruiting_data.dart';
import 'package:people/features/candidate_management/domain/entities/employment_plan.dart';
import 'package:people/features/candidate_management/domain/repositories/candidate_repository.dart';
import 'package:people/features/candidate_management/presentation/providers/candidate_management_providers.dart';
import 'package:people/features/talent_scouting/data/datasources/github_talent_remote_data_source.dart';
import 'package:people/features/talent_scouting/presentation/providers/scouting_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'shares completed process filters and keeps the badge active-only',
    (tester) async {
      tester.view.physicalSize = const Size(2600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      final preferences = await SharedPreferences.getInstance();
      final initial = RecruitingData.initial();
      final data = initial.copyWith(
        candidates: [
          for (final (id, name, stage) in [
            ('active', 'Active', 'new'),
            ('hired', 'Hired', 'hired'),
            ('rejected', 'Rejected', 'rejected'),
          ])
            Candidate(
              id: id,
              firstName: name,
              lastName: 'Candidate',
              stageId: stage,
              sourceId: initial.sources.first.id,
              createdAt: DateTime.utc(2026),
              updatedAt: DateTime.utc(2026),
            ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            authNotifierProvider.overrideWith(_TestAuthNotifier.new),
            candidateRepositoryProvider.overrideWith(
              (ref) async => _TestCandidateRepository(data: data),
            ),
          ],
          child: const PeopleApp(),
        ),
      );
      await tester.pumpAndSettle();

      final active = find.text('Active Candidate');
      final hired = find.text('Hired Candidate');
      final rejected = find.text('Rejected Candidate');
      final showHired = find.byKey(const Key('show-hired-candidates'));
      final showRejected = find.byKey(const Key('show-rejected-candidates'));
      void expectActiveBadge(IconData icon) {
        final badge = tester.widget<Badge>(
          find.ancestor(of: find.byIcon(icon), matching: find.byType(Badge)),
        );
        expect((badge.label! as Text).data, '1');
      }

      expect(active, findsOneWidget);
      expect(hired, findsNothing);
      expect(rejected, findsNothing);
      expectActiveBadge(Icons.people_outline);

      await tester.tap(showHired);
      await tester.pumpAndSettle();
      expect(hired, findsOneWidget);
      expect(rejected, findsNothing);
      expectActiveBadge(Icons.people_outline);

      await tester.tap(find.text('Candidates'));
      await tester.pumpAndSettle();
      expect(hired, findsOneWidget);
      expect(rejected, findsNothing);

      await tester.tap(showHired);
      await tester.tap(showRejected);
      await tester.pumpAndSettle();
      expect(hired, findsNothing);
      expect(rejected, findsOneWidget);
      expectActiveBadge(Icons.people);

      await tester.tap(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      expect(active, findsNothing);
      await tester.tap(showRejected);
      await tester.pumpAndSettle();
      expect(active, findsOneWidget);
      expect(rejected, findsNothing);
    },
  );

  testWidgets('switches the UI language from the header menu', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_TestAuthNotifier.new),
          candidateRepositoryProvider.overrideWith(
            (ref) async => _TestCandidateRepository(),
          ),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hiring pipeline'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Candidate sources'), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      isNull,
    );

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Saved GitHub profiles'), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      3,
    );

    await tester.tap(find.byKey(const Key('navigation-search')));
    await tester.pumpAndSettle();
    expect(find.text('Scouting filters'), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      2,
    );

    await tester.tap(find.text('Candidates'));
    await tester.pumpAndSettle();
    expect(find.text('All candidates'), findsOneWidget);
    expect(find.text('0 of 0 candidates'), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      1,
    );
    await tester.tap(find.byTooltip('Expand or collapse menu'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    final compactRail = tester.widget<NavigationRail>(
      find.byType(NavigationRail),
    );
    expect(compactRail.extended, isFalse);
    expect(compactRail.selectedIndex, 1);
    expect(find.byIcon(Icons.people), findsOneWidget);
    expect(tester.getSize(find.byType(NavigationRail)).width, 104);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();

    expect(find.text('Tutti i candidati'), findsOneWidget);
    expect(preferences.getString('app_locale'), 'it');
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets(
    'scouting requires a real filter and exits loading after a search',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_locale': 'en',
      });
      final preferences = await SharedPreferences.getInstance();
      final client = MockClient((request) async {
        if (request.url.path == '/search/users') {
          return http.Response(
            jsonEncode(<String, Object?>{
              'items': <Object?>[
                <String, Object?>{'login': 'octocat'},
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/users/octocat') {
          return http.Response(
            jsonEncode(<String, Object?>{
              'login': 'octocat',
              'html_url': 'https://github.com/octocat',
              'avatar_url': 'https://example.com/octocat.png',
              'public_repos': 42,
              'followers': 100,
              'name': 'The Octocat',
              'location': 'Milan',
              'bio': 'Builds things with Flutter.',
            }),
            200,
          );
        }
        if (request.url.path == '/users/octocat/repos') {
          return http.Response(
            jsonEncode(<Object?>[
              <String, Object?>{'language': 'Dart'},
            ]),
            200,
          );
        }
        if (request.url.path == '/users/octocat/social_accounts') {
          return http.Response(
            '[{"url":"https://www.linkedin.com/in/octocat"}]',
            200,
          );
        }
        return http.Response('', 404);
      });
      addTearDown(client.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            authNotifierProvider.overrideWith(
              _AuthenticatedTestAuthNotifier.new,
            ),
            candidateRepositoryProvider.overrideWith(
              (ref) async => _TestCandidateRepository(),
            ),
            scoutingHttpClientProvider.overrideWithValue(client),
          ],
          child: const PeopleApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('navigation-search')));
      await tester.pumpAndSettle();

      final startButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Start scouting'),
      );
      expect(startButton.onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, 'Flutter');
      await tester.pump();
      final enabledStartButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Start scouting'),
      );
      expect(enabledStartButton.onPressed, isNotNull);
      await tester.tap(find.widgetWithText(FilledButton, 'Start scouting'));
      await tester.pumpAndSettle();

      expect(find.text('The Octocat'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'LinkedIn'), findsOneWidget);
      final completedButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Start scouting'),
      );
      expect(completedButton.onPressed, isNotNull);
      expect(tester.takeException(), isNull);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets('shows a timeout error instead of remaining in search loading', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();
    final client = MockClient((_) => Completer<http.Response>().future);
    addTearDown(client.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_AuthenticatedTestAuthNotifier.new),
          candidateRepositoryProvider.overrideWith(
            (ref) async => _TestCandidateRepository(),
          ),
          githubTalentRemoteDataSourceProvider.overrideWithValue(
            GitHubTalentRemoteDataSource(
              client: client,
              apiBaseUrl: 'https://api.github.com',
              requestTimeout: const Duration(milliseconds: 50),
              searchTimeout: const Duration(milliseconds: 100),
            ),
          ),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navigation-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Flutter');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Start scouting'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'GitHub took too long to respond. Check your connection and retry.',
      ),
      findsOneWidget,
    );
    expect(find.text('Searching GitHub...'), findsNothing);
    expect(tester.takeException(), isNull);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('keeps the connected account panel within a narrow sidebar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_AuthenticatedTestAuthNotifier.new),
          candidateRepositoryProvider.overrideWith(
            (ref) async => _TestCandidateRepository(),
          ),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navigation-search')));
    await tester.pumpAndSettle();

    expect(find.text('GitHub API connected as: octocat'), findsOneWidget);
    expect(tester.takeException(), isNull);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('shows auth errors without overflowing a narrow sidebar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 710);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_FailedAuthNotifier.new),
          candidateRepositoryProvider.overrideWith(
            (ref) async => _TestCandidateRepository(withCandidate: true),
          ),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navigation-search')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'GitHub OAuth credentials are missing from the build configuration.',
      ),
      findsOneWidget,
    );
    expect(find.text('Connect GitHub API'), findsOneWidget);
    expect(tester.takeException(), isNull);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('collapses and scrolls navigation rail in a short window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 480);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_TestAuthNotifier.new),
          candidateRepositoryProvider.overrideWith(
            (ref) async => _TestCandidateRepository(withCandidate: true),
          ),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Expand or collapse menu'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(NavigationRail)).width, 104);
    expect(tester.takeException(), isNull);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('toggles evaluations visibility from the top header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authNotifierProvider.overrideWith(_TestAuthNotifier.new),
          candidateRepositoryProvider.overrideWith(
            (ref) async => _TestCandidateRepository(withCandidate: true),
          ),
        ],
        child: const PeopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Review CV'), findsOneWidget);
    await tester.tap(find.byKey(const Key('toggle-evaluations-visibility')));
    await tester.pumpAndSettle();
    expect(find.text('Review CV'), findsOneWidget);

    await tester.tap(find.byKey(const Key('toggle-evaluations-visibility')));
    await tester.pumpAndSettle();
    expect(find.text('Review CV'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}

class _TestAuthNotifier extends AuthNotifier {
  @override
  Future<AuthSession?> build() async => null;
}

class _AuthenticatedTestAuthNotifier extends AuthNotifier {
  @override
  Future<AuthSession?> build() async => const AuthSession(
    username: 'octocat',
    accessToken: 'test-token',
    profileUrl: 'https://github.com/octocat',
  );
}

class _FailedAuthNotifier extends AuthNotifier {
  @override
  Future<AuthSession?> build() async =>
      throw const AuthFailure(AuthFailureReason.missingConfiguration);
}

class _TestCandidateRepository implements CandidateRepository {
  _TestCandidateRepository({this.withCandidate = false, this.data});

  final bool withCandidate;
  final RecruitingData? data;

  @override
  Future<RecruitingData> load() async =>
      data ??
      (withCandidate
          ? RecruitingData.initial().copyWith(
              candidates: [
                Candidate(
                  id: 'c-1',
                  firstName: 'Ada',
                  lastName: 'Lovelace',
                  email: 'ada@example.com',
                  phone: '',
                  location: 'London',
                  headline: 'Engineer',
                  skills: const ['Dart'],
                  stageId: 'new',
                  sourceId: 'github',
                  githubUrl: '',
                  linkedinUrl: '',
                  createdAt: DateTime.utc(2026),
                  updatedAt: DateTime.utc(2026),
                ),
              ],
            )
          : RecruitingData.initial());

  @override
  Future<Candidate> saveCandidate(
    Candidate candidate, {
    List<int>? cvBytes,
  }) async => candidate;

  @override
  Future<void> deleteCandidate(String candidateId) async {}

  @override
  Future<void> saveFavorite(FavoriteTalent favorite) async {}

  @override
  Future<void> deleteFavorite(String favoriteId) async {}

  @override
  Future<void> saveInterviewFeedback(
    String candidateId, {
    required String stageId,
    required FeedbackDecision decision,
    required String notes,
    DateTime? recordedAt,
    bool? feedbackSharedWithCandidate,
    DateTime? scheduledAt,
    String? interviewer,
  }) async {}

  @override
  Future<void> moveCandidate(
    String candidateId,
    String destinationStageId, {
    EmploymentPlan? employmentPlan,
  }) async {}

  @override
  Future<void> saveOffer(String candidateId, CandidateOffer offer) async {}

  @override
  Future<void> saveEmployeeReview(
    String candidateId,
    EmployeeReview review,
  ) async {}

  @override
  Future<void> saveEmploymentPlan(
    String candidateId,
    EmploymentPlan plan,
  ) async {}

  @override
  Future<void> saveConfiguration({
    required List<CandidateSource> sources,
    required List<HiringStage> stages,
    List<RecruitingRole>? roles,
  }) async {}

  @override
  Future<List<int>?> readResume(String candidateId) async => null;
}
