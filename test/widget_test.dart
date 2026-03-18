import 'package:flutter_test/flutter_test.dart';
import 'package:one_more_floor/main.dart';
import 'package:one_more_floor/services/ad_service.dart';
import 'package:one_more_floor/services/analytics_service.dart';
import 'package:one_more_floor/services/purchase_service.dart';
import 'package:one_more_floor/services/retention_service.dart';
import 'package:one_more_floor/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders home screen', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final saveService = SaveService();
    await saveService.init();

    await tester.pumpWidget(
      OneMoreFloorApp(
        saveService: saveService,
        adService: AdService(saveService: saveService),
        analyticsService: AnalyticsService(),
        purchaseService: PurchaseService(saveService: saveService),
        retentionService: RetentionService(saveService: saveService),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('One More Floor'), findsOneWidget);
    expect(find.text('Daily Missions'), findsOneWidget);
  });
}
