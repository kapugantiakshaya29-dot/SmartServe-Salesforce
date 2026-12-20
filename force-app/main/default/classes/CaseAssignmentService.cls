public with sharing class CaseAssignmentService {

    public static void assignCases(List<Case> casesToAssign) {

        List<Group> queues = [
            SELECT Id
            FROM Group
            WHERE Type = 'Queue'
            AND DeveloperName = 'SmartServe_Support'
            LIMIT 1
        ];

        if (queues.isEmpty()) {
            return;
        }

        Id queueId = queues[0].Id;

        for (Case supportCase : casesToAssign) {

            // Assign newly created Cases to SmartServe Support Queue
            if (
                supportCase.OwnerId == null ||
                supportCase.OwnerId == UserInfo.getUserId()
            ) {
                supportCase.OwnerId = queueId;
            }
        }
    }
}