---
description: Verifica conexão MCP, testa query, re-autentica se necessário
allowed-tools: Bash
---
# MCP Status — Verificar Conexão com a Org

Verifica se o MCP está ativo e a conexão com a org está saudável.

## Passos

1. Verifica o status do MCP dentro do Claude Code:
```
/mcp
```
Mostra os servidores MCP configurados e seus status.

2. Se o MCP estiver desconectado, tenta reconectar:
```bash
sf org display --target-org k360-dev
sf mcp start --target-org k360-dev
```

3. Verifica se a sessão da org não expirou:
```bash
sf org list --all
```
Se o status mostrar "expired", re-autentica:
```bash
sf org login web --alias k360-dev
```

4. Testa a conexão com uma query simples:
```
Execute: SELECT Id, Name FROM Organization LIMIT 1
```
Se retornar dados → MCP está funcionando ✅
Se retornar erro → verifica autenticação ❌

5. Exibe resumo:
   - Status do MCP Server (conectado/desconectado)
   - Org conectada e usuário autenticado
   - Última sincronização
   - Próxima ação se houver problema
