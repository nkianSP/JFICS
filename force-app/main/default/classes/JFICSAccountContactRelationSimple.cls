public with sharing class JFICSAccountContactRelationSimple {

    public class Response {
        @InvocableVariable public Id officeId;
        @InvocableVariable public Id agencyId;
    }

    @InvocableMethod(label='JFICS Resolve Office/Agency (Current User)')
    public static List<Response> resolve(List<String> ignored) {
        Response r = new Response();

        // Find current user's contact
        User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        if (u.ContactId == null) {
            return new List<Response>{ r }; // returns nulls
        }

        for (AccountContactRelation acr : [
            SELECT Id, AccountId, ContactId, Contact.AccountId
            FROM AccountContactRelation
            WHERE ContactId = :u.ContactId
        ]) {
            if (acr.Contact.AccountId != acr.AccountId) {
                r.officeId = acr.AccountId;
            } else {
                r.agencyId = acr.Contact.AccountId;
            }
            if (r.officeId != null && r.agencyId != null) break;
        }

        return new List<Response>{ r };
    }
}