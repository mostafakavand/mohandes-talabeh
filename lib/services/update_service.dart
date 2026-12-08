import 'dart:convert';
import 'dart:io';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class AppVersionInfo {
  AppVersionInfo._();
  static const String version = '1.2.0';
  static const String repoOwner = 'mostafakavand';
  static const String repoName = 'mohandes-talabeh';
}

class UpdateCheckResult {
  final bool success;
  final bool hasUpdate;
  final String currentVersion;
  final String? latestVersion;
  final String? releaseNotes;
  final String? downloadUrl;
  final String? assetName;
  final int? assetSizeBytes;
  final String? errorMessage;

  const UpdateCheckResult({
    required this.success,
    required this.hasUpdate,
    required this.currentVersion,
    this.latestVersion,
    this.releaseNotes,
    this.downloadUrl,
    this.assetName,
    this.assetSizeBytes,
    this.errorMessage,
  });
}

class UpdateService {
  UpdateService._();
  static final UpdateService instance = UpdateService._();

  static List<int> _parseSemver(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^v', caseSensitive: false), '');
    final mainPart = cleaned.split('+').first.split('-').first;
    final parts = mainPart.split('.');
    return List.generate(3, (i) {
      if (i >= parts.length) return 0;
      return int.tryParse(parts[i]) ?? 0;
    });
  }

  static bool isNewerVersion(String candidate, String current) {
    final a = _parseSemver(candidate);
    final b = _parseSemver(current);
    for (var i = 0; i < 3; i++) {
      if (a[i] > b[i]) return true;
      if (a[i] < b[i]) return false;
    }
    return false;
  }

  Future<bool> _is64BitArm() async {
    try {
      final res = await Process.run('uname', ['-m']);
      final arch = res.stdout.toString().toLowerCase();
      if (arch.contains('aarch64') || arch.contains('arm64')) {
        return true;
      }
      if (arch.contains('armv7') || arch.contains('armeabi')) {
        return false;
      }
    } catch (_) {}
    return !Platform.version.toLowerCase().contains('arm_');
  }

  Future<UpdateCheckResult> checkForUpdates() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final uri = Uri.parse(
        'https://api.github.com/repos/${AppVersionInfo.repoOwner}/${AppVersionInfo.repoName}/releases/latest',
      );
      final request = await client.getUrl(uri);
      request.headers.set('Accept', 'application/vnd.github+json');
      request.headers.set('User-Agent', 'MohandesTalabeh-App/${AppVersionInfo.version}');

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == 404) {
        return const UpdateCheckResult(
          success: true,
          hasUpdate: false,
          currentVersion: AppVersionInfo.version,
          latestVersion: AppVersionInfo.version,
        );
      }

      if (response.statusCode != 200) {
        return const UpdateCheckResult(
          success: false,
          hasUpdate: false,
          currentVersion: AppVersionInfo.version,
          errorMessage: 'امکان دریافت اطلاعات بروزرسانی از گیت‌هاب وجود نداشت.',
        );
      }

      final data = jsonDecode(body) as Map<String, dynamic>;
      final tagName = (data['tag_name'] as String?) ?? '';
      final latestClean = tagName.replaceFirst(RegExp(r'^v', caseSensitive: false), '');
      final notes = (data['body'] as String?)?.trim() ?? '';
      final assets = (data['assets'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();

      final preferArm64 = await _is64BitArm();
      Map<String, dynamic>? chosen;
      for (final asset in assets) {
        final name = ((asset['name'] as String?) ?? '').toLowerCase();
        if (!name.endsWith('.apk')) continue;
        if (preferArm64 && name.contains('arm64')) {
          chosen = asset;
          break;
        }
        if (!preferArm64 && name.contains('armeabi-v7a')) {
          chosen = asset;
          break;
        }
      }
      chosen ??= assets.cast<Map<String, dynamic>?>().firstWhere(
            (a) => ((a?['name'] as String?) ?? '').toLowerCase().endsWith('.apk'),
            orElse: () => null,
          );

      final newer =
          latestClean.isNotEmpty && isNewerVersion(latestClean, AppVersionInfo.version);

      return UpdateCheckResult(
        success: true,
        hasUpdate: newer && chosen != null,
        currentVersion: AppVersionInfo.version,
        latestVersion: latestClean.isEmpty ? AppVersionInfo.version : latestClean,
        releaseNotes: notes,
        downloadUrl: chosen?['browser_download_url'] as String?,
        assetName: chosen?['name'] as String?,
        assetSizeBytes: chosen?['size'] as int?,
      );
    } on SocketException {
      return const UpdateCheckResult(
        success: false,
        hasUpdate: false,
        currentVersion: AppVersionInfo.version,
        errorMessage: 'اتصال اینترنت برقرار نیست. لطفاً اینترنت خود را بررسی کنید.',
      );
    } catch (e) {
      return UpdateCheckResult(
        success: false,
        hasUpdate: false,
        currentVersion: AppVersionInfo.version,
        errorMessage: 'خطا در بررسی بروزرسانی: $e',
      );
    } finally {
      client.close();
    }
  }

  Future<({bool ok, String message})> downloadAndInstallApk({
    required String url,
    required String fileName,
    required void Function(double progress) onProgress,
  }) async {
    if (Platform.isAndroid) {
      final installStatus = await Permission.requestInstallPackages.status;
      if (installStatus.isDenied) {
        final req = await Permission.requestInstallPackages.request();
        if (!req.isGranted) {
          return (
            ok: false,
            message:
                'لطفاً در تنظیمات گوشی اجازه نصب برنامه از این منبع را بدهید و دوباره امتحان کنید.',
          );
        }
      }
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 25);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set('User-Agent', 'MohandesTalabeh-App/${AppVersionInfo.version}');
      final response = await request.close();
      if (response.statusCode != 200) {
        return (
          ok: false,
          message: 'دانلود فایل بروزرسانی ناموفق بود (کد ${response.statusCode}).',
        );
      }

      final total = response.contentLength;
      final dir = await getTemporaryDirectory();
      final outFile = File(p.join(dir.path, fileName));
      final sink = outFile.openWrite();

      var received = 0;
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          onProgress((received / total).clamp(0.0, 1.0));
        }
      }
      await sink.close();
      onProgress(1.0);

      final result = await OpenFilex.open(
        outFile.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done) {
        return (
          ok: false,
          message: 'فایل دانلود شد اما باز کردن نصب‌کننده ناموفق بود: ${result.message}',
        );
      }
      return (ok: true, message: 'فایل نصب نسخه جدید باز شد.');
    } catch (e) {
      return (ok: false, message: 'خطا در دانلود یا نصب بروزرسانی: $e');
    } finally {
      client.close();
    }
  }
}
