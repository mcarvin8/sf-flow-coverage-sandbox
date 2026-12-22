/**
 * Runs Account_Set_Rating down its Over 1M path only, so the Flow counts as covered but its
 * Over 100K and Small paths have no test. Add tests for them to raise its element coverage.
 */
@IsTest
private class AccountRatingTest {
    @IsTest
    static void bigAccountsAreHot() {
        Account account = new Account(Name = 'Big Co', AnnualRevenue = 5000000);
        insert account;

        Assert.areEqual('Hot', [SELECT Rating FROM Account WHERE Id = :account.Id].Rating);
    }
}
