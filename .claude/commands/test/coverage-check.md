---
description: Roda apex run test local e falha se classe ficar abaixo de 85%
allowed-tools: Bash
---
# Test Coverage Check — Validação de Cobertura ≥ 85%

Roda `sf apex run test` na `k360-dev` e falha (exit code não-zero) se
qualquer classe ficar com cobertura abaixo de 85%. Usado:

- Localmente antes de abrir PR (catch precoce)
- Em pre-push hook (opcional)
- Em workflow CI custom

Uso: `/project:test/coverage-check`

## Passos

1. **Confirma org**:
   ```bash
   sf org display --target-org k360-dev --json | jq -r '.result.username'
   ```
   Se não autenticado: pergunta se quer autenticar agora.

2. **Roda os testes** com cobertura code:
   ```bash
   sf apex run test \
     --target-org k360-dev \
     --code-coverage \
     --result-format json \
     --wait 30 \
     --output-dir /tmp/sf-test-results > /tmp/sf-test.json
   ```

3. **Extrai cobertura por classe** com jq:
   ```bash
   THRESHOLD=85
   FAILURES=$(jq -r --argjson t "$THRESHOLD" '
     .result.coverage.coverage[]
     | select(.coveredPercent < $t)
     | "\(.name)\t\(.coveredPercent)%"
   ' /tmp/sf-test.json)

   if [ -n "$FAILURES" ]; then
     echo "❌ Classes abaixo de ${THRESHOLD}%:"
     echo "$FAILURES"
     exit 1
   fi
   ```

4. **Mostra o resumo**:
   ```bash
   jq -r '
     .result.summary
     | "Total: \(.testsRan) | Passed: \(.passing) | Failed: \(.failing) | Cobertura geral: \(.testRunCoverage)"
   ' /tmp/sf-test.json
   ```

5. **Se houver falhas de teste** (não só cobertura):
   ```bash
   jq -r '.result.tests[] | select(.outcome=="Fail") | "\(.fullName): \(.message)"' /tmp/sf-test.json
   ```

6. **Sugestão de próximo passo**:
   - Se cobertura OK: "Pode abrir PR com `/project:git/abrir-pr`"
   - Se faltou cobertura em classe X: "Use `/project:test/plan X` para
     mapear cenários faltantes, depois `/project:test/generate X`"

## Saída esperada

- Exit 0 se todas as classes ≥ 85%
- Exit 1 se alguma classe abaixo do threshold
- Resumo em texto + path do JSON completo em `/tmp/sf-test.json`

## Customização

Para ajustar threshold (ex: projeto exige 90%):
```bash
THRESHOLD=90 /project:test/coverage-check
```
