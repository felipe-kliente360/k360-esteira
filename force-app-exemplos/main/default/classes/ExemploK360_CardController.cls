/**
 * ExemploK360_CardController — controller seed do componente c-exemploK360Card.
 *
 * Padrao demonstrado:
 *   - @AuraEnabled(cacheable=true) → habilita @wire e cache no client
 *   - WITH USER_MODE → respeita CRUD/FLS do usuario corrente
 *   - SOQL fora de loop, com LIMIT, parametro bindado
 *   - AuraHandledException com mensagem util ao usuario
 *   - sem PII em logs
 *
 * Use como base ao criar novo controller de LWC. Substitua pelo controller
 * real do projeto e apague este quando nao precisar mais de referencia.
 */
public with sharing class ExemploK360_CardController {
    private static final Integer LIMITE_MAXIMO = 50;

    @AuraEnabled(cacheable=true)
    public static List<Account> listarAccountsRecentes(Integer limite) {
        Integer qtde = (limite == null || limite <= 0) ? 5 : Math.min(limite, LIMITE_MAXIMO);
        try {
            return [
                SELECT Id, Name, Industry
                FROM Account
                WITH USER_MODE
                ORDER BY CreatedDate DESC
                LIMIT :qtde
            ];
        } catch (System.QueryException e) {
            throw new AuraHandledException('Nao foi possivel carregar accounts: ' + e.getMessage());
        }
    }
}
