trigger QuoteAccepted on Quote (after update) {
    for (Quote q : Trigger.new) {
        if (q.Status == 'Accepted') {
            Account a = [SELECT BC_Customer_No__c FROM Account WHERE Id = :q.AccountId]; //breaches org limits
            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.businesscentral.dynamics.com/v2.0/TENANT/Production/api/v2.0/companies(COMPANY)/salesOrders');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer ' + BC_Settings__c.getOrgDefaults().Access_Token__c);
            req.setBody(JSON.serialize(new Map<String, Object>{
                'customerNumber' => a.BC_Customer_No__c,
                'externalDocumentNumber' => q.QuoteNumber
            }));
            HttpResponse res = new Http().send(req);
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            q.BC_Order_No__c = (String) body.get('number');
        }
    }
}