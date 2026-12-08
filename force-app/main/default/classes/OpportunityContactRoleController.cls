public with sharing class OpportunityContactRoleController {

    @AuraEnabled(cacheable = true)
    public static Id getAccountId(Id oppId){
        List<Opportunity> opps = [
            SELECT AccountId
            FROM Opportunity
            WHERE Id = :oppId
            WITH USER_MODE
            LIMIT 1
        ];

        return opps.isEmpty() ? null : opps[0].AccountId;
    }

    @AuraEnabled
    public static Id createOppContactRole(Id oppId, Id conId, String role, Boolean isPrimary){

        if(oppId == null || conId == null || String.isBlank(role)){
            throw new AuraHandledException('Missing required information.');
        }
        if(isExisting(oppId, conId)){
            throw new AuraHandledException('This contact is already associated with this opportunity.');
        }

        try {

            OpportunityContactRole opr = new OpportunityContactRole(
                OpportunityId = oppId,
                ContactId = conId,
                Role = role,
                IsPrimary = isPrimary
            );
            insert as user opr;

            return opr.Id;
            

        } catch (Exception e) {
            throw new AuraHandledException('An error has occurred! Details: ' + e.getMessage());
        }
    }

    private static Boolean isExisting(Id oppId, Id conId){
        return [SELECT Id FROM OpportunityContactRole WHERE OpportunityId = :oppId AND ContactId = :conId LIMIT 1].size() > 0;
    }
}