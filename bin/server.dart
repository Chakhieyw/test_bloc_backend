import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';

// "ฐานข้อมูล" ผู้ใช้: username → โปรไฟล์ + รหัสผ่าน
// (บทบาทสลับ: ตอนบทที่ 7 มันอยู่ฝั่งแอป ตอนนี้อยู่ฝั่ง server)
final _users = <String, Map<String, dynamic>>{
  'admin': {
    'password': '1234',
    'id': 1,
    'firstName': 'Admin',
    'lastName': 'User',
    'email': 'admin@example.com',
  },
  'emilys': {
    'password': 'emilyspass',
    'id': 2,
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'email': 'emily@example.com',
  },
};

/// ตัวช่วย: สร้าง Response JSON ในบรรทัดเดียว (กันเขียน header ซ้ำ ๆ)
Response _json(Object data, [int status = 200]) => Response(
  status,
  body: jsonEncode(data),
  headers: {'Content-Type': 'application/json; charset=utf-8'},
);

Future<Response> _loginHandler(Request request) async {
  // 1) อ่าน body (เป็น async เพราะ body "ไหล" เข้ามาเป็น stream)
  final Map<String, dynamic> body;
  try {
    body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  } catch (e) {
    return _json({'error': 'body ต้องเป็น JSON'}, 400);
  }

  final username = body['username'] as String?;
  final password = body['password'] as String?;

  // 2) ตรวจความครบถ้วน — เหมือน validation ใน LoginBloc ของเรา
  if (username == null || password == null || username.isEmpty) {
    return _json({'error': 'กรุณากรอก username และ password'}, 400);
  }

  // 3) จำลองเวลาประมวลผล (เหมือน Future.delayed เดิม)
  await Future<void>.delayed(const Duration(milliseconds: 300));

  // 4) ตรวจรหัสผ่าน → ไม่ตรง = 401 Unauthorized
  final user = _users[username];
  if (user == null || user['password'] != password) {
    return _json({'error': 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง'}, 401);
  }

  // 5) สำเร็จ → ออก token (เวอร์ชันจำลอง — JWT จริงเดี๋ยวต่อ)
  return _json({
    'id': user['id'],
    'username': username,
    'firstName': user['firstName'],
    'lastName': user['lastName'],
    'email': user['email'],
    'image': 'https://dummyjson.com/icon/$username/128',
    'accessToken': 'tok_${DateTime.now().millisecondsSinceEpoch}_$username',
  });
}

Future<Response> _updateProfileHandler(Request request) async {
  final Map<String, dynamic> body;
  try {
    body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  } catch (e) {
    return _json({'error': 'body ต้องเป็น JSON'}, 400);
  }
  final username = body['username'] as String?;
  final firstName = body['firstName'] as String?;
  final lastName = body['lastName'] as String?;
  final email = body['email'] as String?;

  if (username == null || username.isEmpty) {
    return _json({'error': 'ต้องระบุ username'}, 400);
  }

  final user = _users[username];
  if (user == null) {
    return _json({'error': 'ไม่พบผู้ใช้'}, 404);
  }

  if (email != null && email.isNotEmpty && !email.contains('@')) {
    return _json({'error': 'email ไม่ถูกต้อง'}, 400);
  }

  if (firstName != null && firstName.isNotEmpty) user['firstName'] = firstName;
  if (lastName != null && lastName.isNotEmpty) user['lastName'] = lastName;
  if (email != null && email.isNotEmpty) user['email'] = email;

  await Future<void>.delayed(const Duration(milliseconds: 300));

  return _json({
    'id': user['id'],
    'username': username,
    'firstName': user['firstName'],
    'lastName': user['lastName'],
    'email': user['email'],
    'image': 'https://dummyjson.com/icon/$username/128',
    'accessToken': 'tok_${DateTime.now().millisecondsSinceEpoch}_$username',
  });
}

Response _rootHandler(Request req) {
  return _json({'status': 'ok', 'service': 'test_bloc_backend'});
}

final _router = Router()
  ..get('/', _rootHandler)
  ..post('/auth/login', _loginHandler)
  ..post('/auth/update-profile', _updateProfileHandler);

Future<void> main(List<String> args) async {
  final ip = InternetAddress.anyIPv4;

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler(_router.call);

  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await serve(handler, ip, port);
  print('Server listening on port ${server.port}');
}
