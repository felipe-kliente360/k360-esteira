# Manifest Wildcard Caveats — Tipos que Wildcard `*` NÃO Cobre

Em `manifest/package.xml`, `<members>*</members>` **não funciona** para
todos os tipos de metadado. Alguns exigem membros explícitos — sem isso,
são silenciosamente ignorados em retrieve E em deploy.

## Tipos críticos que exigem members explícitos

| Tipo | Por quê wildcard falha | Exemplo de members |
|------|-----------------------|--------------------|
| `StandardValueSet` | Lista finita predefinida pela plataforma | `AccountType`, `CaseStatus`, `LeadSource`, `OpportunityStage`, `TaskStatus` |
| `GlobalValueSetTranslation` | Filhos de Global Value Set | `MinhaListaGlobal__gvs-pt_BR` |
| `Translations` | Tradução org-level | `pt_BR`, `es_MX` |
| `CustomObjectTranslation` | Tradução por objeto custom | `Conta__c-pt_BR` |
| `Settings` | Cada `*Settings` é tipo separado | `AccountSettings`, `CaseSettings`, `ChatterSettings` |
| `EmailServicesAddress` | Filhos de EmailServicesFunction | `funcao__address` |
| `ManagedTopics` | Filhos de Site/Network | nome completo |
| `BrandingSet` | Não totalmente coberto por wildcard | listar cada |

## Como descobrir o que falta na sua org

```bash
# Lista TODOS os StandardValueSet ativos na org
sf data query \
  --target-org k360-dev \
  --query "SELECT MasterLabel, Description FROM StandardValueSet" \
  --use-tooling-api

# Lista todas as traduções ativas
sf data query \
  --target-org k360-dev \
  --query "SELECT Language FROM Translations" \
  --use-tooling-api
```

## Padrão recomendado para `package.xml`

Misturar wildcard (cobertura ampla) com members explícitos (tipos
caprichosos):

```xml
<types>
    <members>*</members>
    <name>ApexClass</name>
</types>
<types>
    <members>AccountType</members>
    <members>CaseStatus</members>
    <members>LeadSource</members>
    <members>OpportunityStage</members>
    <name>StandardValueSet</name>
</types>
<types>
    <members>pt_BR</members>
    <name>Translations</name>
</types>
```

## Sintoma típico de membro faltando

Você fez retrieve, deploy de volta, e percebe que:
- Picklist de `Industry` perdeu valores customizados
- Status de Case voltou para os defaults da plataforma
- Tradução pt_BR de objetos custom sumiu

Causa: wildcard não pegou `StandardValueSet` ou `CustomObjectTranslation`.

## Como o template trata isso

`manifest/package.xml` no template ja inclui comentário `<!-- TODO -->`
nos tipos sensíveis. Após o primeiro `/project:setup/retrieve-org`,
descubra os members reais com as queries acima e edite o manifest.

Em CI: o `validate-pr.yml` não detecta members faltando — só descobre
quando deploy efetivo perder dados. Validação manual via diff antes do
merge é obrigatória ao mexer em picklists/traduções.

## Referência

- [Salesforce Metadata API Coverage](https://developer.salesforce.com/docs/metadata-coverage)
- Em dúvida sobre um tipo específico, rode:
  ```bash
  sf project list metadata --target-org k360-dev --metadata-type StandardValueSet
  ```
