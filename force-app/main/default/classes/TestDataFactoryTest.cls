/**
 * Testes para TestDataFactory.
 * Garantem que a fabrica retorna dados validos antes de outros testes
 * dependerem dela.
 */
@isTest
private class TestDataFactoryTest {
    @isTest
    static void criarAccounts_retornaQuantidadeCorretaInserindo() {
        Test.startTest();
        List<Account> accs = TestDataFactory.criarAccounts(3, true);
        Test.stopTest();

        System.assertEquals(3, accs.size(), 'Deve retornar 3 accounts');
        System.assertEquals(3, [SELECT COUNT() FROM Account WHERE Type = 'Customer'], 'Deve persistir no banco');
        for (Account a : accs) {
            System.assertNotEquals(null, a.Id, 'Account inserida deve ter Id');
            System.assertNotEquals(null, a.Name, 'Account deve ter Name');
        }
    }

    @isTest
    static void criarAccounts_naoInserindoNaoPersiste() {
        Test.startTest();
        List<Account> accs = TestDataFactory.criarAccounts(2, false);
        Test.stopTest();

        System.assertEquals(2, accs.size(), 'Deve retornar 2 accounts em memoria');
        for (Account a : accs) {
            System.assertEquals(null, a.Id, 'Account nao inserida nao tem Id');
        }
        System.assertEquals(0, [SELECT COUNT() FROM Account], 'Banco nao deve ter accounts');
    }

    @isTest
    static void criarAccount_nomeUnico() {
        Test.startTest();
        Account acc = TestDataFactory.criarAccount('Empresa Especifica', true);
        Test.stopTest();

        System.assertEquals('Empresa Especifica', acc.Name);
        System.assertNotEquals(null, acc.Id);
    }

    @isTest
    static void criarContacts_vinculaAccounts() {
        List<Account> accs = TestDataFactory.criarAccounts(2, true);

        Test.startTest();
        List<Contact> contacts = TestDataFactory.criarContacts(accs, true);
        Test.stopTest();

        System.assertEquals(2, contacts.size());
        for (Contact c : contacts) {
            System.assertNotEquals(null, c.AccountId, 'Contact deve ter AccountId');
            System.assertNotEquals(null, c.Email, 'Contact deve ter Email');
        }
    }

    @isTest
    static void criarOpportunities_comStageInformado() {
        List<Account> accs = TestDataFactory.criarAccounts(3, true);

        Test.startTest();
        List<Opportunity> opps = TestDataFactory.criarOpportunities(accs, 'Prospecting', true);
        Test.stopTest();

        System.assertEquals(3, opps.size());
        for (Opportunity o : opps) {
            System.assertEquals('Prospecting', o.StageName);
            System.assertNotEquals(null, o.AccountId);
            System.assertEquals(true, o.Amount > 0);
        }
    }

    @isTest
    static void criarUserStandard_geraUsuarioValido() {
        Test.startTest();
        User u = TestDataFactory.criarUserStandard();
        Test.stopTest();

        System.assertNotEquals(null, u.Id);
        System.assertEquals('pt_BR', u.LanguageLocaleKey);
        System.assertEquals('America/Sao_Paulo', u.TimeZoneSidKey);
    }

    @isTest
    static void criarUserAdmin_geraAdminValido() {
        Test.startTest();
        User u = TestDataFactory.criarUserAdmin();
        Test.stopTest();

        System.assertNotEquals(null, u.Id);
        System.assertNotEquals(null, u.Username);
    }

    @isTest
    static void bulk200_naoEstoraGovernorLimits() {
        Test.startTest();
        List<Account> accs = TestDataFactory.criarAccounts(200, true);
        Test.stopTest();

        System.assertEquals(200, accs.size(), 'Bulk 200 deve passar');
        System.assertEquals(200, [SELECT COUNT() FROM Account WHERE Type = 'Customer']);
    }
}
