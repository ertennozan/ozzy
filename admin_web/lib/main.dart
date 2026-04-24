import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_core/shared_core.dart'; // Ortak paketimiz
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AdminWeb());
}

class AdminWeb extends StatelessWidget {
  const AdminWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Süper Admin Paneli',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
      ),
      // Firebase auth durumunu dinleyerek yönlendirme yapıyoruz
      home: StreamBuilder(
        stream: BaseService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            return const DashboardScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}

// --- 1. GİRİŞ EKRANI (LOGIN) ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final BaseService service = BaseService();
  String errorMessage = '';
  bool isLoading = false;

  void _handleLogin() async {
    setState(() { isLoading = true; errorMessage = ''; });
    try {
      await service.login(emailController.text, passwordController.text);
    } catch (e) {
      setState(() {
        errorMessage = 'Giriş başarısız. Lütfen bilgileri kontrol edin.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1F2937), // Koyu arka plan
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(40.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.admin_panel_settings, size: 80, color: Color(0xFFE91E63)),
              const SizedBox(height: 20),
              const Text("Yönetici Girişi", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "E-posta", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Şifre", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              if (errorMessage.isNotEmpty) 
                Text(errorMessage, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F2937), foregroundColor: Colors.white),
                  child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Giriş Yap"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 2. ANA PANEL (DASHBOARD) ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 1; // Varsayılan: Modül Ayarları
  final BaseService service = BaseService();

  final List<String> _menuItems = ['Panel', 'Modül Ayarları', 'Abonelikler', 'Entegrasyon', 'Destek'];
  final List<IconData> _menuIcons = [Icons.dashboard, Icons.settings_applications, Icons.subscriptions, Icons.integration_instructions, Icons.help];

  final Map<String, bool> _moduleStates = {
    'Sans Carki': false, 'Sepette Oneri': false, 'Akilli Beden': false,
    'Flash Urunler': false, 'Whatsapp Sepet': true, 'Native Uygulama': true,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 260,
            color: const Color(0xFF1F2937),
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Text("APP BUILDER", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                const Divider(color: Colors.white24),
                Expanded(
                  child: ListView.builder(
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      bool isSel = _selectedIndex == index;
                      return ListTile(
                        leading: Icon(_menuIcons[index], color: isSel ? const Color(0xFFE91E63) : Colors.white70),
                        title: Text(_menuItems[index], style: TextStyle(color: isSel ? Colors.white : Colors.white70)),
                        onTap: () => setState(() => _selectedIndex = index),
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white),
                  title: const Text("Çıkış Yap", style: TextStyle(color: Colors.white)),
                  onTap: () => service.auth.signOut(),
                ),
              ],
            ),
          ),
          // Content Area
          Expanded(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Text(_menuItems[_selectedIndex], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      const Chip(label: Text("demoevim.com"), backgroundColor: Color(0xFFFCE4EC)),
                    ],
                  ),
                ),
                // Screen Content
                Expanded(child: _getScreen(_selectedIndex)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getScreen(int index) {
    if (index == 1) return _buildModuleSettings();
    return Center(child: Text("${_menuItems[index]} sayfası yakında...", style: const TextStyle(fontSize: 20)));
  }

  Widget _buildModuleSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Wrap(
        spacing: 20, runSpacing: 20,
        children: [
          _card("Sans Carki", "Şans Çarkı", "Müşterilerinize hediye çeki fırsatları sunun."),
          _card("Sepette Oneri", "Sepette Öneri", "Kişiselleştirilmiş ürün önerileri sunun."),
          _card("Akilli Beden", "Akıllı Beden Asistanı", "İadeleri azaltacak beden rehberi."),
          _card("Flash Urunler", "Flash Ürünler", "Süreli indirimli ürünleri listeleyin."),
          _card("Whatsapp Sepet", "Whatsapp Hatırlatma", "Sepette kalan ürünleri hatırlatın."),
          _card("Native Uygulama", "Native Uygulama", "iOS ve Android mobil uygulamanız."),
        ],
      ),
    );
  }

  Widget _card(String id, String title, String desc) {
    bool active = _moduleStates[id] ?? false;
    return Container(
      width: 350,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Switch(
                value: active,
                activeColor: const Color(0xFFE91E63),
                onChanged: (v) => setState(() => _moduleStates[id] = v),
              ),
              ElevatedButton(
                onPressed: active ? () {} : null,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F2937), foregroundColor: Colors.white),
                child: const Text("Ayarlar"),
              )
            ],
          )
        ],
      ),
    );
  }
}