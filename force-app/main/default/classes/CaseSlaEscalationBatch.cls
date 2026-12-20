public with sharing class CaseSlaEscalationBatch
    implements Database.Batchable<Case> {

    // Step 1: Find overdue cases
    public Iterable<Case> start(
        Database.BatchableContext context
    ) {

        return [
            SELECT Id,
                   CaseNumber,
                   Subject,
                   Status,
                   OwnerId,
                   SLA_Deadline__c,
                   Is_Escalated__c
            FROM Case
            WHERE SLA_Deadline__c <= :System.now()
            AND Is_Escalated__c = false
            AND IsClosed = false
        ];
    }

    // Step 2: Process cases
    public void execute(
        Database.BatchableContext context,
        List<Case> scope
    ) {

        CaseEscalationService.escalateCases(scope);
    }

    // Step 3: Finish processing
    public void finish(
        Database.BatchableContext context
    ) {

        System.debug(
            'SmartServe SLA escalation completed.'
        );
    }
}