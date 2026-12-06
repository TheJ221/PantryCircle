import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pantry_circle/views/theme/app_colors.dart';
import 'package:pantry_circle/views/theme/chunky_box.dart';

void main() {
  // A FLAT CARD: WHITE, 2 PX INK OUTLINE, NO SHADOW
  test('flat chunky box has an outline and no shadow', () {
    final box = chunkyBox();

    expect(box.color, AppColors.surface);
    expect(box.border, Border.all(color: AppColors.inkPrimary, width: 2));
    expect(box.boxShadow, isEmpty);
  });

  // A FLOATING CARD: ONE HARD SHADOW, 4 PX DOWN, NO BLUR
  test('floating chunky box has one hard shadow', () {
    final box = chunkyBox(floating: true);

    expect(box.boxShadow, hasLength(1));
    expect(box.boxShadow!.first.offset, const Offset(0, 4));
    expect(box.boxShadow!.first.blurRadius, 0);
  });
}
