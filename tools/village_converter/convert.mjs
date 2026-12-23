import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dequantize } from '@gltf-transform/functions';
import { MeshoptDecoder } from 'meshoptimizer';
await MeshoptDecoder.ready;
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder': MeshoptDecoder});
const [source, dest] = process.argv.slice(2);
const doc = await io.read(source);
await doc.transform(dequantize());
for(const extension of doc.getRoot().listExtensionsUsed()) {
  if(extension.extensionName === 'EXT_meshopt_compression' || extension.extensionName === 'KHR_mesh_quantization') extension.dispose();
}
await io.write(dest, doc);
