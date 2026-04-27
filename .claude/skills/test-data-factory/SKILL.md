---
name: test-data-factory
description: Create or update TestDataFactory.cls with reusable methods for test data based on real required fields from org. Use when user mentions "TestDataFactory", "fabrica de dados", asks to create test data utility, or when test-generate detects missing factory.
allowed-tools: Read, Write, Edit, Bash
---

# Test Data Factory — Auto-invoked Factory Generation

Cria ou atualiza `force-app/main/default/classes/TestDataFactory.cls` com
metodos reutilizaveis para todos objetos do projeto, baseado em campos
obrigatorios reais da org.

Quando aplicar:
- Usuario menciona "TestDataFactory", "fabrica de teste"
- Skill `test-generate` detecta ausencia da factory
- Necessidade de unificar criacao de dados em testes existentes

Workflow interativo: `/project:test/data-factory [objeto]`

Referencia: `.claude/references/apex-best-practices.md`

---

## Inventario

```bash
# Factory existente?
find force-app -name "TestDataFactory.cls"

# Objetos do projeto
grep -A 20 "Objetos Principais" CLAUDE.md
find force-app -name "*.object-meta.xml" | head -20

# Campos obrigatorios
find force-app -name "*.field-meta.xml" | xargs grep -l "required>true" 2>/dev/null

# Classes de teste existentes (identificar criacao inline a unificar)
find force-app -name "*Test.cls"
```

Via MCP (se disponivel): consultar campos obrigatorios reais de cada objeto principal.

## Estrutura obrigatoria

```apex
/**
 * TestDataFactory — Fabrica de dados para testes
 * Padrao: criarObjetos(quantidade, inserir) ou criarObjeto(params, inserir)
 * Convencoes: Boolean inserir, dados realistas, zero IDs hard-coded
 */
@isTest
public class TestDataFactory {

    // ─── PADRAO SALESFORCE ──────────────────────────────────
    public static List<Account> criarAccounts(Integer qtd, Boolean inserir) {
        List<Account> accs = new List<Account>();
        for (Integer i = 0; i < qtd; i++) {
            accs.add(new Account(
                Name = 'Empresa Teste ' + i,
                Type = 'Customer',
                Industry = 'Technology',
                Phone = '11' + String.valueOf(900000000 + i),
                BillingCity = 'Sao Paulo',
                BillingState = 'SP',
                BillingCountry = 'Brasil'
            ));
        }
        if (inserir) insert accs;
        return accs;
    }

    public static List<Contact> criarContacts(List<Account> accs, Boolean inserir) {
        List<Contact> cts = new List<Contact>();
        for (Integer i = 0; i < accs.size(); i++) {
            cts.add(new Contact(
                FirstName = 'Contato', LastName = 'Teste ' + i,
                AccountId = accs[i].Id,
                Email = 'contato' + i + '@empresateste.com.br'
            ));
        }
        if (inserir) insert cts;
        return cts;
    }

    public static List<Opportunity> criarOpportunities(
        List<Account> accs, String stage, Boolean inserir
    ) {
        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; i < accs.size(); i++) {
            opps.add(new Opportunity(
                Name = accs[i].Name + ' - Op ' + i,
                AccountId = accs[i].Id,
                StageName = stage,
                CloseDate = Date.today().addDays(30),
                Amount = 50000 + (i * 10000)
            ));
        }
        if (inserir) insert opps;
        return opps;
    }

    // ─── OBJETOS CUSTOM DO PROJETO ──────────────────────────
    public static List<Contrato__c> criarContratos(
        List<Account> accs, String status, Boolean inserir
    ) {
        List<Contrato__c> cs = new List<Contrato__c>();
        for (Integer i = 0; i < accs.size(); i++) {
            cs.add(new Contrato__c(
                Account__c = accs[i].Id,
                Status__c = status,
                DataInicio__c = Date.today(),
                DataFim__c = Date.today().addYears(1),
                ValorMensal__c = 5000 + (i * 1000)
            ));
        }
        if (inserir) insert cs;
        return cs;
    }

    public static List<Contrato__c> criarContratosBulk(Boolean inserir) {
        List<Account> accs = criarAccounts(1, true);
        List<Contrato__c> bulk = new List<Contrato__c>();
        for (Integer i = 0; i < 200; i++) {
            bulk.add(new Contrato__c(
                Account__c = accs[0].Id,
                Status__c = 'Ativo',
                DataInicio__c = Date.today(),
                DataFim__c = Date.today().addYears(1),
                ValorMensal__c = 1000
            ));
        }
        if (inserir) insert bulk;
        return bulk;
    }

    // ─── USUARIOS ───────────────────────────────────────────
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
            FirstName = 'Test', LastName = 'User',
            Email = aliasPrefix + ts + '@kliente360test.com',
            Username = aliasPrefix + ts + '@kliente360test.com',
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
```

## Regras

- `@isTest public class` (nao conta no limite de codigo)
- Todos metodos com `Boolean inserir`
- Dados realistas (nomes descritivos, valores plausiveis)
- Zero IDs hard-coded
- Nomes unicos via indice ou `System.currentTimeMillis()`
- Adicionar metodos para Custom Metadata/Settings necessarios

## Validar

```bash
sf project deploy validate \
  --source-dir force-app/main/default/classes/TestDataFactory.cls \
  --target-org k360-dev
```

Listar classes de teste existentes que podem ser refatoradas para usar a factory.
