---
description: Branch atual, PRs abertos, últimos runs do CI/CD, próxima ação
allowed-tools: Bash
---
# Status do Projeto

Mostra uma visão geral completa do estado atual do projeto e do time.

## Passos

1. Mostra a branch atual e status local:
```bash
git branch
git status
```

2. Mostra os PRs abertos no repositório:
```bash
gh pr list
```

3. Mostra os últimos workflows do CI/CD:
```bash
gh run list --limit 5
```

4. Mostra os últimos commits no develop:
```bash
git log origin/develop --oneline -10
```

5. Verifica se a branch atual está sincronizada com develop:
```bash
git log develop..HEAD --oneline
git log HEAD..develop --oneline
```

6. Exibe um resumo organizado:
   - ✅ ou ⚠️  Status do CI
   - Branch atual e quantos commits à frente/atrás do develop
   - PRs aguardando revisão
   - Deploys em andamento
   - Próxima ação recomendada
