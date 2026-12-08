public class AccountDescriptionBatch implements Database.Batchable<SObject> {
    private String description;

    public AccountDescriptionBatch(String description) {
        this.description = description;
    }

    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([
            SELECT Id, Description
            FROM Account
            WHERE Description = NULL
        ]);
    }

    public void execute(Database.BatchableContext context, List<SObject> scope) {
        for (SObject record : scope) {
            Account accountRecord = (Account) record;
            accountRecord.Description = description;
        }

        update scope;
    }

    public void finish(Database.BatchableContext context) {
        // Add completion work here, such as sending a summary or chaining a job.
    }
}
