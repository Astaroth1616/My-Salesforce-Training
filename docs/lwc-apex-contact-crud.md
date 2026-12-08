# LWC + Apex Contact CRUD reference

This example uses the standard Salesforce `Contact` object, so it does not require
custom objects or fields.

## Files

- `force-app/main/default/lwc/contactCrud/` contains the Lightning Web Component.
- `force-app/main/default/classes/ContactCrudController.cls` contains the Apex methods.
- `force-app/main/default/classes/ContactCrudControllerTest.cls` tests the Apex CRUD operations.

## How the LWC connects to Apex

An Apex method must be `static`, `public` or `global`, and annotated with
`@AuraEnabled` before an LWC can call it.

The LWC imports a method using this format:

```js
import getContacts from '@salesforce/apex/ContactCrudController.getContacts';
```

### Read with `@wire`

`getContacts()` is annotated with `@AuraEnabled(cacheable=true)`, so the component
can use `@wire(getContacts)`. The framework calls Apex, caches the response, and
reactively supplies either `data` or `error`.

### Create, update, and delete imperatively

Methods that change data cannot be cacheable. The component calls them from an
event handler and waits for the returned Promise:

```js
await saveContact({ contactRecord: this.contact });
await deleteContact({ contactId: row.Id });
```

JavaScript parameter keys must match the Apex parameter names exactly. After a
write succeeds, `refreshApex(this.wiredContactsResult)` reloads the wired list.

## CRUD flow

1. **Read:** `@wire(getContacts)` loads up to 100 Contacts into the datatable.
2. **Create:** Complete the form without an Id and click **Save**.
3. **Update:** Select **Edit** from a row action, change the form, and click **Save**.
4. **Delete:** Select **Delete** from a row action and confirm the prompt.

## Security choices in the sample

- `with sharing` respects record-sharing rules.
- `WITH USER_MODE` enforces object and field access during SOQL.
- `Database.insert/update/delete(..., AccessLevel.USER_MODE)` enforces permissions during DML.
- The controller copies only the fields this example allows the browser to change.

## Try it in an org

Deploy the Apex classes and LWC, then open a Home, App, or Record page in Lightning
App Builder. Drag **Contact CRUD Example** onto the page, save, and activate it.

Run the Apex test class after deployment:

```text
sf apex run test --tests ContactCrudControllerTest --result-format human --wait 10
```
