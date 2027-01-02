public with sharing class StaleApplicationBatch
        implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext context) {

        Integer days = RecruitingSettings.current()
            .Stale_After_Days__c.intValue();

        Datetime cutoff = Datetime.now().addDays(-days);

        return Database.getQueryLocator([
            SELECT Id
            FROM Application__c
            WHERE Stage__c NOT IN ('Hired', 'Rejected')
            AND Is_Stale__c = false
            AND LastModifiedDate <= :cutoff
        ]);
    }

    public void execute(
        Database.BatchableContext context,
        List<SObject> scope
    ) {
        List<Application__c> applications =
            new List<Application__c>();

        for (SObject record : scope) {
            Application__c a = (Application__c) record;
            a.Is_Stale__c = true;
            applications.add(a);
        }

        update applications;
    }

    public void finish(Database.BatchableContext context) {
    AsyncApexJob job = [
        SELECT Status, NumberOfErrors, ExtendedStatus
        FROM AsyncApexJob
        WHERE Id = :context.getJobId()
    ];

    if (job.NumberOfErrors > 0) {
        insert new Error_Log__c(
            Source__c = 'StaleApplicationBatch',
            Severity__c = 'ERROR',
            Message__c = job.NumberOfErrors +
                ' failed batch(es): ' + job.ExtendedStatus
        );
    }
}

    public void execute(SchedulableContext context) {
        Database.executeBatch(new StaleApplicationBatch(), 200);
    }
}