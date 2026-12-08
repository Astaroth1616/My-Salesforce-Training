@IsTest
private class AccountDescriptionBatchSchedulerTest {
    @IsTest
    static void schedulesTheBatchLauncher() {
        String cronExpression = '0 0 0 1 1 ? 2099';

        Test.startTest();
        String jobId = System.schedule(
            'Account Description Batch Scheduler Test',
            cronExpression,
            new AccountDescriptionBatchScheduler()
        );

        CronTrigger scheduledJob = [
            SELECT CronExpression, TimesTriggered
            FROM CronTrigger
            WHERE Id = :jobId
        ];
        System.assertEquals(cronExpression, scheduledJob.CronExpression);
        System.assertEquals(0, scheduledJob.TimesTriggered);
        Test.stopTest();
    }
}
