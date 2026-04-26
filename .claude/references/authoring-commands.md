# Como criar novos commands

Commands ficam em `.claude/commands/<namespace>/<nome>.md` e sao invocados
explicitamente pelo usuario via `/project:<namespace>/<nome>`.

## Quando criar command (vs skill)

Use COMMAND quando:
- Workflow alto risco (deploy, rollback, setup) — usuario DEVE invocar deliberadamente
- Orquestrador de varios passos sequenciais
- Operacao custosa em tempo/billing
- Output longo que ocupa contexto

Use SKILL (`.claude/skills/<nome>/SKILL.md`) quando:
- Capacidade que Claude deve aplicar sem usuario lembrar
- Trigger contextual natural ("revisa", "esta certo")
- Conhecimento de dominio carregado on-demand

Veja `authoring-skills.md` para criar skill.

## Estrutura minima

```markdown
---
description: Frase curta no infinitivo descrevendo o que o command faz
allowed-tools: Bash, Read, Write, Edit
argument-hint: [parametro-opcional]
---

# Titulo do Command

Paragrafo de contexto explicando proposito e quando usar.

Uso: /project:namespace/nome
Uso com argumento: /project:namespace/nome NomeArquivo

Referencias: .claude/references/algum-arquivo.md

---

## FASE 1 — [Nome da fase]

[Instrucoes para Claude executar]

## FASE 2 — [Nome da fase]

[etc.]
```

## Frontmatter obrigatorio

| Campo | Descricao | Exemplo |
|-------|-----------|---------|
| `description` | 1 linha, sem ponto final, no infinitivo | `Code review Apex: bulkification, governor limits` |
| `allowed-tools` | Lista de tools permitidas (CSV) | `Bash, Read, Write, Edit` |

## Frontmatter opcional

| Campo | Descricao |
|-------|-----------|
| `argument-hint` | Sintaxe esperada apos o nome | `[arquivo-ou-classe]` |
| `model` | Forcar modelo especifico | `claude-opus-4-7` |

## Convencoes do projeto

- **Namespace** = nome da pasta dentro de `.claude/commands/`. Existem 11:
  `run`, `setup`, `day`, `git`, `deploy`, `mcp`, `design`, `review`, `test`, `doc`, `analyze`
- **Nome do arquivo** = kebab-case, descritivo. Ex: `nova-feature.md`, `validate-prod.md`
- **Caveman mode** no corpo do command quando descrevendo passos, prosa normal em codigo/exemplos
- **Comentarios em portugues**, commits/codigo em ingles
- **Seguir CLAUDE.md** em padroes de Apex/LWC/Git citados no command

## Argumentos

Variavel `$ARGUMENTS` esta disponivel no corpo. Ex:
```markdown
Se $ARGUMENTS informado, processa aquele arquivo.
Se vazio, lista arquivos modificados e pergunta.
```

## Allowed-tools — escolher granularidade

| Caso | Tools tipicas |
|------|---------------|
| So leitura/analise | `Read, Bash` |
| Gera arquivo novo | `Read, Write` |
| Modifica existente | `Read, Edit` |
| Workflow completo | `Read, Edit, Write, Bash` |
| Integracao externa | `WebFetch` adicional |

Se command pedir tool nao listada em `.claude/settings.json:allow`, usuario sera
prompted. Mantenha consistente — se workflow precisa de Bash, declare `Bash`.

## Apos criar

1. Regenerar catalogo no README:
   ```bash
   node scripts/generate-command-catalog.mjs
   ```
2. Verificar que aparece em `/help` no Claude Code
3. Testar invocacao manual: `/project:namespace/nome`
4. Se equivalente em skill faz sentido, criar tambem em `.claude/skills/<nome>/SKILL.md`

## Checklist antes de commitar

- [ ] Frontmatter com `description` e `allowed-tools` validos
- [ ] Description < 100 chars, no infinitivo
- [ ] Body estruturado em FASEs numeradas
- [ ] Referencias a `.claude/references/*` se aplicavel
- [ ] Catalogo regenerado (`npm run catalog:gen`)
- [ ] Sem credenciais ou paths sensiveis no body
