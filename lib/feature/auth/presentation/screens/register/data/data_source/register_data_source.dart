import 'dart:io';

import 'package:aoun_client/core/http/either.dart';
import 'package:aoun_client/core/http/failure.dart';
import 'package:aoun_client/core/http/http.dart';
import 'package:aoun_client/core/helpers/helpers.dart';

import '../models/register_response.dart';

abstract interface class RegisterDataSource {
  Future<Either<Failure, RegisterResponse>> register({
    required String fullname,
    required String email,
    required String phoneNumber,
    required String password,
    required String whatsappNumber,
    required String nationalId,
    required bool rememberMe,
    required String address,
    required String deviceId,
    required String deviceInfo,
    required String deviceToken,
    File? image,
  });
}

class RegisterDataSourceImpl implements RegisterDataSource {
  final GenericDataSource genericDataSource;
  RegisterDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, RegisterResponse>> register({
    required String fullname,
    required String email,
    required String phoneNumber,
    required String password,
    required String whatsappNumber,
    required String nationalId,
    required bool rememberMe,
    required String address,
    required String deviceId,
    required String deviceInfo,
    required String deviceToken,
    File? image,
  }) {
    // Registration creates an inactive account and returns no tokens, so
    // nothing is cached here and no Authorization header is set: the user
    // has to wait for admin activation and then log in normally.
    return genericDataSource.postData<RegisterResponse>(
      endpoint: Endpoints.register,
      // Sent as multipart/form-data because of the optional photo. Empty
      // values are left out instead of being sent as blank fields.
      multipart: true,
      data: {
        "FullName": fullname,
        "Email": email,
        "NationalId": nationalId,
        "Address": address,
        "PhoneNumber": phoneNumber,
        "WhatsappNumber": whatsappNumber,
        "Password": password,
        "RememberMe": rememberMe,
        "DeviceInfo": deviceInfo,
        "DeviceId": deviceId,
        "DeviceToken": deviceToken,
        "Image": image,
      }..removeWhere((_, value) => value == null || value == ''),
      fromJson: (json) =>
          RegisterResponse.fromJson(json as Map<String, dynamic>),
      headers: {"Authorization": null},
      skipAuthRefresh: true,
    );
  }
}
