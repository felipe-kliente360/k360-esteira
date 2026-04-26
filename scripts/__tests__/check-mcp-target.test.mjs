/**
 * Tests para scripts/check-mcp-target.mjs
 *
 * Roda com node --test (nativo, sem dep externa):
 *   node --test scripts/__tests__/check-mcp-target.test.mjs
 *
 * Estrategia: cria mcp.json temporario em sandbox isolado,
 * roda o script, valida exit code + stderr.
 */

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, writeFileSync, mkdirSync, rmSync, cpSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';

const __dirname = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(__dirname, '..', 'check-mcp-target.mjs');

function runWithMcp(mcpContent) {
    const sandbox = mkdtempSync(join(tmpdir(), 'mcp-test-'));
    try {
        mkdirSync(join(sandbox, 'scripts'), { recursive: true });
        mkdirSync(join(sandbox, '.claude'), { recursive: true });
        cpSync(SCRIPT, join(sandbox, 'scripts', 'check-mcp-target.mjs'));
        if (mcpContent !== null) {
            writeFileSync(join(sandbox, '.claude', 'mcp.json'), mcpContent);
        }
        return spawnSync('node', ['scripts/check-mcp-target.mjs'], {
            cwd: sandbox,
            encoding: 'utf8'
        });
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
}

test('passa quando MCP aponta para dev-org', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: {
                'salesforce-dev': { env: { SF_TARGET_ORG: 'dev-org' } }
            }
        })
    );
    assert.equal(result.status, 0, `stderr: ${result.stderr}`);
    assert.match(result.stdout, /OK/);
});

test('falha quando MCP aponta para prod-org', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: {
                'salesforce-prod': { env: { SF_TARGET_ORG: 'prod-org' } }
            }
        })
    );
    assert.equal(result.status, 1);
    assert.match(result.stderr, /PROIBIDA/);
    assert.match(result.stderr, /prod-org/);
});

test('falha quando MCP aponta para staging-org', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: {
                'salesforce-staging': { env: { SF_TARGET_ORG: 'staging-org' } }
            }
        })
    );
    assert.equal(result.status, 1);
    assert.match(result.stderr, /staging-org/);
});

test('falha quando MCP aponta para production', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: {
                'sf': { env: { SF_TARGET_ORG: 'production' } }
            }
        })
    );
    assert.equal(result.status, 1);
});

test('falha quando MCP aponta para prd', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: { 'sf': { env: { SF_TARGET_ORG: 'prd' } } }
        })
    );
    assert.equal(result.status, 1);
});

test('passa quando mcp.json nao existe (graceful)', () => {
    const result = runWithMcp(null);
    assert.equal(result.status, 0);
});

test('falha com JSON invalido', () => {
    const result = runWithMcp('{ invalid json');
    assert.equal(result.status, 1);
    assert.match(result.stderr, /JSON inv/);
});

test('passa com mcpServers vazio', () => {
    const result = runWithMcp(JSON.stringify({ mcpServers: {} }));
    assert.equal(result.status, 0);
});

test('passa com server sem SF_TARGET_ORG', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: { 'sf': { command: 'sf', args: ['mcp', 'start'] } }
        })
    );
    assert.equal(result.status, 0);
});

test('detecta mesmo com multiplos servers se um for proibido', () => {
    const result = runWithMcp(
        JSON.stringify({
            mcpServers: {
                'sf-dev': { env: { SF_TARGET_ORG: 'dev-org' } },
                'sf-prod': { env: { SF_TARGET_ORG: 'prod-org' } }
            }
        })
    );
    assert.equal(result.status, 1);
    assert.match(result.stderr, /sf-prod/);
});
