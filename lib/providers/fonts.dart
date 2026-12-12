import 'dart:convert';
import 'dart:io';

import 'package:lingoshelf/providers/font_list.dart';
import 'package:lingoshelf/utils/get_path/get_base_path.dart';
import 'package:lingoshelf/utils/get_path/get_temp_dir.dart';
import 'package:lingoshelf/service/reading_fonts.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fonts.g.dart';
part 'fonts.freezed.dart';

const String fontBaseUrl = 'https://fonts.anxcye.com/';
const String fontManifestUrl = '${fontBaseUrl}fonts-manifest.json';

@freezed
abstract class LicenseModel with _$LicenseModel {
  const factory LicenseModel({
    required String name,
    required String url,
  }) = _LicenseModel;

  factory LicenseModel.fromJson(Map<String, dynamic> json) =>
      _$LicenseModelFromJson(json);
}

@freezed
abstract class RemoteFontModel with _$RemoteFontModel {
  const factory RemoteFontModel({
    required String id,
    required String name,
    required List<String> files,
    required int size,
    required String preview,
    required String desc,
    required String official,
    required LicenseModel license,
  }) = _RemoteFontModel;

  factory RemoteFontModel.fromJson(Map<String, dynamic> json) =>
      _$RemoteFontModelFromJson(json);
}

enum DownloadStatus {
  none,
  downloading,
  paused,
  completed,
  failed,
}

@freezed
abstract class FontDownloadState with _$FontDownloadState {
  const factory FontDownloadState({
    required String fontId,
    required String filePath,
    required DownloadStatus status,
    @Default(0.0) double progress,
    String? error,
    CancelToken? cancelToken,
  }) = _FontDownloadState;
}

@Riverpod(keepAlive: true)
class Fonts extends _$Fonts {
  final Dio dio = Dio();

  @override
  Future<List<RemoteFontModel>> build() async {
    final response = await http.get(Uri.parse(fontManifestUrl));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => RemoteFontModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load fonts manifest');
    }
  }
}

@Riverpod(keepAlive: true)
class FontDownloads extends _$FontDownloads {
  @override
  Map<String, FontDownloadState> build() {
    return {};
  }

  Future<void> startDownload(RemoteFontModel font) async {
    final fontId = font.id;
    if (state[fontId]?.status == DownloadStatus.downloading) return;
    final pick = readingFonts.where((f) => f.id == fontId).firstOrNull;
    final tempDir = await getAnxTempDir();
    final fontDir = getFontDir();
    final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 45)));

    if (!fontDir.existsSync()) {
      fontDir.createSync(recursive: true);
    }

    for (final filePath in font.files) {
      final fileName = filePath.split('/').last;
      final tempFilePath =
          '${tempDir.path}/${DateTime.now().microsecondsSinceEpoch}-$fileName';
      final finalFilePath = '${fontDir.path}${Platform.pathSeparator}$fileName';

      final knownFileSize = font.size;

      final cancelToken = CancelToken();

      state = {
        ...state,
        fontId: FontDownloadState(
          fontId: fontId,
          filePath: filePath,
          status: DownloadStatus.downloading,
          progress: 0.0,
          cancelToken: cancelToken,
        )
      };

      try {
        Future<void> fetch(String url) async {
          await dio.download(
            url,
            tempFilePath,
            cancelToken: cancelToken,
            options: Options(
              headers: {
                HttpHeaders.acceptEncodingHeader: 'identity',
              },
            ),
            lengthHeader: 'Content-Length',
            onReceiveProgress: (received, total) {
              if (total == -1) {
                total = knownFileSize;
              }

              if (total > 0 && !cancelToken.isCancelled) {
                final progress = (received / total).clamp(0.0, 1.0);
                state = {
                  ...state,
                  fontId: state[fontId]!.copyWith(progress: progress)
                };
              }
            },
          );
        }

        final tempFile = File(tempFilePath);
        if (pick != null) {
          if (fileName != pick.fileName)
            throw const FormatException('Invalid font path');
          try {
            await fetch(pick.url);
          } on DioException {
            if (cancelToken.isCancelled) return;
            await fetch(pick.mirror);
          }
          if (!await pick.verify(tempFile))
            throw const FormatException('Font verification failed');
        } else {
          await fetch('$fontBaseUrl$filePath');
        }
        if (cancelToken.isCancelled) return;
        await tempFile.copy(finalFilePath);
        state = {
          ...state,
          fontId: state[fontId]!
              .copyWith(status: DownloadStatus.completed, progress: 1.0)
        };
        ref.invalidate(fontListProvider);
      } catch (e) {
        if (cancelToken.isCancelled) {
          return;
        }

        state = {
          ...state,
          fontId: state[fontId]!.copyWith(
            status: DownloadStatus.failed,
            error: e.toString(),
          )
        };
        return;
      } finally {
        final temp = File(tempFilePath);
        if (await temp.exists()) await temp.delete();
      }
    }
  }

  void pauseDownload(String fontId) {
    final download = state[fontId];
    if (download != null && download.status == DownloadStatus.downloading) {
      download.cancelToken?.cancel('Download paused');
      state = {
        ...state,
        fontId: download.copyWith(status: DownloadStatus.paused)
      };
    }
  }

  void resumeDownload(RemoteFontModel font) {
    final fontId = font.id;
    final download = state[fontId];
    if (download != null && download.status == DownloadStatus.paused) {
      startDownload(font);
    }
  }

  void cancelDownload(String fontId) {
    final download = state[fontId];
    if (download != null &&
        (download.status == DownloadStatus.downloading ||
            download.status == DownloadStatus.paused)) {
      download.cancelToken?.cancel('Download canceled');
      state = {
        ...state,
        fontId: download.copyWith(status: DownloadStatus.none, progress: 0.0)
      };
    }
  }

  bool isDownloaded(String fontId, String filePath) {
    final fontDir = getFontDir();
    final fileName = filePath.split('/').last;
    final finalFilePath = '${fontDir.path}${Platform.pathSeparator}$fileName';
    return File(finalFilePath).existsSync();
  }
}
