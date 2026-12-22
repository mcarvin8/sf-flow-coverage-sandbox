/**
 * Test for the Flow Project_Kickoff (Project Kickoff).
 * Record-triggered on Project__c (CreateAndUpdate, RecordAfterSave).
 * Running this test gives the Flow coverage toward "Deploy processes and flows as active".
 */
@IsTest
private class Project_Kickoff_FlowTest {
    @IsTest
    static void runsFlowOnCreate() {
        Account accountParent = new Account(
            Name = 'Test'
        );
        insert accountParent;

        Date kickoff = Date.today().addDays(7);
        Project__c testRecord = new Project__c(
            Name = 'Apollo',
            Account__c = accountParent.Id,
            Budget__c = 1,
            Status__c = 'Active',
            Kickoff_Date__c = kickoff
        );

        Test.startTest();
        insert testRecord;
        Test.stopTest();

        List<Task> tasks = [SELECT Subject, ActivityDate FROM Task WHERE WhatId = :testRecord.Id];
        Assert.areEqual(1, tasks.size(), 'Create_Kickoff_Task should create one Task');
        Assert.areEqual('Kick off Apollo', tasks[0].Subject, 'Task Subject should come from Kickoff_Subject');
        Assert.areEqual(kickoff, tasks[0].ActivityDate, 'Task ActivityDate should be the Kickoff Date');
    }

    @IsTest
    static void runsFlowOnUpdate() {
        Account accountParent = new Account(
            Name = 'Test'
        );
        insert accountParent;

        Project__c testRecord = new Project__c(
            Name = 'Apollo',
            Account__c = accountParent.Id,
            Budget__c = 1
        );
        insert testRecord;
        Assert.isTrue([SELECT Id FROM Task WHERE WhatId = :testRecord.Id].isEmpty(),
            'No Task should exist before the Project is Active');

        Date kickoff = Date.today().addDays(7);
        Test.startTest();
        testRecord.Status__c = 'Active';
        testRecord.Kickoff_Date__c = kickoff;
        update testRecord;
        Test.stopTest();

        List<Task> tasks = [SELECT Subject, ActivityDate FROM Task WHERE WhatId = :testRecord.Id];
        Assert.areEqual(1, tasks.size(), 'Create_Kickoff_Task should create one Task');
        Assert.areEqual('Kick off Apollo', tasks[0].Subject, 'Task Subject should come from Kickoff_Subject');
        Assert.areEqual(kickoff, tasks[0].ActivityDate, 'Task ActivityDate should be the Kickoff Date');
    }
}
