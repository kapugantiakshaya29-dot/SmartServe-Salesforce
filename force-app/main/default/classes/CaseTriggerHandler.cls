public with sharing class CaseTriggerHandler {

    public static void beforeInsert(List<Case> newCases) {

        // Step 1: Calculate SLA deadlines
        SLACalculationService.calculateDeadlines(newCases);

        // Step 2: Assign cases to support queue
        CaseAssignmentService.assignCases(newCases);
    }
}