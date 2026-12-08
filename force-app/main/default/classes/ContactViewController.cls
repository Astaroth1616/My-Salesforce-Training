public with sharing class ContactViewController {

    @AuraEnabled(cacheable = true)
    public static List<OpportunityContactRole> getOppContactRoles(Id oppId){
        return [
            SELECT Id, Contact.Name, Role, IsPrimary, Contact.Email 
            FROM OpportunityContactRole 
            WHERE OpportunityId =: oppId
            WITH USER_MODE
            ORDER BY Contact.Name
        ];
    }
    
}