public with sharing class SmartServeComplaintController {

    @AuraEnabled
    public static Id submitComplaint(
        String customerName,
        String customerEmail,
        String subject,
        String description,
        String priority,
        String origin
    ) {
        if (String.isBlank(customerName) ||
            String.isBlank(customerEmail) ||
            String.isBlank(subject) ||
            String.isBlank(description) ||
            String.isBlank(priority) ||
            String.isBlank(origin)) {

            throw new AuraHandledException(
                'Please complete all required fields.'
            );
        }

        if (!customerEmail.contains('@') ||
            !customerEmail.contains('.')) {
            throw new AuraHandledException(
                'Please enter a valid email address.'
            );
        }

        if (!Schema.sObjectType.Case.isCreateable()) {
            throw new AuraHandledException(
                'You do not have permission to create Cases.'
            );
        }

        Case newCase = new Case(
            SuppliedName = customerName.trim(),
            SuppliedEmail = customerEmail.trim(),
            Subject = subject.trim(),
            Description = description.trim(),
            Priority = priority,
            Origin = origin,
            Status = 'New'
        );

        try {
            SObjectAccessDecision decision =
                Security.stripInaccessible(
                    AccessType.CREATABLE,
                    new List<Case>{ newCase }
                );

            List<SObject> safeRecords = decision.getRecords();

            if (safeRecords.isEmpty()) {
                throw new AuraHandledException(
                    'Unable to prepare the complaint for submission.'
                );
            }

            insert safeRecords;

            Case savedCase = (Case)safeRecords[0];

            return savedCase.Id;

        } catch (DmlException e) {
            throw new AuraHandledException(
                'Unable to submit complaint: ' + e.getDmlMessage(0)
            );
        }
    }
}