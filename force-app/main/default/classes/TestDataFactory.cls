/**
 * TestDataFactory - Fabrica de dados para testes Apex.
 *
 * Padrao de uso:
 *   List<Account> accs = TestDataFactory.criarAccounts(5, true);
 *   List<Contact> cts  = TestDataFactory.criarContacts(accs, true);
 *
 * Convencoes obrigatorias:
 *   - Boolean inserir: true insere no banco, false retorna sem inserir
 *   - Dados realistas (nomes descritivos, valores plausiveis)
 *   - Zero IDs hard-coded
 *   - Nomes unicos via indice ou System.currentTimeMillis()
 *
 * Esta e a versao SEED do template. Adicione metodos para os
 * objetos custom do seu projeto (Contrato__c, Proposta__c, etc.)
 * conforme forem criados.
 */
@isTest
public class TestDataFactory {
    public static List<Account> criarAccounts(Integer quantidade, Boolean inserir) {
        List<Account> accs = new List<Account>();
        for (Integer i = 0; i < quantidade; i++) {
            accs.add(
                new Account(
                    Name = 'Empresa Teste ' + i,
                    Type = 'Customer',
                    Industry = 'Technology',
                    Phone = '11' + String.valueOf(900000000 + i),
                    BillingCity = 'Sao Paulo',
                    BillingState = 'SP',
                    BillingCountry = 'Brasil'
                )
            );
        }
        if (inserir) {
            insert accs;
        }
        return accs;
    }

    public static Account criarAccount(String nome, Boolean inserir) {
        Account acc = new Account(Name = nome, Type = 'Customer', Industry = 'Technology');
        if (inserir) {
            insert acc;
        }
        return acc;
    }

    public static List<Contact> criarContacts(List<Account> accounts, Boolean inserir) {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < accounts.size(); i++) {
            contacts.add(
                new Contact(
                    FirstName = 'Contato',
                    LastName = 'Teste ' + i,
                    AccountId = accounts[i].Id,
                    Email = 'contato' + i + '@empresateste.com.br',
                    Phone = '11' + String.valueOf(980000000 + i),
                    Title = 'Gerente'
                )
            );
        }
        if (inserir) {
            insert contacts;
        }
        return contacts;
    }

    public static List<Opportunity> criarOpportunities(List<Account> accounts, String stage, Boolean inserir) {
        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; i < accounts.size(); i++) {
            opps.add(
                new Opportunity(
                    Name = accounts[i].Name + ' - Op ' + i,
                    AccountId = accounts[i].Id,
                    StageName = stage,
                    CloseDate = Date.today().addDays(30),
                    Amount = 50000 + (i * 10000)
                )
            );
        }
        if (inserir) {
            insert opps;
        }
        return opps;
    }

    public static User criarUserStandard() {
        return criarUser('Standard User', 'tstd');
    }

    public static User criarUserAdmin() {
        return criarUser('System Administrator', 'tadm');
    }

    private static User criarUser(String profileName, String aliasPrefix) {
        Profile p = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];
        Long ts = System.currentTimeMillis();
        User u = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = aliasPrefix + ts + '@kliente360test.invalid',
            Username = aliasPrefix + ts + '@kliente360test.invalid',
            Alias = aliasPrefix,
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
