import 'dart:io';

import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _fixture = File('test/fixtures/product.json').readAsStringSync();

String _page(List<String> products) =>
    '{"products":[${products.join(',')}],"total":${products.length},"skip":0,"limit":30}';

/// Answers every search with one product whose title is the query, so the
/// test can tell which search an emitted state belongs to. "phone" is slow.
ProductApi _api() => ProductApi(
      client: MockClient((request) async {
        final q = request.url.queryParameters['q']!;
        if (q == 'nothing') return http.Response(_page([]), 200);
        if (q == 'phone') await Future<void>.delayed(const Duration(milliseconds: 300));
        final product = _fixture.replaceFirst('"Essence Mascara Lash Princess"', '"$q"');
        return http.Response(_page([product]), 200);
      }),
    );

void main() {
  blocTest<SearchBloc, SearchState>(
    "SearchSubmitted('phone') gives loading then results",
    build: () => SearchBloc(_api()),
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    wait: const Duration(milliseconds: 400),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>().having((s) => s.products.single.title, 'title', 'phone'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    "SearchSubmitted('  ') gives only SearchIdle",
    build: () => SearchBloc(_api()),
    act: (bloc) => bloc.add(const SearchSubmitted('  ')),
    expect: () => [isA<SearchIdle>()],
  );

  blocTest<SearchBloc, SearchState>(
    'zero products is SearchEmpty, not an error',
    build: () => SearchBloc(_api()),
    act: (bloc) => bloc.add(const SearchSubmitted('nothing')),
    expect: () => [isA<SearchLoading>(), isA<SearchEmpty>().having((s) => s.query, 'query', 'nothing')],
  );

  blocTest<SearchBloc, SearchState>(
    'restartable: a slow "phone" is cancelled by "laptop", so only laptop results appear',
    build: () => SearchBloc(_api()),
    act: (bloc) async {
      bloc.add(const SearchSubmitted('phone'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const SearchSubmitted('laptop'));
    },
    wait: const Duration(milliseconds: 500),
    // The second SearchLoading is the same const instance as the current
    // state, so Bloc does not emit it again. The phone results never arrive.
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>().having((s) => s.products.single.title, 'title', 'laptop'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchCleared goes back to idle',
    build: () => SearchBloc(_api()),
    act: (bloc) => bloc.add(const SearchCleared()),
    expect: () => [isA<SearchIdle>()],
  );
}
