public with sharing class CalloutService {

    @InvocableMethod(Label='Realizar Callout')
    public static void sendCallout(List<RequestData> requestDataList) {
      RequestData requestData = requestDataList[0];
      String url = generateUrl(requestData);
      performCallout(url);
    }

    private static String generateUrl(RequestData data) {
      String url = 'https://hook.us1.make.com/zcovpmxyw6axj3aj67de8hk6qpuzi4c4';

      if (String.isNotBlank(data.linkedinUrl)) {
        url += '?linkedinUrl=' + EncodingUtil.urlEncode(data.linkedinUrl, 'UTF-8');
      } else {
        url += '?firstName=' + EncodingUtil.urlEncode(data.firstName, 'UTF-8');
        url += '&lastName=' + EncodingUtil.urlEncode(data.lastName, 'UTF-8');
        url += '&company=' + EncodingUtil.urlEncode(data.company, 'UTF-8');
      }

      url += '&sfLeadId=' + EncodingUtil.urlEncode(data.sfLeadId, 'UTF-8');
      url += '&sfCampaignId=' + EncodingUtil.urlEncode(data.sfCampaignId, 'UTF-8');

      return url;
    }

    @future(callout=true)
    private static void performCallout(String url) {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(url);
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');

      Http http = new Http();
      HttpResponse res;
      try {
        res = http.send(req);
      } catch (Exception e) {
        System.debug('Erro no Callout: ' + e.getMessage());
        throw new CalloutException('Erro no Callout: ' + e.getMessage());
      }
    }

    public class RequestData {
    @InvocableVariable(required=true)
    public String sfLeadId;
    @InvocableVariable(required=true)
    public String sfCampaignId;
    @InvocableVariable
    public String linkedinUrl;

    @InvocableVariable
    public String firstName;
    @InvocableVariable
    public String lastName;
    @InvocableVariable
    public String company;
  }

  public class CalloutException extends Exception {}
}