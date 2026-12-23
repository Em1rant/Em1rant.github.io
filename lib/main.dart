import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// ВСТАВЬ СВОИ ДАННЫЕ ИЗ FIREBASE CONSOLE (те же, что в HTML)
const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyC5uMPZRnUW3uqXg7wLJGQXzkLAzfhLyCE",
  authDomain: "fir-mobile-develop.firebaseapp.com",
  projectId: "fir-mobile-develop",
  storageBucket: "fir-mobile-develop.firebasestorage.app",
  messagingSenderId: "871150128401",
  appId: "1:871150128401:web:921e3237f7d6daeeced0b0"
);

// ВСТАВЬ СВОЙ VAPID KEY ИЗ Project Settings -> Cloud Messaging -> Web Push certificates
const String webVapidKey = 'BMiwGPDMxC3IkSoIGpu8QKENe_Glkn_fnEHhQB0-3Ae-Vqj3JzyCH1Y6xiG-zKIb2UCbVL0JHRO6casvvL8U-Xo';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Web Firebase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB487F0)),
        useMaterial3: true,
      ),
      // Если пользователь уже вошёл — сразу открываем список, иначе — экран входа
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const ExamListScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

// --- ЭКРАН ВХОДА / РЕГИСТРАЦИИ ---
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  String? _error;
  bool _loading = false;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Вход через Google (для Flutter Web)
  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final googleProvider = GoogleAuthProvider();
      await FirebaseAuth.instance.signInWithPopup(googleProvider);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Вход через GitHub (для Flutter Web)
  Future<void> _signInWithGitHub() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final githubProvider = GithubAuthProvider();
      await FirebaseAuth.instance.signInWithPopup(githubProvider);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Вход (Firebase Auth)' : 'Регистрация'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Пароль',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isLogin ? 'Войти' : 'Зарегистрироваться'),
                  ),
                ),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin
                        ? 'Нет аккаунта? Зарегистрироваться'
                        : 'Уже есть аккаунт? Войти',
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('или'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : _signInWithGoogle,
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: const Text('Войти через Google'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : _signInWithGitHub,
                    icon: const Icon(Icons.code),
                    label: const Text('Войти через GitHub'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// --- ЭКРАН 1: Экзаменационный список + Push (FCM) ---
class ExamListScreen extends StatefulWidget {
  const ExamListScreen({super.key});

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _items = [];
  int? _selectedIndex;
  String? _fcmToken;

  @override
  void initState() {
    super.initState();
    // Слушаем пуши, когда вкладка браузера открыта
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'Уведомление';
      final body = message.notification?.body ?? '';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$title: $body')),
      );
    });
  }

  Future<void> _enablePush() async {
  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission();
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    final token = await messaging.getToken(vapidKey: webVapidKey);
    if (token != null) {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance
          .collection('fcm_tokens')
          .doc(token)
          .set({
        'token': token,
        'uid': user?.uid ?? 'anonymous',
        'email': user?.email ?? 'guest',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    setState(() => _fcmToken = token);
  }
}


  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add('$text (new)');
      _controller.clear();
      _selectedIndex = null;
    });
  }

  void _editItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add('$text (edited)');
      _controller.clear();
      _selectedIndex = null;
    });
  }

  void _deleteItem() {
    if (_selectedIndex == null || _selectedIndex! >= _items.length) return;
    setState(() {
      _items.removeAt(_selectedIndex!);
      _controller.clear();
      _selectedIndex = null;
    });
  }

  void _clearList() {
    setState(() {
      _items.clear();
      _controller.clear();
      _selectedIndex = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Список (Exam Task)'),
        actions: [
          IconButton(
            tooltip: 'Открыть FutureBuilder',
            icon: const Icon(Icons.open_in_new),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SummaryScreen(itemsSnapshot: List.from(_items)),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Кнопка включения уведомлений и показ FCM-токена
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _enablePush,
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('Включить Push'),
                ),
              ],
            ),
            if (_fcmToken != null) ...[
              const SizedBox(height: 8),
              SelectableText(
                'FCM Token: $_fcmToken',
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Введите текст',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(onPressed: _addItem, child: const Text('ADD')),
                ElevatedButton(onPressed: _editItem, child: const Text('EDIT')),
                ElevatedButton(
                  onPressed: _deleteItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade100,
                    foregroundColor: Colors.red.shade900,
                  ),
                  child: const Text('DELETE'),
                ),
                OutlinedButton(onPressed: _clearList, child: const Text('CLEAR')),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Список пуст'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final isSelected = index == _selectedIndex;
                        return Card(
                          color: isSelected ? Colors.deepPurple.shade50 : null,
                          child: ListTile(
                            title: Text(_items[index]),
                            selected: isSelected,
                            onTap: () {
                              setState(() {
                                _selectedIndex = index;
                                _controller.text = _items[index];
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- ЭКРАН 2: FutureBuilder + Navigator.pop ---
class SummaryScreen extends StatefulWidget {
  final List<String> itemsSnapshot;

  const SummaryScreen({super.key, required this.itemsSnapshot});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  late Future<List<String>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = Future.delayed(
      const Duration(seconds: 1),
      () => widget.itemsSnapshot,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Сводка (FutureBuilder)'),
      ),
      body: FutureBuilder<List<String>>(
        future: _summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }
          final loadedItems = snapshot.data ?? [];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Всего элементов в списке: ${loadedItems.length}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: loadedItems.length,
                    itemBuilder: (context, index) => ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(loadedItems[index]),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Назад'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
