import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/web/routes/app_config_route.dart';
import 'src/web/routes/root.dart';
import 'src/web/app_health_route.dart';
import 'src/services/ai/ai_service.dart';
import 'src/services/ai/rag_service.dart';
import 'src/services/seed/app_seed.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod and connect it with your generated code.
  final pod = Serverpod(args, Protocol(), Endpoints());
  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      ServerSideSessionsConfigFromPasswords(
        defaultSessionLifetime: Duration(days: 14),
        defaultSessionInactivityTimeout: Duration(days: 7),
      ),
    ],
    identityProviderBuilders: [
      EmailIdpConfigFromPasswords(),
    ],
    authUsersConfig: AuthUsersConfig(
      onBeforeAuthUserCreated:
          (
            session,
            scopes,
            blocked, {
            required transaction,
          }) {
            return (scopes: <Scope>{}, blocked: true);
          },
    ),
  );
  // Setup a default page at the web root.
  // These are used by the default page.
  pod.webServer.addRoute(RootRoute(), '/');
  pod.webServer.addRoute(RootRoute(), '/index.html');

  // Serve all files in the web/static relative directory under /.
  // These are used by the default web page.
  final root = Directory(Uri(path: 'web/static').toFilePath());
  pod.webServer.addRoute(StaticRoute.directory(root));
  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/app/assets/assets/config.json',
  );
  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under the /app path.
    pod.webServer.addRoute(
      FlutterRoute(
        Directory(
          Uri(path: 'web/app').toFilePath(),
        ),
      ),
      '/app',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    pod.webServer.addRoute(
      StaticRoute.file(
        File(
          Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
        ),
      ),
      '/app/**',
    );
  }
  pod.webServer.addRoute(
    AppHealthRoute(),
    '/health',
  );
  // Start the server and apply pending schema migrations BEFORE demo seeding.
  await pod.start();

  // Nạp sẵn dữ liệu RAG và model Ollama ở nền để câu hỏi đầu tiên không phải
  // chờ đọc file embedding và nạp model vào GPU (~10 giây).
  unawaited(_warmUpChatbot());

  // Sample data (docs/pdf_curriculum_database.md) after migrations: on by default in
  // development, opt-in with SEED_DATA=true in staging/production.
  if (AppSeed.isEnabled(pod.runMode, Platform.environment['SEED_DATA'])) {
    final session = await pod.createSession();
    try {
      await AppSeed.run(session, pod.runMode);
    } finally {
      await session.close();
    }
  } else if (Platform.environment['SEED_GRADE_LOAD']?.trim().toLowerCase() ==
      'true') {
    // Chi nap lop dong sinh vien de test nhap diem (khong chay seed chinh).
    final session = await pod.createSession();
    try {
      await AppSeed.runGradeLoadOnly(session);
    } finally {
      await session.close();
    }
  }
}

Future<void> _warmUpChatbot() async {
  final stopwatch = Stopwatch()..start();
  try {
    await RagService.instance().warmUp();
    await AiService.instance.warmUp();
    stdout.writeln(
      '[Chatbot] Warm-up xong sau ${stopwatch.elapsedMilliseconds} ms.',
    );
  } catch (error) {
    stdout.writeln('[Chatbot] Warm-up thất bại, bỏ qua: $error');
  }
}
