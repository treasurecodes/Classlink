import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TermsAndConditions extends StatelessWidget {
  const TermsAndConditions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context); // Navigate back
          },
          icon: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade500, width: 1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.arrow_back),
          ),
        ),
        title: Text("Terms of service"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
            left: 22,
            right: 22,
            top: 10,
            bottom: 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Please read the terms carefully before using our services'),
              const SizedBox(height: 10),
              Text(
                '1. Acceptance of Terms',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "These Terms and Conditions (“Terms”) govern your access to and use of the Class Link mobile application and related services operated by Home Salon Limited (“we,” “our,” or “us”).By creating an account or using Class Link, you agree to be bound by these Terms. If you do not agree, you must not use the app.",
              ),
              const SizedBox(height: 10),
              Text(
                '2. Eligibility',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "Class Link is intended for users aged 12 years and above. ",
              ),
              Text(
                "a. Users under 18 must use the app with parental or guardian permission where required by law. ",
              ),
              Text(
                "b. We reserve the right to suspend or terminate accounts that violate age requirements.",
              ),

              const SizedBox(height: 10),

              Text(
                "3. Account Registration",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),
              Text(
                "To use certain features, you must create an account. You agree to: ",
              ),
              Text("a. Provide accurate and complete information."),
              Text("b. Keep your login credentials secure."),
              Text("c. Notify us immediately of unauthorized access."),
              Text("d. Be responsible for all activity under your account."),
              Text(
                "We reserve the right to suspend or terminate accounts containing false or misleading information.",
              ),
              Text(
                '4. Description of Service',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "Class Link is a student networking platform that allows users to: ",
              ),
              Text(
                "a. Connect with students in the same department across institutions. ",
              ),
              Text("b. Chat privately."),
              Text("c. Follow other users."),
              Text("d. Create and join groups."),
              Text("e. Share academic discussions and content."),
              Text(
                "We may update, modify, or discontinue features at any time without prior notice.",
              ),
              const SizedBox(height: 10),

              Text(
                '5. User Conduct',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text("You agree NOT to: "),
              Text("a. Post false, misleading, or impersonated information."),
              Text("b. Harass, bully, threaten, or intimidate other users."),
              Text("c. Share explicit, violent, or inappropriate content."),
              Text("d. Upload content that violates any law."),
              Text(
                "e. Share another person's private information without consent.",
              ),
              Text("f. Use the app for illegal or fraudulent activities."),
              Text("g. Attempt to hack, disrupt, or damage the platform."),
              Text(
                "Violation of these rules may result in immediate suspension or permanent removal.",
              ),
              const SizedBox(height: 10),

              Text(
                '6. Content Ownership',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "You retain ownership of the content you create and upload. However, by posting content on Class Link, you grant Home Salon Limited a non-exclusive, worldwide, royalty-free license to: Host, Store, Display, Distribute your content solely for the purpose of operating and improving the platform. You are responsible for the content you share.",
              ),
              const SizedBox(height: 10),

              Text('7. Privacy', style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 10),

              Text(
                'Your use of Class Link is also governed by our Privacy Policy. By using the app, you consent to the collection and use of information as outlined in that policy.',
              ),
              const SizedBox(height: 10),

              Text(
                '8. Reporting & Moderation',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                'We may monitor content and user activity to ensure compliance with these Terms. Users may report: Harassment, Inappropriate content, Fake accounts, Abuse or misconduct. We reserve the right to remove content and suspend accounts at our sole discretion.',
              ),
              const SizedBox(height: 10),

              Text(
                '9. Intellectual Property',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "All app design, logos, branding, features, and software are the property of Home Salon Limited. You may not: Copy, Modify, Reverse engineer, Distribute, Reproduce any part of the app without written permission.",
              ),
              const SizedBox(height: 10),

              Text(
                '10. Termination',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "We reserve the right to: Suspend or terminate your account, remove content, restrict access. If you violate these Terms or engage in harmful behavior. You may delete your account at any time.",
              ),
              const SizedBox(height: 10),

              Text(
                '11. Disclaimer of warranties',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "Class Link is provided “as is” and “as available”. We do not guarantee:    ",
              ),
              Text("a. Continuous, uninterrupted service."),
              Text("b. That the platform will be error-free."),
              Text("c. The accuracy of user-generated content."),
              Text("Use of the app is at your own risk."),
              const SizedBox(height: 10),

              Text(
                '12. Limitation of liability',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                'To the maximum extent permitted by law, Home Salon Limited shall not be liable for: Indirect or incidental damages. Loss of data. User disputes. Content shared by users',
              ),
              const SizedBox(height: 10),

              Text(
                '13. Changes To These Terms',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "We may update these Terms at any time. Continued use of the app after updates constitutes acceptance of the revised Terms.",
              ),
              const SizedBox(height: 10),

              Text(
                '14. Governing Law',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                "These Terms shall be governed by and interpreted in accordance with the laws of the Federal Republic of Nigeria.",
              ),
              const SizedBox(height: 10),

              Text(
                '15. Contact Information',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),

              Text(
                'If you have any questions regarding these Terms, contact: Home Salon Limited. Email: homesalon585@gmail.com',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back(result: false);
                      },
                      child: Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back(result: true);
                      },
                      child: Text('Accept and continue'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
