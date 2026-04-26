---
description: Analisa commits, gera título e descrição, cria PR via gh CLI
allowed-tools: Bash, Read
---
# Abrir Pull Request

Abre um PR completo e bem documentado para o develop.

## Passos

1. Verifica a branch atual e garante que está atualizada:
```bash
git status
git push origin BRANCH-ATUAL
```

2. Busca todos os commits da branch em relação ao develop:
```bash
git log develop..HEAD --oneline
```

3. Analisa os commits e as mudanças para gerar automaticamente:
   - **Título** do PR no padrão: `feat: descrição curta`
   - **Descrição** completa contendo:
     - O que foi desenvolvido
     - Por que foi desenvolvido
     - Como testar
     - Objetos/componentes Salesforce afetados
     - Checklist: testes criados, cobertura ok, CLAUDE.md respeitado

4. Mostra o título e descrição gerados e pergunta: "Confirma ou quer ajustar?"

5. Após confirmação, cria o PR:
```bash
gh pr create \
  --base develop \
  --title "TITULO" \
  --body "DESCRICAO"
```

6. Mostra o link do PR criado.

7. Acompanha o início do CI:
```bash
gh run list --limit 3
```

8. Pergunta: "Quer ficar acompanhando o CI ou avisa quando terminar?"
