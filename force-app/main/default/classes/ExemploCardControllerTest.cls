@isTest
private class ExemploCardControllerTest {
    @testSetup
    static void setup() {
        TestDataFactory.criarAccounts(10, true);
    }

    @isTest
    static void retornaAccountsLimitadasPorParametro() {
        Test.startTest();
        List<Account> resultado = ExemploCardController.listarAccountsRecentes(3);
        Test.stopTest();

        System.assertEquals(3, resultado.size(), 'Deve respeitar o limite passado.');
    }

    @isTest
    static void aplicaLimitePadraoQuandoNull() {
        Test.startTest();
        List<Account> resultado = ExemploCardController.listarAccountsRecentes(null);
        Test.stopTest();

        System.assertEquals(5, resultado.size(), 'Limite default deve ser 5.');
    }

    @isTest
    static void aplicaLimiteMaximoQuandoExcedido() {
        Test.startTest();
        List<Account> resultado = ExemploCardController.listarAccountsRecentes(9999);
        Test.stopTest();

        System.assert(resultado.size() <= 50, 'Nao deve exceder o limite maximo de 50.');
    }

    @isTest
    static void aplicaLimitePadraoQuandoZeroOuNegativo() {
        Test.startTest();
        List<Account> r0 = ExemploCardController.listarAccountsRecentes(0);
        List<Account> rNeg = ExemploCardController.listarAccountsRecentes(-5);
        Test.stopTest();

        System.assertEquals(5, r0.size(), 'Zero deve cair no default.');
        System.assertEquals(5, rNeg.size(), 'Negativo deve cair no default.');
    }
}
