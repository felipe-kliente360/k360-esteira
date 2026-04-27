---
description: Troca SF_TARGET_ORG do MCP server com validação anti-prod (não pode apontar para staging/prod)
allowed-tools: Bash, Read, Edit
---

# MCP Switch Target — Trocar Org Conectada ao MCP com Segurança

Reescreve `.claude/mcp.json` apontando o MCP server `salesforce-dev` para
um novo alias. Roda `scripts/check-mcp-target.mjs` antes de salvar — se o
alias estiver na lista proibida (`k360-homol`, `k360-prod`, `production`,
`prd`), aborta sem alterar nada.

Use quando precisar trocar entre `k360-dev`, scratch orgs ou sandboxes de QA
sem editar o JSON manualmente.

---

## Argumento

`$ARGUMENTS` — alias da org alvo (ex: `k360-dev`, `qa-sandbox`, `scratch-feat-x`).

Se vazio, lista orgs autenticadas via `sf org list` e pergunta qual usar.

## Passos

### 1. Validar alias contra lista proibida

```bash
node scripts/mcp-switch-target.mjs --check "$ARGUMENTS"
```

Se falhar (alias proibido), exibir mensagem:
> ❌ Alias "$ARGUMENTS" está na lista proibida. MCP nunca pode apontar
> para k360-homol/k360-prod/production/prd. Operação cancelada.

### 2. Confirmar org está autenticada

```bash
sf org display --target-org "$ARGUMENTS" --json | jq -r '.result.username // empty'
```

Se vazio, abortar com:
> ❌ Org "$ARGUMENTS" não está autenticada. Rode manualmente:
>     sf org login web --alias "$ARGUMENTS"
> e tente novamente.

### 3. Reescrever `.claude/mcp.json`

```bash
node scripts/mcp-switch-target.mjs --apply "$ARGUMENTS"
```

O script valida de novo, faz backup em `.claude/mcp.json.bak` e reescreve
o `SF_TARGET_ORG` do server `salesforce-dev`.

### 4. Validar resultado final

```bash
node scripts/check-mcp-target.mjs
```

Saída esperada: `OK — MCP aponta apenas para k360-dev.`
(O check valida lista proibida — qualquer alias não-proibido passa.)

### 5. Avisar usuário a reiniciar Claude Code

> ✅ MCP target trocado para "$ARGUMENTS".
> Reinicie Claude Code (ou rode `/mcp` para reconectar) para o novo target
> entrar em vigor.

---

## Exemplos

```
> /project:mcp/switch-target qa-sandbox
> /project:mcp/switch-target scratch-contrato-feat
> /project:mcp/switch-target k360-dev
```

Tentativa proibida (será bloqueada):
```
> /project:mcp/switch-target k360-prod
> /project:mcp/switch-target k360-homol
```

## Reverter

Se algo der errado, restaurar backup:
```bash
cp .claude/mcp.json.bak .claude/mcp.json
node scripts/check-mcp-target.mjs
```

## Referência

Ver `.claude/references/multi-org-mcp.md` para casos de uso válidos e
quando justifica adicionar segundo MCP server (multi-target permanente).
