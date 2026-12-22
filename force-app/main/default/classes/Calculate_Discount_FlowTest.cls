/**
 * Test for the Flow Calculate_Discount (Calculate Discount).
 * Autolaunched (no trigger).
 * Running this test gives the Flow coverage toward "Deploy processes and flows as active".
 */
@IsTest
private class Calculate_Discount_FlowTest {
    private static Object runWithTier(String tier) {
        Map<String, Object> inputs = new Map<String, Object>{ 'tier' => tier };
        Flow.Interview interview = Flow.Interview.createInterview('Calculate_Discount', inputs);
        interview.start();
        return interview.getVariableValue('discountPercent');
    }

    @IsTest
    static void goldTierGetsTwentyPercent() {
        Test.startTest();
        Object discount = runWithTier('Gold');
        Test.stopTest();

        Assert.areEqual(20.0, discount, 'Gold_Discount should set discountPercent to 20');
    }

    @IsTest
    static void silverTierGetsTenPercent() {
        Test.startTest();
        Object discount = runWithTier('Silver');
        Test.stopTest();

        Assert.areEqual(10.0, discount, 'Silver_Discount should set discountPercent to 10');
    }

    @IsTest
    static void otherTierGetsNoDiscount() {
        Test.startTest();
        Object discount = runWithTier('Bronze');
        Test.stopTest();

        Assert.areEqual(0.0, discount, 'No_Discount should set discountPercent to 0');
    }
}
