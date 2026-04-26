---
name: design-data-model
description: Design custom objects, fields, relationships, RecordTypes before creating in org (textual ERD + spec + limits checklist). Use when user mentions "modelo de dados", "criar objeto", "schema", "novo Custom Object", "ERD", "relationship", or starting new business process modeling.
allowed-tools: Read, Write, Bash
---

# Design Data Model — Auto-invoked Schema Modeling

Projeta objetos custom, campos, relacionamentos e RecordTypes ANTES de
criar na org. Gera ERD textual + decisoes documentadas + checklist de limites.

Quando aplicar:
- Usuario menciona "criar Account__c", "novo objeto", "modelo de dados"
- Inicio de processo de negocio novo (gestao de contratos, propostas)
- Antes de configurar no Setup do Salesforce

Workflow interativo: `/project:design/data-model`

Referencias: `.claude/references/data-model-best-practices.md`,
`.claude/references/security-best-practices.md`

---

## Coleta de requisitos (max 2 rodadas)

1. Processo de negocio que o modelo suportara
2. Entidades principais
3. Para cada entidade: dados, tipos, obrigatoriedade
4. Relacionamentos entre entidades
5. Volume esperado (avaliar performance)
6. Objetos padrao SF que ja existem e se relacionam
7. RecordTypes diferentes para mesmo objeto?

## Verificar org existente

```bash
# Via MCP — objetos custom existentes
# SELECT QualifiedApiName, Label FROM EntityDefinition
# WHERE IsCustomizable = true ORDER BY QualifiedApiName

find force-app -name "*.object-meta.xml" | head -20
```

Identificar:
- Objetos reutilizaveis (evitar duplicacao)
- Objetos padrao que ja cobrem caso de uso
- Padroes de nomenclatura ja usados

## ERD textual

```
MODELO DE DADOS — [Processo]
═══════════════════════════════
[Account] ────── 1:N ────── [Contrato__c]
 Standard                    Custom NOVO
                                │ 1:N
                                ▼
                          [ContratoItem__c]
                           Custom NOVO

[Contact] ──── Lookup ──── [Contrato__c]
 (gestor opcional)

LEGENDA: 1:N=um para muitos | ─── Master-Detail | ··· Lookup
```

## Especificacao por objeto

```
OBJETO: Contrato__c
Label/Plural: Contrato / Contratos
API Name: Contrato__c

Relacionamentos:
- Account (Master-Detail) → herda sharing, cascade delete
  Justificativa: contrato sem conta nao existe
- Contact/Gestor__c (Lookup) → gestor pode mudar sem afetar contrato

RecordTypes:
- Implementacao → DataInicio, Escopo, ValorFixo
- Sustentacao → DataRenovacao, ValorMensal, SLA

Campos:
| Campo          | API Name      | Tipo           | Obrig |
|----------------|---------------|----------------|-------|
| Nome           | Name          | Text(80)       | Sim   |
| Status         | Status__c     | Picklist       | Sim   |
| ValorMensal    | ValorMensal__c| Currency       | Nao   |
| CodigoExterno  | CodigoExterno__c | Text(50) ExtID | Nao |

LGPD: [campos pessoais identificados]
Volume: ~200 registros/ano
```

## Checklist de limites

- [ ] <=800 campos por objeto
- [ ] <=2 Master-Detail por objeto
- [ ] <=40 relationships por objeto
- [ ] Master-Detail com cascade delete desejado?
- [ ] >10k filhos em MD -> alertar performance
- [ ] Roll-up Summary necessarios mesmo?

## Decisoes documentadas

```
DECISAO 1 — Master-Detail vs Lookup entre Contrato e Account
Escolhido: Master-Detail
Justificativa: contrato nao existe sem conta, cascade delete desejado.
Alternativa descartada: Lookup — registros orfaos acumulariam.
```

## Perguntas em aberto

Listar pontos nao resolvidos para PO/arquiteto.

## Proximos passos

```
1. Criar objetos no Setup (objetos NAO podem ser criados via IDE)
2. Apos criar, /project:setup/retrieve-org para versionar
3. Modelar seguranca: skill design-permissions
4. Automacoes: skill design-flow
```
