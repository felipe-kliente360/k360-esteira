---
description: Mostra diff, sugere commit Conventional, faz push
allowed-tools: Bash, Read
---
# Rotina de Fim do Dia

Salva e documenta todo o trabalho feito no dia.

## Passos

1. Mostra o que foi feito hoje:
```bash
git diff --stat
git status
```

2. Mostra o diff completo das mudanças para revisão.

3. Analisa as mudanças e sugere uma mensagem de commit
   no padrão Conventional Commits em inglês. Exemplos:
   - `feat: add contractCard LWC component`
   - `fix: resolve SOQL query bulkification in ContratoTrigger`
   - `refactor: extract business logic to ContratoService`

4. Pergunta: "Confirma essa mensagem de commit ou quer alterar?"

5. Após confirmação, commita e faz push:
```bash
git add .
git commit -m "MENSAGEM CONFIRMADA"
git push origin BRANCH-ATUAL
```

6. Pergunta: "A feature está completa ou continua amanhã?"
   - Se completa: oferece abrir o PR com /project:git/abrir-pr
   - Se continua: mostra o resumo do que falta e salva como comentário no código

7. Mostra resumo final do dia:
   - Commits feitos
   - Link do branch no GitHub
   - Próximos passos sugeridos
