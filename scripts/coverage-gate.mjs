#!/usr/bin/env node
/**
 * coverage-gate.mjs
 *
 * Parser de saida JSON do `sf project deploy validate --json` ou
 * `sf apex run test --json --code-coverage`. Falha (exit 1) se alguma
 * classe ficar abaixo do limite minimo (default 85%).
 *
 * Uso:
 *   sf project deploy validate --json ... > coverage.json
 *   node scripts/coverage-gate.mjs coverage.json [--min 85] [--ignore Pattern1,Pattern2]
 *
 * Exit codes:
 *   0 = todas as classes >= min OU sem cobertura reportada (no-op)
 *   1 = pelo menos 1 classe abaixo do min
 *   2 = erro de uso / arquivo nao encontrado / json invalido
 */

import { readFileSync, existsSync } from 'node:fs';

const args = process.argv.slice(2);
const file = args[0];

if (!file) {
    console.error('Uso: node scripts/coverage-gate.mjs <coverage.json> [--min 85] [--ignore P1,P2]');
    process.exit(2);
}

if (!existsSync(file)) {
    console.error(`❌ Arquivo nao encontrado: ${file}`);
    process.exit(2);
}

let min = 85;
let ignore = [];
for (let i = 1; i < args.length; i++) {
    if (args[i] === '--min' && args[i + 1]) {
        min = Number(args[i + 1]);
        if (Number.isNaN(min) || min < 0 || min > 100) {
            console.error(`❌ --min invalido: ${args[i + 1]}`);
            process.exit(2);
        }
    }
    if (args[i] === '--ignore' && args[i + 1]) {
        ignore = args[i + 1]
            .split(',')
            .map((s) => s.trim())
            .filter(Boolean);
    }
}

let payload;
try {
    payload = JSON.parse(readFileSync(file, 'utf8'));
} catch (err) {
    console.error(`❌ JSON invalido em ${file}: ${err.message}`);
    process.exit(2);
}

// Aceita formatos comuns:
//   sf project deploy validate --json → result.details.runTestResult.codeCoverage[]
//   sf apex run test --json            → result.coverage.coverage[]
const coverage = extrairCobertura(payload);

if (!coverage || coverage.length === 0) {
    console.log('ℹ️  Nenhuma cobertura reportada — gate ignorado.');
    process.exit(0);
}

const baixos = [];
for (const cls of coverage) {
    if (ignore.some((p) => cls.name.includes(p))) continue;
    if (cls.percent < min) {
        baixos.push(cls);
    }
}

console.log(`Coverage gate: limite ${min}% — ${coverage.length} classes analisadas.`);

if (baixos.length === 0) {
    console.log('✅ Todas as classes acima do limite.');
    process.exit(0);
}

console.error(`\n❌ ${baixos.length} classe(s) abaixo de ${min}%:`);
console.error('─'.repeat(60));
for (const cls of baixos.sort((a, b) => a.percent - b.percent)) {
    const cobertas = cls.linhasCobertas;
    const total = cls.linhasTotais;
    console.error(`  ${cls.name.padEnd(40)} ${cls.percent.toFixed(1).padStart(5)}%  (${cobertas}/${total} linhas)`);
}
console.error('─'.repeat(60));
console.error('Gere/expanda test classes para cobrir os caminhos faltantes.');
console.error('Use a skill `test-generate` ou `/project:test/generate <classe>`.');
process.exit(1);

function extrairCobertura(payload) {
    // Formato 1: sf project deploy validate --json
    const fromValidate = payload?.result?.details?.runTestResult?.codeCoverage;
    if (Array.isArray(fromValidate)) {
        return fromValidate.map((c) =>
            normalizar({
                name: c.name,
                cobertas: Number(c.numLocations) - Number(c.numLocationsNotCovered),
                total: Number(c.numLocations)
            })
        );
    }
    // Formato 2: sf apex run test --json --code-coverage
    const fromTest = payload?.result?.coverage?.coverage;
    if (Array.isArray(fromTest)) {
        return fromTest.map((c) =>
            normalizar({
                name: c.name,
                cobertas: Number(c.totalLines ?? 0) - Number(c.lines?.uncovered?.length ?? 0),
                total: Number(c.totalLines ?? 0)
            })
        );
    }
    // Formato 3: array direto (testes deste script)
    if (Array.isArray(payload)) {
        return payload.map(normalizar);
    }
    return [];
}

function normalizar({ name, cobertas, total, percent }) {
    const safeTotal = Number.isFinite(total) && total > 0 ? total : 0;
    const safeCobertas = Number.isFinite(cobertas) ? cobertas : 0;
    const pct = Number.isFinite(percent) ? percent : safeTotal === 0 ? 100 : (safeCobertas / safeTotal) * 100;
    return {
        name: String(name ?? 'desconhecida'),
        linhasCobertas: safeCobertas,
        linhasTotais: safeTotal,
        percent: pct
    };
}
