import 'package:cloud_firebase/cloud_Firebase/screen/home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {

  final TextEditingController _emailTEController=TextEditingController();
  final TextEditingController _passwordTEController=TextEditingController();
  final GlobalKey<FormState> _formKey=GlobalKey<FormState>();

  bool _signUpInProgress=false;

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
                  Visibility(
                      visible: _signUpInProgress == false,
                      replacement: CircularProgressIndicator(),
                      child: FilledButton(onPressed: _onTapSignIn, child: Text('Sign in'))),
                  TextButton(onPressed: _onTapSignUpButton, child: Text('Sign up'))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTapSignUpButton() {
    Navigator.pop(context);
  }

  Future<void> _onTapSignIn()async{
    if(_formKey.currentState!.validate()){
      try {
        _signUpInProgress= true;
        setState(() {
        });
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailTEController.text.trim(),
          password: _passwordTEController.text,
        );
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=>Home()), (predicate)=>false);
        //print(userCredential);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('login successful!'))
        );
      } on Exception catch (e) {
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

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _emailTEController.dispose();
    _passwordTEController.dispose();
  }
}
