// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', {
    'results': '3',
    'seed': 'lab12',
  });
  final response = await http.get(uri);
  print(response.statusCode); // 200
  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final people = json['results'] as List; // the data is wrapped
  print(people.length); // 3
  for (final p in people) {
    print('${p['name']['first']}: ${p['location']['postcode'].runtimeType}');
  }
  print(json['info']); // seed, results, page, version
    const encoder = JsonEncoder.withIndent('  ');
  print(encoder.convert(people));
}
