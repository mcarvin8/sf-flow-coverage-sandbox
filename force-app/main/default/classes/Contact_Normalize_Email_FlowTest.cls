/**
 * Test for the Flow Contact_Normalize_Email (Contact Normalize Email).
 * Record-triggered on Contact (CreateAndUpdate, RecordBeforeSave).
 * Running this test gives the Flow coverage toward "Deploy processes and flows as active".
 */
@IsTest
private class Contact_Normalize_Email_FlowTest {
    @IsTest
    static void runsFlowOnCreate() {
        Contact testRecord = new Contact(
            LastName = 'Test',
            Email = 'Test@Example.COM'
        );

        Test.startTest();
        insert testRecord;
        Test.stopTest();

        Contact result = [SELECT Id, Email, Description FROM Contact WHERE Id = :testRecord.Id];
        Assert.areEqual('test@example.com', result.Email, 'Lowercase_Email should lowercase Email');
        Assert.areEqual('Email domain: example.com', result.Description, 'Set_Domain should set Description for a work email');
    }

    @IsTest
    static void runsFlowOnUpdate() {
        Contact testRecord = new Contact(
            LastName = 'Test'
        );
        insert testRecord;

        Test.startTest();
        testRecord.Email = 'Someone@GMAIL.com';
        update testRecord;
        Test.stopTest();

        Contact result = [SELECT Id, Email, Description FROM Contact WHERE Id = :testRecord.Id];
        Assert.areEqual('someone@gmail.com', result.Email, 'Lowercase_Email should lowercase Email');
        Assert.areEqual('Personal email address', result.Description, 'Mark_Personal should set Description for a personal email');
    }

    @IsTest
    static void skipsContactWithoutEmail() {
        Contact testRecord = new Contact(LastName = 'Test');

        Test.startTest();
        insert testRecord;
        Test.stopTest();

        Contact result = [SELECT Id, Description FROM Contact WHERE Id = :testRecord.Id];
        Assert.isNull(result.Description, 'The Flow should not run when Email is blank');
    }
}
