trigger CandidateTrigger on Candidate__c (after insert) {
    System.enqueueJob(
        new CandidateScoringJob(Trigger.newMap.keySet())
    );
}