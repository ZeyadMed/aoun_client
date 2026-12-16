import 'dart:convert';
import 'dart:io';

import 'package:aoun_client/core/helpers/helpers.dart';
import 'package:aoun_client/core/http/http.dart';
import 'package:aoun_client/feature/auth/presentation/screens/register/data/data_source/register_data_source.dart';
import 'package:aoun_client/feature/main/profile/model/get_profile_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late String contentType;
  late String body;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      contentType = request.headers.value('content-type') ?? '';
      final bytes = await request.fold<List<int>>([], (a, b) => a..addAll(b));
      body = utf8.decode(bytes, allowMalformed: true);
      request.response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'message': 'ok',
            'data': {'clientId': 7, 'requiresActivation': true},
          }),
        );
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  Future<void> register({File? image}) async {
    // Same default JSON header as the app's Dio instance.
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://127.0.0.1:${server.port}/',
        headers: {'Content-Type': 'application/json'},
      ),
    );
    final source = RegisterDataSourceImpl(
      GenericDataSource(ApiConsumerImpl(dio: dio)),
    );
    final result = await source.register(
      fullname: 'محمد',
      email: '',
      phoneNumber: '01000000000',
      password: 'Passw0rd',
      whatsappNumber: '01000000000',
      nationalId: '12345678901234',
      rememberMe: true,
      address: 'Cairo',
      deviceId: 'd1',
      deviceInfo: 'android',
      deviceToken: '',
      image: image,
    );
    expect(result.fold((_) => null, (r) => r.clientId), 7);
  }

  test('register sends multipart with the Image file', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final image = File('${dir.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);

    await register(image: image);

    expect(contentType, startsWith('multipart/form-data; boundary='));
    expect(body, contains('name="FullName"'));
    expect(body, contains('محمد'));
    expect(body, contains('name="Image"; filename="photo.jpg"'));
    expect(body, contains('image/jpeg'));
  });

  test('register leaves out Image and empty fields', () async {
    await register();

    expect(contentType, startsWith('multipart/form-data; boundary='));
    expect(body, contains('name="PhoneNumber"'));
    expect(body, isNot(contains('name="Image"')));
    expect(body, isNot(contains('name="Email"')));
  });

  test('profile reads imageUrl and accepts null', () {
    expect(
      GetProfileModel.fromJson({'imageUrl': 'https://x.test/a.jpg'}).imageUrl,
      'https://x.test/a.jpg',
    );
    expect(GetProfileModel.fromJson({'imageUrl': null}).imageUrl, isNull);
  });
}
