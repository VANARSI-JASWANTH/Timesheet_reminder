import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings settings =
      InitializationSettings(android: androidSettings);

  await notificationsPlugin.initialize(settings);

  await notificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  runApp(const TimesheetReminderApp());
}

class TimesheetReminderApp extends StatelessWidget {
  const TimesheetReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Timesheet Reminder',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TimeOfDay selectedTime = const TimeOfDay(hour: 17, minute: 0);
  bool reminderEnabled = true;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      selectedTime = TimeOfDay(
        hour: prefs.getInt('hour') ?? 17,
        minute: prefs.getInt('minute') ?? 0,
      );

      reminderEnabled = prefs.getBool('enabled') ?? true;
    });
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('hour', selectedTime.hour);
    await prefs.setInt('minute', selectedTime.minute);
    await prefs.setBool('enabled', reminderEnabled);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings Saved Successfully'),
      ),
    );
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Future<void> showTestNotification() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Test Notification Sent"),
      ),
    );

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'timesheet_channel',
      'Timesheet Reminder',
      channelDescription: 'Timesheet reminder notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await notificationsPlugin.show(
      0,
      'Timesheet Reminder',
      'This is a test notification!',
      details,
    );
  }

Future<void> openTimesheet() async {
  final Uri url = Uri.parse(
    "https://www.ultimatix.net"
  );

  await launchUrl(
    url,
    mode: LaunchMode.externalApplication,
  );
}
  

  @override
  Widget build(BuildContext context) {
    final formattedTime =
        "${selectedTime.hourOfPeriod == 0 ? 12 : selectedTime.hourOfPeriod}:${selectedTime.minute.toString().padLeft(2, '0')} ${selectedTime.period == DayPeriod.am ? 'AM' : 'PM'}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Timesheet Reminder"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.alarm,
              size: 90,
            ),

            const SizedBox(height: 20),

            const Text(
              "Weekday Timesheet Reminder",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 40),

            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text("Reminder Time"),
                subtitle: Text(formattedTime),
                trailing: ElevatedButton(
                  onPressed: pickTime,
                  child: const Text("Change"),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SwitchListTile(
              title: const Text("Enable Reminder"),
              subtitle: const Text("Monday - Friday"),
              value: reminderEnabled,
              onChanged: (value) {
                setState(() {
                  reminderEnabled = value;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveSettings,
                child: const Text(
                  "Save Settings",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                onPressed: showTestNotification,
                child: const Text(
                  "Test Alarm",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: openTimesheet,
                child: const Text(
                  "Open Timesheet",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}