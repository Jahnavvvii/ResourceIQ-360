trigger RIQAllocationTrigger on Resource_Allocation__c (
    before insert, before update,
    after insert, after update,
    after delete, after undelete
) {
    if (Trigger.isBefore) {
        RIQAllocationService.validate(Trigger.new);
    }

    if (Trigger.isAfter) {
        Set<Id> consultantIds = new Set<Id>();

        if (Trigger.new != null) {
            for (Resource_Allocation__c r : Trigger.new)
                consultantIds.add(r.Consultant__c);

            RIQAllocationSharingHandler.synchronize(
                Trigger.newMap.keySet()
            );
        }

        if (Trigger.old != null) {
            for (Resource_Allocation__c r : Trigger.old)
                consultantIds.add(r.Consultant__c);
        }

        RIQAllocationService.recalculate(consultantIds);
    }
}