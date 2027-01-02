public with sharing class StageService {

    public static final Set<String> STAGES = new Set<String>{
        'Applied', 'Screening', 'Interview',
        'Offered', 'Hired', 'Rejected'
    };

    public static Integer moveAll(Set<Id> applicationIds, String stage) {

        if (!STAGES.contains(stage)) {
            throw new ApplicationException('Unknown stage: ' + stage);
        }

        List<Application__c> apps = new List<Application__c>();

        for (Id appId : applicationIds) {
            apps.add(new Application__c(
                Id = appId,
                Stage__c = stage
            ));
        }

        try {
            update apps;
            return apps.size();

        } catch (DmlException e) {
            Logger.error('StageService.moveAll', e);
            return 0;
        }
    }
}