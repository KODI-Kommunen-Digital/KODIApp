import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heidi/src/data/repository/trolley_maker_repository.dart';
import 'package:heidi/src/presentation/main/trolley_maker/sign_in/cubit/trolley_maker_sign_in_cubit.dart';
import 'package:heidi/src/presentation/main/trolley_maker/sign_in/cubit/trolley_maker_signin_state.dart';
import 'package:heidi/src/presentation/widget/app_button.dart';
import 'package:heidi/src/presentation/widget/app_text_input.dart';
import 'package:heidi/src/presentation/widget/custom_webview.dart';
import 'package:heidi/src/utils/common.dart';
import 'package:heidi/src/utils/translate.dart';
import 'package:heidi/src/utils/validate.dart';
// import 'package:url_launcher/url_launcher.dart';

const String _trolleyMakerSignUpUrl =
    'https://mycity.cards/register?region=troisdorf%20stadt';

class TrolleyMakerSigninScreen extends StatefulWidget {
  const TrolleyMakerSigninScreen({super.key});

  @override
  State<TrolleyMakerSigninScreen> createState() =>
      _TrolleyMakerSigninScreenState();
}

class _TrolleyMakerSigninScreenState extends State<TrolleyMakerSigninScreen> {
  late TrolleyMakerSigninCubit trolleyMakerCubit;

  @override
  void initState() {
    super.initState();
    trolleyMakerCubit =
        TrolleyMakerSigninCubit(context.read<TrolleyMakerRepository>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      trolleyMakerCubit.checkAuthState();
    });
  }

  @override
  void dispose() {
    trolleyMakerCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => trolleyMakerCubit,
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              Translate.of(context).translate('sign_in'),
            ),
          ),
          body: BlocConsumer<TrolleyMakerSigninCubit, TrolleyMakerSigninState>(
            listener: (context, state) {
              if (state == const TrolleyMakerSigninState.success()) {
                // The caller (StadtGUTSCHEIN screen) continues to the card
                // the user wanted to open.
                Navigator.pop(context, true);
              }
              state.maybeWhen(
                error: (msg) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(msg)));
                },
                orElse: () {},
              );
            },
            builder: (context, state) => state.maybeWhen(
              initial: () {
                return const SignInLoaded();
              },
              loading: () => const SignInLoading(),
              success: () => Container(),
              error: (msg) => const SignInLoaded(),
              orElse: () {
                return Container();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class SignInLoading extends StatelessWidget {
  const SignInLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator.adaptive(),
    );
  }
}

class SignInLoaded extends StatefulWidget {
  const SignInLoaded({super.key});

  @override
  State<SignInLoaded> createState() => _SignInLoadedState();
}

class _SignInLoadedState extends State<SignInLoaded> {
  final _textIDController = TextEditingController();
  final _textPassController = TextEditingController();
  final _focusID = FocusNode();
  final _focusPass = FocusNode();
  bool _showPassword = false;
  String? _errorID;
  String? _errorPass;

  @override
  void dispose() {
    _textIDController.dispose();
    _textPassController.dispose();
    _focusID.dispose();
    _focusPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TrolleyMakerSigninCubit, TrolleyMakerSigninState>(
      listener: (context, state) async {},
      child: SafeArea(
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Column(
              children: [
                const Spacer(),
                Text(
                  Translate.of(context).translate('trolley_maker_sign_in_info'),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                AutofillGroup(
                  child: Column(
                    children: <Widget>[
                      AppTextInput(
                        hintText:
                            Translate.of(context).translate('cardIdOrEmail'),
                        errorText: _errorID,
                        controller: _textIDController,
                        focusNode: _focusID,
                        autofillHint: const [AutofillHints.username],
                        textInputAction: TextInputAction.next,
                        onChanged: (text) {
                          setState(() {
                            _errorID = UtilValidator.validate(
                              _textIDController.text,
                            );
                          });
                        },
                        onSubmitted: (text) {
                          Utils.fieldFocusChange(context, _focusID, _focusPass);
                        },
                      ),
                      const SizedBox(height: 8),
                      AppTextInput(
                        hintText: Translate.of(context).translate('password'),
                        errorText: _errorPass,
                        textInputAction: TextInputAction.done,
                        autofillHint: const [AutofillHints.password],
                        onChanged: (text) {
                          setState(() {
                            _errorPass = UtilValidator.validate(
                              _textPassController.text,
                            );
                          });
                        },
                        onSubmitted: (text) {
                          _login();
                        },
                        trailing: GestureDetector(
                          dragStartBehavior: DragStartBehavior.down,
                          onTap: () {
                            setState(() {
                              _showPassword = !_showPassword;
                            });
                          },
                          child: Icon(_showPassword
                              ? Icons.visibility
                              : Icons.visibility_off),
                        ),
                        obscureText: !_showPassword,
                        controller: _textPassController,
                        focusNode: _focusPass,
                      ),
                      const SizedBox(height: 16),
                      BlocBuilder<TrolleyMakerSigninCubit,
                          TrolleyMakerSigninState>(
                        builder: (context, state) {
                          return AppButton(
                            Translate.of(context).translate('sign_in'),
                            mainAxisSize: MainAxisSize.max,
                            onPressed: _login,
                            loading: state ==
                                const TrolleyMakerSigninState.loading(),
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          // AppButton(
                          //   Translate.of(context).translate('forgot_password'),
                          //   onPressed: _forgotPassword,
                          //   type: ButtonType.text,
                          // ),
                          const SizedBox(
                            width: 10,
                          ),
                          AppButton(
                            Translate.of(context).translate('sign_up'),
                            onPressed: _signUp,
                            type: ButtonType.text,
                          ),
                        ],
                      ),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.end,
                      //   children: <Widget>[
                      //     TextButton(
                      //       onPressed: () {
                      //         _showInfoDialog();
                      //       },
                      //       child: Text(
                      //         Translate.of(context).translate('info'),
                      //         style: const TextStyle(
                      //             color: Colors.blue, fontWeight: FontWeight.bold),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),
                const Spacer(),
                const Spacer(),
              ],
            )),
      ),
    );
  }

  // Future<void> _forgotPassword() async {
  //   await launchUrl(Uri.parse("https://mycity.cards/reset-password"),
  //       mode: LaunchMode.inAppWebView);
  // }

  // Sign up for trolley maker is handled entirely on the website, so open the
  // registration page in the in-app web view instead of the native form.
  void _signUp() {
    CustomWebViewScreen.showAsBottomSheet(
      context: context,
      url: _trolleyMakerSignUpUrl,
    );
  }

  void _login() async {
    Utils.hiddenKeyboard(context);
    setState(() {
      _errorID = UtilValidator.validate(_textIDController.text);
      _errorPass = UtilValidator.validate(_textPassController.text);
    });
    if (_errorID == null && _errorPass == null) {
      BlocProvider.of<TrolleyMakerSigninCubit>(context).signIn(
        _textIDController.text.trim(),
        _textPassController.text.trim(),
      );
    }
  }

  // void _showInfoDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         child: Padding(
  //           padding: const EdgeInsets.all(16.0),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               const Text(
  //                 'Anleitung',
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.bold,
  //                   fontSize: 22,
  //                 ),
  //               ),
  //               const SizedBox(height: 12),
  //               const Text(
  //                 'Registrieren in der App',
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.bold,
  //                   fontSize: 16,
  //                 ),
  //               ),
  //               const SizedBox(height: 16),
  //               RichText(
  //                 text: TextSpan(
  //                   style: DefaultTextStyle.of(context).style,
  //                   children: const <TextSpan>[
  //                     TextSpan(
  //                       text: 'Schritt 1:',
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 18,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text: ' Nutzername und Passwort festlegen,\n\n',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text: 'Schritt 2:',
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 18,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text:
  //                           ' Es wird Ihnen eine E-Mail gesendet an die Mail, die Sie eingegeben haben,\n\n',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text: 'Schritt 3:',
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 18,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text:
  //                           ' Bitte verifizieren Sie die Mail, indem Sie in Ihr Postfach gehen und den Bestätigungslink drücken,\n\n',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text: 'Schritt 4:',
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 18,
  //                       ),
  //                     ),
  //                     TextSpan(
  //                       text:
  //                           ' Ihr Account ist verifiziert und Sie können sich mit Ihren Login-Daten einloggen\n\nWir wünschen Ihnen viel Spaß beim Benutzen der App!\n\nDanke!!',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               const SizedBox(height: 16),
  //               ElevatedButton(
  //                 onPressed: () {
  //                   Navigator.of(context).pop();
  //                 },
  //                 child: const Text('OK'),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
}
