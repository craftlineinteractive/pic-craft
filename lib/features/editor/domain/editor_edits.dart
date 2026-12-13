import 'package:flutter/foundation.dart';

import 'editor_session.dart';
import 'editor_tool_config.dart';

/// One immutable snapshot of every edit in the session.
@immutable
class EditorEdits {
  /// Creates a snapshot.
  const EditorEdits({
    required this.values,
    required this.width,
    required this.height,
    this.quarterTurns = 0,
    this.flipHorizontal = false,
    this.aspectLocked = true,
  });

  /// The snapshot an editing session starts from.
  factory EditorEdits.initial({required EditorSession session}) {
    // The percentage slider is derived from the width, so it stores nothing.
    final values = <String, double>{
      for (final subTool in EditorToolConfig.sliderSubTools)
        if (subTool.id != 'resize.percentage') subTool.id: subTool.defaultValue,
    };
    return EditorEdits(
      values: Map.unmodifiable(values),
      width: session.originalWidth,
      height: session.originalHeight,
    );
  }

  /// Slider values by sub-tool id.
  final Map<String, double> values;

  /// Output width in pixels.
  final int width;

  /// Output height in pixels.
  final int height;

  /// Clockwise quarter turns, 0 to 3.
  final int quarterTurns;

  /// True when the image is mirrored on the x axis.
  final bool flipHorizontal;

  /// True when width and height stay in proportion.
  final bool aspectLocked;

  /// Value of the slider with [id], or 0.
  double valueOf(String id) => values[id] ?? 0;

  /// Returns a copy with [id] set to [value].
  EditorEdits withValue(String id, double value) =>
      copyWith(values: Map.unmodifiable({...values, id: value}));

  /// Returns a copy with the given fields replaced.
  EditorEdits copyWith({
    Map<String, double>? values,
    int? width,
    int? height,
    int? quarterTurns,
    bool? flipHorizontal,
    bool? aspectLocked,
  }) {
    return EditorEdits(
      values: values ?? this.values,
      width: width ?? this.width,
      height: height ?? this.height,
      quarterTurns: quarterTurns ?? this.quarterTurns,
      flipHorizontal: flipHorizontal ?? this.flipHorizontal,
      aspectLocked: aspectLocked ?? this.aspectLocked,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is EditorEdits &&
        mapEquals(other.values, values) &&
        other.width == width &&
        other.height == height &&
        other.quarterTurns == quarterTurns &&
        other.flipHorizontal == flipHorizontal &&
        other.aspectLocked == aspectLocked;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(
      values.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
    width,
    height,
    quarterTurns,
    flipHorizontal,
    aspectLocked,
  );
}
