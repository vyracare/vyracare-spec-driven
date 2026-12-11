#!/usr/bin/env node
'use strict';

// Verifica pacotes de CI previamente baixados; não faz upload, deploy ou acesso à rede.
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const revisions = Object.freeze({
  dashboard: 'a5c842107308a868d6bc3a30a65f5cb4b69353c1',
  user: 'a1a095dbf763ce8e94dbd50030bdfefb1154f2b0',
  profile: '25719411eb9629448bd884401918f3092803dab3',
  proceedings: 'f1cd543219c18e9c69f0da3f7b5e36aaa20e1272',
  finance: 'ca78deb42ee067be7f708d0afb358e785d351164'
});

function verify(base, expectedCommit) {
  const root = fs.realpathSync(base);
  const manifest = JSON.parse(fs.readFileSync(path.join(root, 'artifact-provenance.json'), 'utf8'));
  if (manifest.commit !== expectedCommit || manifest.environment !== 'dev' || !manifest.sha256 || Array.isArray(manifest.sha256) || typeof manifest.sha256 !== 'object') {
    throw new Error('Revisão, ambiente ou manifesto inválido');
  }
  const files = [];
  function walk(dir) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isSymbolicLink()) throw new Error('Links simbólicos não são permitidos');
      if (entry.isDirectory()) walk(full);
      else if (entry.isFile()) files.push(path.relative(root, full).split(path.sep).join('/'));
      else throw new Error('Entrada de arquivo não suportada');
    }
  }
  walk(root);
  const actual = files.filter(name => name !== 'artifact-provenance.json').sort();
  const declared = Object.keys(manifest.sha256).sort();
  if (JSON.stringify(actual) !== JSON.stringify(declared)) throw new Error('Arquivos diferentes do manifesto');
  if (!actual.includes('native/remoteEntry.json') || !actual.includes('remoteEntry.js')) throw new Error('Entradas de federação ausentes');
  for (const name of actual) {
    const digest = crypto.createHash('sha256').update(fs.readFileSync(path.join(root, ...name.split('/')))).digest('hex');
    if (digest !== manifest.sha256[name]) throw new Error(`Hash diferente: ${name}`);
  }
  return actual.length;
}

try {
  if (process.argv.length !== 3) throw new Error('Uso: node verify-native-pilot-packages.cjs <diretório-dos-cinco-pacotes>');
  const parent = path.resolve(process.argv[2]);
  for (const [name, commit] of Object.entries(revisions)) {
    const dir = path.join(parent, name);
    if (fs.lstatSync(dir).isSymbolicLink()) throw new Error(`${name}: diretório não pode ser link simbólico`);
    const count = verify(dir, commit);
    console.log(`${name}: ${commit.slice(0, 7)}, dev, ${count} hashes conferidos`);
  }
} catch (error) {
  console.error(`Falha: ${error.message}`);
  process.exitCode = 1;
}
