/**
 * Test for the Flow Case_Escalate_High_Priority (Case Escalate High Priority).
 * Record-triggered on Case (CreateAndUpdate, RecordAfterSave).
 * Running this test gives the Flow coverage toward "Deploy processes and flows as active".
 */
@IsTest
private class Case_Escalate_High_Priority_FlowTest {
    private static final String ESCALATED = 'Has an escalated case';

    @IsTest
    static void runsFlowOnCreate() {
        Account acct = new Account(Name = 'Test');
        insert acct;

        Case testRecord = new Case(
            AccountId = acct.Id,
            Priority = 'High'
        );

        Test.startTest();
        insert testRecord;
        Test.stopTest();

        Account result = [SELECT Description FROM Account WHERE Id = :acct.Id];
        Assert.areEqual(ESCALATED, result.Description, 'Flag_Account should set the Account Description');
    }

    @IsTest
    static void runsFlowOnUpdate() {
        Account acct = new Account(Name = 'Test');
        insert acct;

        Case testRecord = new Case(
            AccountId = acct.Id,
            Priority = 'Low'
        );
        insert testRecord;
        Assert.isNull([SELECT Description FROM Account WHERE Id = :acct.Id].Description,
            'The Flow should not run while Priority is not High');

        Test.startTest();
        testRecord.Priority = 'High';
        update testRecord;
        Test.stopTest();

        Account result = [SELECT Description FROM Account WHERE Id = :acct.Id];
        Assert.areEqual(ESCALATED, result.Description, 'Flag_Account should set the Account Description');
    }

    @IsTest
    static void runsFlowWithoutAccount() {
        Case testRecord = new Case(Priority = 'High');

        Test.startTest();
        insert testRecord;
        Test.stopTest();

        // No Account branch: the Flow ends without updating anything.
        Case result = [SELECT Id, AccountId FROM Case WHERE Id = :testRecord.Id];
        Assert.isNull(result.AccountId, 'The Case should be saved with no Account');
    }
}
