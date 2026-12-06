import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/result.dart';
import '../../quran/domain/models/reciter.dart';
import '../domain/models/downloaded_audio_item.dart';

/// Downloads, lists, and deletes offline surah MP3 files using atomic `.part` writes.
class AudioDownloadsRepository {
  AudioDownloadsRepository({
    required this.dioClient,
    Future<String> Function()? rootDirectoryProvider,
  }) : _rootDirectoryProvider = rootDirectoryProvider ?? _defaultRootDir;

  final DioClient dioClient;
  final Future<String> Function() _rootDirectoryProvider;

  final StreamController<AudioDownloadsSnapshot> _controller =
      StreamController<AudioDownloadsSnapshot>.broadcast();
  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, ActiveDownloadTask> _active = {};
  List<DownloadedAudioItem> _items = const [];
  String? _resolvedRoot;

  static Future<String> _defaultRootDir() async {
    final docDir = await getApplicationDocumentsDirectory();
    return '${docDir.path}/ward_audio';
  }

  Stream<AudioDownloadsSnapshot> get stream => _controller.stream;
  AudioDownloadsSnapshot get currentSnapshot => AudioDownloadsSnapshot(
        items: _items,
        active: Map.unmodifiable(_active),
      );

  Future<String> _getRootPath() async {
    if (_resolvedRoot != null) return _resolvedRoot!;
    final path = await _rootDirectoryProvider();
    final dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _resolvedRoot = path;
    return path;
  }

  String _fileName(int surahNumber) =>
      '${surahNumber.toString().padLeft(3, '0')}.mp3';

  Future<String> filePathFor(String reciterId, int surahNumber) async {
    final root = await _getRootPath();
    return '$root/$reciterId/${_fileName(surahNumber)}';
  }

  /// Returns the local `.mp3` path if already downloaded and non-empty, else `null`.
  Future<String?> resolveLocalAudioPath(
    String reciterId,
    int surahNumber,
  ) async {
    final path = await filePathFor(reciterId, surahNumber);
    final file = File(path);
    if (await file.exists() && await file.length() > 0) {
      return path;
    }
    return null;
  }

  Future<List<DownloadedAudioItem>> refreshList() async {
    final root = await _getRootPath();
    final rootDir = Directory(root);
    final found = <DownloadedAudioItem>[];
    if (await rootDir.exists()) {
      await for (final reciterEntity in rootDir.list(followLinks: false)) {
        if (reciterEntity is! Directory) continue;
        final reciterId = _basename(reciterEntity.path);
        await for (final entity in reciterEntity.list(followLinks: false)) {
          if (entity is! File) continue;
          final name = _basename(entity.path);
          if (!name.endsWith('.mp3')) continue;
          final surahNum = int.tryParse(name.replaceAll('.mp3', ''));
          if (surahNum == null || surahNum < 1 || surahNum > 114) continue;
          final stat = await entity.stat();
          if (stat.size <= 0) continue;
          found.add(
            DownloadedAudioItem(
              reciterId: reciterId,
              surahNumber: surahNum,
              filePath: entity.path,
              bytes: stat.size,
              modifiedAt: stat.modified,
            ),
          );
        }
      }
    }
    found.sort((a, b) {
      final recCmp = a.reciterId.compareTo(b.reciterId);
      if (recCmp != 0) return recCmp;
      return a.surahNumber.compareTo(b.surahNumber);
    });
    _items = List<DownloadedAudioItem>.unmodifiable(found);
    _emit();
    return _items;
  }

  Future<Result<DownloadedAudioItem>> downloadSurah(
    String reciterId,
    int surahNumber,
  ) async {
    final key = '$reciterId:$surahNumber';
    if (_active.containsKey(key)) {
      return const Failure(AppStrings.downloadStartedToast);
    }

    final targetPath = await filePathFor(reciterId, surahNumber);
    final targetFile = File(targetPath);
    if (!await targetFile.parent.exists()) {
      await targetFile.parent.create(recursive: true);
    }
    final partPath = '$targetPath.part';
    final partFile = File(partPath);
    if (await partFile.exists()) {
      await partFile.delete();
    }

    final reciter = Reciter.byId(reciterId);
    final url = reciter.surahAudioUrl(surahNumber);
    final cancelToken = CancelToken();
    _cancelTokens[key] = cancelToken;
    _active[key] = ActiveDownloadTask(
      reciterId: reciterId,
      surahNumber: surahNumber,
    );
    _emit();

    try {
      await dioClient.raw.download(
        url,
        partPath,
        cancelToken: cancelToken,
        deleteOnError: true,
        options: Options(receiveTimeout: const Duration(minutes: 5)),
        onReceiveProgress: (received, total) {
          if (!_active.containsKey(key)) return;
          _active[key] = ActiveDownloadTask(
            reciterId: reciterId,
            surahNumber: surahNumber,
            progress: total > 0 ? (received / total).clamp(0.0, 1.0) : null,
            receivedBytes: received,
            totalBytes: total > 0 ? total : 0,
          );
          _emit();
        },
      );

      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await partFile.rename(targetPath);
      final stat = await targetFile.stat();
      final item = DownloadedAudioItem(
        reciterId: reciterId,
        surahNumber: surahNumber,
        filePath: targetPath,
        bytes: stat.size,
        modifiedAt: stat.modified,
      );
      await refreshList();
      return Success(item);
    } on DioException catch (e) {
      await _cleanupPart(partFile);
      if (CancelToken.isCancel(e)) {
        return const Failure(AppStrings.downloadCancelledToast);
      }
      return const Failure(AppStrings.downloadFailedToast);
    } catch (_) {
      await _cleanupPart(partFile);
      return const Failure(AppStrings.downloadFailedToast);
    } finally {
      _cancelTokens.remove(key);
      _active.remove(key);
      _emit();
    }
  }

  void cancelDownload(String reciterId, int surahNumber) {
    final key = '$reciterId:$surahNumber';
    final token = _cancelTokens[key];
    if (token != null && !token.isCancelled) {
      token.cancel('cancelled by user');
    }
  }

  Future<void> deleteDownload(String reciterId, int surahNumber) async {
    final path = await filePathFor(reciterId, surahNumber);
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
    await refreshList();
  }

  Future<void> _cleanupPart(File partFile) async {
    try {
      if (await partFile.exists()) {
        await partFile.delete();
      }
    } catch (_) {}
  }

  String _basename(String path) {
    final sep = path.replaceAll('\\', '/').split('/');
    return sep.isEmpty ? path : sep.last;
  }

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(currentSnapshot);
    }
  }

  Future<void> dispose() async {
    for (final token in _cancelTokens.values) {
      if (!token.isCancelled) token.cancel();
    }
    _cancelTokens.clear();
    await _controller.close();
  }
}
