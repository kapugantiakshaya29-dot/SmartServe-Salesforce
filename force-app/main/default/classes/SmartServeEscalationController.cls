public with sharing class SmartServeEscalationController {

    @AuraEnabled(cacheable=true)
    public static List<Case_Escalation__c> getEscalationHistory(
        Id caseId
    ) {
        if (caseId == null) {
            throw new AuraHandledException(
                'A valid Case ID is required.'
            );
        }

        if (!Schema.sObjectType.Case_Escalation__c.isAccessible()) {
            throw new AuraHandledException(
                'You do not have permission to view escalation records.'
            );
        }

        List<Case_Escalation__c> records = [
            SELECT Id,
                   Name,
                   Case__c,
                   Escalation_Level__c,
                   Reason__c,
                   Escalation_Date__c,
                   Escalated_To__c,
                   Escalated_To__r.Name,
                   Resolution_Notes__c
            FROM Case_Escalation__c
            WHERE Case__c = :caseId
            ORDER BY Escalation_Date__c DESC
            LIMIT 100
        ];

        SObjectAccessDecision decision =
            Security.stripInaccessible(
                AccessType.READABLE,
                records
            );

        return (List<Case_Escalation__c>) decision.getRecords();
    }
}