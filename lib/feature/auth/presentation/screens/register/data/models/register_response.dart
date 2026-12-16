import 'package:equatable/equatable.dart';

/// Response of `POST auth/register`.
///
/// Registration no longer returns any tokens: the new account is created
/// inactive and must be activated by the admin before the client can log in.
class RegisterResponse extends Equatable {
  final int? clientId;
  final bool isActive;
  final bool requiresActivation;
  final String message;

  const RegisterResponse({
    required this.clientId,
    required this.isActive,
    required this.requiresActivation,
    required this.message,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    // Accept either the bare `data` object or the full envelope.
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final message = (data['message'] ?? json['message'])?.toString();

    return RegisterResponse(
      clientId: int.tryParse(data['clientId']?.toString() ?? ''),
      isActive: data['isActive'] == true,
      requiresActivation: data['requiresActivation'] == true,
      message: (message == null || message.isEmpty)
          ? 'تم إنشاء حسابك بنجاح. حسابك في انتظار التفعيل من الإدارة.'
          : message,
    );
  }

  @override
  List<Object?> get props => [clientId, isActive, requiresActivation, message];
}
