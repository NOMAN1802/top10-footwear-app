import 'package:integration_test/integration_test.dart';

import '../test/sell_flow_test.dart' as j2;

/// TRD.md §5 quality gate: J2 sell flow on mock data, on a real phone or
/// emulator: `flutter test integration_test -d <device>`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  j2.main();
}
