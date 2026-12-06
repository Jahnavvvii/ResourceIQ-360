public with sharing class RIQMatchingEngine {

    public class MatchResult implements Comparable {
        @AuraEnabled public Id consultantId {get;set;}
        @AuraEnabled public String consultantName {get;set;}
        @AuraEnabled public Decimal skillScore {get;set;}
        @AuraEnabled public Decimal experienceScore {get;set;}
        @AuraEnabled public Decimal availability {get;set;}
        @AuraEnabled public Decimal matchScore {get;set;}
        @AuraEnabled public Boolean eligible {get;set;}
        @AuraEnabled public String region {get;set;}

        public Integer compareTo(Object other) {
            MatchResult m = (MatchResult)other;

            if (eligible != m.eligible)
                return eligible ? -1 : 1;

            if (matchScore == m.matchScore) return 0;

            return matchScore > m.matchScore ? -1 : 1;
        }
    }

    private static Integer proficiency(String level) {
        Map<String,Integer> levels = new Map<String,Integer>{
            'Beginner' => 1,
            'Intermediate' => 2,
            'Advanced' => 3,
            'Expert' => 4
        };

        return levels.containsKey(level)
            ? levels.get(level) : 0;
    }

    @AuraEnabled(cacheable=true)
    public static List<MatchResult> recommend(Id projectId) {

        if (projectId == null)
            throw new AuraHandledException('Select a project.');

        List<Skill_Requirementt__c> requirements = [
            SELECT Skill__c,
                   Beginner_Intermediate_Advanced_Expert__c,
                   Minimum_Experience__c,
                   Mandatory_Skill__c,
                   Certification_Required__c
            FROM Skill_Requirementt__c
            WHERE Projectt__c = :projectId
            WITH USER_MODE
        ];

        List<Consultant__c> consultants = [
            SELECT Id, Name, Experience_Years__c,
                   Current_Utilization__c, Region__c
            FROM Consultant__c
            WHERE Active__c = true
            AND Employment_Status__c IN ('Available','Allocated')
            WITH USER_MODE
        ];

        Set<Id> consultantIds =
            new Map<Id,Consultant__c>(consultants).keySet();

        Map<Id,Map<Id,Consultant_Skill__c>> skills =
            new Map<Id,Map<Id,Consultant_Skill__c>>();

        for (Consultant_Skill__c cs : [
            SELECT Consultant__c, Skill__c,
                   Proficiency_Level__c,
                   Years_of_Experience__c,
                   Certified__c, Certification_Expiry__c,
                   Verified__c
            FROM Consultant_Skill__c
            WHERE Consultant__c IN :consultantIds
            AND Verified__c = true
            WITH USER_MODE
        ]) {
            if (!skills.containsKey(cs.Consultant__c))
                skills.put(cs.Consultant__c,
                    new Map<Id,Consultant_Skill__c>());

            Map<Id,Consultant_Skill__c> entries =
                skills.get(cs.Consultant__c);

            Consultant_Skill__c previous =
                entries.get(cs.Skill__c);

            if (previous == null ||
                proficiency(cs.Proficiency_Level__c) >
                proficiency(previous.Proficiency_Level__c)) {
                entries.put(cs.Skill__c, cs);
            }
        }

        RIQ_Scoring_Config__mdt config =
            RIQ_Scoring_Config__mdt.getInstance('Default');

        Decimal sw = config == null ? 50 :
            config.Skill_Weight__c;
        Decimal ew = config == null ? 20 :
            config.Experience_Weight__c;
        Decimal aw = config == null ? 30 :
            config.Availability_Weight__c;

        Decimal weightTotal = sw + ew + aw;

        if (weightTotal <= 0 || sw < 0 || ew < 0 || aw < 0)
            throw new AuraHandledException(
                'Invalid scoring configuration.'
            );

        List<MatchResult> results = new List<MatchResult>();

        for (Consultant__c c : consultants) {

            Decimal matched = 0;
            Decimal experience = 0;
            Boolean eligible = true;

            Map<Id,Consultant_Skill__c> ownSkills =
                skills.containsKey(c.Id)
                ? skills.get(c.Id)
                : new Map<Id,Consultant_Skill__c>();

            for (Skill_Requirementt__c req : requirements) {

                Consultant_Skill__c cs =
                    ownSkills.get(req.Skill__c);

                Boolean qualified = cs != null;

                if (qualified) {
                    qualified =
                        proficiency(cs.Proficiency_Level__c) >=
                        proficiency(
                            req.Beginner_Intermediate_Advanced_Expert__c
                        );

                    if (req.Certification_Required__c) {
                        qualified = qualified &&
                            cs.Certified__c &&
                            (cs.Certification_Expiry__c == null ||
                             cs.Certification_Expiry__c >= Date.today());
                    }

                    Decimal requiredYears =
                        req.Minimum_Experience__c == null
                        ? 0 : req.Minimum_Experience__c;

                    Decimal actualYears =
                        cs.Years_of_Experience__c == null
                        ? 0 : cs.Years_of_Experience__c;

                    experience += requiredYears <= 0
                        ? 1
                        : Math.min(1, actualYears / requiredYears);

                    if (actualYears < requiredYears &&
                        req.Mandatory_Skill__c)
                        eligible = false;
                }

                if (qualified) matched++;

                if (!qualified && req.Mandatory_Skill__c)
                    eligible = false;
            }

            MatchResult m = new MatchResult();

            m.consultantId = c.Id;
            m.consultantName = c.Name;
            m.region = c.Region__c;

            m.skillScore = requirements.isEmpty()
                ? 100 : matched * 100 / requirements.size();

            m.experienceScore = requirements.isEmpty()
                ? Math.min(100,
                    (c.Experience_Years__c == null
                    ? 0 : c.Experience_Years__c) * 10)
                : experience * 100 / requirements.size();

            Decimal utilization =
                c.Current_Utilization__c == null
                ? 0 : c.Current_Utilization__c;

            m.availability = Math.max(
                0, Math.min(100, 100 - utilization)
            );

            m.eligible = eligible && m.availability > 0;

            m.matchScore = (
                (m.skillScore * sw +
                 m.experienceScore * ew +
                 m.availability * aw) / weightTotal
            ).setScale(2);

            m.skillScore = m.skillScore.setScale(2);
            m.experienceScore = m.experienceScore.setScale(2);

            results.add(m);
        }

        results.sort();
        return results;
    }
}