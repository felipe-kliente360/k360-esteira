---
description: Configura Git com identidade, branch padrão e aliases (st, co, lg, undo)
allowed-tools: Bash
---
# Git Setup — Configuração Inicial do Git

Configura o Git com boas práticas para trabalho em time.

## Passos

1. Pergunta o nome e e-mail do desenvolvedor.

2. Configura identidade:
```bash
git config --global user.name "Nome Informado"
git config --global user.email "email@informado.com"
```

3. Configura comportamentos padrão:
```bash
git config --global init.defaultBranch main
git config --global pull.rebase false

# Editor padrão como Antigravity
git config --global core.editor "antigravity --wait"
git config --global diff.tool antigravity
git config --global difftool.antigravity.cmd 'antigravity --wait --diff $LOCAL $REMOTE'

# Cores no terminal
git config --global color.ui auto

# Cache de credenciais por 8 horas
git config --global credential.helper 'cache --timeout=28800'
```

4. Cria aliases úteis:
```bash
git config --global alias.st status
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.lg "log --oneline --graph --decorate --all"
git config --global alias.undo "reset --soft HEAD~1"
git config --global alias.today "log --oneline --since='24 hours ago'"
```

5. Verifica a configuração final:
```bash
git config --global --list
```

6. Exibe resumo dos aliases criados:
   - `git st` → git status
   - `git co` → git checkout
   - `git br` → git branch
   - `git lg` → log visual em árvore
   - `git undo` → desfaz último commit mantendo as mudanças
   - `git today` → commits feitos hoje
