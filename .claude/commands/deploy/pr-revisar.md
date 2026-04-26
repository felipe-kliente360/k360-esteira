---
description: Lista PRs, mostra diff, analisa vs CLAUDE.md, aprova ou solicita mudanças
allowed-tools: Bash, Read
---
# GitHub PR — Revisar e Aprovar Pull Requests

Lista, revisa e gerencia Pull Requests do time.

## Passos

1. Lista todos os PRs abertos:
```bash
gh pr list
```

2. Pergunta qual PR quer revisar (pelo número).

3. Mostra os detalhes do PR:
```bash
gh pr view NUMERO
```

4. Mostra as mudanças do PR:
```bash
gh pr diff NUMERO
```

5. Analisa as mudanças e verifica:
   - Se segue os padrões do CLAUDE.md
   - Se tem testes adequados
   - Se há SOQL dentro de loops
   - Se os API names seguem o padrão
   - Se a cobertura de testes está acima de 85%

6. Pergunta: "Quer aprovar, solicitar mudanças ou apenas comentar?"

### Aprovar o PR:
```bash
gh pr review NUMERO --approve --body "LGTM ✅"
```

### Solicitar mudanças:
```bash
gh pr review NUMERO --request-changes --body "COMENTARIO"
```

### Fazer merge após aprovação:
```bash
gh pr merge NUMERO --merge --delete-branch
```

7. Após o merge, atualiza o develop local:
```bash
git checkout develop
git pull origin develop
```
