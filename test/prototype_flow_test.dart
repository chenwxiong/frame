import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/main.dart';

void main() {
  testWidgets('album content can be sent through the frame send module', (
    tester,
  ) async {
    await tester.pumpWidget(const FramePrototypeApp());

    expect(find.text('DXP4800-5032'), findsOneWidget);

    await tester.tap(find.byKey(const Key('suite-album')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-more-first')));
    await tester.pumpAndSettle();

    expect(find.text('发送到相框'), findsOneWidget);

    await tester.tap(find.byKey(const Key('action-send-to-frame')));
    await tester.pumpAndSettle();

    expect(find.text('发送设置'), findsOneWidget);
    expect(find.byKey(const Key('target-frame-living-room')), findsOneWidget);

    await tester.tap(find.byKey(const Key('target-frame-living-room')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('confirm-send')));
    await tester.pumpAndSettle();

    expect(find.text('照片发送成功，点击前往查看'), findsOneWidget);
  });

  testWidgets('smart home exposes the UGREEN frame add flow', (tester) async {
    await tester.pumpWidget(const FramePrototypeApp());

    await tester.tap(find.byKey(const Key('suite-smart-home')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('smart-home-add')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-ugreen-device')));
    await tester.pumpAndSettle();

    expect(find.text('添加我的绿联设备'), findsOneWidget);

    await tester.tap(find.byKey(const Key('account-frame-add-0')));
    await tester.pumpAndSettle();

    expect(find.text('相框设置'), findsOneWidget);
  });
}
