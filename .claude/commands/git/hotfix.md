---
description: Cria branch hotfix/NOME direto de main, plano de fix e backport para develop
argument-hint: <nome-do-hotfix>
allowed-tools: Bash, Read, Edit
---
# Git Hotfix — Correção Urgente em Produção

Cria branch `hotfix/NOME` direto da `main`, aplica fix mínimo e backport
para `develop` e `staging` depois do merge.

Uso: `/project:git/hotfix NOME-DO-HOTFIX`

## Quando usar

- Bug crítico em produção que não pode esperar pelo fluxo normal
  (`feature → develop → staging → main`)
- Vulnerabilidade de segurança
- Dado corrompido / quebra de SLA com cliente

## Quando NÃO usar

- Bug encontrado em staging → corrige em `develop` no fluxo normal
- Melhoria ou refatoração → fluxo `feature/*`
- Falha de teste → não é hotfix, é bug regular

## Passos

1. **Verifica o nome** em `$ARGUMENTS`. Se vazio, pergunta:
   "Qual o nome do hotfix? (ex: pricing-calc-overflow)"

2. **Confirma severidade** com o usuário antes de prosseguir:
   "Hotfix dispara fluxo emergencial e quebra a regra de
   `feature → develop → staging → main`. Confirma que é crítico? (s/N)"

   Se "n": sugere `/project:day/nova-feature $ARGUMENTS` e encerra.

3. **Sincroniza main**:
   ```bash
   git checkout main
   git pull origin main
   ```

4. **Cria branch a partir da main**:
   ```bash
   git checkout -b hotfix/$ARGUMENTS
   ```

5. **Coleta o sintoma e a causa raiz** com o usuário:
   - O que está quebrado em produção?
   - Qual classe/trigger/flow é a causa?
   - Qual o impacto (usuários afetados, dados, SLA)?

6. **Sugere o fix mínimo**:
   - Mudança ≤ 20 linhas idealmente
   - Zero refatoração; só o necessário pra estancar
   - Adicionar/atualizar 1 teste que valida o cenário do bug

7. **Roda validação local**:
   ```bash
   sf project deploy validate \
     --source-dir force-app \
     --target-org k360-dev \
     --test-level RunSpecifiedTests \
     --tests <NomeDoTeste>
   ```

8. **Commit com Conventional Commit `fix:`**:
   ```bash
   git commit -m "fix(<area>): <descrição curta>

   <contexto, links para incidente, root cause>"
   ```

9. **Push e PR para main** (não para develop):
   ```bash
   git push -u origin hotfix/$ARGUMENTS
   gh pr create --base main --title "fix: <descrição>" --label hotfix
   ```

10. **Após merge na main**, faz backport para `develop` e `staging`:
    ```bash
    git checkout develop && git pull
    git cherry-pick <commit-do-hotfix>
    git push

    git checkout staging && git pull
    git cherry-pick <commit-do-hotfix>
    git push
    ```

11. **Documenta o incidente** em `docs/incidentes/YYYY-MM-DD-<nome>.md`
    (ou cria a pasta) com: sintoma, root cause, fix, prevenção futura.

## Saída esperada

- Branch `hotfix/NOME` criada e pushed
- PR aberto com label `hotfix` apontando para `main`
- Backport agendado em `develop` e `staging` após merge
- Incidente documentado
