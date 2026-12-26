import '../models/support_page_content.dart';
import '../widgets/help_menu_screen.dart';
import 'official_support_contact.dart';

const _supportGuideUrl = 'http://help.stppeify.com';

List<SupportPageContent> existingSupportPageRestoreCatalog() {
  final catalog = <SupportPageContent>[
    const SupportPageContent(
      id: '',
      title: 'Help and Contact Support',
      category: 'Support',
      description:
          'Click here for the help guide for application related information. School contact information is currently unavailable. For feedback, support or queries.',
      contactInfo: officialSupportEmail,
      helpInfo: _supportGuideUrl,
    ),
    const SupportPageContent(
      id: '',
      title: 'Account assistance',
      category: 'Account',
      description:
          'For account deletion requests or password assistance, contact headmaster@muthuthevarmhss.com. School records may be subject to separate retention requirements.',
      contactInfo: officialSupportEmail,
      helpInfo: 'Request account deletion; Password assistance',
    ),
    const SupportPageContent(
      id: '',
      title: 'Query - Contact Us',
      category: 'Contact',
      description:
          'Name; Contact Address; Mobile No; Email Id(optional); Message',
      contactInfo: '',
      helpInfo: 'Send',
    ),
    const SupportPageContent(
      id: '',
      title: 'Privacy Policy',
      category: 'Privacy',
      description:
          'If you have questions about this Privacy Policy or how information is handled, please contact: MMHS App / School Administration',
      contactInfo: 'Email: $officialSupportEmail',
      helpInfo: 'Read our Privacy Policy',
    ),
    const SupportPageContent(
      id: '',
      title: 'Home Menu',
      category: 'Help Menu',
      description:
          'Please find below information about the tiles shown at Home menu. For more detailed help you can go to our help site at http://help.stppeity.com.',
      contactInfo: '',
      helpInfo: 'http://help.stppeity.com',
    ),
    const SupportPageContent(
      id: '',
      title: 'Class Menu',
      category: 'Help Menu',
      description:
          'Please find below information about the tiles shown at Class menu. For more detailed help you can go to our help site at http://help.stppeity.com.',
      contactInfo: '',
      helpInfo: 'http://help.stppeity.com',
    ),
    const SupportPageContent(
      id: '',
      title: 'Student Menu',
      category: 'Help Menu',
      description:
          'Please find below information about the tiles shown at Student Menu. For more detailed help you can go to our help site at http://help.stppeify.com. Some tiles may not be visible to users based on roles and school configuration!',
      contactInfo: '',
      helpInfo: 'http://help.stppeify.com',
    ),
  ];

  for (final item in HelpContentScreen.supportRestoreItems) {
    catalog.add(
      SupportPageContent(
        id: '',
        title: item['title'] ?? '',
        category: item['category'] ?? '',
        description: item['description'] ?? '',
        contactInfo: '',
        helpInfo: item['helpInfo'] ?? '',
      ),
    );
  }

  catalog.addAll(const [
    SupportPageContent(
      id: '',
      title: 'Privacy Policy for MMHS',
      category: 'Privacy',
      description:
          'Last updated: October 8, 2026\n\nThis Privacy Policy explains how MMHS ("we", "our", or "the app") handles information when you use the MMHS school application and associated school systems.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '1. Scope of this policy',
      category: 'Privacy',
      description:
          'This Privacy Policy describes the personal and school-related information processed by the MMHS mobile application and associated MMHS backend services when the app is used for school administration, communication, and student support.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '2. Information the app may process',
      category: 'Privacy',
      description:
          'Depending on the features used by the user and school, the app may process account identifiers and contact information, school-related records, and technical service data such as:\n- User account details such as email address, user ID, school role, and authentication data used to sign in and authorize access.\n- Student and parent or guardian profile details may include names, student or admission identifiers, class and section, parent or guardian name, mobile number, and address.\n- Teacher and staff identification, contact, and work information maintained for school administration.\n- Attendance, academic records, class information, notices, messages, and staff or student activity within the app.\n- Uploaded files, images, attachments, or reports when a feature allows document or media upload.\n- Medical event records or related school support information when those features are used and the school enables them.\n- Bus GPS or route-related location data when the bus tracking feature is active.\n- Device and app technical data necessary to operate, secure, and troubleshoot the service.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '3. Authentication and access',
      category: 'Privacy',
      description:
          'The app uses Firebase Authentication and Google Sign-In for Google sign-in. MMHS username and password credentials are authenticated by the MMHS backend. The app does not provide an automated password-reset service; contact the school administrator for password assistance. The backend validates user identity and authorization before allowing school-specific access. Email, identifiers, passwords, and authentication tokens are processed by the relevant sign-in service and backend for authentication and account access management.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '4. How information is used',
      category: 'Privacy',
      description:
          'The app may use this information to:\n- Provide school login, role-based access, and user account management.\n- Display class, attendance, academic, and school communication data to the relevant user.\n- Send notices, messages, or support communications.\n- Support school workflows such as attendance, medical-event tracking, homework uploads, and bus tracking when enabled.\n- Maintain service security, troubleshoot errors, and operate the application reliably.\n- Comply with applicable school or legal requirements.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '5. Files, images, and attachments',
      category: 'Privacy',
      description:
          'Some features allow users to upload files or images. When enabled, the uploaded file, file name, and related metadata may be transmitted to the MMHS backend for storage and access by the relevant school users. Access is limited by the app\'s role-based functionality and the school\'s operational rules.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '6. School communications and student data',
      category: 'Privacy',
      description:
          'MMHS may process student, parent, teacher, and school operational data to support class communication, attendance, notices, resource sharing, and related school workflows. This information is used for legitimate educational and operational purposes within the app and associated school systems.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '7. Medical and location-related data',
      category: 'Privacy',
      description:
          'Medical-event records may include a student identifier, name, class, reported symptoms, known special needs, event description, reporter details, and an image. The app also processes bus route and GPS-device status information. The inspected Android release does not request device-location permissions, and the app source does not collect device or background location. The bus records inspected contain route and device-status details, not a live stream of device GPS coordinates. The class-demography map displays configured points using OpenStreetMap tiles.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '8. Sharing and service providers',
      category: 'Privacy',
      description:
          'School information submitted in the app is processed by the MMHS backend, hosted on Render, and stored in its configured MongoDB database. Uploaded files may be stored in MongoDB GridFS or backend upload storage, depending on the upload route. Firebase Authentication and Google Sign-In are used for sign-in. Firebase Analytics is included in the Android release; if analytics collection is enabled, Google may automatically process app-usage and device identifiers according to Firebase and project settings. The Android release manifest includes advertising-ID and attribution permissions from bundled Google/Firebase libraries, so their collection settings should be reviewed before release. The class-demography map requests map tiles from OpenStreetMap, which receives tile requests, requested map areas, and the requesting network address. No in-app ad-serving code was found.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '9. Data security and retention',
      category: 'Privacy',
      description:
          'The app and backend use reasonable technical and organizational safeguards to protect information against unauthorized access, loss, or misuse. However, no internet-based service can guarantee absolute security. Retention period requires an explicit product/legal decision; data is retained only as long as needed for school operations, system functioning, or applicable legal requirements.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '10. Children\'s and student privacy',
      category: 'Privacy',
      description:
          'MMHS is a school-related application and may process student information for educational, administrative, and safety purposes. Information is handled in line with the app\'s school-use workflows and applicable requirements. The app does not use student data for advertising or targeted marketing.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '11. Permissions and choices',
      category: 'Privacy',
      description:
          'The inspected Android release declares internet and network access, wake-lock, advertising-ID and attribution, Google services and install-referrer, and biometric/fingerprint permissions; several are contributed by bundled Google/Firebase or AndroidX libraries. A manifest declaration alone does not mean the app uses that feature. The release does not declare location, camera, microphone, contacts, phone, SMS, media/storage, or notification permissions, and the app source does not request device location. Users may contact the school administrator to ask about school-related personal information associated with app use where applicable and legally permitted.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '12. Account deletion and data requests',
      category: 'Privacy',
      description:
          'To request review of deletion of an MMHS app login account, contact the school administration at headmaster@muthuthevarmhss.com. The current app does not provide self-service account deletion. An administrator can remove an MMHS login credential, but that action does not delete a Firebase identity, student or staff profile, school records, uploaded files, medical records, messages, or other related records. The school must review the scope of a request and any applicable record-retention requirements; no automatic deletion of those records is promised. Do not send passwords or sign-in tokens in a request.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '13. Changes to this policy',
      category: 'Privacy',
      description:
          'This policy may be updated when the app, its data practices, or the implemented features change. The updated version will be published with a revised “Last updated” date.',
      contactInfo: '',
      helpInfo: '',
    ),
    SupportPageContent(
      id: '',
      title: '14. Contact Us',
      category: 'Privacy',
      description:
          'If you have questions about this Privacy Policy or how information is handled, please contact:\nMMHS App / School Administration\nEmail: headmaster@muthuthevarmhss.com\n\n© 2026 MMHS. All rights reserved.',
      contactInfo: officialSupportEmail,
      helpInfo: '',
    ),
  ]);

  final seen = <String>{};
  return catalog
      .where((item) => item.title.isNotEmpty && item.description.isNotEmpty)
      .where((item) {
        final key =
            '${item.title.trim().toLowerCase()}\u001f${item.category.trim().toLowerCase()}';
        return seen.add(key);
      })
      .toList(growable: false);
}

bool isExistingSupportRestoreItem(
  SupportPageContent existing,
  SupportPageContent restored,
) {
  return existing.title.trim().toLowerCase() ==
          restored.title.trim().toLowerCase() &&
      existing.category.trim().toLowerCase() ==
          restored.category.trim().toLowerCase();
}
