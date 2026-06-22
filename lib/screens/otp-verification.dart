import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OtpVerification extends StatelessWidget {
  const OtpVerification({super.key});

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
        title: Text("OTP Verification"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left:15,right: 15, top:30,bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Center(child: Image.asset("assets/images/logo1.png")),
            const SizedBox(
              height: 30,
            ),
            Text('Please enter the code that we sent to your email address anima***********@gmail.com'),
            const SizedBox(
              height: 30,
            ),
           PinInput(
            length: 6,
            builder: (context, cells) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: cells.map((cell) {
          return Container(
            width: 50,
            height: 50,
            margin: EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              color: cell.isFocused ? Colors.blue : Colors.grey[200],
            ),
            child: Center(
              child: Text(
                cell.character ?? '',
                style: TextStyle(fontSize: 33),
              ),
            ),
          );
                }).toList(),
              );
            },
            onCompleted: (pin) => print('PIN: $pin'),
          ),
           const SizedBox(
              height: 25,
            ),
            TextButton(child: Text('Resend OTP',style: TextStyle(color: Color(0xFF0044FF),),),onPressed: (){},),
          ],),
        ),
      ),
    );
  }
}
