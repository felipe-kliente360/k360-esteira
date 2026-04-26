<!--
  Use Conventional Commits no título do PR (em inglês):
    feat: ...   |  fix: ...     |  refactor: ...
    test: ...   |  docs: ...    |  chore: ...
-->

## Resumo

<!-- Descreva em 1-3 linhas o que muda e por quê. -->

## Tipo de mudança

- [ ] feat — nova funcionalidade
- [ ] fix — correção de bug
- [ ] refactor — refatoração sem mudança de comportamento
- [ ] perf — melhoria de performance
- [ ] test — apenas testes
- [ ] docs — apenas documentação
- [ ] chore — build, CI, configs, sem código de produção

## Componentes alterados

<!-- Marque o que foi tocado: -->

- [ ] Apex Classes / Triggers
- [ ] Lightning Web Components (LWC)
- [ ] Custom Objects / Fields / Record Types
- [ ] Flows / Validation Rules
- [ ] Permission Sets / Profiles / Sharing
- [ ] Layouts / FlexiPages
- [ ] Named Credentials / Connected Apps
- [ ] CI/CD (`.github/workflows/`)
- [ ] Skills do Claude Code (`.claude/`)

## Checklist de qualidade (obrigatório)

- [ ] Apex: cobertura ≥ 85% por classe alterada
- [ ] Apex: zero SOQL/DML em loops (revisado com `/project:review/apex`)
- [ ] Triggers seguem padrão **Trigger → Handler → Service**
- [ ] LWC: SLDS tokens, sem hardcode de cores/spacing (revisado com `/project:review/lwc`)
- [ ] Segurança: CRUD/FLS verificado (revisado com `/project:review/security`)
- [ ] Sem `auth.txt`, secrets ou Auth URLs commitados
- [ ] Análise de impacto rodada se mudou objeto/campo público (`/project:analyze/impact`)
- [ ] CLAUDE.md / AGENTS.md atualizados se padrões mudaram

## Testes

<!-- Como testou? Cenários positivos, negativos, bulk 200? -->

- [ ] Testes positivos
- [ ] Testes negativos
- [ ] Bulk (200+ registros)
- [ ] Manual no sandbox

## Ticket / Issue

<!-- Closes #123  ou  Refs JIRA-456 -->

## Notas para o revisor

<!-- Algo específico que merece atenção? Decisões de design, trade-offs, débitos? -->
