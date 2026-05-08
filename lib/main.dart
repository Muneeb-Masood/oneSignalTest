import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

const String oneSignalAppId = '9453b418-5e08-4eae-adc4-72f41b44f5c0';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await OneSignal.initialize(oneSignalAppId);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OneSignal Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _nameController = TextEditingController();

  String _firstName = '';
  String _statusMessage = 'Enter your first name and enable notifications.';
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _configureOneSignal();
  }

  Future<void> _configureOneSignal() async {
    // 🔔 Push handlers
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });

    OneSignal.Notifications.addClickListener((event) {
      final title = event.notification.title ?? 'Notification';

      setState(() {
        _statusMessage = 'Opened: $title';
      });
    });

    // 🧠 IMPORTANT: In-App Message click listener (NEW requirement)
    OneSignal.InAppMessages.addClickListener((event) async {
      setState(() {
        _statusMessage = 'In-App Message Clicked → Requesting permission...';
      });

      // 👉 Soft push permission prompt (CLIENT REQUIREMENT)
      final accepted =
          await OneSignal.Notifications.requestPermission(true);

      setState(() {
        _notificationsEnabled = accepted;
        _statusMessage = accepted
            ? 'Push permission granted via IAM flow.'
            : 'Push permission denied.';
      });
    });

    // 🔐 Check permission
    final permission = await OneSignal.Notifications.permission;

    setState(() {
      _notificationsEnabled = permission;
    });
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter your first name.';
      });
      return;
    }

    // ✅ Personalization
    OneSignal.User.addTagWithKey('first_name', name);

    setState(() {
      _firstName = name;
      _statusMessage = 'Name saved & tag sent to OneSignal.';
    });
  }

  Future<void> _requestNotificationPermission() async {
    final accepted =
        await OneSignal.Notifications.requestPermission(true);

    setState(() {
      _notificationsEnabled = accepted;
      _statusMessage = accepted
          ? 'Notification permission granted.'
          : 'Notification permission denied.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OneSignal Setup Demo'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _firstName.isEmpty ? 'Hello!' : 'Hello, $_firstName!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),

            Text(
              _notificationsEnabled
                  ? 'Notifications are enabled.'
                  : 'Notifications are NOT enabled yet.',
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'First name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _saveName,
              child: const Text('Save name & send tag'),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _requestNotificationPermission,
              child: const Text('Enable notifications'),
            ),

            const SizedBox(height: 20),

            Text(
              _statusMessage,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'IAM (In-App Message) is used as a soft prompt to request push permission when user interacts with it.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}