public with sharing class ColdEmailNavigationController {
  
  @AuraEnabled
  public static List<Id> getColdEmails(Id recordId){
    Schema.SObjectType sObjectType = recordId.getSObjectType();

    if (String.valueOf(sObjectType) == 'CampaignMember') {
      CampaignMember member = [SELECT Id, CampaignId, LeadId FROM CampaignMember WHERE Id = :recordId];
      System.debug(member);

      Map<Id, ColdMessage__c> coldEmailMap = new Map<Id,ColdMessage__c>([SELECT Id FROM ColdMessage__c WHERE Lead__c = :member.LeadId AND Campaign__c = :member.CampaignId]);
      System.debug(coldEmailMap.keySet());
      return new List<Id>(coldEmailMap.keySet());

    } else {
      return null;
    }
  }

  @AuraEnabled
  public static String sendColdEmail(Id recordId) {
    ColdMessage__c coldEmail = [SELECT Name, Subject__c, Body__c, Lead__r.Email, Lead__r.Name FROM ColdMessage__c WHERE Id = :recordId LIMIT 1];
    String message;
    if (coldEmail.Lead__r.Email != null) {
      Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
      email.setToAddresses(new String[] { coldEmail.Lead__r.Email });
      email.setSubject(coldEmail.Subject__c);

      String emailBody = coldEmail.Body__c;    
      emailBody = emailBody.replace('\n', '<br/>');
      email.setHtmlBody(emailBody);

      Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
      
      if (results[0].success) {
        message = 'Email Enviado com sucesso!';
      } else {
        message = 'O Envio do Email falhou: ' + results[0].errors[0].message;
      }

    }        
    return message;
  }
}