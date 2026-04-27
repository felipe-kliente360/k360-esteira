public with sharing class CustomRelatedListController {
    @AuraEnabled(cacheable=true)
    public static Wrapper getRelatedRecords(
      String recordId, 
      String targetObjectApiName, 
      String leadRelationshipField, 
      String campaignRelationshipField, 
      String queryfields
    ) {

      CampaignMember member = [SELECT Id, CampaignId, LeadId FROM CampaignMember WHERE Id = :recordId];
      System.debug(member);
      String query = 
        'SELECT Id, ' + queryfields + ' FROM ' + targetObjectApiName +
        ' WHERE ' + leadRelationshipField + ' = \'' + member.LeadId + '\' AND ' + campaignRelationshipField + ' = \''+member.CampaignId+'\'';
      System.debug(query);

      List<Column> columns = getFieldLabel(targetObjectApiName, queryfields);
      List<SObject> data = Database.query(query);

      Wrapper wrap = new Wrapper();
      wrap.columns = columns;
      wrap.data = data;

      return wrap;
    }

    private static List<Column> getFieldLabel(String targetObjectApiName, String queryfields){
      List<String> fieldNames = queryfields.remove(' ').split(',');
      List<Column> columns = new List<Column>();
      Schema.DescribeSObjectResult[] descResult = Schema.describeSObjects(new List<String>{targetObjectApiName});
      Map<String,Schema.SObjectField> mfields = descResult[0].SObjectType.getDescribe().fields.getMap();

      for(String field : fieldNames){
        Column col = new Column();
        Schema.DescribeFieldResult fieldResult = mfields.get(field).getDescribe();
        col.label = fieldResult.getLabel();
        col.type = String.valueOf(fieldResult.getType());
        col.fieldName = field;
        columns.add(col);
      }

      return columns;
    }

    public class Wrapper {
      @AuraEnabled
      public List<Column> columns {get; set;}
      @AuraEnabled
      public List<SObject> data {get; set;}
    }

    public class Column {
      @AuraEnabled
      public String label {get; set;}
      @AuraEnabled
      public String type {get; set;}
      @AuraEnabled
      public String fieldName {get; set;}
    }
}