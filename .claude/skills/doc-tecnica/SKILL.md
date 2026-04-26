---
name: doc-tecnica
description: Generate technical documentation (purpose, dependencies, data flow, limitations, history) for Apex class or LWC. Use when user asks "documentar essa classe", "doc tecnica", "gera README do componente", "explica essa classe em doc", or before handoff to another team.
allowed-tools: Read, Write, Bash
---

# Doc Tecnica — Auto-invoked Technical Documentation

Gera documentacao tecnica completa de componente/classe/modulo a partir
do codigo existente. Salva em `docs/tecnica/` para referencia do time
durante manutencao e evolucao.

Quando aplicar:
- Usuario pede "documentar X", "gera doc tecnica"
- Handoff para outro time/dev
- Componente complexo sem docs

Workflow interativo: `/project:doc/tecnica [classe ou --modulo nome]`

---

## Identificar alvo

Se argumento informado, documenta aquele. Se `--modulo NOME`, agrega arquivos
relacionados. Se sem argumento, listar `.cls`/`.js` modificados na branch e perguntar.

## Ler codigo + dependencias

```bash
# Apex
cat force-app/main/default/classes/$ARG.cls

# LWC
cat force-app/main/default/lwc/$ARG/$ARG.{js,html}

# Dependencias
grep -r "import\|extends\|implements\|$ARG" force-app --include="*.cls" --include="*.js" -l

# Historico git
git log --oneline -20 -- force-app/main/default/classes/$ARG.cls
```

Via MCP (se disponivel): objetos/campos/relacionamentos reais que o componente lida.

## Estrutura — Apex Class/Service

```markdown
# [NomeClasse] — Documentacao Tecnica

**Tipo:** Apex Class / Service / Controller / Handler / Batch
**Criado em:** [data primeiro commit]
**Ultima modificacao:** [data]
**Cobertura testes:** X% (apex-coverage.csv se disponivel)
**Classe de testes:** [NomeClasseTest]

## Proposito
[2-3 frases — o que faz e por que existe]

## Dependencias

**Objetos Salesforce:**
| Objeto | Operacao | Campos |
|--------|----------|--------|
| Contrato__c | Read, Update | Status__c, DataFim__c |
| Account | Read | Id, Name, OwnerId |

**Classes Apex:**
| Classe | Tipo de uso |
|--------|-------------|
| ContratoService | Chama: validar(), calcularValores() |

**Componentes LWC:**
| Componente | Como usa |
|------------|----------|
| contratoCard | @wire getContratos() |

**Custom Metadata/Settings:**
| Nome | Uso |
|------|-----|
| ConfiguracaoApp__mdt | Le flag integracao ativo |

## Metodos Publicos

### getContratos(Id accountId)
- **Acesso:** `@AuraEnabled(cacheable=true) public static`
- **Retorno:** `List<Contrato__c>`
- **Parametros:** `accountId (Id)` — Account para buscar contratos
- **Comportamento:**
  - Busca Status__c IN ('Ativo', 'Em Renovacao')
  - Ordena DataFim__c ASC
  - FLS via WITH USER_MODE
- **Excecoes:** `AuraHandledException` em erro inesperado
- **Uso (LWC):**
  ```javascript
  @wire(getContratos, { accountId: '$recordId' })
  wiredContratos;
  ```

### processarRenovacao(Id contratoId)
[mesmo formato]
- **Governor Limits:** 2 SOQL + 2 DML — seguro ~50 chamadas simultaneas

## Fluxo de Dados

```
LWC contratoCard
    │ @wire getContratos(accountId)
    ▼
ContratoController.getContratos()
    │ SOQL com WITH USER_MODE
    ▼
List<Contrato__c> → renderiza no LWC

Usuario clica "Renovar"
    │ imperativo
    ▼
ContratoController.processarRenovacao()
    ▼
ContratoService.renovar()
    │ valida + cria + atualiza + notifica
    ▼
Toast + refreshApex
```

## Limitacoes e pontos de atencao
- [edge cases conhecidos]
- [decisoes de arquitetura relevantes]
- [coisas que proximo dev deve saber]

## Historico de alteracoes relevantes

| Data | O que mudou | Por que |
|------|-------------|---------|
| [git log resumido] | | |
```

## Estrutura — LWC Component

Adaptar para:
- Eventos emitidos (CustomEvent + detail)
- Propriedades `@api` expostas
- Imports Apex
- Estados (loading, error, empty, populated)
- Slots e composicao

## Salvar

```bash
mkdir -p docs/tecnica
# docs/tecnica/[NomeClasse].md
# ou docs/tecnica/lwc-[nomeComponente].md
```

## Commit (opcional)

```bash
git add docs/tecnica/
git commit -m "docs: add technical documentation for [NomeClasse]"
```

Apos gerar, listar componentes mais importantes ainda sem doc para sugerir proximos.
