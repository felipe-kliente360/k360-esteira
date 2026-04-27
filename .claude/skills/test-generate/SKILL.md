---
name: test-generate
description: Generate Apex test class with @testSetup, mocks, System.runAs, AAA pattern, ≥85% coverage target. Use when user asks "criar teste", "gera test class", "test for X", "preciso testar", or after writing new Apex class without test counterpart.
allowed-tools: Read, Write, Edit, Bash
---

# Test Generate — Auto-invoked Apex Test Generation

Gera classe de teste Apex completa para Apex Class ou Trigger existente.
Segue padroes obrigatorios CLAUDE.md: 85% cobertura, @testSetup, padrao AAA,
nomes descritivos, assertions com mensagem.

Quando aplicar:
- Usuario pede "cria teste para X", "gera test class"
- Apex novo sem `*Test.cls` correspondente
- Apos modificacao significativa em classe testada

Workflow interativo: `/project:test/generate [classe]`

Pre-requisito recomendado: usar skill `test-plan` antes para definir cenarios.

---

## Pre-checks

```bash
# TestDataFactory existe?
find force-app -name "TestDataFactory.cls"

# Plano de teste existe?
find .claude -name "test-plan-*.md" 2>/dev/null
```

Se TestDataFactory ausente -> criar junto via skill `test-data-factory`.
Se plano existir -> usar como guia. Se nao, analisar codigo direto.

## Estrutura obrigatoria

```apex
/**
 * Classe de teste para NomeClasse.
 * Cobertura alvo: >= 85%
 * Cenarios: [lista]
 */
@isTest
private class NomeClasseTest {

    @testSetup
    static void setup() {
        List<Account> accounts = TestDataFactory.criarAccounts(5, true);
        TestDataFactory.criarContratos(accounts, 'Ativo', true);
    }

    // ─── Positivos ─────────────────────────────────
    @isTest
    static void testNomeMetodo_cenarioPositivo() {
        // Arrange
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Act
        Test.startTest();
        List<Contrato__c> resultado = NomeClasse.nomeMetodo(acc.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(3, resultado.size(), 'Deve retornar 3 contratos ativos');
        System.assertEquals('Ativo', resultado[0].Status__c, 'Status deve ser Ativo');
    }

    // ─── Negativos ─────────────────────────────────
    @isTest
    static void testNomeMetodo_semPermissao() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        User u = TestDataFactory.criarUserStandard();
        Test.startTest();
        System.runAs(u) {
            try {
                NomeClasse.nomeMetodo(acc.Id);
                System.assert(false, 'Deveria lancar excecao');
            } catch (AuraHandledException e) {
                System.assert(e.getMessage().contains('permissao'),
                    'Mensagem deve mencionar permissao');
            }
        }
        Test.stopTest();
    }

    // ─── Bulk ──────────────────────────────────────
    @isTest
    static void testTrigger_bulk200() {
        List<Contrato__c> bulk = TestDataFactory.criarContratosBulk(false);
        Test.startTest();
        insert bulk;
        Test.stopTest();
        System.assertEquals(200, [SELECT COUNT() FROM Contrato__c WHERE Status__c = 'Ativo']);
    }
}
```

## Regras obrigatorias

**Estrutura**
- `@isTest private class` (nunca public)
- `@testSetup` para dados compartilhados
- AAA: Arrange -> Act (em startTest/stopTest) -> Assert
- `Test.startTest()/stopTest()` em DML/async

**Nomes**
- Padrao: `test[Metodo]_[descricaoCenario]()`
- Ex: `testGetContratos_retornaApenasAtivos`, `testSave_semPermissaoLancaErro`

**Assertions**
- Sempre mensagem descritiva no `assertEquals`
- Verificar tipo E conteudo
- Min 2 assertions por cenario positivo
- Negativos: tipo da excecao + mensagem

**Mocks para callouts (inner class)**
```apex
private class MockSucesso implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HTTPResponse res = new HTTPResponse();
        res.setStatusCode(200);
        res.setBody('{"status":"ok","id":"12345"}');
        return res;
    }
}

@isTest
static void testIntegracao_sucesso() {
    Test.setMock(HttpCalloutMock.class, new MockSucesso());
    Test.startTest();
    NomeClasse.chamarIntegracao('param');
    Test.stopTest();
}
```

**Batch/Queueable**
```apex
Test.startTest();
Database.executeBatch(new NomeBatch(), 200);
Test.stopTest();
// assert estado pos-batch
```

## Cobertura

Apos gerar, mapear cenarios x linhas. Se <85%, adicionar cenarios complementares
automaticamente (branches descobertos, edge cases nao cobertos).

## Salvar e validar

Salvar em `force-app/main/default/classes/NomeClasseTest.cls`.

Oferecer: "Rodar testes agora?"
```bash
sf apex run test --class-names NomeClasseTest --target-org k360-dev \
  --result-format human --code-coverage
```

Se falhar, analisar erro e corrigir automaticamente.

Proximos passos sugeridos:
- skill `review-apex` para validar a classe testada
- `/project:day/fim` para commit
