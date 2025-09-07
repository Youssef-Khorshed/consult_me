import '../error/fauiluire.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart';
import '../services/local_services.dart';
import "package:open_filex/open_filex.dart";
import 'dart:io';
import 'package:consult_me/core/notifications/notification_file.dart';
import 'package:permission_handler/permission_handler.dart';

abstract interface class DownloadManager {
  Future<Either<Failure, String>> downloadFile(String url);
}

class DownloadManagerImpl implements DownloadManager{
  final Dio _dio = sl<Dio>();

  @override
  Future<Either<Failure, String>> downloadFile(String url) {
    return _downloadAndOpen(url);
  }

  Future<Either<Failure, String>> _downloadAndOpen(String url) async {
    final fileName = _extractFileName(url);
    final baseDir = await _resolveDownloadDirectory();
    final filePath = join(baseDir.path, fileName);
    final file = File(filePath);
    int? notificationId;
    try {
      // Ensure directory exists
      await file.parent.create(recursive: true);

      // If file already exists, open directly
      if (await file.exists()) {
        await OpenFilex.open(filePath);
        return Right(filePath);
      }

      // Prepare progress notification
      notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      final notifier = NotificationService.instance();
      await notifier.showProgressNotification(
        title: 'Downloading',
        body: basename(filePath),
        progress: 0,
        id: notificationId,
      );

      int lastProgressSent = -1;
      await _dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) async {
          if (total <= 0) return;
          final pct = (received * 100 / total).clamp(0, 100).toInt();
          if (pct != lastProgressSent) {
            lastProgressSent = pct;
            await notifier.showProgressNotification(
              title: 'Downloading',
              body: '${basename(filePath)}  $pct%',
              progress: pct.toDouble(),
              id: notificationId,
            );
          }
        },
        deleteOnError: true,
        options: Options(responseType: ResponseType.bytes, followRedirects: true),
      );

      // Dismiss notification and open file
      await notifier.dismissNotificationById(notificationId);
      await OpenFilex.open(filePath);
      return Right(filePath);
    } on DioException catch (e) {
      // Dismiss if was shown
      if (notificationId != null) {
        await NotificationService.instance().dismissNotificationById(notificationId!);
      }
      final message = e.message ?? 'Download failed';
      final code = e.response?.statusCode ?? e.type.index + 400; // fallback
      return Left(ServerFailure(message, code));
    } catch (e) {
      if (notificationId != null) {
        await NotificationService.instance().dismissNotificationById(notificationId!);
      }
      return Left(ServerFailure(e.toString(), 500));
    }
  }

  String _extractFileName(String url) {
    try {
      final uri = Uri.parse(url);
      final last = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      if (last.isNotEmpty) return last;
    } catch (_) {}
    // fallback if parsing fails
    return 'file_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<Directory> _resolveDownloadDirectory() async {
    // Default fallback
    Directory fallback = Directory(join(Directory.systemTemp.path, 'ConsultMeDownloads'));

    if (Platform.isAndroid) {
      // Try external public Downloads folder
      final androidDownloads = Directory('/storage/emulated/0/Download/ConsultMe');

      // Request storage permission best-effort
      await _ensureAndroidStoragePermission();

      try {
        await androidDownloads.create(recursive: true);
        return androidDownloads;
      } catch (_) {
        // Fall back to temp if cannot create
        await fallback.create(recursive: true);
        return fallback;
      }
    }

    // Other platforms: use a temp-based folder
    await fallback.create(recursive: true);
    return fallback;
  }

  Future<void> _ensureAndroidStoragePermission() async {
    try {
      final storage = await Permission.storage.status;
      if (!storage.isGranted) {
        await Permission.storage.request();
      }
      // For Android 11+
      final manage = await Permission.manageExternalStorage.status;
      if (!manage.isGranted) {
        await Permission.manageExternalStorage.request();
      }
    } catch (_) {
      // ignore errors, will fallback to temp dir if permission denied
    }
  }
}