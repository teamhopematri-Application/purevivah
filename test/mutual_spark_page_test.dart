import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/member_profile_api_service.dart';
import 'package:flutter_app/mutual_spark_page.dart';

class _FakeMutualSparkApi extends MemberProfileApiService {
  final List<String> hiddenIds = [];

  @override
  Future<Map<String, dynamic>> fetchMutualSparks({
    int page = 1,
    int limit = 50,
  }) async {
    return {
      'success': true,
      'page': page,
      'limit': limit,
      'total': 1,
      'hasMore': false,
      'sparks': [
        {
          'id': 'ms_me_HM14',
          'user_a_id': 'me',
          'user_b_id': 'HM14',
          'spark_activated_at': '2026-12-01T10:00:00.000Z',
          'other_user': {
            'matri_id': 'HM14',
            'f_name': 'Ayesha',
            'l_name': 'Siddiqua',
            'age': 26,
            'city': 'Mumbai',
            'country': 'India',
            'occupation': 'Teacher',
            'verified': true,
          },
        },
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> hideMutualSpark({
    required String otherId,
  }) async {
    hiddenIds.add(otherId);
    return {'success': true};
  }
}

void main() {
  testWidgets('loads backend sparks and hides the selected connection', (
    tester,
  ) async {
    final api = _FakeMutualSparkApi();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(home: MutualSparkPage(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('Mutual Spark'), findsOneWidget);
    expect(find.text('Two-way'), findsOneWidget);
    expect(find.text('See Mutual Sparks'), findsOneWidget);

    await tester.tap(find.text('Sparks'));
    await tester.pumpAndSettle();
    expect(find.text('Ayesha Siddiqua'), findsOneWidget);
    expect(find.text('Mumbai, India'), findsOneWidget);

    await tester.tap(find.byTooltip('More actions for Ayesha Siddiqua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide spark'));
    await tester.pumpAndSettle();

    expect(api.hiddenIds, ['HM14']);
    expect(find.text('Ayesha Siddiqua'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
