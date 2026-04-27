# Modelo de permissoes do Claude Code neste projeto

Este projeto usa **3 niveis** de permissao que coexistem. Documentado aqui
para evitar confusao sobre qual vence quando ha conflito.

## Niveis

### 1. `.claude/settings.json` — Global do projeto

Define o que e permitido/negado em TODO o projeto, independente de qual
command ou skill esta executando.

```json
{
  "permissions": {
    "allow": ["Bash(git *)", "Edit(force-app/**)", ...],
    "deny":  ["Bash(rm -rf *)", "Bash(sf project deploy start *k360-prod*)", ...]
  }
}
```

**Vence sempre o `deny`** — mesmo que command ou skill peca, e bloqueado.

### 2. `allowed-tools` em frontmatter de command

Cada command em `.claude/commands/<ns>/<nome>.md` declara as tools que vai usar:

```yaml
---
description: Review Apex
allowed-tools: Read, Bash, Edit
---
```

**Funcao:** declarativa + UX. Ajuda Claude a saber quais tools devem estar
disponiveis durante a execucao do command. **Nao concede permissao** — se
settings.json proibir uma tool, ela continua proibida.

### 3. `allowed-tools` em frontmatter de skill

Mesmo formato em `.claude/skills/<nome>/SKILL.md`:

```yaml
---
name: review-apex
description: Apex code review...
allowed-tools: Read, Bash, Edit
---
```

Comportamento identico ao command — declarativo, nao concede.

## Ordem de precedencia

```
deny (settings.json)              ← bloqueia tudo, sempre
    ↓
allow (settings.json)             ← permite globalmente
    ↓
allowed-tools (skill/command)     ← declara intencao, nao expande poderes
    ↓
prompt do usuario na hora         ← se nao caiu em allow nem deny, pede aprovacao
```

## Casos comuns

| Situacao | Resultado |
|----------|-----------|
| Command pede `Bash(rm -rf *)` mas settings.json deny | **Bloqueado** |
| Skill pede `Edit(force-app/**)` e settings.json allow | **Permitido sem prompt** |
| Command pede `WebFetch` mas nao esta em allow nem deny | **Prompt de aprovacao** |
| Skill `allowed-tools: Bash` sem `Bash(*)` em allow | **Cada bash gera prompt** |

## Recomendacao para criar command/skill novo

1. Liste em `allowed-tools` apenas o que voce realmente vai usar
2. Verifique se padrao ja esta em `.claude/settings.json:allow`
3. Se nao estiver e for tool comum no projeto, considere adicionar em settings
4. Se for tool sensivel (ex: `Bash(curl ...)`), DEIXE fora de settings — usuario aprova case-a-case

## Verificacao

Para auditar consistencia entre commands/skills e settings.json:

```bash
# Lista tools usadas em todos commands/skills
grep -h "allowed-tools" .claude/commands/**/*.md .claude/skills/**/SKILL.md \
  | sort -u

# Compara com settings.json
jq '.permissions.allow' .claude/settings.json
```

## Permissoes destrutivas — nunca expandir

Estas permanecem em `deny` por padrao do template:

- `Bash(rm -rf *)` — destruicao recursiva
- `Bash(git push --force *)` / `git push -f *` — sobrescreve historico remoto
- `Bash(git reset --hard *)` — descarta trabalho local sem aviso
- `Bash(sf org login *prod*)` — proibido logar em prod via Claude
- `Bash(sf project deploy start *k360-prod*)` — deploy direto prod proibido
- `Read(auth.txt)`, `Read(*.authurl)`, `Read(.env*)` — secrets

Se precisar bypassar uma destas, faca manualmente fora do Claude Code.

## MCP — caso especial

MCP server (`.claude/mcp.json`) tem seu proprio sistema. Regra do projeto:
- MCP so aponta para `k360-dev` (validado por `scripts/check-mcp-target.mjs`)
- Pre-commit + pre-push + CI bloqueiam configuracao errada
- Veja `.claude/references/multi-org-mcp.md` se precisar de outro target

## Mudando settings.json

Use a skill `update-config` ou edite manualmente. Sempre documentar a
alteracao no PR — settings.json mudam impacta todo o time.
