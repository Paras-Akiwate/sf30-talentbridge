trigger ApplicationTrigger on Application__c (before insert, after update) {

    // Day 12: Prevent duplicate applications
    if (Trigger.isBefore && Trigger.isInsert) {

        ApplicationTriggerHandler.blockDuplicates(
            Trigger.new
        );

        // Day 17: Limit active applications per candidate
        // Reads the maximum limit from Recruiting Custom Metadata
        ApplicationTriggerHandler.limitActiveApplications(
            Trigger.new
        );
    }

    // Day 13: Close Job Opening when an application is hired
    if (Trigger.isAfter && Trigger.isUpdate) {

        ApplicationTriggerHandler.closeFilledJobs(
            Trigger.new,
            Trigger.oldMap
        );
    }
}