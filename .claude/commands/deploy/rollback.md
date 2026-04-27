---
description: Reverte para o último deploy validado (quick deploy ou revert+redeploy)
allowed-tools: Bash, Read
---
# Deploy Rollback — Voltar para o Último Deploy Estável

Reverte produção (ou staging) para o último deploy validado. Tem dois
modos:

1. **Quick Deploy** — usa um Deploy ID anterior validado (preferido,
   sem rodar testes de novo, ~5min).
2. **Revert + Redeploy** — `git revert` no commit problemático e push
   no fluxo normal (~30-60min, mas mais transparente em auditoria).

Uso: `/project:deploy/rollback`

## Quando usar

- Deploy em produção quebrou algo crítico não detectado em staging
- Deploy passou no validate mas falhou em runtime
- Cliente reportou regressão pós-deploy

## Quando NÃO usar

- Bug pequeno → use `/project:git/hotfix` (mais rápido, mantém histórico
  linear, evita revert "vazio")
- Quebrou só staging → revert no merge `develop → staging`

## Passos

1. **Confirma severidade**:
   "Rollback é uma ação irreversível em produção e fica visível
   no histórico do GitHub e no Setup Audit Trail. Confirma? (s/N)"

2. **Detecta o target**:
   ```bash
   gh run list --workflow=deploy-prod.yml --limit 5
   gh run list --workflow=deploy-staging.yml --limit 5
   ```
   Pergunta se é prod ou staging.

3. **Lista os últimos deploys bem-sucedidos**:
   ```bash
   sf project deploy report --target-org <k360-prod|k360-homol> --limit 10
   ```
   Mostra Deploy IDs com timestamp e status.

4. **Pergunta o modo**:
   - **(a) Quick Deploy** — usa Deploy ID anterior (mais rápido)
   - **(b) Revert + Redeploy** — `git revert` + push (mais auditável)

### Modo (a) — Quick Deploy

5a. **Identifica o Deploy ID** estável (último com status `Succeeded`
    antes do problemático).

6a. **Confirma e executa**:
    ```bash
    sf project deploy quick \
      --job-id <DEPLOY_ID> \
      --target-org k360-prod \
      --verbose
    ```

7a. **Documenta o rollback**:
    Cria entrada em `docs/incidentes/YYYY-MM-DD-rollback.md` com:
    - Deploy ID atual (ruim)
    - Deploy ID restaurado (bom)
    - Justificativa
    - Próximos passos para corrigir e re-deployar

### Modo (b) — Revert + Redeploy

5b. **Identifica o commit do merge ruim** em `main`:
    ```bash
    git log --oneline --merges main -10
    ```

6b. **Cria branch de revert**:
    ```bash
    git checkout main
    git pull
    git checkout -b revert/<descricao-curta>
    git revert -m 1 <SHA-DO-MERGE>
    ```

7b. **Push e PR**:
    ```bash
    git push -u origin revert/<descricao-curta>
    gh pr create --base main --label rollback \
      --title "revert: <descrição do que está sendo revertido>"
    ```

8b. **Aguarda CI verde**, faz merge, monitora o `deploy-prod.yml`.

9b. **Backport** do revert para `develop` e `staging` se necessário.

## Saída esperada

- Rollback executado
- Incidente documentado em `docs/incidentes/`
- Próximos passos definidos para correção definitiva
