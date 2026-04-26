/**
 * ExemploAccountTriggerHandler — handler seed para trigger de Account.
 *
 * Padrao obrigatorio CLAUDE.md:
 *   - Handler decide qual evento chamar (sem if-soup no trigger)
 *   - Flag estatico de recursao (impede loop infinito quando
 *     Service atualiza o mesmo registro que disparou trigger)
 *   - Logica de negocio NUNCA mora aqui — delega para Service
 *   - Bypass via Custom Setting / Permission para hot-fix em prod
 *
 * Use como base ao criar handler real. Substitua por handler do
 * objeto custom do projeto e apague Exemplo* quando nao precisar mais.
 */
public with sharing class ExemploAccountTriggerHandler {
    @TestVisible
    private static Boolean rodando = false;

    public void run() {
        if (rodando) return; // previne recursao
        if (!Trigger.isExecuting) return;

        rodando = true;
        try {
            switch on Trigger.operationType {
                when BEFORE_INSERT { ExemploAccountService.normalizarPais((List<Account>) Trigger.new); }
                when BEFORE_UPDATE { ExemploAccountService.normalizarPais((List<Account>) Trigger.new); }
                when AFTER_INSERT  { ExemploAccountService.criarLogIntegracao((List<Account>) Trigger.new); }
                when AFTER_UPDATE  { /* sem acao no exemplo */ }
                when else { /* before/after delete/undelete sem acao */ }
            }
        } finally {
            rodando = false;
        }
    }
}
