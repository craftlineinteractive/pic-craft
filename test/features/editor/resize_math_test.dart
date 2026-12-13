import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/editor/application/resize_math.dart';

void main() {
  test('clamping keeps sides inside the accepted range', () {
    expect(ResizeMath.clampSide(0), ResizeMath.minSide);
    expect(ResizeMath.clampSide(-500), ResizeMath.minSide);
    expect(ResizeMath.clampSide(40000), ResizeMath.maxSide);
    expect(ResizeMath.clampSide(1234), 1234);
  });

  test('aspect lock keeps the 4:3 source ratio', () {
    expect(
      ResizeMath.heightForWidth(width: 2000, originalWidth: 4000, originalHeight: 3000),
      1500,
    );
    expect(
      ResizeMath.widthForHeight(height: 1500, originalWidth: 4000, originalHeight: 3000),
      2000,
    );
    expect(
      ResizeMath.heightForWidth(width: 1000, originalWidth: 4000, originalHeight: 3000),
      750,
    );
  });

  test('ratio math rounds to the nearest pixel', () {
    expect(
      ResizeMath.heightForWidth(width: 1003, originalWidth: 4000, originalHeight: 3000),
      752,
    );
    expect(
      ResizeMath.widthForHeight(height: 1003, originalWidth: 4000, originalHeight: 3000),
      1337,
    );
  });

  test('percentage converts both ways', () {
    expect(ResizeMath.widthForPercent(4000, 50), 2000);
    expect(ResizeMath.heightForPercent(3000, 50), 1500);
    expect(ResizeMath.widthForPercent(4000, 133), 5320);
    expect(ResizeMath.percentForWidth(2000, 4000), 50);
    expect(ResizeMath.percentForWidth(4000, 0), 100);
  });

  test('percentage results are clamped', () {
    expect(ResizeMath.widthForPercent(4000, 200), 8000);
    expect(ResizeMath.widthForPercent(20000, 200), ResizeMath.maxSide);
    expect(ResizeMath.widthForPercent(1, 10), ResizeMath.minSide);
  });

  test('a zero source side falls back to the other side', () {
    expect(
      ResizeMath.heightForWidth(width: 800, originalWidth: 0, originalHeight: 3000),
      3000,
    );
    expect(
      ResizeMath.widthForHeight(height: 800, originalWidth: 4000, originalHeight: 0),
      4000,
    );
  });
}
