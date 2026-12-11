@RestResource(urlMapping='/v1/contacts')
global with sharing class TestRestEndpoint {

    @HttpGet
    global static void getContacts() {

        String searchTerm = RestContext.request.params.get('name');

        List<Contact> contacts;

        if (String.isBlank(searchTerm)) {

            contacts = [
                SELECT Id, FirstName, LastName, Email, Phone
                FROM Contact
                WITH USER_MODE
                ORDER BY CreatedDate DESC
                LIMIT 50
            ];

        } else {

            String keyword = '%' + searchTerm + '%';

            contacts = [
                SELECT Id, FirstName, LastName, Email, Phone
                FROM Contact
                WHERE Name LIKE :keyword
                WITH USER_MODE
                ORDER BY Name
                LIMIT 50
            ];

        }

        sendResponse(200, new Map<String, Object>{
            'success' => true,
            'totalRecords' => contacts.size(),
            'data' => contacts
        });
    }

    @HttpPost
    global static void createContact() {

        ContactRequest requestData;

        try {

            requestData = (ContactRequest) JSON.deserialize(
                RestContext.request.requestBody.toString(),
                ContactRequest.class
            );

        } catch (Exception e) {

            sendResponse(400, new Map<String, Object>{
                'success' => false,
                'message' => 'Invalid request body.'
            });

            return;
        }

        if (requestData == null || String.isBlank(requestData.lastName)) {

            sendResponse(400, new Map<String, Object>{
                'success' => false,
                'message' => 'Last Name is required.'
            });

            return;
        }

        try {

            Contact con = new Contact(
                FirstName = requestData.firstName,
                LastName = requestData.lastName,
                Email = requestData.email,
                Phone = requestData.phone
            );

            insert as user con;

            sendResponse(201, new Map<String, Object>{
                'success' => true,
                'message' => 'Contact successfully created.',
                'recordId' => con.Id
            });

        } catch (DmlException e) {

            sendResponse(400, new Map<String, Object>{
                'success' => false,
                'message' => 'Unable to create Contact.'
            });

        }
    }

    private static void sendResponse(
        Integer statusCode,
        Map<String, Object> responseData
    ) {

        RestContext.response.statusCode = statusCode;

        RestContext.response.addHeader(
            'Content-Type',
            'application/json'
        );

        RestContext.response.responseBody =
            Blob.valueOf(JSON.serialize(responseData));

    }

    private class ContactRequest {

        public String firstName;
        public String lastName;
        public String email;
        public String phone;

    }
}