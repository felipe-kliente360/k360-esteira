/**
 * ExemploK360_ApiException — exception customizada do exemplo de integracao.
 *
 * Use exception especifica em vez de System.Exception generico — facilita
 * tratamento granular no Service / Queueable e em retry decisions.
 */
public class ExemploK360_ApiException extends Exception {}
