public with sharing class OpportunityContactRoleController {

    @AuraEnabled(cacheable = true)
    public static Id getAccountId(Id oppId){
        return [SELECT AccountId FROM Opportunity WHERE Id =: oppId WITH USER_MODE LIMIT 1].AccountId;
    }

    @AuraEnabled(cacheable = true)
    public static List<Contact> getContacts(Id accId){
        return [SELECT Id, Name, Email FROM Contact WHERE AccountId =: accId WITH USER_MODE ORDER BY Name];
    }

    @AuraEnabled
    public static Id createOppContactRole(Id oppId, Id conId, String role, Boolean isPrimary){
        try {

            OpportunityContactRole opr = new OpportunityContactRole(
                OpportunityId = oppId,
                ContactId = conId,
                Role = role,
                IsPrimary = isPrimary
            );

            insert opr;
            return opr.Id;

        } catch (Exception e) {
            return '';
        }
    }
}