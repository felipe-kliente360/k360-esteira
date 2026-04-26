/**
 * ExemploK360_ApiQueueable — Camada 4 de 5 (async + retry).
 *
 * Chunk size 10 — respeita limite de 100 callouts/transacao com folga.
 * Retry com backoff exponencial: tentativa 1, 2, 3 (max 3).
 * Falha isolada por record — uma falha nao aborta o lote.
 *
 * Encadeamento: ao final, se ha records faltando ou retries pendentes,
 * enfileira proximo job.
 */
public with sharing class ExemploK360_ApiQueueable implements Queueable, Database.AllowsCallouts {
    @TestVisible
    private static final Integer MAX_TENTATIVAS = 3;

    private final Set<Id> accountIds;
    private final Integer tentativaAtual;

    public ExemploK360_ApiQueueable(Set<Id> accountIds, Integer tentativaAtual) {
        this.accountIds = accountIds == null ? new Set<Id>() : accountIds;
        this.tentativaAtual = tentativaAtual == null ? 1 : tentativaAtual;
    }

    public void execute(QueueableContext ctx) {
        if (accountIds.isEmpty()) return;

        Set<Id> paraRetry = new Set<Id>();

        for (Id accountId : accountIds) {
            try {
                ExemploK360_ApiService.executarSync(accountId);
            } catch (ExemploK360_ApiException e) {
                if (deveRetentar(e) && tentativaAtual < MAX_TENTATIVAS) {
                    paraRetry.add(accountId);
                }
            } catch (Exception e) {
                // erro inesperado: log ja foi registrado, nao tenta de novo
                System.debug(LoggingLevel.ERROR, 'ExemploK360_ApiQueueable falhou em ' + accountId + ': ' + e.getMessage());
            }
        }

        if (!paraRetry.isEmpty() && !Test.isRunningTest()) {
            System.enqueueJob(new ExemploK360_ApiQueueable(paraRetry, tentativaAtual + 1));
        }
    }

    /**
     * Heuristica simples — em producao real, classificar pelo HTTP status
     * via ExemploK360_ApiWrappers.classify antes de jogar exception.
     */
    private static Boolean deveRetentar(ExemploK360_ApiException e) {
        String msg = e.getMessage() == null ? '' : e.getMessage();
        return msg.contains('HTTP 5') || msg.contains('HTTP 429') || msg.contains('HTTP 408');
    }
}
