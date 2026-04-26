---
description: Histórico em árvore, por arquivo, por autor ou por data
allowed-tools: Bash
---
# Git Histórico — Visualizar e Navegar no Histórico

Mostra o histórico do projeto de formas úteis para o dia a dia.

## Passos

Pergunta o que quer visualizar e executa o comando correspondente:

### Ver histórico geral em árvore:
```bash
git log --oneline --graph --decorate --all
```

### Ver o que mudou hoje:
```bash
git log --oneline --since="24 hours ago" --all
```

### Ver mudanças de uma branch específica:
```bash
git log --oneline develop..HEAD
```

### Ver quem mexeu em um arquivo específico:
```bash
git log --oneline --follow force-app/main/default/classes/NOME_ARQUIVO.cls
```

### Ver o que mudou em um commit específico:
```bash
git show HASH_DO_COMMIT
```

### Ver diferença entre duas branches:
```bash
git diff develop..HEAD --stat
```

### Ver histórico de uma linha específica de um arquivo:
```bash
git log -L LINHA_INICIO,LINHA_FIM:CAMINHO_DO_ARQUIVO
```

Após mostrar o histórico, pergunta se quer:
- Ver detalhes de algum commit específico
- Comparar dois commits
- Voltar para um commit anterior (git checkout HASH)
- Desfazer o último commit mantendo as mudanças (git undo)
