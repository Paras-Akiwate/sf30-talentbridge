public with sharing class RecruitingSettings {
    @TestVisible private static Recruiting_Setting__mdt cached;

    public static Recruiting_Setting__mdt current() {
        if (cached == null) {
    Recruiting_Setting__mdt s =
        Recruiting_Setting__mdt.getInstance('Default');

    cached = new Recruiting_Setting__mdt(
        Max_Active_Applications__c =
            s?.Max_Active_Applications__c ?? 3,
        Stale_After_Days__c =
            s?.Stale_After_Days__c ?? 14
    );
}
return cached;
    }
}