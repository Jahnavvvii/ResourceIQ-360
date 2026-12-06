public without sharing class RIQUtilizationBatch
    implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(
        Database.BatchableContext bc
    ) {
        return Database.getQueryLocator([
            SELECT Id FROM Consultant__c
        ]);
    }

    public void execute(
        Database.BatchableContext bc,
        List<SObject> scope
    ) {
        Set<Id> consultantIds = new Set<Id>();

        for (SObject record : scope) {
            consultantIds.add((Id)record.get('Id'));
        }

        RIQAllocationService.recalculate(consultantIds);
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('ResourceIQ utilization refresh completed.');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(
            new RIQUtilizationBatch(), 200
        );
    }
}