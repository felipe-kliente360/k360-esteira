@isTest
private class ExemploK360_CardControllerTest {
    @testSetup
    static void setup() {
        TestDataFactory.criarAccounts(10, true);
    }

    @isTest
    static void retornaAccountsLimitadasPorParametro() {
        Test.startTest();
        List<Account> resultado = ExemploK360_CardController.listarAccountsRecentes(3);
        Test.stopTest();

        System.assertEquals(3, resultado.size(), 'Deve respeitar o limite passado.');
    }

    @isTest
    static void aplicaLimitePadraoQuandoNull() {
        Test.startTest();
        List<Account> resultado = ExemploK360_CardController.listarAccountsRecentes(null);
        Test.stopTest();

        System.assertEquals(5, resultado.size(), 'Limite default deve ser 5.');
    }

    @isTest
    static void aplicaLimiteMaximoQuandoExcedido() {
        Test.startTest();
        List<Account> resultado = ExemploK360_CardController.listarAccountsRecentes(9999);
        Test.stopTest();

        System.assert(resultado.size() <= 50, 'Nao deve exceder o limite maximo de 50.');
    }

    @isTest
    static void aplicaLimitePadraoQuandoZeroOuNegativo() {
        Test.startTest();
        List<Account> r0 = ExemploK360_CardController.listarAccountsRecentes(0);
        List<Account> rNeg = ExemploK360_CardController.listarAccountsRecentes(-5);
        Test.stopTest();

        System.assertEquals(5, r0.size(), 'Zero deve cair no default.');
        System.assertEquals(5, rNeg.size(), 'Negativo deve cair no default.');
    }
}
