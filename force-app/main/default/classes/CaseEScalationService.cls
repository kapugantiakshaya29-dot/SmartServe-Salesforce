public with sharing class CaseEscalationService {

    public static void escalateCases(List<Case> overdueCases) {

        List<Case_Escalation__c> escalationRecords =
            new List<Case_Escalation__c>();

        List<Case> casesToUpdate = new List<Case>();

        for (Case supportCase : overdueCases) {

            if (supportCase.Is_Escalated__c == true) {
                continue;
            }

            Case_Escalation__c escalation =
                new Case_Escalation__c();

            escalation.Case__c = supportCase.Id;
            escalation.Escalated_To__c = UserInfo.getUserId();

            // Use the exact restricted picklist API value
            escalation.Escalation_Level__c = 'Level1';

            escalation.Escalation_Date__c = System.now();

            escalation.Reason__c =
                'SLA deadline exceeded. Case requires supervisor attention.';

            escalationRecords.add(escalation);

            supportCase.Is_Escalated__c = true;
            casesToUpdate.add(supportCase);
        }

        if (!escalationRecords.isEmpty()) {
            insert escalationRecords;
            update casesToUpdate;
        }
    }
}