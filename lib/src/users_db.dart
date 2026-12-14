import 'dart:convert';

import 'package:shelf/shelf.dart';

/// "ฐานข้อมูล" ผู้ใช้ในหน่วยความจำ (username → โปรไฟล์ + รหัสผ่าน)
///
/// หมายเหตุ: ข้อมูลหายเมื่อ server restart — เวอร์ชันจริงจะเปลี่ยนเป็น
/// ฐานข้อมูลจริง (PostgreSQL/SQLite) ในอนาคต
final usersDb = <String, Map<String, dynamic>>{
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

/// ตัวช่วย: สร้าง Response JSON (กันเขียน header ซ้ำ ๆ)
/// เรียกแบบ `_json(data)` = 200, หรือ `_json(data, 404)` = status อื่น
Response json(Object data, [int status = 200]) => Response(
      status,
      body: jsonEncode(data),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
    );

/// โครงการตอบกลับที่ "เหมือนกันทุก endpoint" — API Contract ของเรา:
/// { id, username, firstName, lastName, email, image, accessToken }
Response userResponse(Map<String, dynamic> user, String username) => json({
      'id': user['id'],
      'username': username,
      'firstName': user['firstName'],
      'lastName': user['lastName'],
      'email': user['email'],
      'image': 'https://dummyjson.com/icon/$username/128',
      'accessToken': 'tok_${DateTime.now().millisecondsSinceEpoch}_$username',
    });
