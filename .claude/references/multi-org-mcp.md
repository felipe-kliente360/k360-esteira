# Multi-org MCP — quando e como adicionar segundo target

Por padrao, este template configura apenas **um** MCP server apontando
para `dev-org`. Regra do projeto: MCP **nunca** em `staging-org` ou `prod-org`.

## Por que apenas dev-org

- MCP permite SOQL e DML em tempo real — risco direto se for em prod
- Salvaguardas: `scripts/check-mcp-target.mjs` em pre-commit, pre-push e CI
- Lista proibida hard-coded: `staging-org`, `prod-org`, `production`, `prd`

## Quando justifica adicionar segundo MCP

Casos validos para adicionar um segundo server:

1. **Sandbox de QA isolado** — alias diferente de staging-org
2. **Scratch org temporaria** — para experimentacao sem afetar dev-org
3. **Dev secundaria de um time paralelo** — alias `dev-team-b`

Casos **invalidos**:

- Staging para investigar bug — use `sf data query --target-org staging-org` direto
- Prod para auditoria — use ferramentas oficiais Salesforce, nao MCP

## Como adicionar segundo server

### 1. Verificar nome nao colide com proibidos

```bash
# Aliases proibidos (qualquer match falha o check-mcp-target):
# staging-org, prod-org, production, prd
```

Use nomes como `qa-sandbox`, `scratch-feature-x`, `dev-org-b`.

### 2. Editar `.claude/mcp.json`

```json
{
  "mcpServers": {
    "salesforce-dev": {
      "command": "sf",
      "args": ["mcp", "start"],
      "env": { "SF_TARGET_ORG": "dev-org" }
    },
    "salesforce-qa": {
      "command": "sf",
      "args": ["mcp", "start"],
      "env": { "SF_TARGET_ORG": "qa-sandbox" }
    }
  }
}
```

### 3. Validar localmente

```bash
node scripts/check-mcp-target.mjs
```

Saida esperada: `OK — MCP aponta apenas para dev-org.`

Se falhar, o nome do alias caiu na lista proibida. Renomeie.

### 4. Reiniciar Claude Code

MCP servers sao carregados na inicializacao. `Cmd+Shift+P → Reload Window`
(Antigravity) ou reiniciar terminal/Claude Code.

### 5. Confirmar conexao

```
/mcp
```

Deve listar ambos os servers conectados.

## Como usar dois MCP servers

Quando ha multiplos, especifique qual:

```
"Via MCP salesforce-qa: SELECT Id FROM Account LIMIT 5"
```

Sem especificar, Claude escolhe o primeiro listado.

## Adicionando alias proibido legitimamente (raro)

Se voce tem um caso de uso muito especifico onde precisa apontar para um
alias proibido (ex: `staging-org-readonly` clonado e read-only), edite a
lista em `scripts/check-mcp-target.mjs`:

```javascript
const FORBIDDEN = ['staging-org', 'prod-org', 'production', 'prd'];
// Adicione excecoes APENAS com aprovacao explicita do tech lead.
```

E **documente o motivo no commit** + PR review obrigatorio do security lead.

## Removendo segundo server

```json
{
  "mcpServers": {
    "salesforce-dev": {
      "command": "sf",
      "args": ["mcp", "start"],
      "env": { "SF_TARGET_ORG": "dev-org" }
    }
  }
}
```

Reinicie Claude Code. Sem necessidade de mais nada — settings.json nao
referencia MCP por nome.

## Troubleshooting

**MCP nao conecta:**
```bash
sf org list                          # confirmar que alias existe
sf org display --target-org dev-org  # verificar autenticacao
sf mcp start --target-org dev-org    # testar manualmente
```

**check-mcp-target falha em CI mas passa local:**
- Conferir se branch esta atualizada
- Conferir se workflow esta usando script versao certa (sem cache stale)

**MCP timeout:**
- Verificar internet
- Recriar autenticacao: `sf org login web --alias dev-org`
