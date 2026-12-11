import { api, wire } from 'lwc';
import LightningModal from 'lightning/modal';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import Role_PICKLIST from '@salesforce/schema/OpportunityContactRole.Role';
import getAccountId from '@salesforce/apex/OpportunityContactRoleController.getAccountId';
import createOppContactRole from '@salesforce/apex/OpportunityContactRoleController.createOppContactRole';

export default class OpportunityContactRoleCreator extends LightningModal {
    @api recordId;

    roles = [];
    accId;
    selectedRole = '';
    selectedContact = '';
    isPrimary = false;
    error = false;
    message;
    loading = true;

    connectedCallback() {
        if (!this.recordId) {
            this.error = true;
            this.message = 'An Opportunity record ID is required.';
            this.loading = false;
            return;
        }

        getAccountId({ oppId: this.recordId })
            .then((result) => {
                this.accId = result;

                if (!result) {
                    this.error = true;
                    this.message = 'This Opportunity must have an Account before a contact role can be added.';
                }
            })
            .catch((error) => {
                this.error = true;
                this.message = error.body?.message || 'Unable to retrieve the Opportunity Account.';
            })
            .finally(() => {
                this.loading = false;
            });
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

    get isSubmitDisabled() {
        return this.loading || !this.accId || !this.selectedContact || !this.selectedRole;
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
    
    handleRoleChange(event) {
        this.selectedRole = event.detail.value;
    }

    handleContactChange(event) {
        this.selectedContact = event.detail.recordId;
    }

    handleIsPrimaryChange(event) {
        this.isPrimary = event.target.checked;
    }

    handleCancel() {
        this.close();
    }

    async handleSave() {
        const fields = [...this.template.querySelectorAll('lightning-record-picker, lightning-combobox')];
        const isValid = fields.reduce((valid, field) => {
            field.reportValidity();
            return valid && field.checkValidity();
        }, true);

        if (!isValid || this.isSubmitDisabled) {
            return;
        }

        this.loading = true;
        this.disableClose = true;
        this.error = false;

        try {
            const contactRoleId = await createOppContactRole({
                oppId: this.recordId,
                conId: this.selectedContact,
                role: this.selectedRole,
                isPrimary: this.isPrimary
            });

            this.close({
                success: true,
                contactRoleId,
                message: 'Opportunity Contact Role created.'
            });
        } catch (error) {
            this.error = true;
            this.message = error.body?.message || 'Failed to create the Opportunity Contact Role.';
        } finally {
            this.disableClose = false;
            this.loading = false;
        }
    }
}
