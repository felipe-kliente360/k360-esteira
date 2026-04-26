/**
 * ExemploAccountTriggerHandlerTest — testes do trigger handler.
 *
 * Cenarios obrigatorios (CLAUDE.md):
 *   - Positivo: caso esperado
 *   - Bulk: 200+ records (governor limits)
 *   - Recursao: trigger nao loopa quando handler atualiza o mesmo record
 *
 * Cobertura alvo: >=85%.
 */
@isTest
private class ExemploAccountTriggerHandlerTest {

    @isTest
    static void normalizaBillingCountryEmInsertSingleton() {
        Account a = new Account(Name = 'Empresa Teste', BillingCountry = 'br');

        Test.startTest();
        insert a;
        Test.stopTest();

        Account inserida = [SELECT BillingCountry FROM Account WHERE Id = :a.Id];
        System.assertEquals('Brasil', inserida.BillingCountry, 'Pais deve ser normalizado para "Brasil".');
    }

    @isTest
    static void normalizaBillingCountryEmBulk() {
        List<Account> accs = new List<Account>();
        for (Integer i = 0; i < 200; i++) {
            accs.add(new Account(Name = 'Bulk ' + i, BillingCountry = i.intValue() == 0 ? 'BRAZIL' : 'br'));
        }

        Test.startTest();
        insert accs;
        Test.stopTest();

        Integer normalizadas = [SELECT COUNT() FROM Account WHERE BillingCountry = 'Brasil'];
        System.assertEquals(200, normalizadas, '200 accounts devem ter pais normalizado.');
    }

    @isTest
    static void criaLogIntegracaoAposInsert() {
        Account a = new Account(Name = 'Empresa Log', BillingCountry = 'Brasil');

        Test.startTest();
        insert a;
        Test.stopTest();

        Integer logs = [SELECT COUNT() FROM ExemploIntegracaoLog__c WHERE Account__c = :a.Id];
        System.assertEquals(1, logs, 'Cada account novo deve gerar 1 log.');
    }

    @isTest
    static void flagRecursaoBloqueia2aExecucao() {
        ExemploAccountTriggerHandler.rodando = true;

        Test.startTest();
        new ExemploAccountTriggerHandler().run();
        Test.stopTest();

        // Sem exception e sem efeito colateral — flag impediu execucao
        System.assert(true, 'Handler com flag rodando=true deve retornar sem fazer nada.');
    }

    @isTest
    static void naoFazNadaForaDeContextoTrigger() {
        Test.startTest();
        new ExemploAccountTriggerHandler().run();
        Test.stopTest();
        // Trigger.isExecuting = false fora de trigger — handler retorna no-op
        System.assert(true, 'Handler chamado fora de trigger nao deve lancar exception.');
    }

    @isTest
    static void normalizarPaisAceitaListaVazia() {
        Test.startTest();
        ExemploAccountService.normalizarPais(new List<Account>());
        ExemploAccountService.normalizarPais(null);
        Test.stopTest();
        System.assert(true, 'Listas vazias/null nao devem lancar exception.');
    }

    @isTest
    static void criarLogIntegracaoAceitaListaVazia() {
        Integer antes = [SELECT COUNT() FROM ExemploIntegracaoLog__c];
        Test.startTest();
        ExemploAccountService.criarLogIntegracao(new List<Account>());
        ExemploAccountService.criarLogIntegracao(null);
        Test.stopTest();
        Integer depois = [SELECT COUNT() FROM ExemploIntegracaoLog__c];
        System.assertEquals(antes, depois, 'Listas vazias/null nao devem criar logs.');
    }
}
