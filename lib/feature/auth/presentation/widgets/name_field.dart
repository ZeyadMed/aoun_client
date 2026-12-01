import 'package:flutter/material.dart';

import '../../../../core/helpers/validators.dart';
import '../../../../core/widgets/widgets.dart';

class NameField extends StatelessWidget {
  final TextEditingController controller;

  const NameField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      hintText: 'auth.name_hint',
      prefixIcon: Icons.person_outline,
      validator: Validators.displayNameValidator,
    );
  }
}
