---
description: Orquestra empresa-contexto → org-metadata → analyze/org-diagnostico
allowed-tools: Bash, Read, Write
---
# Run — Diagnóstico Completo da Org

Orquestrador que executa os 3 commands de diagnóstico em sequência.
Cada etapa pode ser re-executada individualmente quando necessário.

Uso: /project:run/org-diagnostico

---

## Quando usar cada command separado

| Situação | Command |
|---|---|
| Atualizar prioridades da empresa sem novo retrieve | `/project:setup/empresa-contexto --atualizar` |
| Atualizar snapshot da org sem refazer o contexto | `/project:setup/org-metadata` |
| Rodar nova análise com dados já existentes | `/project:analyze/org-diagnostico` |
| Fluxo completo do zero | `/project:run/org-diagnostico` (este) |

---

## Sequência de execução

### Etapa 1 de 3 — Contexto da Empresa
Informa: "Etapa 1/3 — Coletando contexto e prioridades da empresa..."
Execute: /project:setup/empresa-contexto
Aguarda confirmação antes de continuar.

### Etapa 2 de 3 — Coleta de Metadados
Informa: "Etapa 2/3 — Conectando na org e empacotando metadados (pode levar alguns minutos)..."
Execute: /project:setup/org-metadata
Aguarda conclusão antes de continuar.

### Etapa 3 de 3 — Análise e Diagnóstico
Informa: "Etapa 3/3 — Analisando org com contexto da empresa e gerando documentos..."
Execute: /project:analyze/org-diagnostico

---

## Resultado final

```
✅ Diagnóstico completo concluído

docs/
├── empresa-contexto.md       — contexto e prioridades da empresa
├── org-completo.xml          — snapshot completo da org
├── sumario.md                — scorecard + roadmap 30/60/90 dias
├── diagnostico-tecnico.md    — para devs e arquitetos
└── relatorio-executivo.md    — para C-level e gestores

docs/metadata-snapshot/reports/
├── org-info.txt
├── org-limits.txt
├── users.csv
├── apex-coverage.csv
└── audit-trail.csv
```
