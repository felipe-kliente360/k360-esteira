import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(__dirname, '..', 'mcp-switch-target.mjs');

function run(args) {
    return spawnSync('node', [SCRIPT, ...args], { encoding: 'utf8' });
}

test('--check com alias proibido falha (prod-org)', () => {
    const r = run(['--check', 'prod-org']);
    assert.equal(r.status, 1);
    assert.match(r.stderr, /lista proibida/);
});

test('--check com alias proibido falha (staging-org)', () => {
    const r = run(['--check', 'staging-org']);
    assert.equal(r.status, 1);
});

test('--check com alias proibido falha (production)', () => {
    const r = run(['--check', 'production']);
    assert.equal(r.status, 1);
});

test('--check com alias proibido falha (prd)', () => {
    const r = run(['--check', 'prd']);
    assert.equal(r.status, 1);
});

test('--check com alias case-insensitive PROD-ORG falha', () => {
    const r = run(['--check', 'PROD-ORG']);
    assert.equal(r.status, 1);
});

test('--check com alias liberado passa (dev-org)', () => {
    const r = run(['--check', 'dev-org']);
    assert.equal(r.status, 0);
    assert.match(r.stdout, /liberado/);
});

test('--check com alias liberado passa (qa-sandbox)', () => {
    const r = run(['--check', 'qa-sandbox']);
    assert.equal(r.status, 0);
});

test('uso inválido sem argumento exit 2', () => {
    const r = run([]);
    assert.equal(r.status, 2);
});

test('uso inválido sem alias exit 2', () => {
    const r = run(['--check']);
    assert.equal(r.status, 2);
});

test('alias vazio falha', () => {
    const r = run(['--check', '   ']);
    assert.equal(r.status, 1);
});
