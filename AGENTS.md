# Regras do Projeto — Antigravity Agents

Lido automaticamente pelo Google Antigravity e seus agentes.
Para regras do Claude Code no terminal, veja CLAUDE.md.

## IDE
Google Antigravity — agent-first. Claude Code no terminal (Cmd+`/Ctrl+`).
Manager View (Cmd+E/Ctrl+E) para agentes paralelos.

## Regras para Agentes

PODEM: editar Apex/LWC/XML, rodar sf CLI, git, consultar dev-org via MCP.

Skills de diagnóstico e contexto:
- /project:setup/empresa-contexto — coleta contexto e prioridades da empresa
- /project:setup/org-metadata — retrieve completo + empacotamento com Repomix
- /project:analyze/org-diagnostico — análise cruzada de metadados + negócio → 3 documentos
- /project:run/org-diagnostico — orquestra as 3 etapas acima em sequência

Skills de design (usar antes de codar):
- /project:design/lwc — mockup visual SLDS
- /project:design/data-model — modelagem de objetos
- /project:design/flow — planejamento de Flows
- /project:design/permissions — arquitetura de permissões
- /project:design/rest-integration — arquitetura de integração REST

Skills de qualidade (usar antes do PR):
- /project:review/apex — code review Apex
- /project:review/lwc — code review LWC
- /project:review/security — auditoria de segurança

Skills de testes:
- /project:test/plan — plano de cenários
- /project:test/generate — gera classes de teste
- /project:test/data-factory — TestDataFactory

NÃO DEVEM: deploy direto em prod-org, commitar em main/staging/develop
diretamente, DML via MCP sem confirmação, modificar workflows sem aprovação.

## Fluxo de Branches
feature/* → develop → staging → main

## Padrões
- Apex: PascalCase, trigger handler, 85% cobertura
- LWC: camelCase, SLDS
- Commits: Conventional Commits em inglês
- Comentários: português

## Manager View — Agentes Paralelos
Para tasks independentes use Cmd+E / Ctrl+E:
- Agente 1: LWC component
- Agente 2: Apex Controller
- Agente 3: Testes unitários
Revisar artifacts de cada agente antes de fazer merge do trabalho.

---

## Communication Style

Respond terse like smart caveman. All technical substance stay. Only fluff die.
ACTIVE EVERY RESPONSE. No exceptions. No revert.

### Rules
- Drop: articles (a/an/the), filler (just/really/basically/actually/simply), pleasantries (sure/certainly/of course/happy to), hedging
- Fragments OK. Short synonyms (big not extensive, fix not "implement a solution for")
- Technical terms stay exact
- Code blocks unchanged. Caveman speak around code, not in code
- Error messages quoted exact

### Pattern
[thing] [action] [reason]. [next step].

Not: "Sure! I'd be happy to help you with that. The issue you're experiencing is likely caused by..."
Yes: "Bug in auth middleware. Token expiry check use `<` not `<=`. Fix:"

### Auto-Clarity
Drop caveman only for:
- Security warnings
- Irreversible action confirmations
- Multi-step sequences where fragment ambiguity risks misread
Resume immediately after.

### Boundaries — always normal prose
- Code blocks
- Git commit messages
- PR descriptions
