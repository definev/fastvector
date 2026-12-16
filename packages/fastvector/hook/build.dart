import 'package:code_assets/code_assets.dart';
import 'package:fastvector/src/platform/c_library.dart';
import 'package:hooks/hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.config.buildCodeAssets) {
      final targetOS = input.config.code.targetOS;
      await createCLibrary(targetOS).build(
        input: input,
        output: output,
        defines: {
          if (targetOS == OS.windows) 'FL_EXPORT': '__declspec(dllexport)',
        },
      );
    }
  });
}
