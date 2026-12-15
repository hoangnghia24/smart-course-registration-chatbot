import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_view_model.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_result_card.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_results_section.dart';

import 'fixtures/f17_card_fixtures.dart';

const _capture = bool.fromEnvironment('F17_CAPTURE');
const _materialFontPath = String.fromEnvironment('F17_MATERIAL_FONT');
const _capturePrefix = String.fromEnvironment(
  'F17_CAPTURE_PREFIX',
  defaultValue: 'f17_card_refinement_v2',
);
const _boundaryKey = ValueKey('f17-review-capture');

Future<void> _saveBoundary(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundaryKey),
  );
  await tester.runAsync(() async {
    final picture = await boundary.toImage(pixelRatio: 2);
    final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    if (bytes == null) throw StateError('Screenshot encoding failed');
    final output = File('artifacts/${_capturePrefix}_$name.png');
    if (await output.exists()) {
      throw StateError('Refusing to overwrite ${output.path}');
    }
    await output.writeAsBytes(bytes.buffer.asUint8List());
  });
}

void main() {
  testWidgets('capture F17 card review fixtures when explicitly requested', (
    tester,
  ) async {
    if (!_capture) return;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);

    // Widget tests normally use Ahem; load the real icon font for the header.
    if (_materialFontPath.isNotEmpty) {
      final font = File(_materialFontPath).readAsBytesSync();
      final roboto = File(
        '${File(_materialFontPath).parent.path}/roboto-regular.ttf',
      ).readAsBytesSync();
      await tester.runAsync(() async {
        await (FontLoader(
          'MaterialIcons',
        )..addFont(Future.value(ByteData.view(font.buffer)))).load();
        await (FontLoader(
          'Roboto',
        )..addFont(Future.value(ByteData.view(roboto.buffer)))).load();
      });
    }

    final records = f17CardFixtures();
    tester.view.physicalSize = const Size(390, 1340);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RepaintBoundary(
            key: _boundaryKey,
            child: ColoredBox(
              color: const Color(0xFFF5F7FA),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: RegistrationResultsSection(
                    model: RegistrationViewModel(records, 1),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _saveBoundary(tester, 'official_list');

    for (final (name, record) in [
      ('auto_assigned', records[0]),
      ('self_registered', records[1]),
      ('improvement', records[2]),
      ('long_name', records[3]),
    ]) {
      tester.view.physicalSize = const Size(390, 900);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: RepaintBoundary(
                key: _boundaryKey,
                child: ColoredBox(
                  color: const Color(0xFFF5F7FA),
                  child: SizedBox(
                    width: 390,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: RegistrationResultCard(enrollment: record),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _saveBoundary(tester, name);
    }

    tester.view.physicalSize = const Size(390, 180);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RepaintBoundary(
            key: _boundaryKey,
            child: SharedAppHeader.academic(
              sectionTitle: 'ĐĂNG KÝ HỌC PHẦN',
              identityLine: 'Sinh viên kiểm thử',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _saveBoundary(tester, 'material_icons_header');
    addTearDown(tester.view.resetPhysicalSize);
  });
}
