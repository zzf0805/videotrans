import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:videotrans/models/video_job.dart';

void main() {
  test('a size mismatch alone requires transcoding, even at 720 lines', () {
    final job = VideoJob(File('video.mp4'))..moovStatus = MoovStatus.ok;
    for (final (width, height) in [
      (1920, 1080),
      (640, 360),
      (960, 720),
      (1280, 800),
      (720, 1280),
    ]) {
      job.videoWidth = width;
      job.videoHeight = height;
      expect(job.canConvert, isTrue, reason: job.resolutionText);
      expect(job.needsMainConvert, isTrue, reason: job.resolutionText);
    }
  });

  test('only upright 720p qualifies for a faststart-only remux', () {
    final job = VideoJob(File('video.mov'))
      ..videoWidth = 1280
      ..videoHeight = 720
      ..moovStatus = MoovStatus.ok;
    expect(job.needsFix, isFalse);

    job.moovStatus = MoovStatus.bad;
    expect(job.canConvert, isTrue);
    expect(job.needsMainConvert, isFalse);

    job.videoRotation = -90;
    expect(job.needsMainConvert, isTrue);
  });
}
