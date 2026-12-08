public class AccountRatingUpdateQueueable implements Queueable {
    private Set<Id> accountIds;
    private String rating;

    public AccountRatingUpdateQueueable(Set<Id> accountIds, String rating) {
        this.accountIds = accountIds;
        this.rating = rating;
    }

    public void execute(QueueableContext context) {
        List<Account> accountsToUpdate = [
            SELECT Id, Rating
            FROM Account
            WHERE Id IN :accountIds
        ];

        for (Account accountRecord : accountsToUpdate) {
            accountRecord.Rating = rating;
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }
}
