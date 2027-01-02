public without sharing class Logger {

    public static void error(String source, Exception e) {

        insert new Error_Log__c(
            Source__c = source,
            Severity__c = 'ERROR',
            Message__c = e.getTypeName() + ': ' +
                         e.getMessage() + '\n' +
                         e.getStackTraceString()
        );
    }
}