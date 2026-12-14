import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test_bloc_backend/src/handlers.dart';

final _router = Router()
  ..get('/', rootHandler)
  ..post('/auth/login', loginHandler)
  ..post('/auth/update-profile', updateProfileHandler);

Future<void> main(List<String> args) async {
  final ip = InternetAddress.anyIPv4;

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler(_router.call);

  // รองรับการเปลี่ยนพอร์ตผ่านตัวแปรแวดล้อม (เช่น $env:PORT = '8081')
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await serve(handler, ip, port);
  print('Server listening on port ${server.port}');
}
