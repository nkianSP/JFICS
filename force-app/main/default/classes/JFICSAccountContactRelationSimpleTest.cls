@IsTest
private class JFICSAccountContactRelationSimpleTest {

    // Utility to get a valid Profile Id for creating a standard user
    private static Id getAnyProfileId() {
        List<Profile> candidates = [SELECT Id, Name FROM Profile WHERE Name LIKE '%Standard%' LIMIT 1];
        if (!candidates.isEmpty()) {
            return candidates[0].Id;
        }
        // Fallback: just take the first available profile
        return [SELECT Id FROM Profile LIMIT 1].Id;
    }

    @IsTest
    static void resolve_currentUser_returnsOfficeAndAgency() {
        // Setup: Agency and Office Accounts
        Account agency = new Account(Name = 'Agency A');
        insert agency;

        Account office = new Account(Name = 'Office B');
        insert office;

        // Contact belongs to agency
        Contact c = new Contact(LastName = 'Test Contact', AccountId = agency.Id);
        insert c;

        // Create a user linked to that contact
        User u = new User(
            Alias = 'tuser',
            Email = 'tuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = getAnyProfileId(),
            TimeZoneSidKey = 'America/New_York',
            UserName = 'tuser+' + System.currentTimeMillis() + '@example.com',
            ContactId = c.Id
        );
        insert u;

        // Create ACRs: one that mismatches (office), one that matches (agency)
        // Mismatch: Contact.AccountId != ACR.AccountId -> sets officeId
        insert new AccountContactRelation(AccountId = office.Id,  ContactId = c.Id);

        // Match: Contact.AccountId == ACR.AccountId -> sets agencyId
        insert new AccountContactRelation(AccountId = agency.Id, ContactId = c.Id);

        // Execute as the created user
        System.runAs(u) {
            Test.startTest();
            List<String> dummy = new List<String>{ 'run' };
            List<JFICSAccountContactRelationSimple.Response> res =
                JFICSAccountContactRelationSimple.resolve(dummy);
            Test.stopTest();

            System.assertEquals(1, res.size(), 'One response expected');
            System.assertEquals(office.Id, res[0].officeId,
                'officeId should be the non-matching ACR.AccountId (the office)');
            System.assertEquals(agency.Id, res[0].agencyId,
                'agencyId should be the Contact.AccountId when it matches ACR.AccountId (the agency)');
        }
    }

    @IsTest
    static void resolve_currentUser_noContact_returnsNulls() {
        // Create a user with no ContactId
        User u = new User(
            Alias = 'nctusr',
            Email = 'nctuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'NoContact',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = getAnyProfileId(),
            TimeZoneSidKey = 'America/New_York',
            UserName = 'nocontact+' + System.currentTimeMillis() + '@example.com'
        );
        insert u;

        System.runAs(u) {
            Test.startTest();
            List<String> dummy = new List<String>{ 'run' };
            List<JFICSAccountContactRelationSimple.Response> res =
                JFICSAccountContactRelationSimple.resolve(dummy);
            Test.stopTest();

            System.assertEquals(1, res.size(), 'One response expected even when no contact');
            System.assertEquals(null, res[0].officeId,
                'officeId should be null if no ContactId is present');
            System.assertEquals(null, res[0].agencyId,
                'agencyId should be null if no ContactId is present');
        }
    }

    @IsTest
    static void resolve_currentUser_onlyOfficeACR_returnsOfficeOnly() {
        // Setup: Only an ACR that mismatches (office) — no matching agency ACR
        Account agency = new Account(Name = 'Agency Only');
        insert agency;

        Account office = new Account(Name = 'Office Only');
        insert office;

        Contact c = new Contact(LastName = 'Contact OfficeOnly', AccountId = agency.Id);
        insert c;

        User u = new User(
            Alias = 'oacusr',
            Email = 'oacuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'OfficeOnly',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = getAnyProfileId(),
            TimeZoneSidKey = 'America/New_York',
            UserName = 'officeonly+' + System.currentTimeMillis() + '@example.com',
            ContactId = c.Id
        );
        insert u;

        // Only the non-matching ACR (sets officeId)
        insert new AccountContactRelation(AccountId = office.Id, ContactId = c.Id);

        System.runAs(u) {
            Test.startTest();
            List<String> dummy = new List<String>{ 'run' };
            List<JFICSAccountContactRelationSimple.Response> res =
                JFICSAccountContactRelationSimple.resolve(dummy);
            Test.stopTest();

            System.assertEquals(1, res.size(), 'One response expected');
            System.assertEquals(office.Id, res[0].officeId,
                'officeId should be set from the non-matching ACR');
            System.assertEquals(null, res[0].agencyId,
                'agencyId should remain null when no matching ACR exists');
        }
    }
}