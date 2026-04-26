---
description: Plano de cenários (positivo/negativo/edge/bulk/segurança/callouts) antes de codar
argument-hint: [arquivo-ou-classe]
allowed-tools: Read, Write
---
# Plan Apex Tests — Planejamento de Testes Antes de Codar

Gera um plano completo de cenários de teste para uma Apex Class ou Trigger
ANTES de escrever as classes de teste. O dev aprova o plano e depois usa
/project:test/generate para implementar.

Uso: /project:test/plan NomeClasse
Uso interativo: /project:test/plan (pergunta qual classe)

Referências: .claude/references/apex-best-practices.md

---

## FASE 1 — Identificar o alvo

Se $ARGUMENTS informado, analisa aquela classe/trigger.
Se não, pergunta: "Qual classe ou trigger quer planejar os testes?"

Lê o arquivo fonte:
```bash
cat force-app/main/default/classes/$ARGUMENTS.cls
# ou
cat force-app/main/default/triggers/$ARGUMENTS.trigger
```

---

## FASE 2 — Análise da classe

Antes de gerar o plano, entende:

1. **Tipo de componente:**
   - Trigger → identifica os eventos (before insert, after update, etc.)
   - Controller (@AuraEnabled) → identifica métodos públicos
   - Service/Utility → identifica métodos públicos e estáticos
   - Batch/Queueable/Schedulable → identifica execute(), start(), finish()
   - REST Resource (@RestResource) → identifica métodos HTTP

2. **Dependências:**
   - Objetos Salesforce utilizados
   - Outros serviços/classes chamados
   - Callouts externos (HttpRequest, WebServiceCallout)
   - Platform Events, Custom Metadata, Custom Settings

3. **Lógica de negócio:**
   - Condições (if/else, switch)
   - Validações e exceções lançadas
   - Operações de banco (SOQL queries, DML)
   - Cálculos e transformações

---

## FASE 3 — Gerar plano de testes

Produzir plano estruturado com todos os cenários necessários.

### Estrutura por cenário:
```
Cenário #N — [Nome descritivo]
Tipo: positivo | negativo | edge case | bulk | segurança
Método testado: NomeMetodo()
Dado: [o que criar no @testSetup ou no próprio teste]
Ação: [o que executar — DML, chamada de método, trigger event]
Verificação: [o que o System.assertEquals deve confirmar]
Mocks necessários: [HttpCalloutMock, StaticResourceCalloutMock, etc.]
Governor limit relevante: [se aplicável]
```

### Categorias obrigatórias:

**Cenários positivos (happy path)**
- Fluxo principal com dados válidos
- Cada branch do código que resulta em sucesso
- Resultado esperado para cada tipo de RecordType (se aplicável)

**Cenários negativos (sad path)**
- Dados inválidos que devem lançar exceção
- Campos obrigatórios ausentes
- Relacionamentos inexistentes
- Validações de negócio que devem falhar
- Cada AuraHandledException esperada

**Edge cases**
- Lista vazia (Trigger.new com 0 registros)
- Registro único vs múltiplos registros
- Valores nulos em campos opcionais
- Valores nos limites (string máxima, número mínimo/máximo)
- RecordType não esperado
- Usuário sem permissão (com System.runAs)
- Dados com caracteres especiais

**Bulk (obrigatório — mínimo 200 registros)**
- Exatamente 200 registros (limite de trigger em DML único)
- Volume que exercita os governor limits planejados
- Performance: verificar que não há SOQL/DML em loop mesmo em bulk

**Segurança (quando aplicável)**
- System.runAs com usuário sem permissão de leitura
- System.runAs com usuário sem permissão de escrita
- System.runAs com perfil básico (não System Admin)
- Dados que deveriam ser inacessíveis por FLS

**Callouts externos (quando aplicável)**
- Mock de resposta de sucesso (HTTP 200)
- Mock de resposta de erro (HTTP 400, 500)
- Mock de timeout
- Mock de resposta com JSON malformado

**Async (quando aplicável — Batch, Queueable, Scheduled)**
- Test.startTest() → executar → Test.stopTest()
- Verificar estado após execução assíncrona
- Testar start(), execute() e finish() do Batch separadamente

---

## FASE 4 — Identificar dependências de setup

Para cada cenário, mapear o que o @testSetup precisa criar:

```
DADOS NECESSÁRIOS NO @testSetup
────────────────────────────────
Objeto: Account
  - 1 registro de tipo "Empresa" com todos os campos obrigatórios
  - 1 registro de tipo "Pessoa Física" (para cenário negativo)

Objeto: Contrato__c
  - 3 registros com status "Ativo" vinculados à Account
  - 1 registro com status "Expirado"
  - 200 registros para teste bulk

Usuários:
  - Perfil "Sales User" sem permissão de edição em Contrato__c
  - Perfil "Manager" com permissão total

Custom Metadata / Custom Settings:
  - ConfiguracaoApp__mdt: registro com flag ativo = true

Mocks necessários:
  - IntegracaoExternaCalloutMock (implementa HttpCalloutMock)
```

---

## FASE 5 — Identificar classe TestDataFactory

Verificar se já existe `TestDataFactory.cls` no projeto:
```bash
find force-app -name "TestDataFactory.cls" 2>/dev/null
```

Se existir: listar os métodos disponíveis que podem ser reutilizados.
Se não existir: sinalizar que /project:test/generate criará uma.

---

## FASE 6 — Plano final formatado

Gerar documento de plano para aprovação:

```
═══════════════════════════════════════════════════
PLANO DE TESTES — NomeClasse.cls
Gerado em: [data] | Branch: [branch atual]
═══════════════════════════════════════════════════

RESUMO
──────
Classe analisada:  NomeClasse.cls
Tipo:              Service / Controller / Trigger Handler
Métodos públicos:  X
Cenários mapeados: Y
Cobertura esperada: ~Z%

DADOS DE SETUP (@testSetup)
─────────────────────────────
[lista de objetos e registros]

MOCKS NECESSÁRIOS
──────────────────
[lista de interfaces HttpCalloutMock a implementar]

CENÁRIOS
──────────

#01 — [Nome] | POSITIVO
Método: nomeMetodo(params)
Dado:   Account ativa + 3 contratos com status "Ativo"
Ação:   NomeClasse.nomeMetodo(accountId)
Verifica:
  - System.assertEquals(3, resultado.size(), 'Deve retornar 3 contratos')
  - System.assertEquals('Ativo', resultado[0].Status__c, 'Status deve ser Ativo')

#02 — [Nome] | NEGATIVO
...

#07 — Bulk 200 registros | BULK
Dado:   200 Contrato__c inseridos
Ação:   trigger before insert com Trigger.new contendo 200 registros
Verifica:
  - System.assertEquals(200, [SELECT COUNT() FROM Contrato__c WHERE Status__c = 'Ativo'])
  - Confirmar que não há SOQL limit exceeded (test passa = sem violação)

[... demais cenários ...]

COBERTURA ESTIMADA
────────────────────
Linhas cobertas pelos cenários acima: ~X%
Linhas que precisam de cenário adicional: [lista de métodos privados complexos]

PRÓXIMOS PASSOS
────────────────
Aprovado este plano? Rode:
/project:test/generate NomeClasse
```

---

## FASE 7 — Aprovação

Perguntar: "O plano está correto? Quer ajustar algum cenário antes de gerar os testes?"

Após aprovação → sugerir /project:test/generate NomeClasse
