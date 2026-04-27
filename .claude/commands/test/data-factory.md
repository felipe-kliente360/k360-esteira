---
description: Cria/atualiza TestDataFactory.cls baseado nos campos obrigatórios reais da org
allowed-tools: Bash, Read, Write, Edit
---
# Generate Test Data Factory — TestDataFactory Completo

Cria ou atualiza a classe TestDataFactory do projeto com métodos para
todos os objetos principais definidos no CLAUDE.md, garantindo que
todos os testes do projeto usem dados consistentes e reutilizáveis.

Uso: /project:test/data-factory
Uso para adicionar objeto específico: /project:test/data-factory NomeObjeto

Referências: .claude/references/apex-best-practices.md

---

## FASE 1 — Inventário

### 1.1 Verificar TestDataFactory existente
```bash
find force-app -name "TestDataFactory.cls" 2>/dev/null
```

Se existir: ler os métodos já disponíveis.
Se não existir: criar do zero.

### 1.2 Mapear objetos do projeto

Ler o CLAUDE.md para a lista de objetos principais:
```bash
grep -A 20 "Objetos Principais" CLAUDE.md
```

Ler os objetos do retrieve para campos obrigatórios reais:
```bash
find force-app -name "*.object-meta.xml" | head -20
find force-app -name "*.field-meta.xml" | xargs grep -l "required>true" 2>/dev/null
```

Consultar via MCP os campos obrigatórios de cada objeto:
```
Quais são os campos obrigatórios de cada objeto principal do CLAUDE.md?
Verificar: label, type, required, defaultValue para cada campo.
```

### 1.3 Inventariar classes de teste existentes
```bash
find force-app -name "*Test.cls" | head -30
```

Para cada classe de teste existente, verificar como cria dados hoje —
identificar padrões inconsistentes a unificar na TestDataFactory.

---

## FASE 2 — Gerar TestDataFactory

### Estrutura obrigatória:

```apex
/**
 * TestDataFactory — Fábrica de dados para testes
 * 
 * Padrão de uso:
 *   List<Account> accounts = TestDataFactory.criarAccounts(5, true);
 *   List<Contrato__c> contratos = TestDataFactory.criarContratos(accounts, 'Ativo', true);
 *
 * Convenções:
 *   - Parâmetro Boolean inserir: true = insere no banco, false = retorna sem inserir
 *   - Dados realistas: nomes descritivos, valores plausíveis para o negócio
 *   - Zero IDs hard-coded
 *   - Nomes únicos: usar índice numérico ou System.currentTimeMillis()
 */
@isTest
public class TestDataFactory {

    // ─── OBJETOS PADRÃO SALESFORCE ─────────────────────────

    /**
     * Cria registros de Account do tipo Empresa.
     */
    public static List<Account> criarAccounts(Integer quantidade, Boolean inserir) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < quantidade; i++) {
            accounts.add(new Account(
                Name            = 'Empresa Teste ' + i,
                Type            = 'Customer',
                Industry        = 'Technology',
                Phone           = '11' + String.valueOf(900000000 + i),
                BillingCity     = 'São Paulo',
                BillingState    = 'SP',
                BillingCountry  = 'Brasil'
            ));
        }
        if (inserir) insert accounts;
        return accounts;
    }

    /**
     * Cria Account única com nome específico.
     */
    public static Account criarAccount(String nome, Boolean inserir) {
        Account acc = new Account(
            Name     = nome,
            Type     = 'Customer',
            Industry = 'Technology'
        );
        if (inserir) insert acc;
        return acc;
    }

    /**
     * Cria Contacts vinculados a Accounts.
     */
    public static List<Contact> criarContacts(
        List<Account> accounts, Boolean inserir
    ) {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < accounts.size(); i++) {
            contacts.add(new Contact(
                FirstName   = 'Contato',
                LastName    = 'Teste ' + i,
                AccountId   = accounts[i].Id,
                Email       = 'contato' + i + '@empresateste.com.br',
                Phone       = '11' + String.valueOf(980000000 + i),
                Title       = 'Gerente'
            ));
        }
        if (inserir) insert contacts;
        return contacts;
    }

    /**
     * Cria Opportunities em estágio específico.
     */
    public static List<Opportunity> criarOpportunities(
        List<Account> accounts, String stage, Boolean inserir
    ) {
        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; i < accounts.size(); i++) {
            opps.add(new Opportunity(
                Name        = accounts[i].Name + ' - Oportunidade ' + i,
                AccountId   = accounts[i].Id,
                StageName   = stage,
                CloseDate   = Date.today().addDays(30),
                Amount      = 50000 + (i * 10000)
            ));
        }
        if (inserir) insert opps;
        return opps;
    }

    // ─── OBJETOS CUSTOM DO PROJETO ─────────────────────────
    // (Gerado baseado nos objetos do CLAUDE.md)

    /**
     * Cria Contrato__c com status específico.
     */
    public static List<Contrato__c> criarContratos(
        List<Account> accounts, String status, Boolean inserir
    ) {
        List<Contrato__c> contratos = new List<Contrato__c>();
        for (Integer i = 0; i < accounts.size(); i++) {
            contratos.add(new Contrato__c(
                Account__c      = accounts[i].Id,
                Status__c       = status,
                DataInicio__c   = Date.today(),
                DataFim__c      = Date.today().addYears(1),
                ValorMensal__c  = 5000 + (i * 1000),
                Descricao__c    = 'Contrato de teste ' + i
            ));
        }
        if (inserir) insert contratos;
        return contratos;
    }

    /**
     * Cria 200 Contratos__c para testes de bulk.
     * Sempre usa o mesmo Account para simplificar.
     */
    public static List<Contrato__c> criarContratosBulk(Boolean inserir) {
        List<Account> accounts = criarAccounts(1, true);
        List<Contrato__c> bulk = new List<Contrato__c>();
        for (Integer i = 0; i < 200; i++) {
            bulk.add(new Contrato__c(
                Account__c      = accounts[0].Id,
                Status__c       = 'Ativo',
                DataInicio__c   = Date.today(),
                DataFim__c      = Date.today().addYears(1),
                ValorMensal__c  = 1000
            ));
        }
        if (inserir) insert bulk;
        return bulk;
    }

    // ─── USUÁRIOS E PERFIS ─────────────────────────────────

    /**
     * Cria usuário com perfil Standard User para testes de segurança.
     */
    public static User criarUserStandard() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            FirstName           = 'Test',
            LastName            = 'User Standard',
            Email               = 'teststandard' + System.currentTimeMillis() + '@kliente360test.com',
            Username            = 'teststandard' + System.currentTimeMillis() + '@kliente360test.com',
            Alias               = 'tstd',
            TimeZoneSidKey      = 'America/Sao_Paulo',
            LocaleSidKey        = 'pt_BR',
            EmailEncodingKey    = 'UTF-8',
            LanguageLocaleKey   = 'pt_BR',
            ProfileId           = p.Id
        );
        insert u;
        return u;
    }

    /**
     * Cria usuário com perfil System Administrator para testes de admin.
     */
    public static User criarUserAdmin() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User u = new User(
            FirstName           = 'Test',
            LastName            = 'Admin',
            Email               = 'testadmin' + System.currentTimeMillis() + '@kliente360test.com',
            Username            = 'testadmin' + System.currentTimeMillis() + '@kliente360test.com',
            Alias               = 'tadm',
            TimeZoneSidKey      = 'America/Sao_Paulo',
            LocaleSidKey        = 'pt_BR',
            EmailEncodingKey    = 'UTF-8',
            LanguageLocaleKey   = 'pt_BR',
            ProfileId           = p.Id
        );
        insert u;
        return u;
    }

    // ─── CUSTOM METADATA / SETTINGS ───────────────────────
    // (Adicionar métodos para Custom Metadata e Custom Settings
    //  necessários nos testes — ex: configurações de integração)

}
```

---

## FASE 3 — Verificar compatibilidade com testes existentes

Para cada classe `*Test.cls` existente:
```bash
grep -r "new Account\|insert acc\|Test.createAccount" force-app --include="*Test.cls" -l
```

Identificar criações de dados inline nas classes de teste.
Para cada uma, verificar se o TestDataFactory pode substituir.
Gerar lista de refatorações recomendadas (não executa automaticamente).

---

## FASE 4 — Salvar e testar

```bash
# Salva a classe
# force-app/main/default/classes/TestDataFactory.cls

# Compila para verificar sintaxe
sf project deploy validate \
  --source-dir force-app/main/default/classes/TestDataFactory.cls \
  --target-org k360-dev
```

---

## FASE 5 — Resumo

```
✅ TestDataFactory criada/atualizada

Métodos disponíveis:
  criarAccounts(n, inserir)
  criarAccount(nome, inserir)
  criarContacts(accounts, inserir)
  criarOpportunities(accounts, stage, inserir)
  criarContratos(accounts, status, inserir)
  criarContratosBulk(inserir)
  criarUserStandard()
  criarUserAdmin()

Classes de teste que podem ser refatoradas para usar TestDataFactory:
  [lista gerada na fase 3]

Próximo passo: /project:test/generate para usar a factory
```
