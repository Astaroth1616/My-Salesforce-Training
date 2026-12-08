/**
 * Apex controller used by the contactCrud Lightning Web Component.
 *
 * Read operations are cacheable so they can be called with @wire in LWC.
 * Write operations are called imperatively because they change Salesforce data.
 */
public with sharing class ContactCrudController {
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts() {
        return [
            SELECT Id, FirstName, LastName, Email, Phone
            FROM Contact
            WITH USER_MODE
            ORDER BY LastName, FirstName
            LIMIT 100
        ];
    }

    @AuraEnabled
    public static Contact saveContact(Contact contactRecord) {
        if (contactRecord == null) {
            throw new AuraHandledException('Contact data is required.');
        }

        if (String.isBlank(contactRecord.LastName)) {
            throw new AuraHandledException('Last name is required.');
        }

        // Copy only the fields this example permits the client to change.
        Contact recordToSave = new Contact(
            Id = contactRecord.Id,
            FirstName = contactRecord.FirstName,
            LastName = contactRecord.LastName,
            Email = contactRecord.Email,
            Phone = contactRecord.Phone
        );

        try {
            if (recordToSave.Id == null) {
                Database.insert(recordToSave, AccessLevel.USER_MODE);
            } else {
                Database.update(recordToSave, AccessLevel.USER_MODE);
            }

            return [
                SELECT Id, FirstName, LastName, Email, Phone
                FROM Contact
                WHERE Id = :recordToSave.Id
                WITH USER_MODE
            ];
        } catch (Exception error) {
            throw new AuraHandledException(error.getMessage());
        }
    }

    @AuraEnabled
    public static void deleteContact(Id contactId) {
        if (contactId == null) {
            throw new AuraHandledException('A contact Id is required.');
        }

        try {
            Database.delete(new Contact(Id = contactId), AccessLevel.USER_MODE);
        } catch (Exception error) {
            throw new AuraHandledException(error.getMessage());
        }
    }
}
