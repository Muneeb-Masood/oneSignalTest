import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

const String oneSignalAppId = '9453b418-5e08-4eae-adc4-72f41b44f5c0';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Debug logs (VERY useful for client recording)
  OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

  // Initialize OneSignal
  await OneSignal.initialize(oneSignalAppId);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController nameController = TextEditingController();

  String firstName = '';
  String status = 'Enter name and test IAM + push';

  @override
  void initState() {
    super.initState();

    // Show notifications when app is open
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });

    // Listen for IAM clicks (useful for your recording)
    OneSignal.InAppMessages.addClickListener((event) {
      setState(() {
        status = "IAM Clicked → requesting permission...";
      });
    });
  }

  /// ✅ Save user + trigger IAM + add tag
  void saveUser() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      setState(() => status = "Please enter a name");
      return;
    }

    // 1. Save tag (for push personalization)
    OneSignal.User.addTagWithKey("first_name", name);

    // 2. IMPORTANT: THIS triggers IAM instantly (fix for your issue)
    OneSignal.InAppMessages.addTrigger("first_name", name);

    setState(() {
      firstName = name;
      status = "User saved + IAM triggered for: $name";
    });
  }

  /// ✅ IAM Soft Push Permission Flow
  Future<void> enableNotifications() async {
    final granted =
        await OneSignal.Notifications.requestPermission(true);

    setState(() {
      status = granted
          ? "Push permission granted"
          : "Push permission denied";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("OneSignal IAM Demo"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // Greeting (PERSONALIZATION DEMO)
            Text(
              firstName.isEmpty
                  ? "Hi there 👋"
                  : "Hi $firstName 👋",
              style: const TextStyle(fontSize: 22),
            ),

            const SizedBox(height: 20),

            // Input
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "First Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            // Save + trigger IAM
            ElevatedButton(
              onPressed: saveUser,
              child: const Text("Save Name (Trigger IAM)"),
            ),

            const SizedBox(height: 12),

            // Push permission (IAM flow requirement)
            ElevatedButton(
              onPressed: enableNotifications,
              child: const Text("Enable Notifications (IAM Flow)"),
            ),

            const SizedBox(height: 20),

            Text(
              status,
              style: const TextStyle(color: Colors.black87),
            ),

            const SizedBox(height: 20),

            const Text(
              "Flow:\n"
              "1. Enter name\n"
              "2. IAM triggers instantly\n"
              "3. Click IAM → request push permission\n"
              "4. Send push from dashboard using tag first_name",
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}