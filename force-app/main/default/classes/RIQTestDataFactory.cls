@IsTest
public class RIQTestDataFactory {

    public static Consultant__c createConsultant() {
        Consultant__c c = new Consultant__c(
            Name = 'Test Consultant',
            Consultant_ID__c = 'TEST-C001',
            Email__c = 'test@example.com',
            Experience_Years__c = 5,
            Employment_Status__c = 'Available',
            Current_Utilization__c = 0,
            Hourly_Rate__c = 1000,
            Active__c = true
        );
        insert c;
        return c;
    }

    public static Projectt__c createProject() {
        Projectt__c p = new Projectt__c(
            Name = 'Test Project',
            Project_Code__c = 'TEST-P001',
            Project_Status__c = 'Planning',
            Project_Priority__c = 'High',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Project_Manager__c = UserInfo.getUserId(),
            Active__c = true
        );

        Map<String,Schema.RecordTypeInfo> types =
            Projectt__c.SObjectType.getDescribe()
            .getRecordTypeInfosByDeveloperName();

        if (types.containsKey('Internal_Project')) {
            p.RecordTypeId =
                types.get('Internal_Project').getRecordTypeId();
        }

        insert p;
        return p;
    }

    public static Resource_Allocation__c allocation(
        Id consultantId, Id projectId,
        Decimal percentage, String code
    ) {
        return new Resource_Allocation__c(
            Consultant__c = consultantId,
            Projectt__c = projectId,
            Allocation_Code__c = code,
            Allocation_Percentage__c = percentage,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(9),
            Allocation_Status__c = 'Confirmed',
            Approval_Status__c = 'Approved'
        );
    }
}