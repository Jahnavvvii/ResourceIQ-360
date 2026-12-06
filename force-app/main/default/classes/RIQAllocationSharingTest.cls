@IsTest
private class RIQAllocationSharingTest {

    @IsTest
    static void testBulkSharingAndRemoval() {

        User manager = [
            SELECT Id FROM User
            WHERE IsActive = true
            AND Username = 'resourceiq.manager@sforg.com'
            LIMIT 1
        ];

        Consultant__c consultant = new Consultant__c(
            Name = 'Sharing Test Consultant',
            Consultant_ID__c = 'TEST-SHARE-001',
            Email__c = 'sharingtest@example.com',
            Active__c = true
        );

        insert consultant;

        Projectt__c project = new Projectt__c(
            Name = 'Sharing Test Project',
            Project_Code__c = 'TEST-SHARE-001',
            Project_Manager__c = manager.Id,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Project_Status__c = 'Planning',
            Active__c = true
        );

        insert project;

        List<Resource_Allocation__c> allocations =
            new List<Resource_Allocation__c>();

        for (Integer i = 0; i < 200; i++) {

            allocations.add(new Resource_Allocation__c(
                Allocation_Code__c = 'SHARE-TEST-' + i,
                Consultant__c = consultant.Id,
                Projectt__c = project.Id,
                Allocation_Percentage__c = 10,
                Start_Date__c = Date.today(),
                End_Date__c = Date.today().addDays(10),
                Allocation_Status__c = 'Requested'
            ));
        }

        Test.startTest();

        insert allocations;

        Set<Id> allocationIds =
            new Map<Id, Resource_Allocation__c>(
                allocations
            ).keySet();

        Integer shareCount = [
            SELECT COUNT()
            FROM Resource_Allocation__Share
            WHERE ParentId IN :allocationIds
            AND UserOrGroupId = :manager.Id
            AND RowCause = 'Project_Manager_Access__c'
        ];

        System.assertEquals(
            200, shareCount,
            'Each allocation must be shared with its manager.'
        );

        update allocations;

        System.assertEquals(200, [
            SELECT COUNT()
            FROM Resource_Allocation__Share
            WHERE ParentId IN :allocationIds
            AND RowCause = 'Project_Manager_Access__c'
        ], 'Repeated updates must not create duplicate shares.');

        project.Project_Manager__c = UserInfo.getUserId();

        update project;

        Test.stopTest();

        Integer remaining = [
            SELECT COUNT()
            FROM Resource_Allocation__Share
            WHERE ParentId IN :allocationIds
            AND RowCause = 'Project_Manager_Access__c'
        ];

        System.assertEquals(
            0, remaining,
            'Outdated manager shares must be removed.'
        );
    }
}