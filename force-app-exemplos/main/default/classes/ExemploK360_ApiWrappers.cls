/**
 * ExemploK360_ApiWrappers — Camada 2 de 5 (DTOs request/response).
 *
 * Wrappers sao objetos serializaveis que casam com o contrato JSON da API.
 * Mantenha-os passivos — sem logica de negocio. Conversao SF↔API fica
 * em metodos estaticos `fromAccount` / `toResultado`.
 *
 * Padroes:
 *   - Campos publicos casando com nomes JSON da API (use @SerializedName style se diferente)
 *   - Conversao centralizada (nao duplicar no Service)
 *   - Codigos de status mapeados em metodos puros
 */
public class ExemploK360_ApiWrappers {

    public class AccountRequest {
        public String externalId;
        public String name;
        public String industry;
        public String country;

        public static AccountRequest fromAccount(Account acc) {
            AccountRequest r = new AccountRequest();
            r.externalId = acc.Id;
            r.name = acc.Name;
            r.industry = acc.Industry;
            r.country = acc.BillingCountry;
            return r;
        }

        public String toJson() {
            return JSON.serialize(this, true);
        }
    }

    public class AccountResponse {
        public String id;
        public String externalId;
        public String status;
        public String message;
    }

    public class ApiError {
        public String code;
        public String message;
        public List<String> details;
    }

    public enum ResultStatus { SUCCESS, RETRYABLE, FATAL }

    /**
     * Mapeamento centralizado HTTP → decisao do Service.
     * Mude aqui se a API tiver semantica especifica (ex: 422 nao-retryable).
     */
    public static ResultStatus classify(Integer httpStatus) {
        if (httpStatus >= 200 && httpStatus < 300) return ResultStatus.SUCCESS;
        if (httpStatus == 408 || httpStatus == 429) return ResultStatus.RETRYABLE;
        if (httpStatus >= 500 && httpStatus < 600) return ResultStatus.RETRYABLE;
        return ResultStatus.FATAL;
    }
}
