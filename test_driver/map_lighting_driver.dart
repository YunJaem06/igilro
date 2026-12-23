import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) throw StateError('Lighting report was not returned.');
    final report = data['report'] as String;
    if (!RegExp(r'^[a-z0-9-]+$').hasMatch(report)) {
      throw const FormatException('Invalid report name.');
    }
    final directory = Directory('.dart_tool/map-lighting-$report');
    await directory.create(recursive: true);
    for (final value in data['screenshots'] as List) {
      final name = value['screenshotName'] as String;
      if (!RegExp(r'^hour-\d+$').hasMatch(name)) {
        throw const FormatException('Invalid screenshot name.');
      }
      await File('${directory.path}/$name.png')
          .writeAsBytes((value['bytes'] as List).cast<int>());
    }
    await File('${directory.path}/report.json').writeAsString(
      const JsonEncoder.withIndent('  ').convert(data['lighting']),
    );
  },
);
