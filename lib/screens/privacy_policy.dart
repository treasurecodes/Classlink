import 'package:flutter/material.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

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
        title: Text("Privacy Policy"),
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
              Text(
                "We value your privacy, and we are committed to protecting your personal information as provided under the National Data Protection Regulation (NDPR). This Privacy Policy outlines how we receive, use, disclose, and safeguard your information when you use our services, including our web/mobile application, and other related services.",
              ),
              const SizedBox(height: 10),
              Text(
                "1. Introduction",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "Welcome to Class Link. Class Link is a social networking platform designed to connect students in the same departments across various institutions. The app enables students to chat, follow one another, create groups, and collaborate academically and socially. Home Salon Limited (“we,” “our,” or “us”) is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use the Class Link mobile application and related services. By using Class Link, you agree to the terms of this Privacy Policy",
              ),
              const SizedBox(height: 10),

              Text(
                "2. Information We Collect",
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              Text("We may collect the following information:"),
              const SizedBox(height: 5),

              Text(
                "A. Personal Information:",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text("i. Full name"),
              Text("ii. Username"),
              Text("iii. Email address"),
              Text("iv. Phone number (if provided)"),
              Text("v. Institution name"),
              Text("vi. Department"),
              Text("vii. Level or year of study"),
              Text("viii. Student ID (where verification is required)"),
              Text("viv. Profile photo"),
              const SizedBox(height: 5),
              Text(
                "B. Profile & Account Information",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text("i. Bio or profile description"),
              Text("ii. Academic interests"),
              Text("iii. Institution-related details"),
              Text("iv. Other information voluntarily provided"),
              const SizedBox(height: 5),
        
              Text(
                "C. User Content",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text("i. Private messages"),
              Text("ii. Group messages"),
              Text("iii. Posts and comments"),
              Text("iv. Uploaded media (photos, documents, PDFs, etc.)"),
              const SizedBox(height: 5),
            
             Text(
                "D. Technical Information",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text("i. Device information"),
              Text("ii. Operating system"),
              Text("iii. IP address"),
              Text("iv. App usage data"),
              Text("v. Log files and crash reports"),
              const SizedBox(height: 5),
            
              Text(
                "E. Location Information",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                "We may collect general location information (such as country or region). Precise location is only collected with your permission.",
              ),
              const SizedBox(height: 10),
              Text(
                "3. How We Use Your Information",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text("We use your information to:"),
              Text("a. Create and manage accounts"),
              Text("b. Connect students within departments and institutions"),
              Text("c. Enable messaging, following, and group features"),
              Text("d. Verify student identity where necessary"),
              Text("e. Improve app functionality and user experience"),
              Text("f. Prevent fraud, abuse, or harmful behavior"),
              Text("g. Provide support and service notifications"),
              Text("We do not sell your personal data to third parties."),
              const SizedBox(height: 10),

              Text(
                "4. Sharing of Information",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text("We may share information:"),
              Text(
                "a. With other users (limited profile information such as name, department, institution, and profile photo)",
              ),
              Text(
                "b. With trusted service providers that support app operations (e.g., hosting, analytics, authentication services)",
              ),
              Text("c. When required by law or legal process"),
              Text(
                "d. In the event of a business transfer such as a merger or acquisition",
              ),
              const SizedBox(height: 10),

              Text(
                "5. Data Retention",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "We retain your information for as long as your account remains active or as needed to provide services.",
              ),
              Text("If you delete your account:"),
              Text(
                "a. Your profile information will be deleted or anonymized.",
              ),
              Text("b. Messages you sent may remain visible to recipients."),
              Text(
                "c. Certain data may be retained for legal, security, or compliance purposes.",
              ),
              const SizedBox(height: 10),

              Text(
                "6. Data Security",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "We implement reasonable technical and organizational measures to protect your personal data. However, no electronic system is completely secure. Users are responsible for protecting their login credentials.",
              ),
              const SizedBox(height: 10),

              Text(
                "7. Your Rights",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text("Depending on applicable laws, you may have the right to:"),
              Text("a. Access your personal data"),
              Text("b.Correct inaccurate information"),
              Text("c. Request deletion of your data"),
              Text("d. Withdraw consent"),
              Text("e. Object to certain processing activities"),
              Text(
                "To exercise your rights, contact us at: homesalon585@gmail.com",
              ),

              const SizedBox(height: 10),
              Text(
                "8. Children's Privacy",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "Class Link is intended for users aged 12 years and above. We do not knowingly collect personal information from children under the age of 12. If we become aware that a child under 12 has provided personal information, we will take immediate steps to delete such data. Users between the ages of 12 and 17 should use the app with the permission and supervision of a parent or legal guardian where required by applicable law. Parents or guardians who believe that their child has provided personal information without consent may contact us at: homesalon585@gmail.com",
              ),
              const SizedBox(height: 10),

              Text(
                "9. Third-Party Services",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "Class Link may integrate with third-party services necessary for app functionality. We are not responsible for the privacy practices of external platforms not operated by Home Salon Limited.",
              ),
              const SizedBox(height: 10),

              Text(
                "10. Changes to This Privacy Policy",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "We may update this Privacy Policy from time to time. Updates will be communicated within the app or through appropriate channels. Continued use of Class Link after changes indicates acceptance of the updated policy.",
              ),
              const SizedBox(height: 10),

              Text(
                "11. Contact Us",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                "If you have any questions about this Privacy Policy, please contact: Home Salon Limited. Email: homesalon585@gmail.com",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
