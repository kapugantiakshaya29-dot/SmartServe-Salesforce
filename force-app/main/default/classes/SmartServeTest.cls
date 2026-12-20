@IsTest
private class SmartServeTest {

    // ==========================================
    // COMMON TEST DATA
    // ==========================================

    @TestSetup
    static void setupData() {

        Account acc = new Account(
            Name = 'SmartServe Test Customer'
        );
        insert acc;

        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'Customer',
            Email = 'test@example.com',
            AccountId = acc.Id
        );
        insert con;

        SLA_Policy__c policy = new SLA_Policy__c(
            Name = 'High Priority SLA',
            Priority__c = 'High',
            Response_Hours__c = 2,
            Resolution_Hours__c = 8,
            Active__c = true
        );
        insert policy;
    }


    // ==========================================
    // TEST 1: SLA CALCULATION
    // ==========================================

    @IsTest
    static void testSLACalculation() {

        Contact con = [
            SELECT Id, AccountId
            FROM Contact
            WHERE Email = 'test@example.com'
            LIMIT 1
        ];

        Test.startTest();

        Case supportCase = new Case(
            Subject = 'Payment failure',
            Description = 'Customer payment failed',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id
        );

        insert supportCase;

        Test.stopTest();

        Case savedCase = [
            SELECT Id,
                   SLA_Policy__c,
                   SLA_Deadline__c,
                   Priority
            FROM Case
            WHERE Id = :supportCase.Id
        ];

        System.assertNotEquals(
            null,
            savedCase.SLA_Policy__c,
            'SLA policy should be assigned'
        );

        System.assertNotEquals(
            null,
            savedCase.SLA_Deadline__c,
            'SLA deadline should be calculated'
        );

        System.assert(
            savedCase.SLA_Deadline__c > System.now(),
            'SLA deadline should be in the future'
        );

        System.assertEquals(
            'High',
            savedCase.Priority
        );
    }


    // ==========================================
    // TEST 2: OVERDUE CASE ESCALATION
    // ==========================================

    @IsTest
    static void testCaseEscalation() {

        Contact con = [
            SELECT Id, AccountId
            FROM Contact
            WHERE Email = 'test@example.com'
            LIMIT 1
        ];

        Case supportCase = new Case(
            Subject = 'Overdue complaint',
            Description = 'Test overdue complaint',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id
        );

        insert supportCase;

        supportCase.SLA_Deadline__c =
            System.now().addHours(-2);

        update supportCase;

        Test.startTest();

        Database.executeBatch(
            new CaseSlaEscalationBatch(),
            200
        );

        Test.stopTest();

        Case escalatedCase = [
            SELECT Id, Is_Escalated__c
            FROM Case
            WHERE Id = :supportCase.Id
        ];

        System.assertEquals(
            true,
            escalatedCase.Is_Escalated__c,
            'Case should be escalated'
        );

        List<Case_Escalation__c> escalations = [
            SELECT Id,
                   Case__c,
                   Escalation_Level__c,
                   Escalated_To__c
            FROM Case_Escalation__c
            WHERE Case__c = :supportCase.Id
        ];

        System.assertEquals(
            1,
            escalations.size(),
            'One escalation record should be created'
        );

        System.assertEquals(
            'Level1',
            escalations[0].Escalation_Level__c
        );

        System.assertEquals(
            UserInfo.getUserId(),
            escalations[0].Escalated_To__c
        );
    }


    // ==========================================
    // TEST 3: DASHBOARD CONTROLLER
    // ==========================================

    @IsTest
    static void testDashboardController() {

        Contact con = [
            SELECT Id, AccountId
            FROM Contact
            WHERE Email = 'test@example.com'
            LIMIT 1
        ];

        Case openCase = new Case(
            Subject = 'Dashboard Open Test',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id,
            Is_Escalated__c = false
        );

        Case escalatedCase = new Case(
            Subject = 'Dashboard Escalated Test',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id,
            Is_Escalated__c = true
        );

        Case closedCase = new Case(
            Subject = 'Dashboard Closed Test',
            Status = 'Closed',
            Priority = 'Medium',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id
        );

        insert new List<Case>{
            openCase,
            escalatedCase,
            closedCase
        };

        Test.startTest();

        SmartServeDashboardController.DashboardData result =
            SmartServeDashboardController.getDashboardData();

        Test.stopTest();

        System.assertNotEquals(
            null,
            result,
            'Dashboard data should not be null'
        );

        System.assertEquals(
            3,
            result.totalCases,
            'Total Cases should be three'
        );

        System.assertEquals(
            2,
            result.openCases,
            'Open Cases should be two'
        );

        System.assertEquals(
            1,
            result.escalatedCases,
            'Escalated Cases should be one'
        );

        System.assertEquals(
            1,
            result.closedCases,
            'Closed Cases should be one'
        );

        System.assertEquals(
            3,
            result.recentCases.size(),
            'Recent Cases should contain three records'
        );
    }


    // ==========================================
    // TEST 4: CASE LIST CONTROLLER
    // ==========================================

    @IsTest
    static void testCaseListController() {

        Contact con = [
            SELECT Id, AccountId
            FROM Contact
            WHERE Email = 'test@example.com'
            LIMIT 1
        ];

        List<Case> testCases = new List<Case>();

        testCases.add(new Case(
            Subject = 'SS_TEST_Payment_Complaint',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id
        ));

        testCases.add(new Case(
            Subject = 'SS_TEST_Technical_Support',
            Status = 'New',
            Priority = 'Medium',
            Origin = 'Phone',
            AccountId = con.AccountId,
            ContactId = con.Id
        ));

        testCases.add(new Case(
            Subject = 'SS_TEST_Account_Issue',
            Status = 'Closed',
            Priority = 'Low',
            Origin = 'Email',
            AccountId = con.AccountId,
            ContactId = con.Id
        ));

        insert testCases;

        Case firstCase = [
            SELECT Id, CaseNumber
            FROM Case
            WHERE Id = :testCases[0].Id
        ];

        Test.startTest();

        // Retrieve all three test cases

        List<Case> allCases =
            SmartServeCaseListController.getCases(
                'SS_TEST_', null, null
            );

        System.assertEquals(
            3,
            allCases.size(),
            'Should return all three test cases'
        );

        // Search by Subject

        List<Case> searchedCases =
            SmartServeCaseListController.getCases(
                'SS_TEST_Payment_Complaint', null, null
            );

        System.assertEquals(
            1,
            searchedCases.size(),
            'Subject search should return one case'
        );

        // Filter by Status

        List<Case> statusCases =
            SmartServeCaseListController.getCases(
                'SS_TEST_', 'New', null
            );

        System.assertEquals(
            2,
            statusCases.size(),
            'New status filter should return two cases'
        );

        // Filter by Priority

        List<Case> priorityCases =
            SmartServeCaseListController.getCases(
                'SS_TEST_', null, 'High'
            );

        System.assertEquals(
            1,
            priorityCases.size(),
            'High priority filter should return one case'
        );

        // Combine all filters

        List<Case> combinedCases =
            SmartServeCaseListController.getCases(
                'SS_TEST_Payment', 'New', 'High'
            );

        System.assertEquals(
            1,
            combinedCases.size(),
            'Combined filters should return one case'
        );

        // Search with no matching result

        List<Case> noResults =
            SmartServeCaseListController.getCases(
                'SS_TEST_Not_Existing', null, null
            );

        System.assertEquals(
            0,
            noResults.size(),
            'Non-matching search should return zero cases'
        );

        // Search by Case Number

        List<Case> numberResults =
            SmartServeCaseListController.getCases(
                firstCase.CaseNumber, null, null
            );

        System.assertEquals(
            1,
            numberResults.size(),
            'Case Number search should return one case'
        );

        Test.stopTest();
    }


    // ==========================================
    // TEST 5: SUCCESSFUL COMPLAINT SUBMISSION
    // ==========================================

    @IsTest
    static void testComplaintSubmission() {

        Test.startTest();

        Id caseId =
            SmartServeComplaintController.submitComplaint(
                'Rahul Test',
                'rahul.test@example.com',
                'Payment Complaint',
                'Payment transaction failed.',
                'High',
                'Web'
            );

        Test.stopTest();

        System.assertNotEquals(
            null,
            caseId,
            'Complaint should return a Case ID'
        );

        Case savedCase = [
            SELECT Id,
                   Subject,
                   SuppliedName,
                   SuppliedEmail,
                   Description,
                   Priority,
                   Origin,
                   Status
            FROM Case
            WHERE Id = :caseId
        ];

        System.assertEquals(
            'Payment Complaint',
            savedCase.Subject
        );

        System.assertEquals(
            'Rahul Test',
            savedCase.SuppliedName
        );

        System.assertEquals(
            'rahul.test@example.com',
            savedCase.SuppliedEmail
        );

        System.assertEquals(
            'High',
            savedCase.Priority
        );

        System.assertEquals(
            'New',
            savedCase.Status
        );
    }


    // ==========================================
    // TEST 6: EMPTY COMPLAINT VALIDATION
    // ==========================================

    @IsTest
    static void testComplaintEmptyFields() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            SmartServeComplaintController.submitComplaint(
                '',
                'test@example.com',
                'Test Complaint',
                'Test Description',
                'High',
                'Web'
            );

        } catch (AuraHandledException e) {

            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Empty required fields should throw an exception'
        );
    }


    // ==========================================
    // TEST 7: INVALID EMAIL VALIDATION
    // ==========================================

    @IsTest
    static void testComplaintInvalidEmail() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            SmartServeComplaintController.submitComplaint(
                'Rahul Test',
                'invalid-email',
                'Test Complaint',
                'Test Description',
                'High',
                'Web'
            );

        } catch (AuraHandledException e) {

            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Invalid email should throw an exception'
        );
    }


    // ==========================================
    // TEST 8: ESCALATION HISTORY
    // ==========================================

    @IsTest
    static void testEscalationHistory() {

        Contact con = [
            SELECT Id, AccountId
            FROM Contact
            WHERE Email = 'test@example.com'
            LIMIT 1
        ];

        Case supportCase = new Case(
            Subject = 'Escalation History Test',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web',
            AccountId = con.AccountId,
            ContactId = con.Id
        );

        insert supportCase;

        Case_Escalation__c escalation =
            new Case_Escalation__c(
                Case__c = supportCase.Id,
                Escalated_To__c = UserInfo.getUserId(),
                Escalation_Level__c = 'Level1',
                Escalation_Date__c = System.now(),
                Reason__c = 'Test escalation history',
                Resolution_Notes__c = 'Awaiting resolution'
            );

        insert escalation;

        Test.startTest();

        List<Case_Escalation__c> history =
            SmartServeEscalationController.getEscalationHistory(
                supportCase.Id
            );

        Test.stopTest();

        System.assertNotEquals(
            null,
            history,
            'Escalation history should not be null'
        );

        System.assertEquals(
            1,
            history.size(),
            'One escalation record should be returned'
        );

        System.assertEquals(
            supportCase.Id,
            history[0].Case__c
        );

        System.assertEquals(
            'Level1',
            history[0].Escalation_Level__c
        );

        System.assertEquals(
            'Test escalation history',
            history[0].Reason__c
        );
    }


    // ==========================================
    // TEST 9: NULL CASE ID VALIDATION
    // ==========================================

    @IsTest
    static void testEscalationHistoryNullCaseId() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            SmartServeEscalationController.getEscalationHistory(
                null
            );

        } catch (AuraHandledException e) {

            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Null Case ID should throw an exception'
        );
    }

}