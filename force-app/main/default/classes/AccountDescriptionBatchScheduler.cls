public class AccountDescriptionBatchScheduler implements Schedulable {
    public void execute(SchedulableContext context) {
        Database.executeBatch(
            new AccountDescriptionBatch('Processed by the scheduled batch'),
            200
        );
    }
}
