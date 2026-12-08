@IsTest
private class OpportunityContactRoleControllerTest {
    @TestSetup
    static void makeData(){
        Account acc1 = new Account(
            Name = 'Acc 1'
        );
        insert acc1;

        Contact con1 = new Contact(
            LastName = 'Brad',
            Email = 'brad@test.com',
            AccountId = acc1.Id
        );
        insert con1;

        Opportunity opp1 = new Opportunity(
            Name = 'Opp 1',
            AccountId = acc1.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp1;
    }

    @IsTest
    static void testGetAccountId(){

        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'Opp 1' LIMIT 1];
        
        Test.startTest();

        Id accId = OpportunityContactRoleController.getAccountId(opp.Id);

        Test.stopTest();

        Assert.areEqual(opp.AccountId, accId, 'The returned Account ID should match the Opportunity Account ID.');
    }

    @IsTest
    static void testCreateOppContactRole(){

        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Opp 1' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE Email = 'brad@test.com' LIMIT 1];
        
        Test.startTest();

        Id createdRoleId =
            OpportunityContactRoleController.createOppContactRole(
                opp.Id,
                con.Id,
                'Business User',
                true
            );

        Test.stopTest();

        List<OpportunityContactRole> oppContactRoles = [
            SELECT Id, OpportunityId, ContactId, Role, IsPrimary
            FROM OpportunityContactRole
            WHERE OpportunityId = :opp.Id
            AND ContactId = :con.Id
        ];

        Assert.areEqual(1, oppContactRoles.size(), 'Opportunity Contact Role should be created.');
        Assert.areEqual(
            createdRoleId,
            oppContactRoles[0].Id,
            'The returned ID should match the created record ID.'
        );
        Assert.areEqual(
            'Business User',
            oppContactRoles[0].Role,
            'The Contact Role should be Business User.'
        );
        Assert.isTrue(
            oppContactRoles[0].IsPrimary,
            'The Contact Role should be marked as primary.'
        );
    }

    @IsTest
    static void testCreateOppContactRoleWithMissingRole(){

        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Opp 1' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE Email = 'brad@test.com' LIMIT 1];
        
        Test.startTest();

        try {
            OpportunityContactRoleController.createOppContactRole(
                opp.Id,
                con.Id,
                '',
                false
            );

            Assert.fail(
                'An exception should be thrown when Role is blank.'
            );

        } catch (AuraHandledException e) {
            // Expected exception
        }


        Test.stopTest();

        List<OpportunityContactRole> oppContactRoles = [
            SELECT Id
            FROM OpportunityContactRole
            WHERE OpportunityId = :opp.Id
            AND ContactId = :con.Id
        ];

        Assert.areEqual(
            0,
            oppContactRoles.size(),
            'No Opportunity Contact Role should be created.'
        );
    }

    @IsTest
    static void testCreateOppContactRoleWithMissingContact(){

        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Opp 1' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE Email = 'brad@test.com' LIMIT 1];
        
        Test.startTest();

        try {
            OpportunityContactRoleController.createOppContactRole(
                opp.Id,
                null,
                'Business User',
                false
            );

            Assert.fail(
                'An exception should be thrown when ContactId is blank.'
            );

        } catch (AuraHandledException e) {
            // Expected exception
        }


        Test.stopTest();

        List<OpportunityContactRole> oppContactRoles = [
            SELECT Id
            FROM OpportunityContactRole
            WHERE OpportunityId = :opp.Id
            AND ContactId = :con.Id
        ];

        Assert.areEqual(
            0,
            oppContactRoles.size(),
            'No Opportunity Contact Role should be created.'
        );
    }

    @IsTest
    static void testCreateOppContactRoleWithMissingOpportunity(){

        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Opp 1' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE Email = 'brad@test.com' LIMIT 1];
        
        Test.startTest();

        try {
            OpportunityContactRoleController.createOppContactRole(
                null,
                con.Id,
                'Business User',
                false
            );

            Assert.fail(
                'An exception should be thrown when OpportunityId is blank.'
            );

        } catch (AuraHandledException e) {
            // Expected exception
        }


        Test.stopTest();

        List<OpportunityContactRole> oppContactRoles = [
            SELECT Id
            FROM OpportunityContactRole
            WHERE OpportunityId = :opp.Id
            AND ContactId = :con.Id
        ];

        Assert.areEqual(
            0,
            oppContactRoles.size(),
            'No Opportunity Contact Role should be created.'
        );
    }

    @IsTest
    static void testDuplicateContactRole(){

        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Opp 1' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE Email = 'brad@test.com' LIMIT 1];

        OpportunityContactRoleController.createOppContactRole(
                opp.Id,
                con.Id,
                'Business User',
                false
            );
        
        Test.startTest();

        try {
            OpportunityContactRoleController.createOppContactRole(
                opp.Id,
                con.Id,
                'Business User',
                false
            );

            Assert.fail(
                'An exception should be thrown when Opportunity Contact Role is already existing.'
            );

        } catch (AuraHandledException e) {
            // Expected exception
        }


        Test.stopTest();

        List<OpportunityContactRole> oppContactRoles = [
            SELECT Id
            FROM OpportunityContactRole
            WHERE OpportunityId = :opp.Id
            AND ContactId = :con.Id
        ];

        Assert.areEqual(
            1,
            oppContactRoles.size(),
            'No duplicate Opportunity Contact Role should be created.'
        );
    }
}