#!/usr/bin/env node
/**
 * generate-command-catalog.mjs
 *
 * Lê o frontmatter YAML de cada comando em `.claude/commands/**\/*.md` e
 * regenera a seção "Referência completa de comandos" do README.md.
 *
 * O bloco no README é delimitado por:
 *   <!-- COMMAND-CATALOG:START -->
 *   ...gerado...
 *   <!-- COMMAND-CATALOG:END -->
 *
 * Uso:
 *   node scripts/generate-command-catalog.mjs
 */

import { readFileSync, writeFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative, dirname, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = join(__dirname, '..');
const COMMANDS_DIR = join(ROOT, '.claude', 'commands');
const README = join(ROOT, 'README.md');

const START_MARK = '<!-- COMMAND-CATALOG:START -->';
const END_MARK = '<!-- COMMAND-CATALOG:END -->';

// Ordem dos grupos no catálogo + emoji + título.
const GROUPS = [
    ['run', '🎯', 'run/ — Orquestradores'],
    ['setup', '🛠️', 'setup/ — Configuração Inicial'],
    ['day', '📅', 'day/ — Rotina Diária'],
    ['git', '🔀', 'git/ — Controle de Versão'],
    ['deploy', '🚀', 'deploy/ — Deploy e CI/CD'],
    ['mcp', '🧠', 'mcp/ — Acesso à Org em Tempo Real'],
    ['design', '🎨', 'design/ — Design Pré-Coding'],
    ['review', '🔬', 'review/ — Code Review'],
    ['test', '🧪', 'test/ — Testes'],
    ['doc', '📚', 'doc/ — Documentação'],
    ['analyze', '🔎', 'analyze/ — Análise']
];

function walk(dir) {
    const out = [];
    for (const entry of readdirSync(dir)) {
        const full = join(dir, entry);
        if (statSync(full).isDirectory()) out.push(...walk(full));
        else if (entry.endsWith('.md')) out.push(full);
    }
    return out;
}

function parseFrontmatter(content) {
    if (!content.startsWith('---\n')) return null;
    const end = content.indexOf('\n---\n', 4);
    if (end === -1) return null;
    const block = content.substring(4, end);
    const meta = {};
    for (const line of block.split('\n')) {
        const m = line.match(/^([a-zA-Z-]+):\s*(.*)$/);
        if (m) meta[m[1]] = m[2].trim();
    }
    return meta;
}

function commandSlug(file) {
    // .claude/commands/day/nova-feature.md → day/nova-feature
    const rel = relative(COMMANDS_DIR, file);
    return rel.replace(/\.md$/, '').split(sep).join('/');
}

function generate() {
    const byGroup = {};
    for (const file of walk(COMMANDS_DIR)) {
        const meta = parseFrontmatter(readFileSync(file, 'utf8'));
        if (!meta || !meta.description) {
            console.warn(`[skip] sem frontmatter: ${relative(ROOT, file)}`);
            continue;
        }
        const slug = commandSlug(file);
        const group = slug.split('/')[0];
        (byGroup[group] ||= []).push({ slug, ...meta });
    }

    const lines = [START_MARK, ''];
    for (const [group, emoji, heading] of GROUPS) {
        const items = byGroup[group];
        if (!items || items.length === 0) continue;
        lines.push(`### ${emoji} ${heading}`, '');
        lines.push('| Comando | O que faz |');
        lines.push('|---|---|');
        items.sort((a, b) => a.slug.localeCompare(b.slug));
        for (const it of items) {
            const cmd = '`/project:' + it.slug + (it['argument-hint'] ? ' ' + it['argument-hint'] : '') + '`';
            lines.push(`| ${cmd} | ${it.description} |`);
        }
        lines.push('');
    }
    // Grupos sem mapeamento explícito (futuros).
    for (const group of Object.keys(byGroup)) {
        if (GROUPS.find(([g]) => g === group)) continue;
        lines.push(`### ${group}/`, '');
        lines.push('| Comando | O que faz |');
        lines.push('|---|---|');
        for (const it of byGroup[group].sort((a, b) => a.slug.localeCompare(b.slug))) {
            const cmd = '`/project:' + it.slug + (it['argument-hint'] ? ' ' + it['argument-hint'] : '') + '`';
            lines.push(`| ${cmd} | ${it.description} |`);
        }
        lines.push('');
    }
    lines.push(END_MARK);
    return lines.join('\n');
}

function injectIntoReadme(catalog) {
    const content = readFileSync(README, 'utf8');
    const startIdx = content.indexOf(START_MARK);
    const endIdx = content.indexOf(END_MARK);
    if (startIdx === -1 || endIdx === -1) {
        throw new Error(`Marcadores ${START_MARK} / ${END_MARK} não encontrados em README.md`);
    }
    const before = content.substring(0, startIdx);
    const after = content.substring(endIdx + END_MARK.length);
    writeFileSync(README, before + catalog + after);
}

const catalog = generate();
injectIntoReadme(catalog);
console.log('OK — catálogo regenerado em README.md');
