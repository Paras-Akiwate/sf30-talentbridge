@isTest
private class CandidateScoringJobTest {

    @isTest
    static void scoresCandidateCorrectly() {

        Candidate__c candidate = new Candidate__c(
            Name = 'Queueable Test',
            Email__c = 'test@example.com',
            Phone__c = '9876543210',
            Total_Experience__c = 2
        );

        insert candidate;

        Test.startTest();

        System.enqueueJob(
            new CandidateScoringJob(
                new Set<Id>{candidate.Id}
            )
        );

        Test.stopTest();

        Candidate__c result = [
            SELECT Profile_Score__c
            FROM Candidate__c
            WHERE Id = :candidate.Id
        ];

        System.assertEquals(
            75,
            result.Profile_Score__c,
            'Candidate should receive a score of 75.'
        );
    }
}