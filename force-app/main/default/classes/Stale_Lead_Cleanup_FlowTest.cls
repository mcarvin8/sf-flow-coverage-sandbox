/**
 * Test for the Flow Stale_Lead_Cleanup (Stale Lead Cleanup).
 * Schedule-triggered. Apex tests cannot fire the schedule, so this test starts the Flow directly.
 * Running this test gives the Flow coverage toward "Deploy processes and flows as active".
 *
 * Started from Apex, $Record is not set, so the Flow takes its No Record path and changes nothing.
 * Mark Cold and Save Lead only run on the schedule, so they stay uncovered.
 */
@IsTest
private class Stale_Lead_Cleanup_FlowTest {
    @IsTest
    static void runsFlowWithoutRecord() {
        Lead lead = new Lead(LastName = 'Stale', Company = 'Acme', Status = 'Open - Not Contacted');
        insert lead;

        Test.startTest();
        Flow.Interview interview = Flow.Interview.createInterview('Stale_Lead_Cleanup', new Map<String, Object>());
        interview.start();
        Test.stopTest();

        Lead after = [SELECT Rating FROM Lead WHERE Id = :lead.Id];
        Assert.isNull(after.Rating, 'Started without $Record, the Flow should not change any Lead');
    }
}
