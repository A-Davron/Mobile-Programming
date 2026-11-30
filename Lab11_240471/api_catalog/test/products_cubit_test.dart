import 'dart:io';

import 'package:api_catalog/cubit/details_cubit.dart';
import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _fixture = File('test/fixtures/product.json').readAsStringSync();

/// A ProductApi whose server always answers with one fixture product per page
/// and claims there are [total] products in all.
ProductApi _fakeApi({int total = 3, List<Uri>? requests}) => ProductApi(
      client: MockClient((request) async {
        requests?.add(request.url);
        if (request.url.path.startsWith('/products/')) {
          return http.Response(_fixture, 200);
        }
        final skip = int.parse(request.url.queryParameters['skip'] ?? '0');
        return http.Response(
          '{"products":[$_fixture],"total":$total,"skip":$skip,"limit":1}',
          200,
        );
      }),
    );

ProductApi _failingApi() => ProductApi(client: MockClient((_) async => http.Response('oops', 500)));

void main() {
  group('ProductsCubit', () {
    blocTest<ProductsCubit, ProductsState>(
      'load success gives loading then loaded',
      build: () => ProductsCubit(_fakeApi()),
      act: (cubit) => cubit.load(),
      expect: () => [isA<ProductsLoading>(), isA<ProductsLoaded>()],
      verify: (cubit) {
        final state = cubit.state as ProductsLoaded;
        expect(state.products.single.title, 'Essence Mascara Lash Princess');
        expect(state.total, 3);
        expect(state.hasMore, isTrue);
      },
    );

    blocTest<ProductsCubit, ProductsState>(
      'load failure gives loading then error',
      build: () => ProductsCubit(_failingApi()),
      act: (cubit) => cubit.load(),
      expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
    );

    final requests = <Uri>[];
    blocTest<ProductsCubit, ProductsState>(
      'loadMore appends the next page and ignores a second tap while loading',
      setUp: requests.clear,
      build: () => ProductsCubit(_fakeApi(requests: requests)),
      act: (cubit) async {
        await cubit.load();
        // Two taps without waiting: only one request may go out.
        final first = cubit.loadMore();
        final second = cubit.loadMore();
        await Future.wait([first, second]);
      },
      skip: 2, // loading + first page
      expect: () => [
        isA<ProductsLoaded>().having((s) => s.isLoadingMore, 'isLoadingMore', true),
        isA<ProductsLoaded>()
            .having((s) => s.products.length, 'products', 2)
            .having((s) => s.isLoadingMore, 'isLoadingMore', false),
      ],
      verify: (_) {
        expect(requests, hasLength(2));
        expect(requests.last.queryParameters['skip'], '1');
      },
    );
  });

  group('DetailsCubit', () {
    blocTest<DetailsCubit, DetailsState>(
      'load gives loading then the product with its reviews',
      build: () => DetailsCubit(_fakeApi(), 1),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<DetailsLoading>(),
        isA<DetailsLoaded>().having((s) => s.product.reviews.length, 'reviews', 3),
      ],
    );
  });
}
