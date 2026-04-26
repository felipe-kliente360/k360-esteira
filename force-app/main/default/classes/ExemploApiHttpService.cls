/**
 * ExemploApiHttpService — Camada 1 de 5 (transporte HTTP isolado).
 *
 * Responsabilidade unica: montar HttpRequest, enviar, devolver HttpResponse.
 * Sem business logic. Sem parsing de payload. Sem decisao de retry.
 *
 * Padroes obrigatorios:
 *   - Endpoint via Named Credential ('callout:NomeAPI_NC') — zero URL hard-coded
 *   - Timeout explicito (default 30s)
 *   - Headers minimos (Content-Type, Accept)
 *   - CalloutException encapsulada em ExemploApiException com contexto
 *
 * Use como base ao criar HttpService real do projeto. Substitua o nome do
 * NamedCredential e apague esta classe quando nao precisar mais de referencia.
 */
public with sharing class ExemploApiHttpService {
    @TestVisible
    private static final Integer TIMEOUT_MS = 30000;

    @TestVisible
    private static final String NC = 'callout:Exemplo_API_NC';

    public static HttpResponse get(String path) {
        return send(build('GET', path, null));
    }

    public static HttpResponse post(String path, String body) {
        return send(build('POST', path, body));
    }

    public static HttpResponse put(String path, String body) {
        return send(build('PUT', path, body));
    }

    public static HttpResponse del(String path) {
        return send(build('DELETE', path, null));
    }

    private static HttpRequest build(String method, String path, String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(NC + path);
        req.setMethod(method);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setTimeout(TIMEOUT_MS);
        if (body != null) {
            req.setBody(body);
        }
        return req;
    }

    private static HttpResponse send(HttpRequest req) {
        try {
            return new Http().send(req);
        } catch (System.CalloutException e) {
            throw new ExemploApiException(
                'HTTP fail [' + req.getMethod() + ' ' + req.getEndpoint() + ']: ' + e.getMessage(),
                e
            );
        }
    }
}
