@IsTest
private class LeadScoringActionTest {
    @IsTest
    static void scoresCompanies() {
        List<Integer> scores = LeadScoringAction.score(new List<String>{ 'Acme Inc', 'Acme', '' });
        Assert.areEqual(new List<Integer>{ 80, 50, 0 }, scores);
    }
}
