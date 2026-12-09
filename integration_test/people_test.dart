import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'suites/candidate_workflows.dart';
import 'suites/resume_ocr.dart';
import 'suites/scouting_workflows.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Keep one entrypoint so Windows does not relaunch the app between suites.
  // Groups isolate candidate fixtures from the native OCR tests.
  group('Candidate workflows', registerCandidateWorkflowTests);
  group('Scouting workflows', registerScoutingWorkflowTests);
  group('Resume OCR', registerResumeOcrTests);
}
