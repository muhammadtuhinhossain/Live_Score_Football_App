import 'package:cloud_firebase/cloud_Firebase/screen/sign_in_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {

  final TextEditingController _emailTEController=TextEditingController();
  final TextEditingController _passwordTEController=TextEditingController();
  final TextEditingController _confirmPasswordTEController=TextEditingController();
  final GlobalKey<FormState> _formKey=GlobalKey<FormState>();

  bool _signUpInProgress=false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    FirebaseCrashlytics.instance.log('Into sign up screen');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('SignUp Screen'),
      centerTitle: true,
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SafeArea(
            child: Form(
              key: _formKey,
              autovalidateMode: .onUserInteraction,
              child: Column(
                spacing: 20,
                children: [
                  TextFormField(
                    controller: _emailTEController,
                    decoration: InputDecoration(
                      hintText: 'Email',
                      labelText: 'Email',
                        border: OutlineInputBorder()
                    ),
                    validator: (String? value){
                      if(value?.trim().isEmpty ?? true){
                        return 'Enter your Email';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _passwordTEController,
                    decoration: InputDecoration(
                        hintText: 'Password',
                        labelText: 'Password',
                        border: OutlineInputBorder()
                    ),
                    validator: (String? value){
                      if((value?.length ?? 0) <5){
                        return 'Enter your password at least 6 letter';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _confirmPasswordTEController,
                    decoration: InputDecoration(
                        hintText: 'ConfirmPassword',
                        labelText: 'ConfirmPassword',
                      border: OutlineInputBorder()
                    ),
                    validator: (String? value){
                      if((value?? '') != _passwordTEController.text){
                        return 'Dose not match with password';
                      }
                      return null;
                    },
                  ),
                  Visibility(
                      visible: _signUpInProgress == false,
                      replacement: CircularProgressIndicator(),
                      child: FilledButton(onPressed: _onTapSignUp, child: Text('SignUp'))),
                  TextButton(onPressed: _onTapSignInButton, child: Text('Sign in'))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTapSignInButton() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => SignInScreen()));
  }

  Future<void> _onTapSignUp()async{
    FirebaseCrashlytics.instance.log('Tapped on sign up button');
    if(_formKey.currentState!.validate()){
      try {
        _signUpInProgress= true;
        setState(() {
        });
        final UserCredential userCredential=await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailTEController.text.trim(),
            password: _passwordTEController.text,
        );
        //print(userCredential);
        _cleanTextFields();
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('New account has been created!'))
        );
      } on Exception catch (e) {
        FirebaseCrashlytics.instance.log('Sign up exception $e');
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text(e.toString()))
       );
      }finally{
        _signUpInProgress= false;
    setState(() {
  });
  }
    }
  }

  void _cleanTextFields(){
    _emailTEController.clear();
    _passwordTEController.clear();
    _confirmPasswordTEController.clear();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _emailTEController.dispose();
    _passwordTEController.dispose();
    _confirmPasswordTEController.dispose();
  }
}
