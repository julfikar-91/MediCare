import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/pages/ai_chat_page.dart';
import 'package:dr_pro/pages/bookings_page.dart';
import 'package:dr_pro/pages/consult_doctor_page.dart';
import 'package:dr_pro/pages/home_page.dart';
import 'package:dr_pro/pages/splash_page.dart';
import 'package:dr_pro/services/auth_session_service.dart';
import 'package:dr_pro/services/medical_document_service.dart';
import 'package:dr_pro/widgets/home_reference_sections.dart';

void main() {
  testWidgets(
    'Splash -> Welcome (reference match) -> Nurse Login -> Onboarding -> Home flow',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      AuthSessionService.instance.resetForTest();

      await tester.pumpWidget(
        const MaterialApp(
          home: SplashPage(displayDuration: Duration(milliseconds: 50)),
        ),
      );

      expect(find.text('NIRMANAKAYA HEALTCARE'), findsOneWidget);
      expect(
        find.text('Smart Healthcare & Clinical Companion'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Your Health, Our Priority'), findsOneWidget);
      expect(
        find.text('Book Doctors. Check\nReports. Stay Healthy.'),
        findsOneWidget,
      );
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to Your Account'), findsOneWidget);
      expect(find.text('Quick Demo Login'), findsNothing);
      expect(find.text('Continue with Gmail'), findsOneWidget);

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.text('Create Patient Account'), findsOneWidget);

      await tester.tap(find.text('Login').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'julfikar@health.in',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'securePass99',
      );

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Login'));
      await tester.tap(find.widgetWithText(FilledButton, 'Login'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 3'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 3'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Step 3 of 3'), findsOneWidget);
      await tester.tap(find.text('Finish & Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Hello Julfikar'), findsOneWidget);
    },
  );

  testWidgets(
    'NIRMANAKAYA HEALTCARE home screen and 5-tab bottom navigation work on 360dp width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      expect(find.text('Hello Julfikar'), findsOneWidget);
      expect(find.text('How can we help you today?'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
      expect(
        find.text('Search doctors, hospitals, or lab tests...'),
        findsOneWidget,
      );
      expect(find.text('24/7 CARE'), findsOneWidget);
      expect(find.text('Book Now'), findsOneWidget);
      expect(find.text('Quick Access'), findsOneWidget);
      expect(find.text('Upcoming Appointment'), findsOneWidget);
      expect(find.text('Dr. Subhajit Sen'), findsOneWidget);
      expect(find.text('Cardiologist'), findsOneWidget);
      expect(find.text('Tue, Apr 29 • 10:30 AM'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Full Body Checkup'), findsOneWidget);
      expect(find.text('Home pickup • From ₹350'), findsOneWidget);
      expect(find.text('Symptom Guidance'), findsOneWidget);
      expect(find.text('Instant care & help'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // 5-tab bottom navigation
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Bookings'), findsOneWidget);
      expect(find.text('Nirmanakaya AI'), findsWidgets);
      expect(find.text('Health'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Tap Bookings tab
      await tester.tap(find.text('Bookings'));
      await tester.pumpAndSettle();
      expect(find.text('My Bookings'), findsOneWidget);
      expect(
        find.widgetWithText(FilterChip, 'Doctor Appointments'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilterChip, 'Lab Test Bookings'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilterChip, 'Upcoming'), findsNothing);
      expect(find.widgetWithText(FilterChip, 'Completed'), findsNothing);
      expect(find.widgetWithText(FilterChip, 'Cancelled'), findsNothing);

      // Tap Health tab
      await tester.tap(find.text('Health'));
      await tester.pumpAndSettle();
      expect(find.text('Health & Wellness'), findsOneWidget);
      expect(find.text('Your Fitness Journey Starts Here'), findsOneWidget);

      // Tap Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Patient Profile'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Doctor Appointments'), findsOneWidget);
      expect(find.text('Lab Test Bookings'), findsOneWidget);
    },
  );

  testWidgets(
    'Nirmanakaya AI chatbot shows auto-help suggestions and call number',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      await tester.tap(find.text('Nirmanakaya AI').last);
      await tester.pumpAndSettle();

      expect(find.text('Nirmanakaya AI Assistant'), findsOneWidget);
      expect(find.text('Nirmanakaya 24/7 Care Desk'), findsOneWidget);
      expect(find.text('+880 1711-000123'), findsOneWidget);

      await tester.tap(find.text('Fever & headache help').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('General Physician On-Call'), findsOneWidget);
      expect(find.text('+880 1711-224466'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Call').last);
      await tester.pumpAndSettle();

      expect(find.text('Call Now'), findsOneWidget);
      expect(find.text('Copy Number'), findsOneWidget);
    },
  );

  testWidgets(
    'Consult Doctor discovery, search, profile, booking form & confirmation',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ConsultDoctorPage(skipAutoLocationForTest: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Find the Right Doctor'), findsOneWidget);
      expect(
        find.text('Doctors near North 24 Parganas, West Bengal'),
        findsOneWidget,
      );
      expect(find.text('Dr. Sreeparna Mukherjee'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Cardiologist');
      await tester.pumpAndSettle();

      expect(find.text('Dr. Subhajit Sen'), findsOneWidget);
      expect(find.text('Dr. Sreeparna Mukherjee'), findsNothing);

      await tester.tap(find.text('Dr. Subhajit Sen'));
      await tester.pumpAndSettle();

      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.text('About Doctor'), findsOneWidget);
      expect(find.text('Specializations'), findsOneWidget);
      expect(find.text('Available Slots'), findsOneWidget);
      expect(find.text('Video Call'), findsOneWidget);
      expect(find.text('In-Person'), findsOneWidget);
      expect(find.text('Chat'), findsOneWidget);

      await tester.tap(find.text('Book Appointment'));
      await tester.pumpAndSettle();

      expect(find.text('Booked ✓'), findsOneWidget);

      await tester.tap(find.text('Booked ✓'));
      await tester.pumpAndSettle();

      expect(find.text('Booking Confirmation'), findsNWidgets(2));
      expect(find.text('Booked'), findsOneWidget);
      expect(find.text('Dr. Subhajit Sen'), findsOneWidget);
      expect(find.text('View Appointment'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
    },
  );

  testWidgets('Lab Tests discovery, filtering, and instant profile booking', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(
      find.descendant(
        of: find.byType(QuickAccessSection),
        matching: find.text('Lab Tests'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lab Tests & Diagnostics'), findsOneWidget);
    expect(find.text('Complete Blood Count (CBC)'), findsOneWidget);

    await tester.tap(find.text('Diabetes'));
    await tester.pumpAndSettle();

    expect(find.text('HbA1c & Diabetes Care Panel'), findsOneWidget);
    expect(find.text('Complete Blood Count (CBC)'), findsNothing);

    await tester.tap(find.text('Book Test').first);
    await tester.pumpAndSettle();

    expect(find.text('Test Details'), findsOneWidget);
    expect(find.text('Included Parameters'), findsOneWidget);

    await tester.tap(find.text('Book Test • ₹499'));
    await tester.pumpAndSettle();

    expect(find.text('Booked ✓'), findsOneWidget);
  });

  testWidgets('Hero poster carousel auto-slides cleanly on 360dp and 412dp', (
    WidgetTester tester,
  ) async {
    int doctorCalls = 0;
    int labCalls = 0;
    int aiCalls = 0;

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ConsultOnlineHeroCard(
              onBookNow: () => doctorCalls++,
              onLabTestPressed: () => labCalls++,
              onAskAiPressed: () => aiCalls++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('24/7 CARE'), findsOneWidget);
    expect(find.text('Book Now'), findsOneWidget);
    await tester.tap(find.text('Book Now'));
    expect(doctorCalls, 1);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('HOME PICKUP'), findsOneWidget);
    expect(find.text('Book Test'), findsOneWidget);
    await tester.tap(find.text('Book Test'));
    expect(labCalls, 1);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('SMART AI CARE'), findsOneWidget);
    expect(find.text('Ask AI Now'), findsOneWidget);
    await tester.tap(find.text('Ask AI Now'));
    expect(aiCalls, 1);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('24/7 CARE'), findsOneWidget);

    tester.view.physicalSize = const Size(412, 915);
    await tester.pumpAndSettle();
    expect(find.text('Book Now'), findsOneWidget);
  });

  testWidgets('Persistent login skips welcome/login until explicit Logout', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'drpro_is_logged_in': true,
      'drpro_user_name': 'Julfikar Rahman',
      'drpro_user_age': 28,
      'drpro_user_gender': 'Male',
      'drpro_user_phone': '+91 98300 55443',
      'drpro_user_email': 'julfikar@health.in',
    });
    AuthSessionService.instance.resetForTest();

    await tester.pumpWidget(
      const MaterialApp(
        home: SplashPage(displayDuration: Duration(milliseconds: 50)),
      ),
    );

    expect(find.text('NIRMANAKAYA HEALTCARE'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Hello Julfikar Rahman'), findsOneWidget);
    expect(AuthSessionService.instance.isLoggedIn, isTrue);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    expect(find.text('Patient Profile'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Log Out'), 200);
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Are you sure you want to log out of your NIRMANAKAYA HEALTCARE account?',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();

    expect(AuthSessionService.instance.isLoggedIn, isFalse);
    expect(find.text('Sign in to Your Account'), findsOneWidget);
  });

  testWidgets(
    'Patient Profile redesign & Edit Profile updates information cleanly on 360dp',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      AuthSessionService.instance.resetForTest();
      await AuthSessionService.instance.saveLoginSession(
        const UserProfile(
          name: 'Julfikar Ali',
          age: 27,
          gender: 'Male',
          phone: '+91 98300 11223',
          email: 'julfikar@drpro.in',
        ),
      );

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();

      expect(find.text('Patient Profile'), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('My Bookings'), findsOneWidget);
      expect(find.text('Doctor Appointments'), findsOneWidget);
      expect(find.text('Lab Test Bookings'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('julfikar@drpro.in'), findsOneWidget);

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Profile Picture'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('Wellness'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Julfikar Khan',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'Age'), '29');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'khan@drpro.in',
      );

      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Patient Profile'), findsOneWidget);
      expect(find.text('Julfikar Khan'), findsNWidgets(2));
      expect(find.text('29 yrs • Male'), findsOneWidget);
      expect(find.text('29 years'), findsOneWidget);
      expect(find.text('khan@drpro.in'), findsOneWidget);
    },
  );

  testWidgets('Home voice mic animates, changes color, and writes heard text', (
    WidgetTester tester,
  ) async {
    VoidCallback? finishListening;

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          voiceListenOverride:
              ({
                required ValueChanged<String> onTranscript,
                required VoidCallback onCompleted,
                required VoidCallback onUnavailable,
              }) async {
                finishListening = onCompleted;
                Future<void>.delayed(const Duration(milliseconds: 20), () {
                  onTranscript('Cardiologist Kolkata');
                });
              },
        ),
      ),
    );

    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    await tester.tap(find.byTooltip('Voice search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    expect(find.text('Listening... Speak now'), findsOneWidget);
    expect(find.text('Cardiologist Kolkata'), findsOneWidget);

    finishListening?.call();
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    expect(find.text('Cardiologist Kolkata'), findsOneWidget);
  });

  testWidgets('AiChatPage matches reference layout with live voice input', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: AiChatPage(
          voiceListenOverride:
              ({
                required ValueChanged<String> onTranscript,
                required VoidCallback onCompleted,
                required VoidCallback onUnavailable,
              }) async {
                Future<void>.delayed(const Duration(milliseconds: 20), () {
                  onTranscript('Headache and mild fever');
                });
              },
        ),
      ),
    );

    expect(find.text('Nirmanakaya AI Assistant'), findsOneWidget);
    expect(find.text('Online • Auto Help & Helpline'), findsOneWidget);
    expect(find.text('Nirmanakaya 24/7 Care Desk'), findsOneWidget);
    expect(find.text('+880 1711-000123'), findsOneWidget);
    expect(find.text('Fever & headache help'), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);

    await tester.tap(find.byTooltip('Voice input'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    expect(find.text('Listening... Speak now'), findsOneWidget);
    expect(find.text('Headache and mild fever'), findsOneWidget);

    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    expect(find.text('Headache and mild fever'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('General Physician On-Call'), findsOneWidget);
  });

  testWidgets(
    'AiChatPage auto-reads answers aloud and speaker icon toggles it off/on',
    (WidgetTester tester) async {
      final List<String> spokenAnswers = <String>[];
      int stopCount = 0;

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: AiChatPage(
            ttsSpeakOverride: spokenAnswers.add,
            ttsStopOverride: () => stopCount++,
          ),
        ),
      );

      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      expect(find.byTooltip('Auto-read answers: On'), findsOneWidget);

      await tester.tap(find.text('Fever & headache help'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(spokenAnswers.length, 1);

      await tester.tap(find.byTooltip('Auto-read answers: On'));
      await tester.pumpAndSettle();

      expect(stopCount, 1);
      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
      expect(find.byTooltip('Auto-read answers: Off'), findsOneWidget);

      await tester.tap(find.text('Medicine timing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(spokenAnswers.length, 1);

      await tester.tap(find.byTooltip('Auto-read answers: Off'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'Bookings shows upcoming & completed records, Rx & Lab Report viewers, PDF download & share',
    (WidgetTester tester) async {
      final List<String> downloadedFiles = <String>[];
      final List<String> sharedFiles = <String>[];

      MedicalDocumentService.instance.downloadOverride =
          (String fileName, List<int> bytes) async {
            expect(bytes, isNotEmpty);
            downloadedFiles.add(fileName);
            return '/tmp/$fileName';
          };
      MedicalDocumentService.instance.shareOverride =
          (String fileName, String subject, String text) async {
            sharedFiles.add(fileName);
          };
      addTearDown(() {
        MedicalDocumentService.instance.downloadOverride = null;
        MedicalDocumentService.instance.shareOverride = null;
      });

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: BookingsPage()));

      expect(find.text('Dr. Anirban Chatterjee'), findsOneWidget);
      expect(find.textContaining('Demo'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('Dr. Rituparna Dasgupta'), findsOneWidget);

      await tester.tap(find.text('View Rx').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('Digital Prescription'), findsOneWidget);
      expect(find.text('Verified Rx PDF'), findsOneWidget);
      expect(find.byType(PdfPreview), findsOneWidget);

      await tester.tap(find.text('Download PDF'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(downloadedFiles.length, 1);
      expect(downloadedFiles.first, startsWith('Nirmanakaya_Prescription_'));

      await tester.tap(find.text('Share'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(sharedFiles.length, 1);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      await tester.ensureVisible(
        find.widgetWithText(FilterChip, 'Lab Test Bookings'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Lab Test Bookings'));
      await tester.pumpAndSettle();

      expect(find.text('Full Body Wellness Checkup'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -380));
      await tester.pumpAndSettle();
      expect(find.text('Complete Blood Count (CBC)'), findsOneWidget);

      await tester.tap(find.text('View Report').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('Diagnostic Lab Report'), findsOneWidget);
      expect(find.text('NABL PDF'), findsOneWidget);
      expect(find.byType(PdfPreview), findsOneWidget);

      await tester.tap(find.text('Download PDF'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(downloadedFiles.length, 2);
      expect(downloadedFiles.last, startsWith('Nirmanakaya_LabReport_'));

      await tester.tap(find.text('Share'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(sharedFiles.length, 2);
    },
  );

  testWidgets(
    'AiChatPage responds in Demo Mode on greetings with clickable TEAM Julfikar Ali email',
    (WidgetTester tester) async {
      Uri? launchedMailUri;

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: AiChatPage(
            ttsSpeakOverride: (_) {},
            emailLaunchOverride: (Uri uri) => launchedMailUri = uri,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.tap(find.byTooltip('Send message'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('currently running in Demo Mode'),
        findsOneWidget,
      );
      expect(find.text('TEAM Julfikar Ali'), findsOneWidget);
      expect(find.text('customer.uspvt.help24.7@gmail.com'), findsOneWidget);

      await tester.tap(find.text('customer.uspvt.help24.7@gmail.com'));
      await tester.pumpAndSettle();

      expect(launchedMailUri, isNotNull);
      expect(launchedMailUri?.scheme, 'mailto');
      expect(launchedMailUri?.path, 'customer.uspvt.help24.7@gmail.com');
    },
  );

  testWidgets(
    'ConsultDoctorPage voice mic listens inline, animates, and filters doctors',
    (WidgetTester tester) async {
      VoidCallback? finishListening;

      await tester.pumpWidget(
        MaterialApp(
          home: ConsultDoctorPage(
            skipAutoLocationForTest: true,
            voiceListenOverride:
                ({
                  required ValueChanged<String> onTranscript,
                  required VoidCallback onCompleted,
                  required VoidCallback onUnavailable,
                }) async {
                  finishListening = onCompleted;
                  Future<void>.delayed(const Duration(milliseconds: 20), () {
                    onTranscript('Cardiologist');
                  });
                },
          ),
        ),
      );

      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
      await tester.tap(find.byTooltip('Voice Search'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));

      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      expect(find.text('Listening... Speak now'), findsOneWidget);
      expect(find.text('Cardiologist'), findsWidgets);
      expect(find.text('Dr. Subhajit Sen'), findsOneWidget);

      finishListening?.call();
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
      expect(find.text('Dr. Subhajit Sen'), findsOneWidget);
    },
  );
}
