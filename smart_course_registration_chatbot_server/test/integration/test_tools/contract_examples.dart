import 'dart:convert';
import 'dart:io';

/// Xuat response that tu RPC test khi can ban giao; khong ghi file luc test thuong.
Future<void> saveContractExample(String name, Object response) async {
  final path = Platform.environment['P1_EXAMPLE_DIR'];
  if (path == null) return;
  final directory = await Directory(path).create(recursive: true);
  await File('${directory.path}/$name.json').writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(response)}\n',
  );
}
