---
description: Stash → pull develop → merge na branch → stash pop → resolve conflitos
allowed-tools: Bash
---
# Sincronizar com o Time

Traz as atualizações do time para a branch atual sem perder o trabalho em andamento.

## Passos

1. Verifica se há trabalho não commitado:
```bash
git status
```

2. Se houver arquivos modificados, guarda temporariamente:
```bash
git stash
```

3. Atualiza o develop:
```bash
git checkout develop
git pull origin develop
```

4. Volta para a branch atual:
```bash
git checkout -
```

5. Traz as atualizações do develop:
```bash
git merge develop
```

6. Recupera o trabalho que estava em andamento:
```bash
git stash pop
```

7. Se houver conflitos após o merge:
   - Lista os arquivos com conflito
   - Pergunta: "Quer que eu resolva os conflitos agora?"
   - Se sim, resolve cada conflito mantendo as duas funcionalidades

8. Mostra resumo:
   - O que veio de novo do develop
   - Status atual dos arquivos
   - Confirmação que está sincronizado
