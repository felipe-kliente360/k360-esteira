/**
 * ExemploK360_ApiServiceTest — testes do exemplo de integracao REST.
 *
 * Demonstra padroes obrigatorios para test class de callout:
 *   - HttpCalloutMock para simular respostas HTTP (sucesso, erro, retry)
 *   - @TestSetup para dados compartilhados
 *   - Test.startTest() / stopTest() ao redor da chamada async
 *   - Asserts em log persistente (forense rastreavel)
 *
 * Cobertura alvo: >=85%. Cenarios: positivo, FATAL, RETRYABLE, bulk, sem id.
 */
@isTest
private class ExemploK360_ApiServiceTest {

    @testSetup
    static void setup() {
        TestDataFactory.criarAccounts(3, true);
    }

    private class MockSucesso implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse r = new HttpResponse();
            r.setStatusCode(201);
            r.setBody('{"id":"ext-123","status":"created"}');
            return r;
        }
    }

    private class MockErroFatal implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse r = new HttpResponse();
            r.setStatusCode(400);
            r.setBody('{"code":"INVALID","message":"campo obrigatorio ausente"}');
            return r;
        }
    }

    private class MockErroRetryable implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse r = new HttpResponse();
            r.setStatusCode(503);
            r.setBody('{"code":"UNAVAILABLE","message":"tente novamente"}');
            return r;
        }
    }

    @isTest
    static void executarSyncSucessoRegistraLogPositivo() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockSucesso());

        Test.startTest();
        String body = ExemploK360_ApiService.executarSync(acc.Id);
        Test.stopTest();

        System.assert(body.contains('ext-123'), 'Body deve conter id externo.');
        ExemploK360_IntegracaoLog__c log = [
            SELECT Sucesso__c, HttpStatus__c
            FROM ExemploK360_IntegracaoLog__c
            WHERE Account__c = :acc.Id
            LIMIT 1
        ];
        System.assertEquals(true, log.Sucesso__c, 'Log deve marcar sucesso=true.');
        System.assertEquals(201, log.HttpStatus__c, 'Status 201 deve ser persistido.');
    }

    @isTest
    static void executarSyncFatalLancaExcecao() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockErroFatal());

        Test.startTest();
        Boolean lancou = false;
        try {
            ExemploK360_ApiService.executarSync(acc.Id);
        } catch (ExemploK360_ApiException e) {
            lancou = true;
        }
        Test.stopTest();

        System.assert(lancou, 'Deve lancar ExemploK360_ApiException em HTTP 4xx FATAL.');
        ExemploK360_IntegracaoLog__c log = [
            SELECT Sucesso__c, HttpStatus__c
            FROM ExemploK360_IntegracaoLog__c
            WHERE Account__c = :acc.Id
            LIMIT 1
        ];
        System.assertEquals(false, log.Sucesso__c, 'Log deve marcar sucesso=false.');
        System.assertEquals(400, log.HttpStatus__c);
    }

    @isTest
    static void enfileirarSincronizacaoCriaJobs() {
        List<Account> accs = [SELECT Id FROM Account];
        Set<Id> ids = new Map<Id, Account>(accs).keySet();
        Test.setMock(HttpCalloutMock.class, new MockSucesso());

        Test.startTest();
        ExemploK360_ApiService.enfileirarSincronizacao(ids);
        Test.stopTest();

        // 3 accounts, chunk 10 → 1 job só
        Integer logs = [SELECT COUNT() FROM ExemploK360_IntegracaoLog__c];
        System.assertEquals(3, logs, 'Cada account no chunk gera 1 log.');
    }

    @isTest
    static void enfileirarSincronizacaoComSetVazioNaoLancaErro() {
        Test.startTest();
        ExemploK360_ApiService.enfileirarSincronizacao(new Set<Id>());
        ExemploK360_ApiService.enfileirarSincronizacao(null);
        Test.stopTest();

        Integer logs = [SELECT COUNT() FROM ExemploK360_IntegracaoLog__c];
        System.assertEquals(0, logs, 'Set vazio/null nao gera callouts.');
    }

    @isTest
    static void sincronizarAccountSemIdLancaAuraException() {
        Test.startTest();
        Boolean lancou = false;
        try {
            ExemploK360_ApiService.sincronizarAccount(null);
        } catch (AuraHandledException e) {
            lancou = true;
        }
        Test.stopTest();
        System.assert(lancou, 'AccountId null deve lancar AuraHandledException.');
    }

    @isTest
    static void classifyMapeamentoStatusCorreto() {
        System.assertEquals(ExemploK360_ApiWrappers.ResultStatus.SUCCESS, ExemploK360_ApiWrappers.classify(200));
        System.assertEquals(ExemploK360_ApiWrappers.ResultStatus.SUCCESS, ExemploK360_ApiWrappers.classify(201));
        System.assertEquals(ExemploK360_ApiWrappers.ResultStatus.RETRYABLE, ExemploK360_ApiWrappers.classify(429));
        System.assertEquals(ExemploK360_ApiWrappers.ResultStatus.RETRYABLE, ExemploK360_ApiWrappers.classify(503));
        System.assertEquals(ExemploK360_ApiWrappers.ResultStatus.FATAL, ExemploK360_ApiWrappers.classify(400));
        System.assertEquals(ExemploK360_ApiWrappers.ResultStatus.FATAL, ExemploK360_ApiWrappers.classify(404));
    }
}
