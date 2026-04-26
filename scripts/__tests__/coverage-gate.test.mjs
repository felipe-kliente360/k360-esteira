import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { writeFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(__dirname, '..', 'coverage-gate.mjs');

function fixture(payload) {
    const dir = mkdtempSync(join(tmpdir(), 'cov-gate-'));
    const file = join(dir, 'cov.json');
    writeFileSync(file, JSON.stringify(payload));
    return { file, cleanup: () => rmSync(dir, { recursive: true, force: true }) };
}

function run(args) {
    return spawnSync('node', [SCRIPT, ...args], { encoding: 'utf8' });
}

test('uso sem arquivo exit 2', () => {
    const r = run([]);
    assert.equal(r.status, 2);
});

test('arquivo inexistente exit 2', () => {
    const r = run(['/tmp/nao-existe-' + Date.now() + '.json']);
    assert.equal(r.status, 2);
});

test('formato sf project deploy validate — todas acima passa', () => {
    const { file, cleanup } = fixture({
        result: {
            details: {
                runTestResult: {
                    codeCoverage: [
                        { name: 'ClasseA', numLocations: 100, numLocationsNotCovered: 5 },
                        { name: 'ClasseB', numLocations: 50, numLocationsNotCovered: 2 }
                    ]
                }
            }
        }
    });
    try {
        const r = run([file]);
        assert.equal(r.status, 0);
    } finally {
        cleanup();
    }
});

test('formato sf project deploy validate — uma abaixo falha', () => {
    const { file, cleanup } = fixture({
        result: {
            details: {
                runTestResult: {
                    codeCoverage: [
                        { name: 'ClasseA', numLocations: 100, numLocationsNotCovered: 5 },
                        { name: 'ClasseRuim', numLocations: 100, numLocationsNotCovered: 50 }
                    ]
                }
            }
        }
    });
    try {
        const r = run([file]);
        assert.equal(r.status, 1);
        assert.match(r.stderr, /ClasseRuim/);
    } finally {
        cleanup();
    }
});

test('formato sf apex run test --code-coverage', () => {
    const { file, cleanup } = fixture({
        result: {
            coverage: {
                coverage: [{ name: 'ClasseA', totalLines: 100, lines: { uncovered: [1, 2, 3] } }]
            }
        }
    });
    try {
        const r = run([file]);
        assert.equal(r.status, 0);
    } finally {
        cleanup();
    }
});

test('--min customizado (90)', () => {
    const { file, cleanup } = fixture({
        result: {
            details: {
                runTestResult: {
                    codeCoverage: [{ name: 'ClasseA', numLocations: 100, numLocationsNotCovered: 12 }]
                }
            }
        }
    });
    try {
        const r = run([file, '--min', '90']);
        assert.equal(r.status, 1, '88% deve falhar com --min 90');
    } finally {
        cleanup();
    }
});

test('--ignore exclui classes do gate', () => {
    const { file, cleanup } = fixture({
        result: {
            details: {
                runTestResult: {
                    codeCoverage: [{ name: 'ExemploCardController', numLocations: 100, numLocationsNotCovered: 50 }]
                }
            }
        }
    });
    try {
        const r = run([file, '--ignore', 'Exemplo']);
        assert.equal(r.status, 0, 'Classes Exemplo* devem ser ignoradas');
    } finally {
        cleanup();
    }
});

test('sem cobertura reportada exit 0', () => {
    const { file, cleanup } = fixture({ result: { details: { runTestResult: {} } } });
    try {
        const r = run([file]);
        assert.equal(r.status, 0);
        assert.match(r.stdout, /ignorado/);
    } finally {
        cleanup();
    }
});

test('--min invalido exit 2', () => {
    const { file, cleanup } = fixture([]);
    try {
        const r = run([file, '--min', 'abc']);
        assert.equal(r.status, 2);
    } finally {
        cleanup();
    }
});
