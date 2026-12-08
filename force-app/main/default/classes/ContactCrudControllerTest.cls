@IsTest
private class ContactCrudControllerTest {
    @TestSetup
    static void createTestContacts() {
        insert new List<Contact>{
            new Contact(FirstName = 'Grace', LastName = 'Hopper', Email = 'grace@example.com'),
            new Contact(FirstName = 'Alan', LastName = 'Turing', Email = 'alan@example.com')
        };
    }

    @IsTest
    static void getContactsReturnsContacts() {
        Test.startTest();
        List<Contact> contacts = ContactCrudController.getContacts();
        Test.stopTest();

        Assert.areEqual(2, contacts.size(), 'The seeded contacts should be returned.');
        Assert.areEqual('Hopper', contacts[0].LastName, 'Contacts should be sorted by last name.');
    }

    @IsTest
    static void saveContactCreatesAndUpdatesAContact() {
        Test.startTest();
        Contact savedContact = ContactCrudController.saveContact(
            new Contact(
                FirstName = 'Ada',
                LastName = 'Lovelace',
                Email = 'ada@example.com',
                Phone = '555-0100'
            )
        );

        savedContact.Phone = '555-0199';
        Contact updatedContact = ContactCrudController.saveContact(savedContact);
        Test.stopTest();

        Assert.isNotNull(savedContact.Id, 'Create should return the new Contact Id.');
        Assert.areEqual('555-0199', updatedContact.Phone, 'Update should save the changed phone.');
    }

    @IsTest
    static void deleteContactRemovesAContact() {
        Contact contactToDelete = [SELECT Id FROM Contact WHERE LastName = 'Turing' LIMIT 1];

        Test.startTest();
        ContactCrudController.deleteContact(contactToDelete.Id);
        Test.stopTest();

        Assert.areEqual(
            0,
            [SELECT COUNT() FROM Contact WHERE Id = :contactToDelete.Id],
            'The selected contact should be deleted.'
        );
    }
}
