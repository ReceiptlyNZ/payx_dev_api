import 'package:anywhereservice/app/modules/providerslist_page/controllers/providerslist_page_controller.dart';
import 'package:anywhereservice/app/modules/terminals_page/views/terminal_details_tile.dart';
import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('Provider terminal grouping and search', () {
    late ProviderslistPageController controller;
    final provider = ProviderModel(
      id: 'provider-a',
      companyName: 'Provider A',
      keys: ['primary', 'secondary'],
    );
    final otherProvider = ProviderModel(
      id: 'provider-b',
      companyName: 'Provider B',
      keys: ['other'],
    );

    setUp(() {
      final terminals = [
        EftposTerminal(id: 'one', key: 'primary', deviceName: 'Counter'),
        EftposTerminal(
          id: 'two',
          key: 'secondary',
          deviceName: 'Mobile',
          deviceInfo: {'serialNumber': 'SERIAL-123'},
        ),
        EftposTerminal(id: 'three', key: 'other'),
        EftposTerminal(id: 'unassigned', key: ''),
      ].obs;
      controller = ProviderslistPageController(terminals: terminals);
    });

    tearDown(() {
      controller.onClose();
    });

    test('includes every provider key without mixing providers', () {
      expect(controller.getTerminalsForProvider(provider).map((t) => t.id), [
        'one',
        'two',
      ]);
      expect(
        controller.getTerminalsForProvider(otherProvider).map((t) => t.id),
        ['three'],
      );
      expect(controller.getTerminalsForProvider(ProviderModel()), isEmpty);
      expect(
        controller.getTerminalsForProvider(ProviderModel(keys: [])),
        isEmpty,
      );
    });

    test('terminal search finds name, ID and serial on secondary keys', () {
      controller.searchMode.value = 'terminal';
      for (final query in ['MOBILE', 'two', 'serial-123']) {
        controller.searchQuery.value = query;
        expect(controller.getFilteredProviders([provider, otherProvider]), [
          provider,
        ]);
        expect(
          controller.getFilteredTerminalsForProvider(provider).map((t) => t.id),
          ['two'],
        );
      }
      controller.searchQuery.value = 'not-found';
      expect(
        controller.getFilteredProviders([provider, otherProvider]),
        isEmpty,
      );
    });

    test('provider search retains all terminals in matching groups', () {
      controller.searchQuery.value = 'provider a';
      expect(controller.getFilteredProviders([provider, otherProvider]), [
        provider,
      ]);
      expect(
        controller.getFilteredTerminalsForProvider(provider),
        hasLength(2),
      );
    });
  });

  testWidgets('terminal details and actions fit a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var opened = false;
    var assigned = false;
    final lastSeen = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TerminalDetailsTile(
            terminal: EftposTerminal(
              id: 'terminal-123',
              deviceName: 'Counter',
              hbVersion: '1.2.3',
              paymentAPP: 'Payment 4.5',
              lastSeen: lastSeen,
              activate: true,
              tnc: false,
              ip: '192.168.1.25',
            ),
            merchantNames: const ['Shop One', 'Shop Two'],
            onTap: () => opened = true,
            onAssignMerchant: () => assigned = true,
          ),
        ),
      ),
    );

    for (final text in [
      'Counter (terminal-123)',
      'Online',
      'Link version: 1.2.3',
      'Payment app: Payment 4.5',
      'Activated: Yes',
      'T&C: No',
      'IP: 192.168.1.25',
      'Merchants: Shop One, Shop Two',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.textContaining('Last seen:'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Assign Merchant'));
    expect(assigned, isTrue);
    expect(opened, isFalse);
    await tester.tap(find.text('Counter (terminal-123)'));
    expect(opened, isTrue);
  });

  testWidgets(
    'missing terminal details are safe and owner action is optional',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TerminalDetailsTile(terminal: EftposTerminal(), onTap: null),
          ),
        ),
      );
      expect(find.text('Last seen: Never'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.text('Activated: Unknown'), findsOneWidget);
      expect(find.text('T&C: Unknown'), findsOneWidget);
      expect(find.text('Assign Merchant'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
