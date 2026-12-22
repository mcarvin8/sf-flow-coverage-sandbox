/**
 * Test for the Flow Order_Event_Update_Account (Order Event Update Account).
 * Triggered by the platform event Demo_Order_Event__e.
 * Running this test gives the Flow coverage toward "Deploy processes and flows as active".
 */
@IsTest
private class Order_Event_Update_Account_FlowTest {
    @IsTest
    static void runsFlowOnEvent() {
        Account acct = new Account(Name = 'Test', AccountNumber = 'FLOWTEST-001');
        insert acct;

        Demo_Order_Event__e testEvent = new Demo_Order_Event__e(
            Account_Number__c = 'FLOWTEST-001',
            Order_Number__c = 'ORD-42'
        );

        Test.startTest();
        EventBus.publish(testEvent);
        Test.getEventBus().deliver();
        Test.stopTest();

        Account result = [SELECT Description FROM Account WHERE Id = :acct.Id];
        Assert.areEqual('Last order: ORD-42', result.Description, 'Update_Account should record the last order on the Account');
    }
}
