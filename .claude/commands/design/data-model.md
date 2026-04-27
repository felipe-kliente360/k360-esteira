---
description: ERD textual + especificação de objetos, campos, relacionamentos + checklist de limites
allowed-tools: Read, Write
---
# Design Data Model — Modelagem de Objetos Pré-Configuração

Projeta objetos custom, campos, relacionamentos e RecordTypes ANTES
de criar na org. Gera diagrama ERD textual e decisões de modelagem
para aprovação de PO, arquiteto e dev.

Uso: /project:design/data-model

Referências:
- .claude/references/data-model-best-practices.md
- .claude/references/security-best-practices.md

---

## FASE 1 — Coleta de requisitos

Perguntar ao usuário (máx 2 rodadas):

```
1. Qual processo de negócio esse modelo vai suportar?
   (ex: gestão de contratos B2B, processo de proposta comercial)

2. Quais são as "entidades" principais desse processo?
   (ex: Contrato, Proposta, Parceiro, Item de Contrato)

3. Para cada entidade, quais dados precisam ser armazenados?
   (campos, tipos, se são obrigatórios)

4. Como as entidades se relacionam entre si?
   (ex: um contrato pertence a uma conta, tem vários itens)

5. Quantos registros são esperados? (para avaliar performance)
   (ex: ~500 contratos/ano, pico de 2.000 registros)

6. Quais objetos padrão do Salesforce já existem que se relacionam?
   (Account, Contact, Opportunity, Case, etc.)

7. Existem RegordTypes diferentes para o mesmo objeto?
   (ex: Contrato de Implementação vs Contrato de Sustentação)
```

---

## FASE 2 — Consultar objetos existentes via MCP

Antes de propor novos objetos, verificar o que já existe na org:
```bash
# Listar objetos custom existentes
sf data query \
  --query "SELECT QualifiedApiName, Label, Description FROM EntityDefinition WHERE IsCustomizable = true AND IsCustomSetting = false ORDER BY QualifiedApiName LIMIT 100" \
  --target-org k360-dev
```

Identificar:
- Objetos que podem ser reutilizados (evitar duplicação)
- Objetos padrão que já cobrem o caso de uso
- Padrões de nomenclatura já usados na org

---

## FASE 3 — Proposta de modelo

### 3.1 — Diagrama ERD Textual

Gerar diagrama legível representando o modelo proposto:

```
MODELO DE DADOS — [Nome do Processo]
═══════════════════════════════════════

[Account] ──────────── 1:N ──────────── [Contrato__c]
 Standard Object                         Custom Object
 Já existe na org                        NOVO

                                              │
                                              │ 1:N
                                              │
                                         [ContratoItem__c]
                                          Custom Object
                                          NOVO

[Contact] ─────────── Lookup ────────── [Contrato__c]
 Standard Object                        Gestor do Contrato
 (opcional)

LEGENDA:
1:N  = um para muitos (Master-Detail ou Lookup)
N:M  = muitos para muitos (via Junction Object)
─── = Master-Detail (cascade delete, sharing herdado)
···  = Lookup (sem cascade, sharing independente)
```

### 3.2 — Especificação de cada objeto

Para cada objeto proposto:

```
OBJETO: Contrato__c
Label: Contrato
Plural Label: Contratos
API Name: Contrato__c
Tipo: Custom Object

Relacionamentos:
- Account (Master-Detail) → herda sharing da Account
  Justificativa: contrato sem conta não existe; cascade delete desejado
- Contact/Gestor__c (Lookup) → gestor pode mudar sem afetar o contrato

RecordTypes:
- Implementacao → campos: DataInicio, Escopo, ValorFixo
- Sustentacao → campos: DataRenovacao, ValorMensal, SLA

Campos principais:
| Campo              | API Name             | Tipo           | Obrig | Notas |
|--------------------|----------------------|----------------|-------|-------|
| Nome               | Name                 | Text(80)       | Sim   | Padrão SF |
| Status             | Status__c            | Picklist       | Sim   | Ativo/Expirado/Cancelado |
| Data de Início     | DataInicio__c        | Date           | Sim   | |
| Data de Fim        | DataFim__c           | Date           | Não   | |
| Valor Mensal       | ValorMensal__c       | Currency       | Não   | Sustentação |
| Código Externo     | CodigoExterno__c     | Text(50) ExtID | Não   | Para integração |
| Descrição          | Descricao__c         | Long Text      | Não   | |

Campos sensíveis/LGPD: Nenhum identificado
Dados pessoais: Não

Estimativa de volume: ~200 registros/ano
Performance risk: Baixo
```

### 3.3 — Alertas de Limite

Verificar para cada objeto proposto:
- Não ultrapassar 800 campos por objeto
- Não ultrapassar 2 Master-Detail por objeto
- Não ultrapassar 40 relacionamentos totais por objeto
- Objetos com > 10.000 filhos em Master-Detail → alertar sobre performance
- Roll-up Summary fields custosos → avaliar necessidade real

---

## FASE 4 — Decisões e Justificativas

Para cada decisão de modelagem, documentar:

```
DECISÕES DE MODELAGEM
═════════════════════

DECISÃO 1 — Master-Detail vs Lookup entre Contrato__c e Account
Escolhido: Master-Detail
Justificativa: Contrato não existe sem Account (negócio B2B da Kliente 360).
Cascade delete é desejado. Sharing herdado simplifica segurança.
Alternativa considerada: Lookup — descartado porque sem cascade delete,
registros órfãos poderiam acumular.

DECISÃO 2 — RecordTypes para Contrato__c
Escolhido: 2 RecordTypes (Implementacao e Sustentacao)
Justificativa: Processos distintos com campos e validações diferentes.
Alternativa considerada: Campo Tipo__c picklist — descartado porque
os campos obrigatórios diferem entre os tipos (campos de sustentação
não fazem sentido em implementação).

PERGUNTAS EM ABERTO
────────────────────
1. Contratos de Sustentação podem ter múltiplos itens? (define se precisa de ContratoItem__c)
2. O histórico de renovação precisa ser rastreado? (define se precisa de objeto de renovação)
3. Integrações externas vão usar o campo CodigoExterno__c? (define se External ID é necessário)
```

---

## FASE 5 — Checklist pré-implementação

Verificar antes de criar na org:

- [ ] Todos os objetos têm propósito único e bem definido?
- [ ] Relacionamentos Master-Detail têm cascade delete desejado?
- [ ] Nenhum objeto ultrapassa 800 campos planejados?
- [ ] Nenhum objeto tem mais de 2 Master-Detail?
- [ ] Total de relationships por objeto ≤ 40?
- [ ] RecordTypes justificados (campos ou validações diferentes)?
- [ ] Campos de dados pessoais identificados e protegidos?
- [ ] Nomes de API seguem padrão do CLAUDE.md?
- [ ] Objetos padrão existentes reutilizados onde possível?
- [ ] Volumes estimados não causam risco de performance?

---

## FASE 6 — Próximos passos

Após aprovação do modelo:
```
✅ Modelo aprovado!

Próximos passos:
1. Criar objetos e campos no Setup do navegador Salesforce
   (objetos e campos não podem ser criados via IDE — apenas configurados)

2. Após criar na org, rodar retrieve para versionar:
   /project:setup/retrieve-org

3. Modelar a segurança:
   /project:design/permissions

4. Se houver automações necessárias:
   /project:design/flow
```
