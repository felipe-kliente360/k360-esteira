---
name: test-plan
description: Plan test scenarios (positive/negative/edge/bulk/security/callouts) before coding tests. Use when user asks "que cenarios testar", "plano de testes", "antes de codar test", "what to test", or before generating Apex test class for new/modified class.
allowed-tools: Read, Write
---

# Test Plan — Auto-invoked Test Scenario Planning

Planejamento de cenarios de teste Apex ANTES de codar a classe de teste.
Mapeia tipo do componente, dependencias, cenarios obrigatorios e dados
de @testSetup. Output e plano para aprovacao, nao codigo.

Quando aplicar:
- Usuario pergunta "o que devo testar?", "quais cenarios?"
- Antes de criar classe de teste para Apex existente
- Apos modificar logica que precisa nova cobertura

Workflow interativo: `/project:test/plan [classe]`

Para gerar a classe de teste apos plano aprovado, usar skill `test-generate`.

---

## Analise da classe alvo

Identificar tipo:
- Trigger -> eventos (before/after insert/update/delete)
- Controller (@AuraEnabled) -> metodos publicos expostos
- Service/Utility -> metodos publicos staticos
- Batch/Queueable/Schedulable -> execute/start/finish
- @RestResource -> metodos HTTP

Mapear dependencias:
- SObjects usados
- Outras classes/services chamados
- Callouts (HttpRequest, WebServiceCallout)
- Platform Events, Custom Metadata, Custom Settings

## Categorias obrigatorias de cenarios

### Positivos (happy path)
- Fluxo principal com dados validos
- Cada branch que resulta em sucesso
- Resultado por RecordType (se aplicavel)

### Negativos (sad path)
- Dados invalidos -> excecao esperada
- Campos obrigatorios ausentes
- Validacoes de negocio que falham
- Cada AuraHandledException esperada

### Edge cases
- Lista vazia (Trigger.new com 0 registros)
- Registro unico vs multiplos
- Valores nulos em campos opcionais
- Limites (string maxima, numero min/max)
- Caracteres especiais
- Usuario sem permissao (System.runAs)

### Bulk (OBRIGATORIO — minimo 200 registros)
- Exatamente 200 (limite trigger DML)
- Verificar ausencia de SOQL/DML em loop em volume
- Performance (CPU time)

### Seguranca (quando aplicavel)
- System.runAs com perfil basico
- Usuario sem permissao Read/Edit
- Dados inacessiveis por FLS

### Callouts (quando aplicavel)
- Mock sucesso (HTTP 200)
- Mock erro (HTTP 400, 500)
- Mock timeout
- Mock JSON malformado

### Async (quando aplicavel)
- Test.startTest/stopTest envolve execucao
- Estado verificado apos execucao assincrona
- Batch: testar start/execute/finish separadamente

## Formato do plano

```
PLANO DE TESTES — NomeClasse.cls
═════════════════════════════════
Tipo: [Service/Controller/Trigger Handler]
Metodos publicos: X | Cenarios mapeados: Y
Cobertura esperada: ~Z%

DADOS @testSetup
  Account: 1 Empresa + 1 Pessoa Fisica
  Contrato__c: 3 Ativos + 1 Expirado
  Users: 1 sem permissao + 1 Manager

MOCKS
  IntegracaoCalloutMock (implements HttpCalloutMock)

CENARIOS
#01 [Nome] | POSITIVO
  Dado: [setup]
  Acao: NomeClasse.metodo(params)
  Verifica: assertEquals(X, ...) com mensagem

#02 [Nome] | NEGATIVO
  ...

#07 Bulk 200 | BULK
  ...
```

Verificar TestDataFactory existente:
```bash
find force-app -name "TestDataFactory.cls"
```

Listar metodos disponiveis para reuso, ou sinalizar criacao via skill `test-data-factory`.

Apos plano aprovado, sugerir gerar classe via skill `test-generate` ou `/project:test/generate`.
