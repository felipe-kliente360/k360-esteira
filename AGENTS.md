# Regras do Projeto — Antigravity Agents

Lido automaticamente pelo Google Antigravity e seus agentes nativos.

## Source of truth

**`CLAUDE.md` = fonte unica de padroes e regras do projeto** (orgs, branches,
API names, arquitetura Apex, MCP, testes, communication style).

Este arquivo (`AGENTS.md`) cobre apenas o **delta** especifico do Antigravity
— Manager View, paralelismo, restricoes de agente. Tudo que nao esta aqui,
consulte `CLAUDE.md`.

---

## IDE — Antigravity

Agent-first. Claude Code roda no terminal integrado (Cmd+`/Ctrl+`).
Manager View (Cmd+E/Ctrl+E) gerencia ate 3 agentes em paralelo.

## Permissoes do agente

**PODEM:**
- Editar Apex/LWC/XML em `force-app/**`
- Rodar `sf` CLI (queries, deploy validate, retrieve)
- Operacoes Git (commit, push em branches feature/fix/hotfix/*)
- Consultar `k360-dev` via MCP

**NAO PODEM:**
- Deploy direto em `k360-prod` ou `k360-homol`
- Commit direto em `main`, `staging`, `develop` (so via PR)
- DML via MCP sem confirmacao explicita
- Modificar `.github/workflows/**` ou `.claude/settings.json` sem aprovacao
- Login em qualquer org (`sf org login *` esta bloqueado nas permissions)

## Skills auto-invocaveis disponiveis

15 skills em `.claude/skills/<nome>/SKILL.md` sao invocadas automaticamente
quando o contexto casa com a `description`. Lista completa + commands
equivalentes na secao "Skills auto-invocaveis" do `README.md`.

Categorias rapidas:
- **Diagnostico:** setup/empresa-contexto, setup/org-metadata, analyze/org-diagnostico
- **Design (pre-coding):** design/lwc, design/data-model, design/flow, design/permissions, design/rest-integration
- **Review (pre-PR):** review/apex, review/lwc, review/security, review/flow, review/data-model
- **Testes:** test/plan, test/generate, test/data-factory

## Manager View — paralelismo

Para tasks **independentes** use Cmd+E / Ctrl+E para abrir multiplos agentes:

```
Agente 1: novo LWC component
Agente 2: novo Apex Controller
Agente 3: test class do controller
```

Revise os artifacts de cada agente **antes** de fazer merge do trabalho —
agentes paralelos nao veem mudancas uns dos outros.

Nao use paralelismo para tasks que dependem entre si (Service que usa Wrapper
que ainda nao existe) — fica no mesmo agente sequencial.
