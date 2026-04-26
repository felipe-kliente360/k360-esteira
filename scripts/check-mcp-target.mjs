#!/usr/bin/env node
/**
 * check-mcp-target.mjs
 *
 * Garante que `.claude/mcp.json` aponta APENAS para `dev-org`.
 * Falha (exit 1) se encontrar `staging-org` ou `prod-org` em
 * `SF_TARGET_ORG`. Usado em pre-commit e em CI.
 *
 * Regra do projeto: MCP só na dev-org. Nunca em staging ou produção.
 */

import { readFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const MCP = join(__dirname, '..', '.claude', 'mcp.json');

if (!existsSync(MCP)) {
    console.error(`[check-mcp-target] ${MCP} não existe.`);
    process.exit(0); // não-fatal: mcp ainda não foi configurado
}

let config;
try {
    config = JSON.parse(readFileSync(MCP, 'utf8'));
} catch (err) {
    console.error(`[check-mcp-target] JSON inválido em ${MCP}: ${err.message}`);
    process.exit(1);
}

const FORBIDDEN = ['staging-org', 'prod-org', 'production', 'prd'];
let found = [];

for (const [name, server] of Object.entries(config.mcpServers ?? {})) {
    const target = server.env?.SF_TARGET_ORG;
    if (!target) continue;
    if (FORBIDDEN.includes(target)) {
        found.push({ server: name, target });
    }
}

if (found.length) {
    console.error('❌ MCP aponta para org PROIBIDA:');
    for (const f of found) {
        console.error(`   server "${f.server}" → SF_TARGET_ORG=${f.target}`);
    }
    console.error('\nRegra do projeto: MCP só pode conectar em dev-org.');
    console.error('Edite .claude/mcp.json e troque para "dev-org".');
    process.exit(1);
}

console.log('OK — MCP aponta apenas para dev-org.');
