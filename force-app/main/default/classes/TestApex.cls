public with sharing class TestApex {
    public static List<Contact> getContacts(Id accId){
        return [SELECT Id, Name FROM Contact WHERE AccountId = :accId ORDER BY Name];
    }

    public static void updatePhone(Id accId, String phone){
        Account getAcc = [SELECT Id, Phone FROM Account WHERE Id = :accId LIMIT 1];
        getAcc.Phone = phone;
        update getAcc;
    }

    @AuraEnabled(cacheable = true)
    public static List<Contact> getSearchedContacts(String name) {
        return [
            SELECT Id, Name, Email
            FROM Contact
            WHERE Name LIKE :('%' + name + '%')
            ORDER BY Name
        ];
    }
}