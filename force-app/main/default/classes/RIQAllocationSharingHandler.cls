public without sharing class RIQAllocationSharingHandler {

    public static void synchronize(Set<Id> allocationIds) {

        if (allocationIds.isEmpty()) return;

        Map<Id, Id> desired = new Map<Id, Id>();

        for (Resource_Allocation__c allocation : [
            SELECT Id, OwnerId,
                   Projectt__r.Project_Manager__c
            FROM Resource_Allocation__c
            WHERE Id IN :allocationIds
        ]) {
            Id managerId = allocation.Projectt__r == null
                ? null
                : allocation.Projectt__r.Project_Manager__c;

            if (managerId != null &&
                managerId != allocation.OwnerId) {
                desired.put(allocation.Id, managerId);
            }
        }

        List<Resource_Allocation__Share> obsolete =
            new List<Resource_Allocation__Share>();

        List<Resource_Allocation__Share> additions =
            new List<Resource_Allocation__Share>();

        Set<Id> existing = new Set<Id>();

        for (Resource_Allocation__Share share : [
            SELECT Id, ParentId, UserOrGroupId, AccessLevel
            FROM Resource_Allocation__Share
            WHERE ParentId IN :allocationIds
            AND RowCause = 'Project_Manager_Access__c'
        ]) {
            if (desired.get(share.ParentId) ==
                share.UserOrGroupId &&
                share.AccessLevel == 'Edit') {

                existing.add(share.ParentId);

            } else {
                obsolete.add(share);
            }
        }

        for (Id allocationId : desired.keySet()) {

            if (!existing.contains(allocationId)) {

                additions.add(
                    new Resource_Allocation__Share(
                        ParentId = allocationId,
                        UserOrGroupId = desired.get(allocationId),
                        AccessLevel = 'Edit',
                        RowCause = 'Project_Manager_Access__c'
                    )
                );
            }
        }

        if (!obsolete.isEmpty()) delete obsolete;
        if (!additions.isEmpty()) insert additions;
    }

    public static void synchronizeProjects(Set<Id> projectIds) {

        if (projectIds.isEmpty()) return;

        Set<Id> allocationIds = new Set<Id>();

        for (Resource_Allocation__c allocation : [
            SELECT Id
            FROM Resource_Allocation__c
            WHERE Projectt__c IN :projectIds
        ]) {
            allocationIds.add(allocation.Id);
        }

        synchronize(allocationIds);
    }
}