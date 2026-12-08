public class AddPrimaryContact implements Queueable {
    
    private Contact con;
    private String abbr;
    
    public AddPrimaryContact(Contact con, String abbr){
        this.con = con;
        this.abbr = abbr;
    }
    
    public void execute(QueueableContext qc){
        List<Account> accounts = [SELECT Id FROM Account WHERE BillingStateCode = :abbr LIMIT 200];
        
        List<Contact> contactsToInsert = new List<Contact>();

        for (Account acc : accounts) {
            Contact newContact = con.clone(
                false, false, false, false
            );

            newContact.AccountId = acc.Id;
            contactsToInsert.add(newContact);
        }

        if (!contactsToInsert.isEmpty()) {
            insert contactsToInsert;
        }
    }
}