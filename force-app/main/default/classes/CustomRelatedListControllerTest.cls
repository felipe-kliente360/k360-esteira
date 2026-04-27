@IsTest
public class CustomRelatedListControllerTest {
    
    @TestSetup
    static void setupTestData() {
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company'
        );
        insert testLead;
        
        Campaign testCampaign = new Campaign(
            Name = 'Test Campaign',
            IsActive = true
        );
        insert testCampaign;
        
        CampaignMember testMember = new CampaignMember(
            LeadId = testLead.Id,
            CampaignId = testCampaign.Id
        );
        insert testMember;

        SpinQuestion__c question = new SpinQuestion__c(
            Lead__c = testLead.Id,
            Campaign__c = testCampaign.Id,
            Context__c = 'blabla',
            Question__c = 'blablabla'
        );
        insert question;

    }
    
    @IsTest
    static void testGetRelatedRecords() {
        CampaignMember testMember = [SELECT Id FROM CampaignMember LIMIT 1];
        
        String recordId = testMember.Id;
        String targetObjectApiName = 'SpinQuestion__c'; 
        String leadRelationshipField = 'Lead__c';
        String campaignRelationshipField = 'Campaign__c'; 
        String queryfields = 'Question__c,Context__c'; 

        Test.startTest();
        CustomRelatedListController.Wrapper result = CustomRelatedListController.getRelatedRecords(
            recordId, targetObjectApiName, leadRelationshipField, campaignRelationshipField, queryfields
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assert(result.columns.size() > 0, 'Deve retornar ao menos uma coluna');
        System.assert(result.data.size() > 0, 'Deve retornar ao menos um registro de dados');
    }
}