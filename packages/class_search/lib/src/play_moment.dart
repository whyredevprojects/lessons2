import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'search_source.dart';

/// Opens the class and plays it from there.
void playMoment(BuildContext context, WidgetRef ref, FoundMoment moment) {
  final FoundMoment(:lecture, :at) = moment;
  navigateToTarget(context, UserTarget.lecture(lecture.id));
  unawaited(ref.read(playbackProvider.notifier).load(lecture, startAt: at));
}
