import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  final fixture = File('test/fixtures/people.json').readAsStringSync();

  blocTest<PeopleCubit, PeopleState>(
    'load() emits loading then loaded',
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient(
          (_) async => http.Response(
            fixture,
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      ),
    ),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );
}
