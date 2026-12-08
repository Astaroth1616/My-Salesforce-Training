@IsTest
private class AccountRatingUpdateQueueableTest {
    @IsTest
    static void updatesSelectedAccounts() {
        List<Account> testAccounts = new List<Account>{
            new Account(Name = 'Account One'),
            new Account(Name = 'Account Two'),
            new Account(Name = 'Account Not Selected', Rating = 'Cold')
        };
        insert testAccounts;

        Set<Id> selectedAccountIds = new Set<Id>{
            testAccounts[0].Id,
            testAccounts[1].Id
        };
        Set<Id> allAccountIds = new Map<Id, Account>(testAccounts).keySet();

        Test.startTest();
        Id jobId = System.enqueueJob(
            new AccountRatingUpdateQueueable(selectedAccountIds, 'Hot')
        );
        Test.stopTest();

        System.assertNotEquals(null, jobId);

        Map<Id, Account> accountsById = new Map<Id, Account>([
            SELECT Rating
            FROM Account
            WHERE Id IN :allAccountIds
        ]);
        System.assertEquals('Hot', accountsById.get(testAccounts[0].Id).Rating);
        System.assertEquals('Hot', accountsById.get(testAccounts[1].Id).Rating);
        System.assertEquals('Cold', accountsById.get(testAccounts[2].Id).Rating);
    }
}
