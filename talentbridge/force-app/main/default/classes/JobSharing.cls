public without sharing class JobSharing {

    public static void shareWithHiringManagers(List<Job_Opening__c> jobs) {

        Set<Id> clientIds = new Set<Id>();

        for (Job_Opening__c job : jobs) {
            if (job.Client__c != null) {
                clientIds.add(job.Client__c);
            }
        }

        Map<Id, Account> clients = new Map<Id, Account>(
            [SELECT Id, Hiring_Manager__c
             FROM Account
             WHERE Id IN :clientIds]
        );

        List<Job_Opening__Share> shares = new List<Job_Opening__Share>();

        for (Job_Opening__c job : jobs) {
            Account client = clients.get(job.Client__c);

            if (client == null || client.Hiring_Manager__c == null) {
                continue;
            }

            shares.add(new Job_Opening__Share(
                ParentId = job.Id,
                UserOrGroupId = client.Hiring_Manager__c,
                AccessLevel = 'Read',
                RowCause = Schema.Job_Opening__Share.RowCause.Hiring_Manager__c
            ));
        }

        if (!shares.isEmpty()) {
            Database.insert(shares, false);
        }
    }
}