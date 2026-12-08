import { LightningElement, api, wire } from 'lwc';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import OppContactRole_OBJECT from '@salesforce/schema/OpportunityContactRole'
import Role_PICKLIST from '@salesforce/schema/OpportunityContactRole.Role'
import getAccountId from '@salesforce/apex/OpportunityContactRoleController.getAccountId';
import createOppContactRole from '@salesforce/apex/OpportunityContactRoleController.createOppContactRole';

export default class OpportunityContactRoleCreator extends LightningElement {

    @api recordId;

    roles = [];
    contacts = [];

    accId;
    selectedRole = '';
    selectedContact = '';
    isPrimary = false;
    error = false;
    success = false;
    message;
    loading = false;

    connectedCallback(){
        getAccountId({oppId: this.recordId})
        .then(result => {
            this.accId = result;
        })
        .catch(error => {
            this.error = true;
            this.message = error.body?.message || 'Unable to retrieve account Id';
        })
    }

    get contactFilter() {
        return {
            criteria: [{
                fieldPath: 'AccountId',
                operator: 'eq',
                value: this.accId
            }]
        };
    }

    recordTypeId;

    @wire(getObjectInfo, {
        objectApiName: OppContactRole_OBJECT
    })
    getOppConRoleInfo({ data, error }) {
        if (data) {
            this.recordTypeId = data.defaultRecordTypeId;
        } else if (error) {
            console.error('Object Info Error:', JSON.stringify(error));
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '012000000000000AAA',
        fieldApiName: Role_PICKLIST
    })
    getRoles({ data, error }) {
        if (data) {
            this.roles = data.values;
        } else if (error) {
            this.error = true;
            this.message = error.body?.message || 'Unable to retrieve roles';
        }
    }
    
    handleRoleChange(event){
        this.selectedRole = event.detail.value;
    }

    handleContactChange(event){
        this.selectedContact = event.detail.recordId;
    }

    handleIsPrimaryChange(event){
        this.isPrimary = event.target.checked;
    }

    handleReset(){
        this.selectedRole = '';
        this.selectedContact = '';
        this.isPrimary = false;
    }

    handleSubmit(){
        this.loading = true;
        createOppContactRole({
            oppId: this.recordId || null,
            conId: this.selectedContact  || null,
            role: this.selectedRole  || null,
            isPrimary: this.isPrimary, 
        }).then(result => {
            console.log("Success: " + result);
            this.message = 'Opportunity Contact Role Created! Id: ' + result;
            this.error = false;
            this.success = true;
        }).catch(error => {
            console.error("Error " + error);
            this.error = true;
            this.message = error.body?.message || 'Failed to create Opportunity Contact Role.'
        }).finally(() => {
            this.selectedContact = '';
            this.selectedRole = '';
            this.isPrimary = false;
            this.success = false;
            this.loading = false;
        })
    }
}