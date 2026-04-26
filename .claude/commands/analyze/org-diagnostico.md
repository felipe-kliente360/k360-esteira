---
description: Lê empresa-contexto.md + org-completo.xml → 3 documentos: executivo, técnico, C-level
allowed-tools: Read, Write
---
# Analyze — Diagnóstico da Org

Lê docs/empresa-contexto.md e docs/org-completo.xml e gera o diagnóstico
completo em 3 documentos: sumário executivo, diagnóstico técnico e
relatório para C-level.

Requer que os dois inputs existam. Se não existirem, indica quais
commands executar primeiro.

Uso: /project:analyze/org-diagnostico

---

## Verificar inputs

```bash
test -f docs/empresa-contexto.md || echo "MISSING: empresa-contexto.md"
test -f docs/org-completo.xml    || echo "MISSING: org-completo.xml"
```

Se empresa-contexto.md não existir:
```
Contexto da empresa não encontrado.
Execute primeiro: /project:setup/empresa-contexto
```

Se org-completo.xml não existir:
```
Metadados da org não encontrados.
Execute primeiro: /project:setup/org-metadata
```

Se ambos existirem, exibir datas de criação e confirmar:
```
Inputs encontrados:
  empresa-contexto.md   atualizado em: [data]
  org-completo.xml      gerado em:     [data]

Iniciar diagnóstico com estes arquivos?
```

---

## Prompt de análise

Com os dois arquivos como contexto, executar o prompt completo abaixo.

---

```
Você é uma equipe de especialistas Salesforce:
- Arquiteto Salesforce sênior (15 anos em B2B enterprise)
- Consultor de CRM e estratégia de RevOps
- Especialista em segurança e governança de dados

Você tem acesso a dois arquivos:
1. empresa-contexto.md — contexto estratégico e prioridades reais da empresa
2. org-completo.xml    — todos os metadados da org Salesforce (retrieve completo
                         + reports de usuários, limites, cobertura e audit trail)

INSTRUÇÃO CENTRAL — LEIA ANTES DE TUDO:
1. Leia empresa-contexto.md COMPLETAMENTE antes de analisar a org
2. Use o contexto para validar se a org faz sentido para ESTE negócio
3. Identifique gaps entre o que a empresa precisa e o que existe
4. Contextualize cada achado com impacto real neste negócio específico
5. Priorize recomendações pelo ROI para ESTA empresa e pelas dores relatadas
6. Cite o nome real da empresa — proibido recomendações genéricas

══════════════════════════════════════
PARTE A — DIAGNÓSTICO TÉCNICO
══════════════════════════════════════

1. ARQUITETURA DE DADOS
   - O modelo de dados reflete o ciclo de vida do cliente desta empresa?
   - Objetos custom: nomenclatura, normalização, redundâncias
   - Campos ausentes para este negócio / campos obsoletos
   - RecordTypes adequados para os segmentos informados?
   - Relacionamentos que deveriam existir mas não existem

2. CÓDIGO APEX
   - Qualidade: bulkification, governor limits, tratamento de erros
   - Padrões: trigger handlers, service layer, separation of concerns
   - Dívidas: código duplicado, métodos longos, SOQL em loops
   - Cobertura: usar apex-coverage.csv para evidências reais
   - Segurança: CRUD/FLS, injeção SOQL, dados sensíveis

3. LIGHTNING WEB COMPONENTS
   - Qualidade: componentização, reuso, performance
   - Alinhamento com os processos do negócio descrito
   - Componentes Aura legados a migrar para LWC
   - UX adequado para os usuários desta empresa?

4. AUTOMAÇÕES
   Considere os processos de negócio descritos no contexto:
   - Inventário: Flows, Workflow Rules, Process Builders, Triggers
   - Os processos cobrem o ciclo de venda/atendimento desta empresa?
   - Processos manuais que deveriam estar automatizados
   - Conflitos entre automações, recursividade, legados a migrar

5. SEGURANÇA E GOVERNANÇA
   Considere o porte e setor informados:
   - Profiles vs Permission Sets adequados para os times descritos?
   - Usuários sem login recente (evidências em users.csv)
   - Volume de System Admins justificado para este tamanho?
   - LGPD/GDPR: dados sensíveis identificados, conformidade
   - Riscos específicos para este setor

6. INTEGRAÇÕES E APIs
   Cruzar com ferramentas mencionadas no contexto:
   - Connected Apps existentes vs sistemas que a empresa usa
   - Gaps de integração esperados para este tipo de negócio
   - Padrões: REST, SOAP, Platform Events, CDC
   - Autenticação e segurança das integrações

7. DÍVIDAS TÉCNICAS — TABELA RANQUEADA
   | # | Dívida | Severidade | Esforço | Impacto neste negócio | Ação recomendada |
   Severidade: CRITICA / ALTA / MEDIA / BAIXA

══════════════════════════════════════
PARTE B — VISÃO ESTRATÉGICA DE NEGÓCIO
══════════════════════════════════════

8. ALINHAMENTO NEGÓCIO × ORG
   - A org está configurada para o modelo de negócio descrito?
   - Processos críticos NÃO mapeados que deveriam estar
   - A jornada do cliente descrita está representada na org?
   - KPIs importantes para este negócio são mensuráveis?
   - O que a empresa DISSE que usa vs o que REALMENTE está na org

9. GAPS ESTRATÉGICOS
   Baseado no segmento, modelo de receita, objetivos e prioridades informadas:
   - Features do Salesforce que agregariam valor direto
   - Clouds não contratados mas relevantes para este setor
   - Automações de alto impacto ausentes para este negócio
   - Oportunidades de Einstein/Agentforce aplicáveis
   - Iniciativas que respondem diretamente às prioridades dos próximos 90 dias

10. MATURIDADE DO USO — Score 1 a 5
    - Justificativa baseada no contexto real desta empresa
    - Benchmark: empresas similares deste setor tipicamente estão em...
    - O que está bem feito e deve ser mantido/expandido
    - Roadmap de evolução:
      30 dias: ações urgentes e quick wins
      60 dias: melhorias de processo e automação
      90 dias: evolução estratégica alinhada às prioridades informadas

11. OPORTUNIDADES DE ROI RANKEADAS
    | Oportunidade | Esforço | ROI Esperado | Impacto Operacional |
    Priorizar pelas dores e expectativas relatadas no contexto

12. RISCOS DE NEGÓCIO
    - Riscos técnicos com impacto nas operações desta empresa
    - Bus factor: dependência crítica de pessoas identificada
    - Conformidade: LGPD, requisitos do setor
    - Scalability: a org suporta o crescimento descrito?

══════════════════════════════════════
FORMATO DE SAÍDA OBRIGATÓRIO
══════════════════════════════════════

Gerar 3 documentos separados:

DOCUMENTO 1 — SUMÁRIO EXECUTIVO (sumario.md)
  - 1 página com os 5 pontos mais críticos
  - Score de maturidade com justificativa
  - Roadmap 30/60/90 dias resumido
  - Próximas 3 ações imediatas

DOCUMENTO 2 — DIAGNÓSTICO TÉCNICO (diagnostico-tecnico.md)
  - Linguagem técnica para devs e arquitetos
  - Tabelas ranqueadas de dívidas técnicas com evidências
  - Exemplos de código mostrando problema e solução proposta
  - Checklist de ações priorizadas por severidade

DOCUMENTO 3 — RELATÓRIO EXECUTIVO (relatorio-executivo.md)
  - Linguagem acessível para C-level e gestores
  - Impacto de cada achado no negócio desta empresa (em termos de negócio)
  - Roadmap completo com estimativas de esforço
  - Estimativa de investimento vs retorno por iniciativa
  - Próximos passos com decisões necessárias

REGRAS INVIOLÁVEIS:
- Sempre citar nome real da empresa e contexto específico
- Toda recomendação deve referenciar achado concreto na org
- Proibido frases genéricas sem relacionar ao contexto desta empresa
- Priorizar sempre pelas dores e prioridades relatadas no contexto
- Responder diretamente às expectativas informadas nas perguntas 21-24
```

---

## Salvar documentos

```bash
mkdir -p docs

# Salvar cada documento gerado:
# docs/sumario.md
# docs/diagnostico-tecnico.md
# docs/relatorio-executivo.md
```

---

## Confirmar

```
✅ Diagnóstico concluído

Documentos gerados em docs/:
  sumario.md              — scorecard + roadmap 30/60/90 dias
  diagnostico-tecnico.md  — para devs e arquitetos
  relatorio-executivo.md  — para C-level e gestores

Próximos passos:
  /project:doc/release-notes    — para versionar as entregas
  /project:review/security      — aprofundar auditoria de segurança
  /project:analyze/impact       — antes de modificar componentes críticos
```
