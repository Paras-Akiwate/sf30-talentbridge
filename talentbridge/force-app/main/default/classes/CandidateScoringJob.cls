public with sharing class CandidateScoringJob implements Queueable {

    private final Set<Id> candidateIds;

    public CandidateScoringJob(Set<Id> candidateIds) {
        this.candidateIds = candidateIds;
    }

    public void execute(QueueableContext context) {

        List<Candidate__c> people = [
            SELECT Id, Email__c, Phone__c, Total_Experience__c,
                (SELECT Id FROM Applications__r LIMIT 1)
            FROM Candidate__c
            WHERE Id IN :candidateIds
        ];

        for (Candidate__c c : people) {

            Integer score = 0;

            if (String.isNotBlank(c.Email__c)) {
                score += 25;
            }

            if (String.isNotBlank(c.Phone__c)) {
                score += 25;
            }

            if (c.Total_Experience__c != null &&
                c.Total_Experience__c > 0) {
                score += 25;
            }

            if (!c.Applications__r.isEmpty()) {
                score += 25;
            }

            c.Profile_Score__c = score;
        }

        update people;
    }
}