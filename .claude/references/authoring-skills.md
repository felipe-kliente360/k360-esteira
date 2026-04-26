# Como criar novas skills

Skills ficam em `.claude/skills/<nome>/SKILL.md` e sao invocadas
**automaticamente** pelo Claude quando o contexto da conversa casa com a
`description` do frontmatter — usuario nao precisa lembrar slash command.

## Quando criar skill (vs command)

Use SKILL quando:
- Capacidade que Claude deve aplicar sem usuario lembrar
- Trigger contextual natural ("revisa esse codigo", "criar teste")
- Conhecimento de dominio carregado on-demand
- Tem assets de apoio (templates, references)

Use COMMAND (`.claude/commands/<ns>/<nome>.md`) quando:
- Workflow alto risco (deploy, setup, rollback)
- Operacao deliberada que merece slash explicito
- Orquestrador de multiplos passos

Veja `authoring-commands.md` para criar command.

## Estrutura minima

```markdown
---
name: nome-skill
description: O que faz + quando aplicar (gatilhos contextuais precisos). Use when user mentions X, Y, Z, edits files in Z/**, or asks "como/o que/quando".
allowed-tools: Read, Edit, Bash
---

# Titulo da Skill

Paragrafo explicando capacidade e quando aplicar.

Quando aplicar:
- [Contexto especifico 1]
- [Contexto especifico 2]
- [Padrao de mensagem do usuario]

Workflow interativo completo: `/project:namespace/nome`

Referencia detalhada: `.claude/references/algum-arquivo.md`

---

## [Sub-secao 1]

[Instrucoes auto-executaveis]

## [Sub-secao 2]

[etc.]
```

## Frontmatter

| Campo | Descricao | Obrigatorio |
|-------|-----------|-------------|
| `name` | Identificador kebab-case da skill | Sim |
| `description` | **Trigger preciso** — Claude usa para decidir quando aplicar | Sim |
| `allowed-tools` | Tools permitidas | Sim |

### Description — a parte mais critica

O `description` controla quando a skill e auto-invocada. Deve ser:

1. **Objetivo claro** — "X review", "Generate Y", "Design Z"
2. **Lista de gatilhos contextuais** — palavras-chave, padroes de mensagem, edicoes de arquivo
3. **Especifico, nao generico** — "Review Apex" perde para "Apex code review (bulkification, CRUD/FLS, trigger handler)"

Exemplo bom:
```yaml
description: Apex code review (bulkification, governor limits, CRUD/FLS, trigger handler, sharing). Use when user asks to review Apex (.cls, .trigger), pre-PR check, "esta correto?", "tem problema?", "code review", "revisa essa classe", or when modifying/creating Apex files.
```

Exemplo ruim:
```yaml
description: Reviews Apex code
```

## Estrutura de pasta

Skills suportam assets ao lado do SKILL.md:

```
.claude/skills/design-rest-integration/
├── SKILL.md                           # preambulo + body
├── templates/
│   ├── HttpService.cls.template
│   └── Wrapper.cls.template
└── references/
    ├── error-handling.md
    └── retry-patterns.md
```

Skills carregam apenas o preambulo (description) ate serem invocadas
(progressive disclosure). Body + assets sao puxados sob demanda.

## Convencoes do projeto

- **Nome** = kebab-case, sem prefixo (skill `review-apex`, nao `review/apex`)
- Mesma capacidade pode ter skill + command — skill auto-invoca, command e fallback explicito
- Skills referencam command equivalente para workflow completo: `Workflow interativo: /project:ns/nome`
- Conhecimento detalhado fica em `.claude/references/*` (compartilhado entre skill e command)
- **Caveman mode** no corpo, prosa normal em codigo/exemplos

## Padroes de gatilho por tipo de skill

| Tipo | Gatilhos tipicos |
|------|------------------|
| Review | "revisa", "review", "esta certo?", "tem problema?", edicao de arquivo do tipo |
| Generate | "cria X", "gera Y", "preciso de Z" |
| Design | "novo X", "design da Y", "como modelar Z" |
| Analyze | "vai quebrar?", "se eu mudar X", "impacto" |
| Doc | "documenta X", "doc tecnica", "explica em doc" |

## Checklist antes de commitar

- [ ] Frontmatter com `name`, `description` precisa, `allowed-tools`
- [ ] Description lista gatilhos especificos (nao generico)
- [ ] Body referencia command equivalente (se existir)
- [ ] Body referencia `.claude/references/*` aplicaveis
- [ ] Estrutura de pasta correta (`SKILL.md` em pasta com nome da skill)
- [ ] Tabela de skills atualizada em `CLAUDE.md` e `README.md`
- [ ] Sem duplicacao massiva com command — skill = capability core, command = workflow interativo

## Workflow recomendado para nova capability

1. Escrever command primeiro (`.claude/commands/<ns>/<nome>.md`) — workflow completo
2. Se invocacao automatica fizer sentido, criar skill (`.claude/skills/<nome>/SKILL.md`)
3. Skill referencia command para workflow interativo
4. Conhecimento compartilhado vai em `.claude/references/`
5. Atualizar tabelas de skills em `CLAUDE.md` e `README.md`
