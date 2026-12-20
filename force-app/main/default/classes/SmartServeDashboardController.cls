public with sharing class SmartServeDashboardController {

    // Dashboard data wrapper
    public class DashboardData {

        @AuraEnabled
        public Integer totalCases { get; set; }

        @AuraEnabled
        public Integer openCases { get; set; }

        @AuraEnabled
        public Integer escalatedCases { get; set; }

        @AuraEnabled
        public Integer closedCases { get; set; }

        @AuraEnabled
        public List<Case> recentCases { get; set; }
    }

    // Fetch dashboard information
    @AuraEnabled(cacheable=true)
    public static DashboardData getDashboardData() {

        DashboardData result = new DashboardData();

        // Total cases
        result.totalCases = [
            SELECT COUNT()
            FROM Case
        ];

        // Open cases
        result.openCases = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = false
        ];

        // Escalated cases
        result.escalatedCases = [
            SELECT COUNT()
            FROM Case
            WHERE Is_Escalated__c = true
            AND IsClosed = false
        ];

        // Closed cases
        result.closedCases = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = true
        ];

        // Latest 10 cases
        result.recentCases = [
            SELECT Id,
                   CaseNumber,
                   Subject,
                   Status,
                   Priority,
                   Owner.Name,
                   CreatedDate,
                   SLA_Deadline__c,
                   Is_Escalated__c
            FROM Case
            ORDER BY CreatedDate DESC
            LIMIT 10
        ];

        return result;
    }

}