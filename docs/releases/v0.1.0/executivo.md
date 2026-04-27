# Release v0.1.0 — Resumo Executivo (SEED)

> ⚠️ **Exemplo do template** — sobrescreva no primeiro release real.

**Tag:** v0.1.0
**Data:** YYYY-MM-DD
**Status de produção:** scaffold em k360-dev (não promovido)

---

## O que mudou para o usuário final

**Nada visível.** Esta release entrega apenas a esteira de desenvolvimento
e exemplos de referência para o time. Nenhuma feature de negócio foi
disponibilizada para usuários finais.

## O que mudou para o time de TI

- Pipeline CI/CD configurado: PRs validados automaticamente, deploy em staging
  e produção via merge controlado
- Padrões de código formalizados via `.claude/` (15 references + 50 comandos
  + 15 skills auto-invocáveis)
- Gate de cobertura de testes (>=85%) bloqueia merge em PRs com regressão
- Templates de integração REST e LWC prontos para clonar/adaptar

## Próxima entrega prevista

| Release | Conteúdo previsto | Data alvo |
|---------|-------------------|-----------|
| v0.2.0  | Primeiro custom object de negócio + LWC equivalente | (definir) |
| v1.0.0  | MVP funcional em produção | (definir) |

## Métricas

- Apex classes: 7 (5 exemplo, 2 reais)
- LWC: 1 (exemplo)
- Custom Objects: 1 (exemplo)
- Cobertura média de testes: >85%
- Workflows GitHub Actions: 4
- Comandos Claude Code: 50

## Aprovações

- [ ] Tech Lead — código revisado
- [ ] Security Lead — settings.json + permissions revisados
- [ ] Product Owner — escopo confirmado como scaffold
- [ ] DevOps — pipelines validados em sandbox
