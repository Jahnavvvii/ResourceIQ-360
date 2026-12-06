public without sharing class RIQAllocationService {

    public static void validate(
        List<Resource_Allocation__c> records
    ) {
        Set<Id> consultantIds = new Set<Id>();
        Set<Id> changedIds = new Set<Id>();

        for (Resource_Allocation__c r : records) {
            if (r.Id != null) changedIds.add(r.Id);
            if (r.Consultant__c != null)
                consultantIds.add(r.Consultant__c);
        }

        if (consultantIds.isEmpty()) return;

        List<Consultant__c> lockedConsultants = [
            SELECT Id FROM Consultant__c
            WHERE Id IN :consultantIds
            FOR UPDATE
        ];

        List<Resource_Allocation__c> existing = [
            SELECT Id, Consultant__c,
                   Allocation_Percentage__c,
                   Start_Date__c, End_Date__c,
                   Allocation_Status__c
            FROM Resource_Allocation__c
            WHERE Consultant__c IN :consultantIds
            AND Id NOT IN :changedIds
            AND Allocation_Status__c IN ('Confirmed','Active')
        ];

        existing.addAll(records);

        Map<Id,List<Resource_Allocation__c>> grouped =
            new Map<Id,List<Resource_Allocation__c>>();

        for (Resource_Allocation__c r : existing) {
            if (!isCommitted(r)) continue;

            if (!grouped.containsKey(r.Consultant__c)) {
                grouped.put(r.Consultant__c,
                    new List<Resource_Allocation__c>());
            }

            grouped.get(r.Consultant__c).add(r);
        }

        for (Resource_Allocation__c r : records) {
            if (!isCommitted(r)) continue;

            Map<Date,Decimal> changes = new Map<Date,Decimal>();

            for (Resource_Allocation__c other :
                grouped.get(r.Consultant__c)) {

                if (other.Start_Date__c > r.End_Date__c ||
                    other.End_Date__c < r.Start_Date__c)
                    continue;

                Date startDay = other.Start_Date__c < r.Start_Date__c
                    ? r.Start_Date__c : other.Start_Date__c;

                Date endDay = other.End_Date__c > r.End_Date__c
                    ? r.End_Date__c : other.End_Date__c;

                addChange(changes, startDay,
                    other.Allocation_Percentage__c);

                addChange(changes, endDay.addDays(1),
                    -other.Allocation_Percentage__c);
            }

            List<Date> days = new List<Date>(changes.keySet());
            days.sort();

            Decimal total = 0;

            for (Date day : days) {
                total += changes.get(day);

                if (total > 100) {
                    r.addError(
                        'ResourceIQ: Consultant allocation exceeds 100%.'
                    );
                    break;
                }
            }
        }
    }

    private static Boolean isCommitted(
        Resource_Allocation__c r
    ) {
        return r.Consultant__c != null &&
            r.Start_Date__c != null &&
            r.End_Date__c != null &&
            r.Allocation_Percentage__c != null &&
            (r.Allocation_Status__c == 'Confirmed' ||
             r.Allocation_Status__c == 'Active');
    }

    private static void addChange(
        Map<Date,Decimal> changes,
        Date day,
        Decimal amount
    ) {
        Decimal previous = changes.containsKey(day)
            ? changes.get(day) : 0;

        changes.put(day, previous + amount);
    }

    public static void recalculate(Set<Id> consultantIds) {

        consultantIds.remove(null);
        if (consultantIds.isEmpty()) return;

        List<Consultant__c> consultants = [
            SELECT Id, Current_Utilization__c
            FROM Consultant__c
            WHERE Id IN :consultantIds
            FOR UPDATE
        ];

        Map<Id,Decimal> totals = new Map<Id,Decimal>();

        Date today = Date.today();

        for (AggregateResult ar : [
            SELECT Consultant__c consultantId,
                   SUM(Allocation_Percentage__c) utilization
            FROM Resource_Allocation__c
            WHERE Consultant__c IN :consultantIds
            AND Allocation_Status__c IN ('Confirmed','Active')
            AND Start_Date__c <= :today
            AND End_Date__c >= :today
            GROUP BY Consultant__c
        ]) {
            totals.put(
                (Id)ar.get('consultantId'),
                (Decimal)ar.get('utilization')
            );
        }

        List<Consultant__c> updates = new List<Consultant__c>();

        for (Consultant__c c : consultants) {
            Decimal total = totals.containsKey(c.Id)
                ? totals.get(c.Id) : 0;

            if (c.Current_Utilization__c != total) {
                c.Current_Utilization__c = total;
                updates.add(c);
            }
        }

        if (!updates.isEmpty()) update updates;
    }
}