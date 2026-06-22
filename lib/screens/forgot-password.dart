import 'package:flutter/material.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({Key? key}) : super(key: key);

  @override
  _ForgotPasswordState createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context); // Navigate back
          },
          icon: Container(decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade500, width: 1),borderRadius: BorderRadius.circular(9)),child: Icon(Icons.arrow_back)),
        ),
        title: Text("Forgot Password"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment:CrossAxisAlignment.start,
            children: [
            Center(child: Image.asset("assets/images/logo1.png")),
            const SizedBox(height: 10),
            Form(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Password'),
               const SizedBox(height: 7),
                     TextFormField(
                        autocorrect: false,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(25)),
                            borderSide: BorderSide(color: Colors.black),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(25)),
                            borderSide: BorderSide(color: Colors.red),
                          ),
                          suffixIcon: IconButton(
                            onPressed: null,
                            icon: Icon(Icons.visibility),
                          ),
                          hintText: 'min 8 characters',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                        onSaved: (val) {},
                      ),
                        const SizedBox(height: 18),
          
                      Text("Confirm New Password"),
                      const SizedBox(height: 7),
                      TextFormField(
                        autocorrect: false,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(25)),
                            borderSide: BorderSide(color: Colors.black),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(25)),
                            borderSide: BorderSide(color: Colors.red),
                          ),
                          suffixIcon: IconButton(
                            onPressed: null,
                            icon: Icon(Icons.visibility),
                          ),
                          hintText: 'retype password',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please retype your password';
                          }
                          return null;
                        },
                        onSaved: (val) {},
                      ),
                      const SizedBox(height: 18), const SizedBox(height: 18),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            print("Button pressed!");
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF0044FF),
                            fixedSize: Size(320, 60),
                          ),
                          child: Text(
                            "Continue",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    Center(
                      child: TextButton(child: Text('Back to login', style: TextStyle(color: Color(0xFF0044FF),),),onPressed: (){}, 
                      ),
                    ),
      
            ],
          ))
          ],),
        ),
      ),
    );
  }
}
