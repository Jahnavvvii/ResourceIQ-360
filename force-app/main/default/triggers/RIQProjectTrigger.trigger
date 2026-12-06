trigger RIQProjectTrigger on Projectt__c (after update) {

    Set<Id> changedProjects = new Set<Id>();

    for (Projectt__c project : Trigger.new) {

        if (project.Project_Manager__c !=
            Trigger.oldMap.get(project.Id).Project_Manager__c) {

            changedProjects.add(project.Id);
        }
    }

    RIQAllocationSharingHandler.synchronizeProjects(
        changedProjects
    );
}