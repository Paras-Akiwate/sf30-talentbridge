public class CandidateDuplicates {
	public static Map<String, List<Candidate__c>> byEmail(List<Candidate__c> candidates) {
        Map<String, List<Candidate__c>> groups = new Map<String, List<Candidate__c>>();

        for (Candidate__c c : candidates) {
            if (String.isBlank(c.Email__c)) {
                continue;
            }

            String key = c.Email__c.trim().toLowerCase();

            if (!groups.containsKey(key)) {
                groups.put(key, new List<Candidate__c>());
            }

            groups.get(key).add(c);
        }

        return groups;
    }

    public static Set<String> duplicateEmails(List<Candidate__c> candidates) {
        Set<String> result = new Set<String>();
        Map<String, List<Candidate__c>> groups = byEmail(candidates);

        for (String email : groups.keySet()) {
            if (groups.get(email).size() > 1) {
                result.add(email);
            }
        }

        return result;
    }
}