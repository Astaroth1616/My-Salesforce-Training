import { LightningElement, api, wire } from 'lwc';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import OppContactRole_OBJECT from '@salesforce/schema/OpportunityContactRole'
import Role_PICKLIST from '@salesforce/schema/OpportunityContactRole.Role'
import getAccountId from '@salesforce/apex/OpportunityContactRoleController.getAccountId';
import getContacts from '@salesforce/apex/OpportunityContactRoleController.getContacts';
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
    message;

    contactFilter = {
        criteria: [{
            fieldPath: "AccountId",
            operator: "eq",
            value: this.accId
        }]
    };


    @wire(getObjectInfo, {objectApiName: OppContactRole_OBJECT})
    oppConRoleInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$oppConRoleInfo.data.defaultRecordTypeId',
        fieldApiName: Role_PICKLIST
    })
    getRoles({data, error}){
        if(data){
            this.roles = data;
            this.message = undefined;
        }else if(error){
            this.error = true;
            this.message = error.body?.message || 'Unable to retrieve roles';
        }
    }

    @wire(getAccountId, { oppId: '$recordId' })
    getAccId({data, error}){
        if(data){
            this.accId = data;
            this.message = undefined;
        }else if(error){
            this.error = true;
            this.message = error.body?.message || 'Unable to retrieve account';
        }
    }

    @wire(getContacts, { accId: '$accId' })
    getContacts({data, error}){
        if(data){
            this.contacts = data;
            this.message = undefined;
        }else if(error){
            this.error = true;
            this.message = error.body?.message || 'Unable to retrieve contacts';
        }
    }

    handleRoleChange(event){
        this.selectedRole = event.detail.value;
    }

    handleContactChange(event){
        this.selectedContact = event.detail.value;
    }

    handleIsPrimaryChange(event){
        this.isPrimary = event.detail.value;
    }

    async handleSubmit(){
        await createOppContactRole({
            oppId: '$recordId',
            conId: this.selectedContact,
            role: this.selectedRole,
            isPrimary: this.isPrimary, 
        }).then(result => {
            console.log("Success: " + result);
            this.message = 'Opportunity Contact Role Created! ' + result;
            this.error = false;
        }).catch(error => {
            console.error("Error " + error);
            this.error = true;
            this.message = error.body?.message || 'Failed to create Opportunity Contact Role.'
        })
    }
}