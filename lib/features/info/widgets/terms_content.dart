import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import 'terms_section.dart';
import 'terms_contact_card.dart';

class TermsContent extends StatelessWidget {
  const TermsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Terms & Conditions",
          style: AppTextStyles.editorialHeader34.copyWith(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "LAST UPDATED: MARCH 2026",
          style: AppTextStyles.interCaption.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: AppColors.softGrey,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 48),

        const SizedBox(height: 24),
        Text(
          "LEGAL CORNER: TERMS OF SERVICE & PRIVACY POLICY",
          style: AppTextStyles.editorialHeader14Tracking.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: AppColors.brandPurple,
          ),
        ),
        const SizedBox(height: 36),

        const TermsSection(
          title: "1. Acceptance of Terms",
          content:
              "Welcome to Story of Us (the \"Service\"). By accessing or using our application, whether on mobile devices or standard web browsers, you explicitly agree to be bound by these Terms of Service and our Privacy Policy. If you do not agree to all of these terms, you are prohibited from using this Service and must cease usage immediately.",
        ),
        const TermsSection(
          title: "2. Service Description & Account-Less Model",
          content:
              "Story of Us is a location-based emotional storytelling archive that allows users to write messages, tag specific recipients, select feelings (emojis), and anchor them to exact geographic coordinates on a interactive map.\n\nTo maximize user privacy and convenience, Story of Us operates on an account-less model. We do not require registration, login credentials, email signup, or user profiles. All story submissions are published directly and anonymously, with no linkage to an offline identity.",
        ),
        const TermsSection(
          title: "3. User-Generated Content (UGC) Policy",
          content:
              "As a provider of an interactive storytelling medium, we hold strict safety standards. You are solely responsible for the content (messages, recipient names, custom location tags) that you submit.\n\nStrictly Prohibited Content:\n- Harassment, bullying, hate speech, or defamatory statements.\n- Explicit, sexually suggestive, or violent material.\n- Child Sexual Abuse Material (CSAM) and Child Sexual Exploitation and Abuse (CSAE).\n- Personally identifiable information of others without explicit authorization.\n- Spam, advertising, or automated submissions.\n\nContent Review & Moderation:\nWe do not pre-screen stories, but we enforce robust post-moderation. We reserve the absolute right to remove, flag, or modify any story, message, or coordinate that we determine, in our sole discretion, violates these guidelines or is otherwise objectionable.\n\nUGC Reporting and Flagging:\nUsers can easily report objectionable content by tapping the \"Report\" button on any story, choosing \"Inappropriate Content\", and describing the violation. We commit to reviewing and taking action on all legitimate reports within 24 hours.",
        ),
        const TermsSection(
          title: "4. Privacy Policy: Personal Data We Collect",
          content:
              "Your privacy is our utmost priority. Because Story of Us is account-less, we collect very limited information. However, due to the nature of the Service, we process the following data:\n\n- Geolocation Data (Approximate and Precise): We request access to your device's GPS / location services. This is strictly used to display nearby stories and help you place your stories on the map. Your precise coordinates (latitude and longitude) are only transmitted to our database when you voluntarily choose to submit a story at a given location. We do not continuously track your location in the background, nor do we sell location logs to any third party.\n\n- User Submissions: The recipient name, the message body, the emoji feeling, and any custom location tags you enter during submission are stored in our secure databases to be displayed publicly on the map.\n\n- Security Challenge Data: To protect the integrity of Story of Us against bot attacks and automated spam, we utilize Cloudflare Turnstile security verification when you submit a story. A temporary cryptographic token is generated and processed solely to verify that the submission is made by a human.",
        ),
        const TermsSection(
          title: "5. Third-Party Services & Data Processors",
          content:
              "We utilize trusted third-party service providers to power the application infrastructure. These services process data in accordance with their respective privacy policies:\n\n- Supabase: Used for database storage, hosting, and data orchestration. Your stories, feeling tags, and pinned coordinates are securely saved on Supabase servers.\n- Cloudflare Turnstile: Used for anti-spam security verification.\n- OpenStreetMap / Nominatim API: Used to render map tiles, retrieve address descriptions from coordinates, and search for place suggestions. We transmit anonymous lat/long parameters or text search strings to populate map results. No personal data is sent to map provider APIs.",
        ),
        const TermsSection(
          title: "6. Data Retention & User Deletion Requests",
          content:
              "Data Retention:\nStories and coordinates submitted to Story of Us are kept in the public digital archive indefinitely to maintain the location's emotional memory footprint, unless a deletion request is initiated.\n\nHow to Request Data Deletion:\nEven though we do not use accounts, you retain complete rights over the data you submit. If you wish to delete a story you have posted, or if you believe a story contains inaccurate or inappropriate information, you can submit a removal request through two simple methods:\n\n1. In-App Report: Tap \"Report\" on the story details card (or navigate to the Info overlay and select the \"Report\" tab), choose the category \"Inappropriate Content\", paste the link or reference ID of the story, and submit it.\n2. Email Support: Send an email containing the details or coordinates of the story to negatif.tech@gmail.com. We will verify the request and remove the story from our servers promptly.",
        ),
        const TermsSection(
          title: "7. Children's Privacy (COPPA & GDPR)",
          content:
              "Story of Us is intended for general audiences and is not directed at or designed to attract children under the age of 13 (or under 16 in the European Union). We do not knowingly collect, store, or process personal data or coordinates from individuals under these ages. If we discover that a child under these age limits has posted a story without verifiable parental consent, we will remove it immediately.",
        ),
        const TermsSection(
          title: "8. Limitation of Liability",
          content:
              "Story of Us, its developers, and affiliates are provided on an \"AS IS\" and \"AS AVAILABLE\" basis. We make no warranties, expressed or implied, regarding the continuous availability, safety, or accuracy of coordinates and stories. We shall not be liable for any indirect, incidental, or consequential damages resulting from your use of or inability to use the Service.",
        ),
        const TermsSection(
          title: "9. Contact and Developer Information",
          content:
              "For any questions, legal inquiries, data deletion requests, or copyright concerns, please contact the developer team at:\n\nEmail: negatif.tech@gmail.com\nDeveloper: Alapakadala Studio",
        ),
        const TermsSection(
          title: "10. Changes to These Terms",
          content:
              "We reserve the right to modify these Terms of Service & Privacy Policy at any time to reflect software improvements, regulatory changes, or updated Google Play store policies. The date at the top of this page will represent when the terms were last revised. Continued use of Story of Us following any updates constitutes acceptance of the new terms.",
        ),

        const SizedBox(height: 16),
        const TermsContactCard(),
        const SizedBox(height: 60),
        const AppFooter(),
      ],
    );
  }
}
