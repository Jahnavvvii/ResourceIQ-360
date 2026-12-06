public with sharing class RIQMatchingAction {

    public class Request {
        @InvocableVariable(required=true)
        public Id projectId;
    }

    public class Response {
        @InvocableVariable
        public Id consultantId;

        @InvocableVariable
        public String consultantName;

        @InvocableVariable
        public Decimal matchScore;

        @InvocableVariable
        public Boolean matchFound;
    }

    @InvocableMethod(
        label='ResourceIQ Find Best Consultant'
        description='Find the highest-ranked eligible consultant'
    )
    public static List<Response> findBest(
        List<Request> requests
    ) {
        List<Response> responses = new List<Response>();
        Map<Id,Response> cached = new Map<Id,Response>();

        Set<Id> projectIds = new Set<Id>();

        for (Request req : requests) {
            if (req.projectId != null)
                projectIds.add(req.projectId);
        }

        if (projectIds.size() > 20) {
            throw new MatchingException(
                'Process a maximum of 20 distinct projects per invocation.'
            );
        }

        for (Request req : requests) {

            if (cached.containsKey(req.projectId)) {
                responses.add(cached.get(req.projectId));
                continue;
            }

            Response output = new Response();
            output.matchFound = false;

            if (req.projectId != null) {

                for (RIQMatchingEngine.MatchResult result :
                    RIQMatchingEngine.recommend(req.projectId)) {

                    if (result.eligible) {
                        output.consultantId = result.consultantId;
                        output.consultantName = result.consultantName;
                        output.matchScore = result.matchScore;
                        output.matchFound = true;
                        break;
                    }
                }
            }

            cached.put(req.projectId, output);
            responses.add(output);
        }

        return responses;
    }

    public class MatchingException extends Exception {}
}