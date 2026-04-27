---
description: Gera classe de teste com @testSetup, mocks, System.runAs, cobertura ≥85%
argument-hint: [arquivo-ou-classe]
allowed-tools: Read, Write
---
# Generate Apex Tests — Geração de Classes de Teste

Gera a classe de teste Apex completa para uma classe ou trigger existente,
baseada no plano de /project:test/plan ou analisando o código diretamente.

Uso: /project:test/generate NomeClasse
Uso após plano aprovado: /project:test/generate NomeClasse --from-plan

Referências: .claude/references/apex-best-practices.md

---

## FASE 1 — Verificar plano existente

Verificar se há plano de testes aprovado para a classe:
```bash
find .claude -name "test-plan-$ARGUMENTS*.md" 2>/dev/null
```

Se existir plano aprovado → gerar testes baseado nele.
Se não existir → rodar análise completa da classe (equivalente ao /project:test/plan)
               → gerar testes diretamente sem etapa de aprovação separada.

---

## FASE 2 — Verificar TestDataFactory

```bash
find force-app -name "TestDataFactory.cls" 2>/dev/null
```

Se existir: ler os métodos disponíveis e reutilizar na geração.
Se não existir: criar TestDataFactory.cls junto com a classe de teste.

---

## FASE 3 — Gerar TestDataFactory (se necessário)

Criar ou atualizar `force-app/main/default/classes/TestDataFactory.cls`
com métodos para os objetos necessários nos testes.

### Padrão obrigatório do TestDataFactory:
```apex
@isTest
public class TestDataFactory {

    /**
     * Cria Account do tipo Empresa com campos obrigatórios.
     * @param quantidade — número de registros a criar
     * @param inserir — true para inserir no banco, false para retornar sem inserir
     */
    public static List<Account> criarAccounts(Integer quantidade, Boolean inserir) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < quantidade; i++) {
            accounts.add(new Account(
                Name = 'Empresa Teste ' + i,
                Type = 'Customer',
                Phone = '11999999' + String.valueOf(i).leftPad(3, '0')
            ));
        }
        if (inserir) insert accounts;
        return accounts;
    }

    public static List<Contrato__c> criarContratos(
        List<Account> accounts, String status, Boolean inserir
    ) {
        List<Contrato__c> contratos = new List<Contrato__c>();
        for (Account acc : accounts) {
            contratos.add(new Contrato__c(
                Account__c = acc.Id,
                Status__c = status,
                DataInicio__c = Date.today(),
                DataFim__c = Date.today().addYears(1),
                ValorMensal__c = 5000
            ));
        }
        if (inserir) insert contratos;
        return contratos;
    }

    // Adicionar método para cada objeto necessário nos testes
}
```

### Regras do TestDataFactory:
- Anotado com `@isTest` (não conta no limite de código da org)
- Métodos sempre recebem `Boolean inserir` para controle de DML
- Dados realistas: nomes como "Empresa Teste N", valores numéricos válidos
- Zero hard-coded IDs
- Um método por objeto principal necessário nos testes do projeto

---

## FASE 4 — Gerar a classe de teste

### Estrutura obrigatória da classe de teste:
```apex
/**
 * Classe de teste para NomeClasse.
 * Cobertura alvo: >= 85%
 *
 * Cenários:
 * - [lista dos cenários do plano]
 */
@isTest
private class NomeClasseTest {

    // ─── Setup ────────────────────────────────────────────
    @testSetup
    static void setup() {
        // Criar todos os dados necessários UMA vez para todos os métodos
        List<Account> accounts = TestDataFactory.criarAccounts(5, true);
        TestDataFactory.criarContratos(accounts, 'Ativo', true);
    }

    // ─── Cenários positivos ───────────────────────────────

    @isTest
    static void testNomeMetodo_cenarioPositivo() {
        // Arrange
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Act
        Test.startTest();
        List<Contrato__c> resultado = NomeClasse.nomeMetodo(acc.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(3, resultado.size(),
            'Deve retornar 3 contratos ativos para a conta');
        System.assertEquals('Ativo', resultado[0].Status__c,
            'Status deve ser Ativo');
    }

    // ─── Cenários negativos ───────────────────────────────

    @isTest
    static void testNomeMetodo_semPermissao() {
        // Arrange
        Account acc = [SELECT Id FROM Account LIMIT 1];
        User userSemPermissao = criarUserBasico();

        // Act & Assert
        Test.startTest();
        System.runAs(userSemPermissao) {
            try {
                NomeClasse.nomeMetodo(acc.Id);
                System.assert(false, 'Deveria ter lançado exceção de permissão');
            } catch (AuraHandledException e) {
                System.assert(e.getMessage().contains('permissão'),
                    'Mensagem de erro deve mencionar permissão');
            }
        }
        Test.stopTest();
    }

    // ─── Bulk ─────────────────────────────────────────────

    @isTest
    static void testTrigger_bulk200Registros() {
        // Arrange — criar 200 registros para testar limite de trigger
        List<Account> accounts = TestDataFactory.criarAccounts(1, true);
        List<Contrato__c> contratos =
            TestDataFactory.criarContratos(
                new List<Account>{accounts[0]}, 'Rascunho', false
            );
        // Ajustar para 200 registros
        List<Contrato__c> bulk = new List<Contrato__c>();
        for (Integer i = 0; i < 200; i++) {
            bulk.add(contratos[0].clone(false, true));
        }

        // Act
        Test.startTest();
        insert bulk;
        Test.stopTest();

        // Assert
        System.assertEquals(200,
            [SELECT COUNT() FROM Contrato__c WHERE Status__c = 'Ativo'],
            'Todos os 200 registros devem ter sido processados corretamente');
    }

    // ─── Helpers privados ─────────────────────────────────

    private static User criarUserBasico() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@testkliente360.com',
            Username = 'testuser' + System.currentTimeMillis() + '@testkliente360.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Sao_Paulo',
            LocaleSidKey = 'pt_BR',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'pt_BR',
            ProfileId = p.Id
        );
        insert u;
        return u;
    }
}
```

### Regras obrigatórias de geração:

**Estrutura**
- `@isTest private class` (nunca public)
- `@testSetup` para dados compartilhados entre métodos
- Padrão AAA: Arrange → Act (dentro de startTest/stopTest) → Assert
- `Test.startTest()` / `Test.stopTest()` em todo método que executa DML ou async

**Nomes de métodos**
- Padrão: `test[NomeMetodo]_[descricaoCenario]()`
- Exemplos: `testGetContratos_retornaApenasAtivos()`, `testSave_semPermissaoLancaErro()`

**Assertions**
- Sempre incluir mensagem descritiva no System.assertEquals
- Verificar tipo E conteúdo (não só que não é null)
- Mínimo 2 assertions por cenário positivo
- Cenários negativos: sempre verificar tipo da exceção E mensagem

**Mocks para callouts**
```apex
// Implementar dentro da classe de teste ou como inner class
@isTest
private class NomeClasseTest {

    private class MockCalloutSucesso implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"ok","id":"12345"}');
            return res;
        }
    }

    @isTest
    static void testIntegracao_respostaSucesso() {
        Test.setMock(HttpCalloutMock.class, new MockCalloutSucesso());
        Test.startTest();
        NomeClasse.chamarIntegracao('param');
        Test.stopTest();
        // assertions
    }
}
```

**Batch / Queueable / Schedulable**
```apex
@isTest
static void testBatch_processamento() {
    // Setup: criar dados
    TestDataFactory.criarContratos(...);

    Test.startTest();
    Database.executeBatch(new NomeBatch(), 200);
    Test.stopTest();

    // Assert estado após o batch
    System.assertEquals(X, [SELECT COUNT() FROM Contrato__c WHERE Status__c = 'Processado']);
}
```

---

## FASE 5 — Verificar cobertura estimada

Após gerar, analisar o código fonte e os testes gerados:
- Listar linhas/branches do código fonte
- Mapear quais cenários cobrem cada linha
- Calcular cobertura estimada
- Se abaixo de 85%: adicionar cenários complementares automaticamente

---

## FASE 6 — Salvar arquivos

```bash
# Salvar classe de teste
# force-app/main/default/classes/NomeClasseTest.cls

# Salvar TestDataFactory (se criada/atualizada)
# force-app/main/default/classes/TestDataFactory.cls
```

Mostrar diff dos arquivos criados/modificados.

---

## FASE 7 — Rodar os testes

Pergunta: "Quer rodar os testes agora para verificar a cobertura?"

Se sim:
```bash
sf apex run test \
  --class-names NomeClasseTest \
  --target-org k360-dev \
  --result-format human \
  --code-coverage
```

Exibe resultado: cobertura atingida, testes passando/falhando.
Se algum teste falhar, analisa o erro e corrige automaticamente.

---

## FASE 8 — Próximos passos

Após geração e testes verdes:
```
✅ NomeClasseTest.cls gerada — X cenários, Y% cobertura
✅ TestDataFactory.cls criada/atualizada

Próximos passos:
1. /project:review/apex NomeClasse — code review antes do PR
2. /project:day/fim — commitar os arquivos
3. /project:git/abrir-pr — abrir Pull Request
```
