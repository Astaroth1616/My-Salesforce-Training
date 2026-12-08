@IsTest
public class AddPrimaryContactTest {
	@TestSetup
    public static void setup(){
        List<Account> accs = new List<Account>();
        for(Integer i = 0; i < 50; i++){
            accs.add(new Account(
                Name = 'Account '+i, 
                BillingStateCode = 'NY', 
                BillingCountryCode = 'US'
            ));
        }
        
        for(Integer i = 50; i < 100; i++){
            accs.add(new Account(
                Name = 'Account '+i, 
                BillingStateCode = 'CA', 
                BillingCountryCode = 'US'
            ));
        }
        
        insert accs;
    }
    
    @IsTest
    public static void testAddPrimaryContact(){
        Test.StartTest();
        
        System.EnqueueJob(
            new AddPrimaryContact(
                new Contact(LastName = 'Primary', Email = 'testP@test.com'), 
                'CA')
        );
        
        Test.StopTest();
    }
}