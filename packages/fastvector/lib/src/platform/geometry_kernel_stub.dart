import 'dart:typed_data';

const bool isGeometryKernelSupported = false;
int get nativeBezierCalls => 0;
int get nativeBezierFallbacks => 0;
int get nativeGeometryKernelCalls => 0;
int get nativeStrokeCalls => 0;
void recordNativeStrokeCall() {}
int flattenBezierNative(
  Float32List pts,
  int count,
  bool closingCurve,
  Float32List x,
  Float32List y,
  int start,
  double flatnessSq,
  (double, double, double, double, double, double)? transform,
) => -2;

int flattenBezierNativeScalar(
  Float32List pts,
  int count,
  bool closingCurve,
  Float32List x,
  Float32List y,
  int start,
  double flatnessSq,
  bool hasTransform,
  double a,
  double b,
  double c,
  double d,
  double tx,
  double ty,
) => -2;

const nativeStrokePointLimit = 1024, nativeStrokeContourLimit = 128;
const nativeStrokeOutputLimit = 8192;

int expandStrokeNative(
  Float32List sourceX,
  Float32List sourceY,
  int vertices,
  Int32List starts,
  Int32List ends,
  Uint8List closed,
  int contours,
  double halfWidth,
  int cap,
  int join,
  double miter,
  double flatness,
  Float64List scratch,
  Float32List outputX,
  Float32List outputY,
  Int32List outputStarts,
  Int32List outputEnds,
) => -2;
