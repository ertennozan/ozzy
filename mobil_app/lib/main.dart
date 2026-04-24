import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_core/shared_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MobilApp());
}

class MobilApp extends StatelessWidget {
  const MobilApp({super.key});

  @override
  Widget build(BuildContext context) {
    final BaseService service = BaseService();

    return MaterialApp(
      title: 'Mobil Uygulama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text("Mobil Uygulama")),
        body: Center(
          child: StreamBuilder(
            stream: service.getAppSettings(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }
              if (!snapshot.hasData || snapshot.data?.data() == null) {
                return const Text("Web panelinden başlık bekleniyor...");
              }
              
              var data = snapshot.data!.data() as Map<String, dynamic>;
              return Text(
                data['app_title'] ?? "Başlık Yok",
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              );
            },
          ),
        ),
      ),
    );
  }
}