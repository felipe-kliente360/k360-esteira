/**
 * ExemploK360_AccountService — logica de negocio para Account.
 *
 * Padroes obrigatorios:
 *   - Bulkificado: opera em List, nunca em record unico
 *   - Zero SOQL/DML em loop
 *   - Metodos publicos pequenos (1 responsabilidade cada)
 *   - WITH USER_MODE em qualquer SOQL
 *   - DML com AccessLevel.SYSTEM_MODE so em log/auditoria
 *
 * Use como base ao criar service real. Apague junto com ExemploK360_*
 * quando o time tiver componentes reais.
 */
public with sharing class ExemploK360_AccountService {

    /**
     * Normaliza campo BillingCountry — exemplo de logica before-save.
     * Trigger BEFORE_INSERT/UPDATE chama aqui para enriquecer o record
     * antes de gravar (sem precisar de DML adicional).
     */
    public static void normalizarPais(List<Account> accounts) {
        if (accounts == null || accounts.isEmpty()) return;
        for (Account acc : accounts) {
            if (String.isBlank(acc.BillingCountry)) continue;
            String pais = acc.BillingCountry.trim().toLowerCase();
            if (pais == 'brasil' || pais == 'br' || pais == 'brazil') {
                acc.BillingCountry = 'Brasil';
            }
        }
    }

    /**
     * Cria log de integracao para cada Account novo — exemplo de
     * logica after-insert. Bulk insert num so DML.
     */
    public static void criarLogIntegracao(List<Account> accounts) {
        if (accounts == null || accounts.isEmpty()) return;
        List<ExemploK360_IntegracaoLog__c> logs = new List<ExemploK360_IntegracaoLog__c>();
        for (Account acc : accounts) {
            logs.add(new ExemploK360_IntegracaoLog__c(
                Account__c = acc.Id,
                Sucesso__c = true,
                DataHora__c = System.now(),
                Tentativa__c = 0,
                Endpoint__c = 'trigger-after-insert',
                Resposta__c = 'Account criado: ' + acc.Name
            ));
        }
        Database.insert(logs, AccessLevel.SYSTEM_MODE);
    }
}
