@IsTest
private class ApplicationTriggerTest {

    // Creates common test data for all test methods.
    @TestSetup
    static void makeData() {

        Account client = new Account(
            Name = 'Test Client'
        );
        insert client;

        Job_Opening__c job = new Job_Opening__c(
            Name = 'Test Job',
            Client__c = client.Id,
            StatusStatus__c = 'Open',
            Min_Experience__c = 1
        );
        insert job;

        Candidate__c cand = new Candidate__c(
            Name = 'Test Candidate',
            Email__c = 'test@example.com',
            Total_Experience__c = 2
        );
        insert cand;

        insert new Application__c(
            Job_Opening__c = job.Id,
            Candidate__c = cand.Id
        );
    }

    // TEST 1: Prevent duplicate applications.
    @IsTest
    static void blocksASecondApplicationForTheSameJob() {

        Application__c first = [
            SELECT Job_Opening__c, Candidate__c
            FROM Application__c
            LIMIT 1
        ];

        Application__c again = new Application__c(
            Job_Opening__c = first.Job_Opening__c,
            Candidate__c = first.Candidate__c
        );

        Test.startTest();

        Database.SaveResult result = Database.insert(
            again,
            false
        );

        Test.stopTest();

        Assert.isFalse(
            result.isSuccess(),
            'A duplicate must be blocked'
        );

        Assert.isTrue(
            result.getErrors()[0].getMessage().contains('already applied')
        );
    }

    // TEST 2: Close the job when an application becomes Hired.
    @IsTest
    static void hiringClosesTheJob() {

        Application__c originalApp = [
            SELECT Id, Job_Opening__c
            FROM Application__c
            LIMIT 1
        ];

        Id jobId = originalApp.Job_Opening__c;

        // Sparse update: update only the application ID and Stage.
        Application__c appToUpdate = new Application__c(
            Id = originalApp.Id,
            Stage__c = 'Hired'
        );

        Test.startTest();

        update appToUpdate;

        Test.stopTest();

        Job_Opening__c job = [
            SELECT StatusStatus__c
            FROM Job_Opening__c
            WHERE Id = :jobId
        ];

        Assert.areEqual(
            'Closed',
            job.StatusStatus__c,
            'Job should close when application becomes Hired'
        );
    }

    // TEST 3: Handle 200 applications in one transaction.
    @IsTest
    static void handles200ApplicationsAtOnce() {

        Job_Opening__c job = [
            SELECT Id
            FROM Job_Opening__c
            LIMIT 1
        ];

        List<Candidate__c> people = new List<Candidate__c>();

        for (Integer i = 0; i < 200; i++) {
            people.add(
                new Candidate__c(
                    Name = 'Bulk ' + i,
                    Email__c = 'bulk' + i + '@example.com',
                    Total_Experience__c = 1
                )
            );
        }

        insert people;

        List<Application__c> apps = new List<Application__c>();

        for (Candidate__c c : people) {
            apps.add(
                new Application__c(
                    Job_Opening__c = job.Id,
                    Candidate__c = c.Id
                )
            );
        }

        Test.startTest();

        insert apps;

        Test.stopTest();

        Assert.areEqual(
            201,
            [SELECT COUNT() FROM Application__c],
            'Expected 201 applications including the original one'
        );
    }

    // DAY 14 NEW TEST:
    // Verify that 150 applications can become Hired together.
    // This prevents the SOQL 101 incident from happening again.
    @IsTest
    static void hiring150AtOnceClosesTheJob() {

        Job_Opening__c job = [
            SELECT Id
            FROM Job_Opening__c
            LIMIT 1
        ];

        // Create 150 unique candidates.
        List<Candidate__c> people = new List<Candidate__c>();

        for (Integer i = 0; i < 150; i++) {
            people.add(
                new Candidate__c(
                    Name = 'Day14 Candidate ' + i,
                    Email__c = 'day14_' + i + '@example.com',
                    Total_Experience__c = 2
                )
            );
        }

        insert people;

        // Create one application for each candidate.
        List<Application__c> apps = new List<Application__c>();

        for (Candidate__c c : people) {
            apps.add(
                new Application__c(
                    Job_Opening__c = job.Id,
                    Candidate__c = c.Id
                )
            );
        }

        insert apps;

        // DAY 14 CHANGE:
        // Prepare separate sparse records for the bulk update.
        // Only Id and Stage__c are included.
        List<Application__c> hiredApps = new List<Application__c>();

        for (Application__c app : apps) {
            hiredApps.add(
                new Application__c(
                    Id = app.Id,
                    Stage__c = 'Hired'
                )
            );
        }

        Test.startTest();

        // Update all 150 applications in one DML operation.
        update hiredApps;

        Test.stopTest();

        // Verify that the related job is now Closed.
        Job_Opening__c updatedJob = [
            SELECT StatusStatus__c
            FROM Job_Opening__c
            WHERE Id = :job.Id
        ];

        Assert.areEqual(
            'Closed',
            updatedJob.StatusStatus__c,
            'Job should close when 150 applications become Hired together'
        );
    }
}