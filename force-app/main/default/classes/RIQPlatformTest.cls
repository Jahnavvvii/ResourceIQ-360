@IsTest
private class RIQPlatformTest {

    @TestSetup
    static void setupData() {

        Consultant__c c =
            RIQTestDataFactory.createConsultant();

        Projectt__c p =
            RIQTestDataFactory.createProject();

        Skill__c s = new Skill__c(
            Name = 'Test Python',
            Skill_Code__c = 'TEST-S001',
            Skill_Category__c = 'Technical',
            Specialization__c = 'Python',
            Active__c = true
        );
        insert s;

        insert new Consultant_Skill__c(
            Consultant__c = c.Id,
            Skill__c = s.Id,
            Proficiency_Level__c = 'Expert',
            Years_of_Experience__c = 5,
            Verified__c = true,
            Certified__c = true,
            Certification_Expiry__c =
                Date.today().addYears(1)
        );

        insert new Skill_Requirementt__c(
            Requirement_Code__c = 'TEST-R001',
            Projectt__c = p.Id,
            Skill__c = s.Id,
            Beginner_Intermediate_Advanced_Expert__c =
                'Advanced',
            Minimum_Experience__c = 3,
            Mandatory_Skill__c = true,
            Certification_Required__c = true
        );
    }

    @IsTest
    static void testMatching() {

        Projectt__c p = [
            SELECT Id FROM Projectt__c LIMIT 1
        ];

        Test.startTest();

        List<RIQMatchingEngine.MatchResult> results =
            RIQMatchingEngine.recommend(p.Id);

        Test.stopTest();

        System.assertEquals(1, results.size(),
            'Expected one consultant');

        System.assertEquals(true, results[0].eligible,
            'Consultant should be eligible');

        System.assertEquals(100, results[0].matchScore,
            'Fully qualified consultant should score 100');
    }

    @IsTest
    static void testInvocable() {

        Projectt__c p = [
            SELECT Id FROM Projectt__c LIMIT 1
        ];

        RIQMatchingAction.Request req =
            new RIQMatchingAction.Request();

        req.projectId = p.Id;

        Test.startTest();

        List<RIQMatchingAction.Response> results =
            RIQMatchingAction.findBest(
                new List<RIQMatchingAction.Request>{req, req}
            );

        Test.stopTest();

        System.assertEquals(2, results.size(),
            'One response per request');

        System.assertEquals(true, results[0].matchFound,
            'An eligible match should exist');

        System.assertEquals(
            results[0].consultantId,
            results[1].consultantId,
            'Repeated requests should return same match'
        );
    }

    @IsTest
    static void testAllocationLifecycle() {

        Consultant__c c = [
            SELECT Id FROM Consultant__c LIMIT 1
        ];

        Projectt__c p = [
            SELECT Id FROM Projectt__c LIMIT 1
        ];

        Test.startTest();

        Resource_Allocation__c a =
            RIQTestDataFactory.allocation(
                c.Id, p.Id, 60, 'TEST-A001'
            );

        insert a;

        c = [
            SELECT Current_Utilization__c
            FROM Consultant__c WHERE Id = :c.Id
        ];

        System.assertEquals(60,
            c.Current_Utilization__c,
            'Utilization should equal 60%');

        Resource_Allocation__c excessive =
            RIQTestDataFactory.allocation(
                c.Id, p.Id, 50, 'TEST-A002'
            );

        Database.SaveResult result =
            Database.insert(excessive, false);

        System.assertEquals(false, result.isSuccess(),
            '110% allocation must be blocked');

        System.assert(
            result.getErrors()[0].getMessage()
                .contains('exceeds 100%'),
            'Expected capacity validation error'
        );

        a.Allocation_Percentage__c = 40;
        update a;

        c = [
            SELECT Current_Utilization__c
            FROM Consultant__c WHERE Id = :c.Id
        ];

        System.assertEquals(40,
            c.Current_Utilization__c,
            'Updated utilization should equal 40%');

        delete a;

        c = [
            SELECT Current_Utilization__c
            FROM Consultant__c WHERE Id = :c.Id
        ];

        System.assertEquals(0,
            c.Current_Utilization__c,
            'Deleted allocation must release capacity');

        undelete a;

        c = [
            SELECT Current_Utilization__c
            FROM Consultant__c WHERE Id = :c.Id
        ];

        System.assertEquals(40,
            c.Current_Utilization__c,
            'Restored allocation must restore utilization');

        Test.stopTest();
    }

    @IsTest
    static void testIneligibleConsultant() {

        Consultant_Skill__c cs = [
            SELECT Id, Proficiency_Level__c
            FROM Consultant_Skill__c LIMIT 1
        ];

        cs.Proficiency_Level__c = 'Beginner';
        update cs;

        Projectt__c p = [
            SELECT Id FROM Projectt__c LIMIT 1
        ];

        Test.startTest();

        List<RIQMatchingEngine.MatchResult> results =
            RIQMatchingEngine.recommend(p.Id);

        Test.stopTest();

        System.assertEquals(false, results[0].eligible,
            'Insufficient proficiency must be detected');
    }

    @IsTest
    static void testBatch() {

        Test.startTest();

        Database.executeBatch(
            new RIQUtilizationBatch(), 200
        );

        Test.stopTest();

        Consultant__c c = [
            SELECT Current_Utilization__c
            FROM Consultant__c LIMIT 1
        ];

        System.assertEquals(0,
            c.Current_Utilization__c,
            'Consultant without allocations has zero utilization');
    }

    @IsTest
    static void testScheduledJob() {

        Test.startTest();

        String jobId = System.schedule(
            'RIQ Test Schedule',
            '0 0 2 * * ?',
            new RIQUtilizationBatch()
        );

        System.assertNotEquals(null, jobId,
            'Scheduled job must be created');

        Test.stopTest();
    }
}