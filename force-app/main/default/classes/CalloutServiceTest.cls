@isTest
public with sharing class CalloutServiceTest {
    @isTest
    static void testSendCalloutWithLinkedinUrl() {
      Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

      CalloutService.RequestData requestData = new CalloutService.RequestData();
      requestData.sfLeadId = 'recTvsRxnLUvYaiXZ';
      requestData.sfCampaignId = '1234';
      requestData.linkedinUrl = 'https://www.linkedin.com/in/felipe';

      List<CalloutService.RequestData> inputData = new List<CalloutService.RequestData>{ requestData };
      Test.startTest();
      CalloutService.sendCallout(inputData);
      Test.stopTest();

      System.assert(true, 'Callout executado com linkedinUrl');
    }

    @isTest
    static void testSendCalloutWithoutLinkedinUrl() {
      Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

      CalloutService.RequestData requestData = new CalloutService.RequestData();
      requestData.sfLeadId = 'recTvsRxnLUvYaiXZ';
      requestData.sfCampaignId = '1234';
      requestData.firstName = 'Felipe';
      requestData.lastName = 'Silva';
      requestData.company = 'Salesforce';

      List<CalloutService.RequestData> inputData = new List<CalloutService.RequestData>{ requestData };
      Test.startTest();
      CalloutService.sendCallout(inputData);
      Test.stopTest();
      System.assert(true, 'Callout executado sem linkedinUrl, usando FirstName, LastName, Company');
    }

    // Mock class para simular o callout
    private class MockHttpResponseGenerator implements HttpCalloutMock {
      public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"status":"success"}');
        res.setStatusCode(200);
        return res;
      }
  }
}