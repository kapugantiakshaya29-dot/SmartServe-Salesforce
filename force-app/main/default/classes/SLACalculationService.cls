public with sharing class SLACalculationService {

    public static void calculateDeadlines(List<Case> casesToProcess) {

        Set<String> priorities = new Set<String>();

        // Collect case priorities
        for (Case supportCase : casesToProcess) {

            if (String.isBlank(supportCase.Priority)) {
                supportCase.Priority = 'Medium';
            }

            priorities.add(supportCase.Priority);
        }

        // Retrieve active SLA policies
        Map<String, SLA_Policy__c> policiesByPriority =
            new Map<String, SLA_Policy__c>();

        for (SLA_Policy__c policy : [
            SELECT Id, Priority__c, Resolution_Hours__c
            FROM SLA_Policy__c
            WHERE Active__c = true
            AND Priority__c IN :priorities
            ORDER BY LastModifiedDate DESC
        ]) {

            if (!policiesByPriority.containsKey(policy.Priority__c)) {
                policiesByPriority.put(
                    policy.Priority__c,
                    policy
                );
            }
        }

        // Calculate deadline for each case
        for (Case supportCase : casesToProcess) {

            SLA_Policy__c policy =
                policiesByPriority.get(supportCase.Priority);

            if (policy != null &&
                policy.Resolution_Hours__c != null) {

                Integer hours =
                    policy.Resolution_Hours__c.intValue();

                supportCase.SLA_Policy__c = policy.Id;

                supportCase.SLA_Deadline__c =
                    System.now().addHours(hours);
            }
        }
    }
}