import 'dart:io';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_screen_recording/flutter_screen_recording.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:share_plus/share_plus.dart';

class ScreenRecordController extends GetxController {
  final isRecording = false.obs;
  String? lastSavedPath;

  /// Request permissions:
  /// - microphone (if withAudio true) - we require this to start recording with audio.
  /// - storage (only requested for older devices; not blocking).
  Future<bool> _requestPermissions({required bool withAudio}) async {
    if (withAudio) {
      final micStatus = await Permission.microphone.request();
      if (!micStatus.isGranted) {
        return false; // mic needed when recording audio
      }
    }

    if (Platform.isAndroid) {
      // request storage for older devices (<=Android 10). On modern Android MediaStore works without this.
      try {
        await Permission.storage.request();
      } catch (_) {}
    }

    return true;
  }

  /// Start recording (screen-only or screen+mic)
  Future<void> startRecording({bool withAudio = false}) async {
    if (isRecording.value) return;

    final ok = await _requestPermissions(withAudio: withAudio);
    if (!ok) {
      Get.snackbar('Permission', 'Please grant microphone permission to record audio.');
      return;
    }

    final videoName = 'screen_${DateTime.now().millisecondsSinceEpoch}';

    try {
      // plugin sometimes exposes sync or async API; handle either by wrapping in Future.value().
      final dynamic startedRaw = withAudio
          ? FlutterScreenRecording.startRecordScreenAndAudio(videoName)
          : FlutterScreenRecording.startRecordScreen(videoName);

      final bool started = await Future.value(startedRaw);

      if (started) {
        isRecording.value = true;
        Get.snackbar('Recording', 'Started recording');
      } else {
        Get.snackbar('Recording', 'Could not start recording');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  /// Stop recording, save to gallery and update lastSavedPath.
  Future<void> stopRecording() async {
    if (!isRecording.value) return;

    try {
      // stopRecordScreen may be a sync getter or Future; handle both.
      final dynamic stopRaw = FlutterScreenRecording.stopRecordScreen;
      final String path = await Future.value(stopRaw);

      isRecording.value = false;
      lastSavedPath = path;

      // Try to save to gallery using gallery_saver_plus
      try {
        final bool? saved = await GallerySaver.saveVideo(path, albumName: 'ScreenRecords', toDcim: true);
        if (saved == true) {
          Get.snackbar('Saved', 'Video saved to gallery');
        } else {
          Get.snackbar('Saved', 'Recording saved at path:\n$path (gallery save failed)');
        }
      } catch (e) {
        Get.snackbar('Saved', 'Recording saved at path:\n$path\n(gallery save error: $e)');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  /// Share the last saved recording (if exists)
  Future<void> shareLastRecording() async {
    final path = lastSavedPath;
    if (path == null) {
      Get.snackbar('Share', 'No recording found to share');
      return;
    }
    try {
      // share_plus: share files
      await Share.shareFiles([path], text: 'My screen recording');
    } catch (e) {
      Get.snackbar('Share Error', e.toString());
    }
  }
}
