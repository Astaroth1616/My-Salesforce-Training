@IsTest
private class AccountDescriptionBatchTest {
    @IsTest
    static void updatesOnlyAccountsWithoutDescriptions() {
        insert new List<Account>{
            new Account(Name = 'Account One'),
            new Account(Name = 'Account Two'),
            new Account(
                Name = 'Already Processed',
                Description = 'Keep this value'
            )
        };

        Test.startTest();
        Id jobId = Database.executeBatch(
            new AccountDescriptionBatch('Processed by the batch'),
            200
        );
        Test.stopTest();

        System.assertNotEquals(null, jobId);

        Map<String, Account> accountsByName = new Map<String, Account>();
        for (Account accountRecord : [
            SELECT Name, Description
            FROM Account
        ]) {
            accountsByName.put(accountRecord.Name, accountRecord);
        }

        System.assertEquals(
            'Processed by the batch',
            accountsByName.get('Account One').Description
        );
        System.assertEquals(
            'Processed by the batch',
            accountsByName.get('Account Two').Description
        );
        System.assertEquals(
            'Keep this value',
            accountsByName.get('Already Processed').Description
        );
    }
}
