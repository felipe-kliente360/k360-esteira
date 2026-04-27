@isTest
public class ColdEmailNavigationControllerTest {
    
  @testSetup
  static void setupData() {
    Lead testLead = new Lead(FirstName= 'Vinicius', LastName = 'Alves', Company = 'Empresa de Teste', Email = 'test@example.com', Linkedin__c = 'https://www.linkedin.com/in/vinicius-alves-050806162/');
    insert testLead;

    Campaign testCampaign = new Campaign(Name = 'Campanha Teste');
    insert testCampaign;

    CampaignMember testCampaignMember = new CampaignMember(CampaignId = testCampaign.Id, LeadId = testLead.Id);
    insert testCampaignMember;

    ColdMessage__c testColdEmail = new ColdMessage__c(
      Subject__c = 'Teste Assunto',
      Body__c = 'Olá, esse é um teste de email.',
      Lead__c = testLead.Id,
      Campaign__c = testCampaign.Id
    );
    insert testColdEmail;
  }
    
  @isTest
  static void testGetColdEmails() {
    CampaignMember testCampaignMember = [SELECT Id FROM CampaignMember LIMIT 1];
    
    Test.startTest();
    List<Id> coldEmailIds = ColdEmailNavigationController.getColdEmails(testCampaignMember.Id);
    Test.stopTest();
    
    System.assertNotEquals(null, coldEmailIds);
    System.assertEquals(1, coldEmailIds.size());
  }
    
  @isTest
  static void testSendColdEmail() {
    ColdMessage__c testColdEmail = [SELECT Id FROM ColdMessage__c LIMIT 1];

    Test.startTest();
    String resultMessage = ColdEmailNavigationController.sendColdEmail(testColdEmail.Id);
    Test.stopTest();        
    System.assertEquals('Email Enviado com sucesso!', resultMessage);
  }
}