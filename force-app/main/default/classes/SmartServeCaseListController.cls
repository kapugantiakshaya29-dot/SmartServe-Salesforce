public with sharing class SmartServeCaseListController {

    @AuraEnabled(cacheable=true)
    public static List<Case> getCases(
        String searchKey,
        String statusFilter,
        String priorityFilter
    ) {

        String query =
            'SELECT Id, CaseNumber, Subject, Status, ' +
            'Priority, Origin, Owner.Name, CreatedDate ' +
            'FROM Case WHERE Id != null';

        // Status filter
        if (!String.isBlank(statusFilter)) {
            query += ' AND Status = \'' +
                String.escapeSingleQuotes(statusFilter.trim()) + '\'';
        }

        // Priority filter
        if (!String.isBlank(priorityFilter)) {
            query += ' AND Priority = \'' +
                String.escapeSingleQuotes(priorityFilter.trim()) + '\'';
        }

        // Search filter
        if (!String.isBlank(searchKey)) {
            String searchValue =
                '%' + String.escapeSingleQuotes(searchKey.trim()) + '%';

            query += ' AND (Subject LIKE \'' + searchValue +
                '\' OR CaseNumber LIKE \'' + searchValue + '\')';
        }

        query += ' ORDER BY CreatedDate DESC LIMIT 200';

        return Database.query(query);
    }
}