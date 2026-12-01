import 'package:flutter/material.dart';

import '../../../../core/helpers/validators.dart';
import '../../../../core/widgets/widgets.dart';

class AddressField extends StatelessWidget {
  final TextEditingController controller;

  const AddressField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      hintText: 'auth.address_hint',
      prefixIcon: Icons.location_on_outlined,
      validator: Validators.cityValidator,
    );
  }
}
