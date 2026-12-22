/**
 * Runs every element of Opportunity_Closed_Won_Task.
 */
@IsTest
private class OpportunityTaskTest {
    @IsTest
    static void closedWonCreatesThankYouTask() {
        Opportunity opportunity = new Opportunity(
            Name = 'Demo deal',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opportunity;

        opportunity.StageName = 'Closed Won';
        update opportunity;

        Assert.areEqual(
            1,
            [SELECT COUNT() FROM Task WHERE WhatId = :opportunity.Id AND Subject = 'Send thank-you']
        );
    }
}
