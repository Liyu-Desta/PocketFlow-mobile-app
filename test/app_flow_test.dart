import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketflow/data/local_store.dart';
import 'package:pocketflow/models/budget.dart';
import 'package:pocketflow/models/transaction.dart';

import 'helpers.dart';

Future<void> pumpApp(WidgetTester tester, LocalStore store) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(testApp(store));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new user sees the empty state and can load example data', (tester) async {
    await pumpApp(tester, MemoryStore());
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.text('Br 0.00'), findsNWidgets(3), reason: 'balance, income and spending');

    final loadButton = find.widgetWithText(OutlinedButton, 'Load example data');
    await tester.ensureVisible(loadButton);
    await tester.pumpAndSettle();
    await tester.tap(loadButton);
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsNothing);
    expect(find.text('Coffee'), findsOneWidget);
  });

  testWidgets('adding an expense updates the balance and the list', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store);

    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount'), findsOneWidget, reason: 'an empty amount is rejected');

    await tester.enterText(find.byKey(const Key('amountField')), '250');
    await tester.enterText(find.byKey(const Key('titleField')), 'Groceries');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('-Br 250.00'), findsWidgets);
    expect(find.text('Br 250.00'), findsOneWidget, reason: 'spent this month');
    expect(store.all(Boxes.transactions), hasLength(1));
  });

  testWidgets('a zero amount is rejected', (tester) async {
    await pumpApp(tester, MemoryStore());
    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amountField')), '0');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('The amount must be more than 0'), findsOneWidget);
  });

  testWidgets('editing and deleting a transaction', (tester) async {
    final store = MemoryStore();
    await store.put(Boxes.transactions, 'a', tx('a', 40, title: 'Taxi', category: 'transport').toJson());
    await pumpApp(tester, store);

    await tester.tap(find.text('Taxi'));
    await tester.pumpAndSettle();
    expect(find.text('Edit transaction'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('amountField')), '45');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('-Br 45.00'), findsNWidgets(2), reason: 'the list row and the balance');

    await tester.tap(find.text('Taxi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Taxi'), findsNothing);
    expect(store.all(Boxes.transactions), isEmpty);
  });

  testWidgets('budgets show how much is spent and warn near the limit', (tester) async {
    final store = MemoryStore();
    await store.put(Boxes.budgets, 'food', const Budget(category: 'food', limit: 100).toJson());
    await store.put(Boxes.transactions, 'a', tx('a', 80).toJson());
    await store.put(Boxes.transactions, 'b', tx('b', 500, type: TxType.income, category: 'salary').toJson());
    await pumpApp(tester, store);

    await tester.tap(find.text('Budgets'));
    await tester.pumpAndSettle();
    expect(find.text('Almost there'), findsOneWidget);
    expect(find.text('Limit Br 100.00'), findsOneWidget);
    expect(find.textContaining('left for the next 18 days'), findsOneWidget);
  });

  testWidgets('analytics and settings screens open without errors', (tester) async {
    await pumpApp(tester, MemoryStore());
    final loadButton = find.widgetWithText(OutlinedButton, 'Load example data');
    await tester.ensureVisible(loadButton);
    await tester.pumpAndSettle();
    await tester.tap(loadButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.text('No spending in this period'), findsNothing);
    await tester.tap(find.text('This year'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US Dollar'));
    await tester.pumpAndSettle();
    expect(find.text('USD - US Dollar'), findsOneWidget);
  });

  testWidgets('the name is saved and shown in the greeting', (tester) async {
    await pumpApp(tester, MemoryStore());
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add your name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Liya');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Liya'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Liya'), findsOneWidget);
  });

  testWidgets('the user enters the money they have from the balance card', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store);
    expect(find.text('Tap the pencil to enter the money you have now.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('editBalance')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('balanceField')), '7,500');
    await tester.tap(find.byKey(const Key('saveBalance')));
    await tester.pumpAndSettle();

    expect(find.text('Br 7,500.00'), findsOneWidget);
    expect(find.text('Br 0.00'), findsNWidgets(2), reason: 'it is not counted as income or spending');
    expect(find.text('Tap the pencil to enter the money you have now.'), findsNothing);
  });

  testWidgets('a computer screen gets a side menu and two columns on Home', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryStore();
    await store.put(Boxes.transactions, 'a', tx('a', 120, title: 'Coffee').toJson());
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Add transaction'), findsOneWidget, reason: 'the add button is in the menu');

    // Recent transactions are next to the balance card, not below it.
    final balance = tester.getTopLeft(find.text('Total balance'));
    final coffee = tester.getTopLeft(find.text('Coffee'));
    expect(coffee.dx, greaterThan(balance.dx + 300));
    expect(coffee.dy, lessThan(tester.getTopLeft(find.text('Income this month')).dy));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Preferences'), findsOneWidget);

    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saveButton')), findsOneWidget);
  });
}
