class Person {
  const Person({
    required this.uuid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.country,
    required this.postcode,
    required this.nat,
    required this.age,
    required this.thumbnail,
    required this.picture,
    required this.birthday,
    required this.latitude,
    required this.longitude,
    this.idValue,
  });

  final String uuid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String country;
  final String postcode;
  final String nat;
  final int age;
  final String thumbnail;
  final String picture;
  final DateTime birthday;
  final double latitude;
  final double longitude;
  final String? idValue;

  String get fullName => '$firstName $lastName';

  factory Person.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>;
    final location = json['location'] as Map<String, dynamic>;
    final coordinates = location['coordinates'] as Map<String, dynamic>;
    final picture = json['picture'] as Map<String, dynamic>;
    final dob = json['dob'] as Map<String, dynamic>;
    final id = json['id'] as Map<String, dynamic>?;
    return Person(
      uuid: (json['login'] as Map<String, dynamic>)['uuid'] as String,
      firstName: name['first'] as String,
      lastName: name['last'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      city: location['city'] as String,
      country: location['country'] as String,
      // Number for some countries (US), string for others (GB, NL).
      postcode: location['postcode'].toString(),
      nat: json['nat'] as String,
      age: dob['age'] as int,
      thumbnail: picture['thumbnail'] as String,
      picture: picture['large'] as String,
      birthday: DateTime.parse(dob['date'] as String),
      // Coordinates arrive as strings such as "-69.8246".
      latitude: _toDouble(coordinates['latitude']),
      longitude: _toDouble(coordinates['longitude']),
      // Some nationalities send null here.
      idValue: id?['value'] as String?,
    );
  }

  static double _toDouble(Object? value) => switch (value) {
    final num n => n.toDouble(),
    final String s => double.parse(s),
    _ => throw FormatException('Not a number: $value'),
  };
}
