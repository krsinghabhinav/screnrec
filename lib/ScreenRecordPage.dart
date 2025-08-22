import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screen_record_controller.dart';

class ScreenRecordPage extends StatelessWidget {
  const ScreenRecordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ScreenRecordController());
    return Scaffold(
      appBar: AppBar(title: const Text('Screen Recorder (Android)')),
      body: Center(
        child: Obx(() {
          final recording = c.isRecording.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.fiber_manual_record),
                label: const Text('Start (screen + mic)'),
                onPressed: recording ? null : () => c.startRecording(withAudio: true),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.videocam),
                label: const Text('Start (screen only)'),
                onPressed: recording ? null : () => c.startRecording(withAudio: false),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.stop),
                label: const Text('Stop'),
                onPressed: recording ? () => c.stopRecording() : null,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Share Last'),
                onPressed: c.lastSavedPath == null ? null : () => c.shareLastRecording(),
              ),
              const SizedBox(height: 20),
              if (c.lastSavedPath != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SelectableText('Saved at: ${c.lastSavedPath}'),
                ),
            ],
          );
        }),
      ),
    );
  }
}
