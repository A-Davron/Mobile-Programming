import 'dart:io';

import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:api_catalog/screens/products_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = File('test/fixtures/product.json').readAsStringSync();

  Future<void> pump(WidgetTester tester, ProductApi api) async {
    await tester.pumpWidget(RepositoryProvider.value(
      value: api,
      child: MaterialApp(
        home: BlocProvider(
          create: (c) => ProductsCubit(c.read<ProductApi>())..load(),
          child: const ProductsScreen(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('list shows a row with price and rating, and Load more with the total', (tester) async {
    await pump(
      tester,
      ProductApi(client: MockClient((_) async =>
          http.Response('{"products":[$fixture],"total":194,"skip":0,"limit":20}', 200))),
    );

    expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
    expect(find.text('\$9.99 · ★ 2.6'), findsOneWidget);
    expect(find.text('Load more (1 of 194)'), findsOneWidget);
    // The thumbnail fails to load in tests: an icon, never a red error box.
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });

  testWidgets('an error shows its message and a Retry button', (tester) async {
    await pump(tester, ProductApi(client: MockClient((_) async => throw http.ClientException('offline'))));

    expect(find.textContaining('No internet connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
