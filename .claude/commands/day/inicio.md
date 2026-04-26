---
description: git pull develop, log 24h, checkout na branch, merge develop
allowed-tools: Bash
---
# Rotina de Início do Dia

Executa a rotina completa de início do dia de desenvolvimento.

## Passos

1. Abre o Antigravity na pasta do projeto (se não estiver aberto):
```bash
antigravity .
```

2. Abre o terminal integrado do Antigravity (Cmd + `) e inicia Claude Code:
```bash
claude
```

3. Atualiza o develop local:
```bash
git checkout develop
git pull origin develop
```

4. Mostra o que o time fez desde ontem:
```bash
git log --oneline --since="24 hours ago" origin/develop
```

5. Lista minhas branches ativas:
```bash
git branch
```

6. Pergunta: "Em qual feature você vai trabalhar hoje?"
   - Se for uma branch existente: faz checkout nela
   - Se for nova feature: pergunta o nome e cria com git checkout -b feature/NOME

7. Sincroniza a branch escolhida com o develop:
```bash
git merge develop
```

8. Se houver conflitos, lista os arquivos e pergunta se quer resolver agora.

9. Mostra resumo final:
   - Branch atual
   - Últimos commits da branch
   - Status dos arquivos (git status)
   - Status do MCP: /mcp
   - Mensagem: "Pronto! O que vamos desenvolver hoje?"
