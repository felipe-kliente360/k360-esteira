---
description: Instala @salesforce/mcp e configura .claude/mcp.json
allowed-tools: Bash, Read, Write
---
# Setup MCP — Configurar Salesforce MCP Server

Instala e configura o Salesforce DX MCP Server para que o Claude Code
tenha acesso direto à org em tempo real.

## O que o MCP permite após configurado
- Claude consulta objetos, campos e metadados reais da org
- Executa SOQL queries diretamente
- Conhece os API names corretos sem suposições
- Roda Apex anônimo e vê o resultado
- Detecta erros antes de sugerir deploy

---

## Passos

1. Verifica se o Salesforce CLI está instalado e atualizado:
```bash
sf --version
sf update
```

2. Instala o pacote do Salesforce MCP:
```bash
npm install -g @salesforce/mcp
```

3. Verifica se a dev-org está autenticada:
```bash
sf org list
```
Se não estiver, autentica:
```bash
sf org login web --alias dev-org
```

4. Cria a pasta de configuração do Claude se não existir:
```bash
mkdir -p .claude
```

5. Cria o arquivo `.claude/mcp.json` com a configuração do MCP:
```json
{
  "mcpServers": {
    "salesforce-dev": {
      "command": "sf",
      "args": ["mcp", "start"],
      "env": {
        "SF_TARGET_ORG": "dev-org"
      }
    }
  }
}
```

6. Adiciona `.claude/mcp.json` ao `.forceignore` para não subir para a org:
```bash
echo ".claude/" >> .forceignore
```

7. Verifica se o `.gitignore` já ignora o `.claude/`:
```bash
grep -q ".claude/" .gitignore || echo ".claude/" >> .gitignore
```
Pergunta: "Quer versionar o mcp.json no GitHub?"
- Se sim: remove do .gitignore (não tem credenciais, é seguro)
- Se não: mantém ignorado

8. Testa o MCP iniciando o Claude Code:
```bash
claude
```
Dentro do Claude Code, verifica se o MCP está ativo:
```
/mcp
```
Deve mostrar: `salesforce-dev` conectado.

9. Faz um teste prático consultando a org:
```
> "Liste os objetos custom disponíveis na dev-org"
> "Mostre os campos do objeto Contrato__c"
> "Execute uma query SOQL: SELECT Id, Name FROM Account LIMIT 5"
```

10. Se o MCP estiver funcionando corretamente, exibe resumo:
   - ✅ MCP Server: salesforce-dev conectado
   - ✅ Org: dev-org
   - ✅ Claude Code com acesso direto à org
   - Lembra que staging-org e prod-org nunca devem ser usadas via MCP

11. Se houver erro de conexão, verifica:
```bash
# Re-autentica a org
sf org login web --alias dev-org

# Verifica saúde da org
sf org display --target-org dev-org

# Testa o MCP manualmente
sf mcp start --target-org dev-org
```

12. Atualiza o CLAUDE.md confirmando que o MCP está ativo e qual org está configurada.
