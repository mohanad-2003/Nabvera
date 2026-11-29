const { createHash } = require('node:crypto');
const { copyFileSync, cpSync, readdirSync, readFileSync, rmSync, unlinkSync, writeFileSync } = require('node:fs');
const { dirname, resolve } = require('node:path');

const project = resolve(__dirname, '..');
const output = resolve(project, 'build', 'web');

function fingerprint(content) {
  return createHash('sha256').update(content).digest('hex').slice(0, 16);
}

const main = readFileSync(resolve(output, 'main.dart.js'));
const bootstrap = readFileSync(resolve(output, 'flutter_bootstrap.js'), 'utf8');
const indexPath = resolve(output, 'index.html');
const index = readFileSync(indexPath, 'utf8');

const mainReference = '"main.dart.js"';
const bootstrapReference = /src="flutter_bootstrap(?:\.[0-9a-f]{16})?\.js"/;
const canvasKitReference = 'canvasKitBaseUrl: "canvaskit/"';
const engineRevision = bootstrap.match(/"engineRevision":"([0-9a-f]{40})"/)?.[1];
if (!bootstrap.includes(mainReference) || !bootstrapReference.test(index) ||
    !bootstrap.includes(canvasKitReference) || !engineRevision) {
  throw new Error('Expected a Flutter web build with Dart JS and local CanvasKit.');
}

// Keep changed scripts on new URLs so browsers can keep using Firebase's CDN.
const mainName = `main.${fingerprint(main)}.dart.js`;
const canvasKitDirectory = `canvaskit.${engineRevision}`;
const releaseBootstrap = bootstrap
  .replace(mainReference, JSON.stringify(mainName))
  .replace(canvasKitReference, `canvasKitBaseUrl: "${canvasKitDirectory}/"`);
const bootstrapName = `flutter_bootstrap.${fingerprint(releaseBootstrap)}.js`;
cpSync(resolve(output, 'canvaskit'), resolve(output, canvasKitDirectory), { recursive: true });
writeFileSync(resolve(output, mainName), main);
writeFileSync(resolve(output, bootstrapName), releaseBootstrap);
copyFileSync(
  resolve(project, 'web', 'custom_sw_template.js'),
  resolve(output, 'flutter_service_worker.js'),
);
writeFileSync(indexPath, index.replace(bootstrapReference, `src="${bootstrapName}"`));

const releaseFile = /^(?:main\.[0-9a-f]{16}\.dart|flutter_bootstrap\.[0-9a-f]{16})\.js$/;
const releaseDirectory = /^canvaskit\.[0-9a-f]{40}$/;
for (const entry of readdirSync(output, { withFileTypes: true })) {
  if (entry.isFile() && releaseFile.test(entry.name) && entry.name !== mainName && entry.name !== bootstrapName) {
    unlinkSync(resolve(output, entry.name));
  }
  if (entry.isDirectory() && releaseDirectory.test(entry.name) && entry.name !== canvasKitDirectory) {
    const staleCanvasKit = resolve(output, entry.name);
    if (dirname(staleCanvasKit) !== output) {
      throw new Error('Unexpected CanvasKit directory outside the build output.');
    }
    rmSync(staleCanvasKit, { recursive: true });
  }
}
