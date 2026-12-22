/**
 * Invocable action the Lead_Intake screen Flow calls. `sf flowcov readiness` lists its line coverage
 * under the screen Flow, since an Apex test can reach it even though no test can run the screen Flow.
 */
public with sharing class LeadScoringAction {
    @InvocableMethod(label='Score Lead' description='Scores a lead from its company name.')
    public static List<Integer> score(List<String> companies) {
        List<Integer> scores = new List<Integer>();
        for (String company : companies) {
            if (String.isBlank(company)) {
                scores.add(0);
            } else if (company.containsIgnoreCase('inc')) {
                scores.add(80);
            } else {
                scores.add(50);
            }
        }
        return scores;
    }
}
