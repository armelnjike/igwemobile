import 'package:flutter/material.dart';

import '../widgets/custom_scaffold.dart';

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({super.key});

  @override
  State<ForgetPasswordPage> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return CustomScaffold(child: Text('Forget Password  !'));
  }
}
