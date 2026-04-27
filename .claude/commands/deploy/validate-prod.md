---
description: Validate (check-only) em k360-prod sem deploy. Pré-flight do PR staging→main
allowed-tools: Bash
---
# Deploy Validate-Prod — Pré-Flight para Produção

Roda `sf project deploy validate` (check-only) na `k360-prod` antes de
abrir o PR `staging → main`. Não altera nada em prod, mas garante que
o deploy real vai passar.

Uso: `/project:deploy/validate-prod`

## Quando usar

- Antes de abrir PR `staging → main` em mudanças grandes ou sensíveis
- Quando o deploy de staging passou mas a divergência prod-staging é alta
- Para gerar um `Deploy ID` que pode ser usado em **Quick Deploy**
  depois (deploy sem rodar testes de novo, mais rápido)

## Passos

1. **Verifica a branch atual**:
   ```bash
   git rev-parse --abbrev-ref HEAD
   ```
   Se não estiver em `staging` ou `main`, pergunta se quer continuar
   mesmo assim.

2. **Sincroniza staging**:
   ```bash
   git fetch origin staging
   ```

3. **Confirma com o usuário**:
   "Validate em k360-prod não modifica nada, mas roda RunLocalTests
   na produção e pode levar >30min em orgs grandes. Continuar? (s/N)"

4. **Autentica em k360-prod se necessário**:
   ```bash
   sf org list | grep k360-prod || sf org login web --alias k360-prod
   ```

5. **Roda validate**:
   ```bash
   sf project deploy validate \
     --source-dir force-app \
     --target-org k360-prod \
     --test-level RunLocalTests \
     --verbose \
     --json > /tmp/validate-prod.json
   ```

6. **Extrai o Deploy ID** do output:
   ```bash
   jq -r '.result.id' /tmp/validate-prod.json
   ```
   Salva em variável para possível Quick Deploy posterior.

7. **Apresenta resumo**:
   - Deploy ID (válido por 4h para Quick Deploy)
   - Componentes alterados
   - Testes rodados / falhados
   - Cobertura geral

8. **Sugere próximo passo**:
   - Se passou: "Validate OK. Para abrir o PR staging→main rodar `/project:deploy/prod`"
   - Se falhou: lista as falhas e sugere correção

## Saída esperada

- Deploy ID salvo (para Quick Deploy)
- Relatório de validação em `/tmp/validate-prod.json`
- Status de testes e cobertura
