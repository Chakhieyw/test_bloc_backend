import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:test_bloc_backend/src/users_db.dart';

/// POST /auth/login
/// body: {username, password}
/// → 200: โปรไฟล์เต็ม + accessToken | 400: ข้อมูลไม่ครบ/body พัง | 401: รหัสผ่านผิด
Future<Response> loginHandler(Request request) async {
  final Map<String, dynamic> body;
  try {
    body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  } catch (e) {
    return json({'error': 'body ต้องเป็น JSON'}, 400);
  }

  final username = body['username'] as String?;
  final password = body['password'] as String?;

  if (username == null || password == null || username.isEmpty) {
    return json({'error': 'กรุณากรอก username และ password'}, 400);
  }

  // จำลองเวลาประมวลผล (เหมือน server จริงที่ต้อง query ฐานข้อมูล)
  await Future<void>.delayed(const Duration(milliseconds: 300));

  final user = usersDb[username];
  if (user == null || user['password'] != password) {
    return json({'error': 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง'}, 401);
  }

  return userResponse(user, username);
}

/// POST /auth/update-profile
/// body: {username, firstName?, lastName?, email?} — แก้เฉพาะฟิลด์ที่ส่งมา
/// → 200: โปรไฟล์ล่าสุด | 400: body/ข้อมูลไม่ถูกต้อง | 404: ไม่พบผู้ใช้
Future<Response> updateProfileHandler(Request request) async {
  final Map<String, dynamic> body;
  try {
    body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  } catch (e) {
    return json({'error': 'body ต้องเป็น JSON'}, 400);
  }

  final username = body['username'] as String?;
  final firstName = body['firstName'] as String?;
  final lastName = body['lastName'] as String?;
  final email = body['email'] as String?;

  if (username == null || username.isEmpty) {
    return json({'error': 'ต้องระบุ username'}, 400);
  }

  final user = usersDb[username];
  if (user == null) {
    return json({'error': 'ไม่พบผู้ใช้'}, 404);
  }

  // validate ที่ server เสมอ — ห้ามเชื่อผู้เรียก (แอปตรวจแล้วก็ตาม)
  if (email != null && email.isNotEmpty && !email.contains('@')) {
    return json({'error': 'email ไม่ถูกต้อง'}, 400);
  }

  // partial update — ส่งมาแก้เท่านั้น (แนวคิดเดียวกับ copyWith ฝั่งแอป)
  if (firstName != null && firstName.isNotEmpty) user['firstName'] = firstName;
  if (lastName != null && lastName.isNotEmpty) user['lastName'] = lastName;
  if (email != null && email.isNotEmpty) user['email'] = email;

  await Future<void>.delayed(const Duration(milliseconds: 300));

  return userResponse(user, username);
}

/// GET /
/// ใช้ตรวจว่า server มีชีวิต (health check)
Response rootHandler(Request request) {
  return json({'status': 'ok', 'service': 'test_bloc_backend'});
}
