import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

const String oneSignalAppId = '9453b418-5e08-4eae-adc4-72f41b44f5c0';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  OneSignal.initialize(oneSignalAppId);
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
  String status = 'Start by entering your name 👇';

  @override
  void initState() {
    super.initState();

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });
  }

  void saveUser() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      setState(() => status = "Please enter your name");
      return;
    }

    OneSignal.User.addTagWithKey("first_name", name);
    OneSignal.InAppMessages.addTrigger("first_name", name);

    setState(() {
      firstName = name;
      status = "Welcome $name 👋";
    });
  }

  Future<void> enableNotifications() async {
    final granted =
        await OneSignal.Notifications.requestPermission(true);

    setState(() {
      status = granted
          ? "Notifications enabled 🎉"
          : "Permission denied";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("OneSignal Demo"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const SizedBox(height: 20),

            // Greeting Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                  )
                ],
              ),
              child: Text(
                firstName.isEmpty
                    ? "Hi there 👋"
                    : "Hi $firstName 👋",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Input
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Enter your name",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveUser,
                child: const Text("Save & Trigger IAM"),
              ),
            ),

            const SizedBox(height: 10),

            // Push Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                onPressed: enableNotifications,
                child: const Text("Enable Notifications"),
              ),
            ),

            const SizedBox(height: 25),

            // Status
            Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}