
// Handles application trigger operations for the TalentBridge recruitment app.
public with sharing class ApplicationTriggerHandler {

    public static void blockDuplicates(List<Application__c> incoming) {

        Set<Id> candidateIds = new Set<Id>();

        for (Application__c a : incoming) {
            if (a.Candidate__c != null) {
                candidateIds.add(a.Candidate__c);
            }
        }

        Set<String> taken = new Set<String>();

        for (Application__c a : [
            SELECT Candidate__c, Job_Opening__c
            FROM Application__c
            WHERE Candidate__c IN :candidateIds
        ]) {
            taken.add(a.Candidate__c + '|' + a.Job_Opening__c);
        }

        for (Application__c a : incoming) {
            String key = a.Candidate__c + '|' + a.Job_Opening__c;

            if (taken.contains(key)) {
                a.addError(
                    'This candidate has already applied for this job.'
                );
            }

            taken.add(key);
        }
    }

    public static void closeFilledJobs(
        List<Application__c> updated,
        Map<Id, Application__c> oldMap
    ) {

        // DAY 14 FIX:
        // Collect all Job Opening IDs first.
        // This avoids running SOQL and DML inside the loop.

        Set<Id> jobIds = new Set<Id>();

        for (Application__c a : updated) {

            // Only process applications newly changed to Hired.
            if (
                a.Stage__c == 'Hired' &&
                oldMap.get(a.Id).Stage__c != 'Hired' &&
                a.Job_Opening__c != null
            ) {
                jobIds.add(a.Job_Opening__c);
            }
        }

        // Stop if no jobs need to be closed.
        if (jobIds.isEmpty()) {
            return;
        }

        // Prepare all job updates in one list.
        List<Job_Opening__c> jobs = new List<Job_Opening__c>();

        for (Id jobId : jobIds) {
            jobs.add(
                new Job_Opening__c(
                    Id = jobId,
                    StatusStatus__c = 'Closed'
                )
            );
        }

        // One bulk DML operation outside the loop.
        update jobs;
    }

    public static void limitActiveApplications(List<Application__c> incoming) {
    Integer maxActive = RecruitingSettings.current()
        .Max_Active_Applications__c.intValue();

    Set<Id> candidateIds = new Set<Id>();

    for (Application__c a : incoming) {
        if (a.Candidate__c != null) {
            candidateIds.add(a.Candidate__c);
        }
    }

    Map<Id, Integer> active = new Map<Id, Integer>();

    for (AggregateResult row : [
        SELECT Candidate__c c, COUNT(Id) n
        FROM Application__c
        WHERE Candidate__c IN :candidateIds
        AND Stage__c NOT IN ('Hired', 'Rejected')
        GROUP BY Candidate__c
    ]) {
        active.put((Id) row.get('c'), (Integer) row.get('n'));
    }

    for (Application__c a : incoming) {
        Integer count = active.containsKey(a.Candidate__c)
            ? active.get(a.Candidate__c) : 0;

        if (count >= maxActive) {
            a.addError('This candidate already has ' + count
                + ' active applications (limit ' + maxActive + ').');
        }

        active.put(a.Candidate__c, count + 1);
    }
}


}