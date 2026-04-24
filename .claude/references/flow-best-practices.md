# Salesforce Flow Best Practices — Referência para Skills

Referência para a skill design-flow-architecture.
Baseada no Salesforce Flow Developer Center 2025/2026.

---

## Tipos de Flow e Quando Usar

| Tipo | Trigger | Quando usar |
|---|---|---|
| Record-Triggered (Before Save) | Criação/update de registro, antes do save | Atualizar campos do próprio registro triggering — rápido, sem DML extra |
| Record-Triggered (After Save) | Criação/update de registro, após o save | Criar/atualizar registros relacionados, enviar emails, chamar Apex |
| Schedule-Triggered | Data/hora agendada | Manutenção noturna, lembretes, relatórios periódicos |
| Platform Event-Triggered | Publicação de Platform Event | Integrações assíncronas, event-driven architecture |
| Screen Flow | Ação do usuário | Wizards, formulários guiados, processos multi-step |
| Autolaunched (sem trigger) | Chamado por outro flow, Apex, API | Subflows reutilizáveis, lógica modular |

---

## Before Save vs After Save — Decisão

**Use Before Save quando:**
- Atualizar campos do próprio registro que triggerou o flow
- Validações simples (alternativa a Validation Rules)
- Cálculos rápidos antes do save
- **Vantagem:** Sem DML extra, mais rápido, menor consumo de limits

**Use After Save quando:**
- Criar ou atualizar registros relacionados
- Enviar emails ou notificações
- Chamar Apex invocable
- Precisar do ID do registro (só existe após o save)
- Publicar Platform Events

**Regra crítica:** Nunca usar After Save para atualizar o próprio registro triggering.
Cada update extra = 1 DML extra = risco de recursão e governor limits.

---

## Order of Execution — Onde o Flow entra

```
1. System Validation Rules
2. Apex Before Triggers
3. *** FLOW — Before Save ***
4. Standard Validation Rules (Duplicate Rules, Required Fields)
5. Record Saved to Database
6. Apex After Triggers
7. *** FLOW — After Save ***
8. Assignment Rules (Lead/Case)
9. Workflow Rules (legado)
10. Escalation Rules
```

---

## Bulkification em Flows

Flows processam até 200 registros por transação (mesmo limite dos Triggers).
Projetado corretamente, o Flow é automaticamente bulk-safe.

### Antipatterns de bulkification em Flow

**ERRADO — Get Records dentro de Loop:**
```
Loop: para cada Oportunidade
  → Get Records: busca Account relacionada  ← query por iteração!
  → Assignment: atualiza campo
```

**CORRETO — Get Records antes do Loop:**
```
Get Records: busca todas as Accounts relacionadas (operador "In")
Loop: para cada Oportunidade
  → Assignment: usa collection das Accounts (sem nova query)
Update Records: atualiza todos fora do loop
```

**ERRADO — Update Records dentro de Loop:**
```
Loop: para cada Contrato
  → Update Records: salva o registro  ← DML por iteração!
```

**CORRETO — Collection Assignment + Update fora do Loop:**
```
Loop: para cada Contrato
  → Assignment: adiciona a collection "ContratosParaAtualizar"
Update Records: atualiza a collection inteira (1 DML)
```

### Verificar coleção antes de DML
```
Decision: {!ContratosParaAtualizar.size} Greater Than 0
  → SIM: Update Records
  → NÃO: fim (evita erro em coleção vazia)
```

---

## Conflitos de Automação — Ordem e Recursão

### Problema: múltiplos flows no mesmo objeto
Se um objeto tem vários Record-Triggered Flows Before Save:
- Salesforce não garante a ordem de execução
- Dois flows podem sobrescrever o mesmo campo

**Solução:** Consolidar em um único flow por objeto por tipo (before/after).
Usar subflows para modularizar sem multiplicar entry points.

### Problema: recursão
Flow After Save atualiza o registro → trigger novamente o flow.

**Solução:** Usar Entry Conditions corretas:
- "Only when a record is created or updated" com condição específica
- Nunca usar "Every time" sem condição de campo
- Testar com System.debug para confirmar que não reentra

### Coexistência Flow + Apex Trigger
Ambos podem existir no mesmo objeto. Atenção:
- Apex Before Trigger roda ANTES do Flow Before Save
- Apex After Trigger roda ANTES do Flow After Save
- Se Apex já faz a lógica, não duplicar no Flow

---

## Nomenclatura (padrão do projeto)

| Tipo | Padrão | Exemplo |
|---|---|---|
| Record-Triggered | `NomeObjeto_DescricaoAcao` | `Contrato_CalcularValorTotal` |
| Screen Flow | `SF_NomeProcesso` | `SF_QualificacaoLead` |
| Scheduled | `SCH_NomeProcesso` | `SCH_AlertaContratoExpirando` |
| Autolaunched (subflow) | `SUB_NomeProcesso` | `SUB_EnviarNotificacaoEquipe` |
| Platform Event | `PE_NomeEvento` | `PE_ProcessarPedidoIntegracao` |

---

## Quando o Flow Não é Suficiente → Usar Apex

| Situação | Por quê ir para Apex |
|---|---|
| Volume > 10.000 registros por execução | Flow tem limite de 250.000 interviews/dia |
| Lógica de negócio muito complexa | +20 elementos = difícil de manter |
| Callouts HTTP customizados | Flow suporta HTTP callouts mas limitado |
| Processamento assíncrono de massa | Usar Batch Apex |
| Lógica de recursão controlada | Mais fácil gerenciar em Apex |
| Integração bidirecional complexa | Apex Trigger + Queueable |

---

## Checklist de Flow antes de Ativar

- [ ] Tipo correto (Before/After Save) para a necessidade?
- [ ] Entry Conditions evitam processamento desnecessário?
- [ ] Get Records fora de Loops (não por iteração)?
- [ ] Update/Create Records fora de Loops (não DML por iteração)?
- [ ] Verificação de coleção vazia antes de DML?
- [ ] Nenhum outro flow no mesmo objeto/tipo com conflito potencial?
- [ ] Sem update do próprio registro triggering em After Save?
- [ ] Testado com 200+ registros em sandbox (bulk)?
- [ ] Nomenclatura segue padrão do projeto?
- [ ] Testado em sandbox antes de ativar em produção?
- [ ] Flow legacy (Workflow Rule / Process Builder) desativado se substituído?
