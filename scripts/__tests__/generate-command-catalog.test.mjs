/**
 * Tests para scripts/generate-command-catalog.mjs
 *
 * Roda com:
 *   node --test scripts/__tests__/generate-command-catalog.test.mjs
 *
 * Estrategia: monta projeto temporario com .claude/commands/ ficticio +
 * README.md com marcadores, executa script, valida output.
 */

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, writeFileSync, mkdirSync, rmSync, cpSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';

const __dirname = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(__dirname, '..', 'generate-command-catalog.mjs');

function setupSandbox(commandFiles, readmeContent) {
    const sandbox = mkdtempSync(join(tmpdir(), 'catalog-test-'));
    mkdirSync(join(sandbox, 'scripts'), { recursive: true });
    mkdirSync(join(sandbox, '.claude', 'commands'), { recursive: true });
    cpSync(SCRIPT, join(sandbox, 'scripts', 'generate-command-catalog.mjs'));

    for (const [path, content] of Object.entries(commandFiles)) {
        const full = join(sandbox, '.claude', 'commands', path);
        mkdirSync(dirname(full), { recursive: true });
        writeFileSync(full, content);
    }
    writeFileSync(join(sandbox, 'README.md'), readmeContent);
    return sandbox;
}

function runIn(sandbox) {
    return spawnSync('node', ['scripts/generate-command-catalog.mjs'], {
        cwd: sandbox,
        encoding: 'utf8'
    });
}

const README_BASE = `# Test
<!-- COMMAND-CATALOG:START -->
old content
<!-- COMMAND-CATALOG:END -->
end
`;

test('gera tabela basica com 1 comando', () => {
    const sandbox = setupSandbox(
        {
            'day/status.md': '---\ndescription: Show status\nallowed-tools: Bash\n---\n# Body\n'
        },
        README_BASE
    );
    try {
        const result = runIn(sandbox);
        assert.equal(result.status, 0, `stderr: ${result.stderr}`);
        const readme = readFileSync(join(sandbox, 'README.md'), 'utf8');
        assert.match(readme, /day\/status/);
        assert.match(readme, /Show status/);
        assert.doesNotMatch(readme, /old content/);
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});

test('agrupa comandos por namespace na ordem definida', () => {
    const sandbox = setupSandbox(
        {
            'review/apex.md': '---\ndescription: Review apex\n---\n',
            'day/status.md': '---\ndescription: Day status\n---\n',
            'setup/git.md': '---\ndescription: Setup git\n---\n'
        },
        README_BASE
    );
    try {
        const result = runIn(sandbox);
        assert.equal(result.status, 0);
        const readme = readFileSync(join(sandbox, 'README.md'), 'utf8');
        const setupIdx = readme.indexOf('Setup git');
        const dayIdx = readme.indexOf('Day status');
        const reviewIdx = readme.indexOf('Review apex');
        assert.ok(setupIdx < dayIdx, 'setup deve vir antes de day');
        assert.ok(dayIdx < reviewIdx, 'day deve vir antes de review');
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});

test('inclui argument-hint no comando se presente', () => {
    const sandbox = setupSandbox(
        {
            'test/generate.md':
                '---\ndescription: Gera test\nargument-hint: [classe]\n---\n'
        },
        README_BASE
    );
    try {
        runIn(sandbox);
        const readme = readFileSync(join(sandbox, 'README.md'), 'utf8');
        assert.match(readme, /test\/generate \[classe\]/);
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});

test('pula comando sem frontmatter ou sem description', () => {
    const sandbox = setupSandbox(
        {
            'good/cmd.md': '---\ndescription: Good\n---\n',
            'bad/no-front.md': '# No frontmatter here\n',
            'bad/no-desc.md': '---\nallowed-tools: Bash\n---\n'
        },
        README_BASE
    );
    try {
        const result = runIn(sandbox);
        assert.equal(result.status, 0);
        const readme = readFileSync(join(sandbox, 'README.md'), 'utf8');
        assert.match(readme, /Good/);
        assert.doesNotMatch(readme, /no-front/);
        assert.doesNotMatch(readme, /no-desc/);
        assert.match(result.stderr, /\[skip\]/);
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});

test('falha se README nao tem marcadores', () => {
    const sandbox = setupSandbox(
        {
            'day/status.md': '---\ndescription: x\n---\n'
        },
        '# Empty README sem marcadores'
    );
    try {
        const result = runIn(sandbox);
        assert.notEqual(result.status, 0);
        assert.match(result.stderr, /Marcadores/);
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});

test('preserva conteudo antes e depois dos marcadores', () => {
    const sandbox = setupSandbox(
        { 'day/x.md': '---\ndescription: X\n---\n' },
        '# Title\n\nIntro paragraph.\n\n<!-- COMMAND-CATALOG:START -->\nold\n<!-- COMMAND-CATALOG:END -->\n\nFooter section.\n'
    );
    try {
        runIn(sandbox);
        const readme = readFileSync(join(sandbox, 'README.md'), 'utf8');
        assert.match(readme, /Intro paragraph/);
        assert.match(readme, /Footer section/);
        assert.match(readme, /day\/x/);
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});

test('grupo desconhecido cai no fallback ao final', () => {
    const sandbox = setupSandbox(
        {
            'custom-group/special.md': '---\ndescription: Special cmd\n---\n'
        },
        README_BASE
    );
    try {
        const result = runIn(sandbox);
        assert.equal(result.status, 0);
        const readme = readFileSync(join(sandbox, 'README.md'), 'utf8');
        assert.match(readme, /custom-group/);
        assert.match(readme, /Special cmd/);
    } finally {
        rmSync(sandbox, { recursive: true, force: true });
    }
});
