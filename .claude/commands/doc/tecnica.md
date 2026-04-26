---
description: Documentação técnica: propósito, dependências, fluxo de dados, limitações, histórico
argument-hint: [arquivo-ou-classe]
allowed-tools: Read, Write
---
# Doc Técnica — Documentação Técnica de Componentes

Gera documentação técnica completa de um componente, classe ou módulo
a partir do código existente. Salva em docs/tecnica/ para referência
do time durante manutenção e evolução.

Uso: /project:doc/tecnica NomeClasse
Uso para LWC: /project:doc/tecnica nomeComponente
Uso para módulo inteiro: /project:doc/tecnica --modulo contratos

---

## FASE 1 — Identificar o alvo

Se $ARGUMENTS informado, documenta aquele componente/classe.
Se `--modulo NOME`, documenta todos os arquivos relacionados ao módulo.
Se sem argumento, lista arquivos modificados na branch e pergunta.

---

## FASE 2 — Ler o código

```bash
# Para Apex
cat force-app/main/default/classes/$ARGUMENTS.cls

# Para LWC
cat force-app/main/default/lwc/$ARGUMENTS/$ARGUMENTS.js
cat force-app/main/default/lwc/$ARGUMENTS/$ARGUMENTS.html

# Encontrar dependências
grep -r "import\|extends\|implements\|$ARGUMENTS" \
  force-app --include="*.cls" --include="*.js" -l
```

Complementar com MCP para contexto real da org:
```
Via MCP: Quais objetos, campos e relacionamentos
este componente lida na org real?
```

---

## FASE 3 — Gerar documentação

### Para Apex Class/Service:

```markdown
# [NomeClasse] — Documentação Técnica

**Tipo:** Apex Class / Service / Controller / Handler / Batch / Schedulable
**Criado em:** [data do primeiro commit via git log]
**Última modificação:** [data via git log]
**Cobertura de testes:** X% (via apex-coverage.csv se disponível)
**Classe de testes:** [NomeClasseTest]

---

## Propósito

[Descrição em 2-3 frases do que essa classe faz e por que existe]

---

## Dependências

**Objetos Salesforce:**
| Objeto | Operação | Campos Utilizados |
|---|---|---|
| Contrato__c | Read, Update | Status__c, DataFim__c, ValorMensal__c |
| Account | Read | Id, Name, OwnerId |

**Classes Apex:**
| Classe | Tipo de Uso |
|---|---|
| ContratoService | Chama: validar(), calcularValores() |
| NotificacaoService | Chama: enviar() |

**Componentes LWC:**
| Componente | Como usa esta classe |
|---|---|
| contratoCard | @wire getContratos() |

**Custom Metadata / Settings:**
| Nome | Uso |
|---|---|
| ConfiguracaoApp__mdt | Lê flag de integração ativo |

---

## Métodos Públicos

### getContratos(Id accountId)
```
Acesso: @AuraEnabled(cacheable=true) public static
Retorno: List<Contrato__c>
Parâmetros:
  accountId (Id) — Id da Account para buscar contratos relacionados

Comportamento:
  - Busca contratos com Status__c IN ('Ativo', 'Em Renovação')
  - Ordena por DataFim__c ASC
  - Enforça FLS via WITH USER_MODE

Exceções:
  - AuraHandledException — quando ocorre erro inesperado na query

Exemplo de uso (LWC):
  @wire(getContratos, { accountId: '$recordId' })
  wiredContratos;
```

### processarRenovacao(Id contratoId)
```
Acesso: public static
Retorno: void
Parâmetros:
  contratoId (Id) — Id do contrato a renovar

Comportamento:
  1. Busca contrato e Account relacionada
  2. Valida que status é 'Ativo'
  3. Cria novo Contrato__c com DataInicio = DataFim do atual + 1
  4. Atualiza status do original para 'Expirado'
  5. Envia notificação via NotificacaoService

Exceções:
  - ContratoService.ContratoException — se status não for 'Ativo'
  - AuraHandledException — para outros erros

Governor Limits relevantes:
  - 2 SOQL queries (Contrato + Account)
  - 2 DML statements (insert novo + update original)
  - Seguro para bulk até ~50 chamadas simultâneas
```

---

## Fluxo de Dados

```
LWC contratoCard
    │ @wire getContratos(accountId)
    │
    ▼
ContratoController.getContratos()
    │ SOQL: SELECT ... FROM Contrato__c WHERE Account__c = :id WITH USER_MODE
    │
    ▼
Retorna List<Contrato__c> → renderiza no LWC
    
Usuário clica "Renovar"
    │ imperativo processarRenovacao(id)
    │
    ▼
ContratoController.processarRenovacao()
    │ chama ContratoService.renovar()
    │
    ▼
ContratoService.renovar()
    │ valida + cria novo + atualiza original
    │ chama NotificacaoService.enviar()
    │
    ▼
Toast de sucesso no LWC → refreshApex
```

---

## Limitações e Pontos de Atenção

- [Limitações conhecidas, edge cases, decisões de arquitetura relevantes]
- [Coisas que o próximo dev deve saber antes de modificar]

---

## Histórico de Alterações Relevantes

| Data | O que mudou | Por quê |
|---|---|---|
| [git log resumido dos últimos commits relevantes] | | |
```

### Para LWC Component:

Estrutura similar mas adaptada:
- Eventos emitidos (CustomEvent com detail)
- Propriedades @api expostas
- Dependências de Apex (imports)
- Estados suportados (loading, error, empty, populated)
- Slots e composição

---

## FASE 4 — Criar pasta e salvar

```bash
mkdir -p docs/tecnica

# Salva em:
docs/tecnica/[NomeClasse].md
# ou
docs/tecnica/lwc-[nomeComponente].md
```

---

## FASE 5 — Commit

```bash
git add docs/tecnica/
git commit -m "docs: add technical documentation for [NomeClasse]"
```

Exibe link para o arquivo gerado e sugere próximo passo:
se houver mais componentes sem documentação → lista os mais importantes.
