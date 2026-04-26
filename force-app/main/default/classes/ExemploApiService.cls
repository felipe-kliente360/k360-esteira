/**
 * ExemploApiService — Camada 3 de 5 (orquestracao).
 *
 * Decide:
 *   - Qual record processar (query com WITH USER_MODE)
 *   - Sync vs async (delega para Queueable em volume)
 *   - Como interpretar resposta (via Wrappers.classify)
 *   - Quando registrar log (sempre — sucesso ou falha)
 *
 * NUNCA chamar diretamente de Trigger. Trigger -> Handler -> enfileirar(...).
 *
 * Padroes:
 *   - SOQL fora de loop, com WITH USER_MODE
 *   - Sem DML em loop
 *   - Logs persistentes (ExemploIntegracaoLog__c) — registro forense de toda chamada
 *   - Excecoes ExemploApiException nao engolidas em silencio
 */
public with sharing class ExemploApiService {

    /**
     * Entrypoint @AuraEnabled — chamado por LWC (botao "Sincronizar").
     * Para 1 record so: callout sincrono.
     */
    @AuraEnabled
    public static String sincronizarAccount(Id accountId) {
        if (accountId == null) {
            throw new AuraHandledException('AccountId obrigatorio.');
        }
        try {
            return executarSync(accountId);
        } catch (Exception e) {
            throw new AuraHandledException('Falha ao sincronizar: ' + e.getMessage());
        }
    }

    /**
     * Entrypoint para volume — enfileira chunks de 10 callouts/transacao.
     * Chame deste metodo a partir de Flow `Run Asynchronously` ou Trigger Handler.
     */
    public static void enfileirarSincronizacao(Set<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) return;
        List<Id> lista = new List<Id>(accountIds);
        Integer chunkSize = 10;
        for (Integer i = 0; i < lista.size(); i += chunkSize) {
            Integer fim = Math.min(i + chunkSize, lista.size());
            Set<Id> chunk = new Set<Id>();
            for (Integer j = i; j < fim; j++) chunk.add(lista[j]);
            System.enqueueJob(new ExemploApiQueueable(chunk, 1));
        }
    }

    /**
     * Executa callout para 1 account. Usado pelo entrypoint sync e pelo Queueable.
     */
    public static String executarSync(Id accountId) {
        Account acc = [
            SELECT Id, Name, Industry, BillingCountry
            FROM Account
            WHERE Id = :accountId
            WITH USER_MODE
            LIMIT 1
        ];
        ExemploApiWrappers.AccountRequest req = ExemploApiWrappers.AccountRequest.fromAccount(acc);
        String requestJson = req.toJson();
        HttpResponse resp = ExemploApiHttpService.post('/v1/accounts', requestJson);
        ExemploApiWrappers.ResultStatus status = ExemploApiWrappers.classify(resp.getStatusCode());
        registrarLog(accountId, requestJson, resp, status, 1);
        if (status == ExemploApiWrappers.ResultStatus.FATAL) {
            throw new ExemploApiException('API rejeitou (HTTP ' + resp.getStatusCode() + '): ' + resp.getBody());
        }
        return resp.getBody();
    }

    /**
     * Persiste log da chamada — sempre, sucesso ou falha. Forense.
     * Truncar Request/Response se >32k para nao estourar LongTextArea.
     */
    public static void registrarLog(
        Id accountId,
        String requestBody,
        HttpResponse resp,
        ExemploApiWrappers.ResultStatus status,
        Integer tentativa
    ) {
        String body = resp == null ? '' : (resp.getBody() == null ? '' : resp.getBody());
        if (body.length() > 32000) body = body.substring(0, 32000);
        String reqBody = requestBody == null ? '' : requestBody;
        if (reqBody.length() > 32000) reqBody = reqBody.substring(0, 32000);
        ExemploIntegracaoLog__c log = new ExemploIntegracaoLog__c(
            Account__c = accountId,
            HttpStatus__c = resp == null ? null : resp.getStatusCode(),
            Sucesso__c = (status == ExemploApiWrappers.ResultStatus.SUCCESS),
            DataHora__c = System.now(),
            Tentativa__c = tentativa,
            Endpoint__c = '/v1/accounts',
            RequestBody__c = reqBody,
            Resposta__c = body
        );
        Database.insert(log, AccessLevel.SYSTEM_MODE);
    }
}
