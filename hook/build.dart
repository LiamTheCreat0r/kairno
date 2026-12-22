import 'package:flutter_scene/build_hooks.dart';
import 'package:hooks/hooks.dart';

/// Compile les shaders de `assets/scene/` pour la plateforme visée.
void main(List<String> args) async {
  await build(args, (input, output) async {
    // flutter_scene:init:start
    await buildMaterials(buildInput: input, buildOutput: output);
    // flutter_scene:init:end
    await buildTargetShaderBundleJson(
      buildInput: input,
      buildOutput: output,
      manifestFileName: 'assets/scene/post.shaderbundle.json',
      // Comme les shaders du moteur, sinon l'édition de liens échoue.
      glesLanguageVersion: 300,
    );
  });
}
