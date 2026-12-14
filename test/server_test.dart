import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart';
import 'package:test/test.dart';

void main() {
  // พอร์ต 8081 (ไม่ใช่ 8080) เพื่อไม่ชนกับ server ที่อาจรันค้างใน terminal อื่น
  final port = '8081';
  final host = 'http://127.0.0.1:$port';
  late Process p;

  setUp(() async {
    p = await Process.start(
      'dart',
      ['run', 'bin/server.dart'],
      environment: {'PORT': port},
    );
    // รอจน server พิมพ์บรรทัดแรก (แปลว่าพร้อมรับ request แล้ว)
    await p.stdout.first;
  });

  tearDown(() => p.kill());

  test('GET / → JSON สถานะ ok', () async {
    final response = await get(Uri.parse('$host/'));
    expect(response.statusCode, 200);
    expect(response.headers['content-type'], contains('application/json'));
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    expect(body['status'], 'ok');
    expect(body['service'], 'test_bloc_backend');
  });

  test('POST /auth/login สำเร็จ → 200 + โปรไฟล์เต็ม + accessToken', () async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': 'admin', 'password': '1234'}),
    );
    expect(response.statusCode, 200);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    // ตรวจ "สัญญา" ที่ฝั่งแอป (User.fromJson) คาดหวังครบทุกฟิลด์
    expect(body['id'], 1);
    expect(body['username'], 'admin');
    expect(body['firstName'], 'Admin');
    expect(body['lastName'], 'User');
    expect(body['email'], 'admin@example.com');
    expect(body['image'], isA<String>());
    expect((body['accessToken'] as String), startsWith('tok_'));
  });

  test('POST /auth/login รหัสผ่านผิด → 401 + error ภาษาไทย', () async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': 'admin', 'password': 'ผิด'}),
    );
    expect(response.statusCode, 401);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    expect(body['error'], 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง');
  });

  test('POST /auth/login body ไม่ใช่ JSON → 400', () async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: 'ไม่ใช่ json',
    );
    expect(response.statusCode, 400);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    expect(body['error'], 'body ต้องเป็น JSON');
  });

  test('POST /auth/login ขาดฟิลด์ → 400', () async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': 'admin'}),
    );
    expect(response.statusCode, 400);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    expect(body['error'], 'กรุณากรอก username และ password');
  });

  test('ชื่อผู้ใช้ที่ไม่มีในระบบ → 401', () async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': 'hacker', 'password': '1234'}),
    );
    expect(response.statusCode, 401);
  });

  test('route ที่ไม่มีอยู่ → 404', () async {
    final response = await get(Uri.parse('$host/foobar'));
    expect(response.statusCode, 404);
  });
}
