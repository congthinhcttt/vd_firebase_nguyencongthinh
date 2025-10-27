import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GitHub Auth Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthPage(),
    );
  }
}

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  Future<void> _signInWithGitHub(BuildContext context) async {
    const clientId = 'Ov23liRdSc1EwDSY10dQ';
    const clientSecret = 'a193a9cdef9927c02d87bd3a8a6a0ad14db7e1fc';
    const redirectUrl = 'https://flutter-firebase-95751.firebaseapp.com/__/auth/handler';

    // B1: Mở trang đăng nhập GitHub
    final result = await FlutterWebAuth2.authenticate(
      url: "https://github.com/login/oauth/authorize?client_id=$clientId&scope=read:user%20user:email",
      callbackUrlScheme: "https",
    );

    // B2: Lấy mã code trả về từ GitHub
    final code = Uri.parse(result).queryParameters['code'];

    // B3: Gửi code để đổi lấy access_token
    final response = await http.post(
      Uri.parse("https://github.com/login/oauth/access_token"),
      headers: {'Accept': 'application/json'},
      body: {
        'client_id': clientId,
        'client_secret': clientSecret,
        'code': code,
      },
    );

    final accessToken = json.decode(response.body)['access_token'];

    // B4: Đăng nhập Firebase bằng GitHub credential
    final githubAuthCredential = GithubAuthProvider.credential(accessToken);
    await FirebaseAuth.instance.signInWithCredential(githubAuthCredential);

    // B5: Chuyển sang màn hình chat
    // ignore: use_build_context_synchronously
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ChatScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signInAnonymously();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                );
              },
              child: const Text('Đăng nhập ẩn danh'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _signInWithGitHub(context),
              child: const Text('Đăng nhập tài khoản GitHub'),
            ),
          ],
        ),
      ),
    );
  }
}
