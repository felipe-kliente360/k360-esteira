---
description: Soft reset, checkout ou revert com confirmação antes de ações destrutivas
allowed-tools: Bash
---
# Git Desfazer — Reverter Mudanças com Segurança

Desfaz mudanças de forma segura dependendo da situação.

## Passos

1. Verifica o estado atual:
```bash
git status
git log --oneline -5
```

2. Pergunta o que quer desfazer:
   - Mudanças não commitadas em um arquivo
   - Todos os arquivos não commitados
   - O último commit (mantendo as mudanças)
   - O último commit (descartando as mudanças)
   - Um commit específico já no GitHub

3. Executa o comando correto para cada situação:

### Descartar mudanças de um arquivo específico:
```bash
git checkout -- force-app/main/default/classes/ARQUIVO.cls
```

### Descartar todas as mudanças não commitadas:
```bash
git checkout -- .
```

### Desfazer último commit mantendo as mudanças:
```bash
git reset --soft HEAD~1
```

### Desfazer último commit descartando as mudanças:
```bash
git reset --hard HEAD~1
```

### Reverter um commit já no GitHub (cria novo commit):
```bash
git revert HASH_DO_COMMIT
git push origin BRANCH-ATUAL
```

4. Antes de qualquer ação destrutiva (hard reset), avisa:
   "⚠️ Isso vai descartar suas mudanças permanentemente.
    Tem certeza? Isso não pode ser desfeito."
   Aguarda confirmação explícita antes de executar.

5. Após desfazer, mostra o estado atual e confirma o resultado.
