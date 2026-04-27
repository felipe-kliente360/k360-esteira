#!/usr/bin/env node
/**
 * mcp-switch-target.mjs
 *
 * Troca SF_TARGET_ORG do MCP server `salesforce-dev` em .claude/mcp.json
 * com validação anti-prod. Aborta se alias estiver na lista proibida.
 *
 * Uso:
 *   node scripts/mcp-switch-target.mjs --check <alias>   # só valida, exit 0/1
 *   node scripts/mcp-switch-target.mjs --apply <alias>   # valida + reescreve
 *
 * Lista proibida vem de scripts/check-mcp-target.mjs (mantida em sync manual).
 */

import { readFileSync, writeFileSync, copyFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const MCP = join(__dirname, '..', '.claude', 'mcp.json');
const BACKUP = `${MCP}.bak`;

const FORBIDDEN = ['k360-homol', 'k360-prod', 'production', 'prd'];

const [, , mode, alias] = process.argv;

if (!mode || !alias || !['--check', '--apply'].includes(mode)) {
    console.error('Uso: node scripts/mcp-switch-target.mjs --check|--apply <alias>');
    process.exit(2);
}

const aliasLower = alias.toLowerCase().trim();

if (!aliasLower) {
    console.error('❌ Alias vazio.');
    process.exit(1);
}

if (FORBIDDEN.includes(aliasLower)) {
    console.error(`❌ Alias "${alias}" está na lista proibida (${FORBIDDEN.join(', ')}).`);
    console.error('   MCP nunca pode apontar para staging/prod. Operação abortada.');
    process.exit(1);
}

if (mode === '--check') {
    console.log(`OK — alias "${alias}" liberado para uso em MCP.`);
    process.exit(0);
}

// --apply
if (!existsSync(MCP)) {
    console.error(`❌ ${MCP} não existe. Rode /project:setup/mcp primeiro.`);
    process.exit(1);
}

let config;
try {
    config = JSON.parse(readFileSync(MCP, 'utf8'));
} catch (err) {
    console.error(`❌ JSON inválido em ${MCP}: ${err.message}`);
    process.exit(1);
}

if (!config.mcpServers?.['salesforce-dev']) {
    console.error('❌ Server "salesforce-dev" não encontrado em mcp.json.');
    console.error('   Estrutura esperada: { mcpServers: { "salesforce-dev": { env: { SF_TARGET_ORG: "..." } } } }');
    process.exit(1);
}

copyFileSync(MCP, BACKUP);

config.mcpServers['salesforce-dev'].env = {
    ...(config.mcpServers['salesforce-dev'].env ?? {}),
    SF_TARGET_ORG: alias
};

// Também atualiza o flag -o do sf-mcp-server (CLI requer; env var não basta).
const args = config.mcpServers['salesforce-dev'].args ?? [];
const oIdx = args.indexOf('-o');
if (oIdx !== -1 && oIdx + 1 < args.length) {
    args[oIdx + 1] = alias;
} else {
    args.push('-o', alias);
}
config.mcpServers['salesforce-dev'].args = args;

writeFileSync(MCP, `${JSON.stringify(config, null, 2)}\n`);

console.log(`✅ MCP target trocado para "${alias}".`);
console.log(`   Backup em ${BACKUP}.`);
console.log('   Reinicie Claude Code (ou rode /mcp) para reconectar.');
