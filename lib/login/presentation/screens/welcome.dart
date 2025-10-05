import 'package:flutter/material.dart';
import 'package:igwe_mobile/login/presentation/screens/signin_page.dart';
import 'package:igwe_mobile/login/presentation/screens/signup_page.dart';
import 'package:igwe_mobile/login/presentation/widgets/Welcome_button.dart';
import 'package:igwe_mobile/login/presentation/widgets/custom_scaffold.dart';
import 'package:igwe_mobile/themes/theme.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      child: Column(
        children: [
          Flexible(
            flex: 8,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 0, horizontal: 40.0),
              child: Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Welcome Back !',
                        style: TextStyle(
                          fontSize: 45.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text:
                            '\n Enter personal details for your personal account',
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            flex: 1,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Row(
                children: [
                  Expanded(
                    child: WelcomeButton(
                      buttontext: 'Sign In',
                      onTap: SignInPage(),
                      bColor: Colors.transparent,
                      textColor: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: WelcomeButton(
                      buttontext: 'Sign Up',
                      onTap: SignUpPage(),
                      bColor: Colors.white,
                      textColor: lightColorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
