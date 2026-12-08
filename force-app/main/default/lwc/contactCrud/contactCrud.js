import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';

// The text after @salesforce/apex/ is ClassName.methodName.
import getContacts from '@salesforce/apex/ContactCrudController.getContacts';
import saveContact from '@salesforce/apex/ContactCrudController.saveContact';
import deleteContact from '@salesforce/apex/ContactCrudController.deleteContact';

const EMPTY_CONTACT = {
    Id: null,
    FirstName: '',
    LastName: '',
    Email: '',
    Phone: ''
};

const COLUMNS = [
    { label: 'First Name', fieldName: 'FirstName' },
    { label: 'Last Name', fieldName: 'LastName' },
    { label: 'Email', fieldName: 'Email', type: 'email' },
    { label: 'Phone', fieldName: 'Phone', type: 'phone' },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'Edit', name: 'edit' },
                { label: 'Delete', name: 'delete' }
            ]
        }
    }
];

export default class ContactCrud extends LightningElement {
    columns = COLUMNS;
    contacts = [];
    contact = { ...EMPTY_CONTACT };
    error;
    isLoading = false;
    wiredContactsResult;

    // @wire is ideal for cacheable read methods. Salesforce calls this method
    // automatically and provisions fresh data when refreshApex is requested.
    @wire(getContacts)
    wiredContacts(result) {
        this.wiredContactsResult = result;
        const { data, error } = result;

        if (data) {
            this.contacts = data;
            this.error = undefined;
        } else if (error) {
            this.contacts = [];
            this.error = this.getErrorMessage(error);
        }
    }

    get cardTitle() {
        return `Contact CRUD (${this.contacts.length})`;
    }

    get formTitle() {
        return this.contact.Id ? 'Edit Contact' : 'New Contact';
    }

    get isEditing() {
        return Boolean(this.contact.Id);
    }

    handleInputChange(event) {
        this.contact = {
            ...this.contact,
            [event.target.name]: event.target.value
        };
    }

    async handleSave() {
        const inputs = [...this.template.querySelectorAll('lightning-input')];
        const allValid = inputs.reduce((valid, input) => {
            input.reportValidity();
            return input.checkValidity() && valid;
        }, true);

        if (!allValid) {
            return;
        }

        const wasEditing = this.isEditing;
        this.isLoading = true;

        try {
            // Imperative Apex receives an object whose key matches the Apex
            // parameter name: saveContact(Contact contactRecord).
            await saveContact({ contactRecord: this.contact });
            this.showToast(
                'Success',
                `Contact ${wasEditing ? 'updated' : 'created'}.`,
                'success'
            );
            this.resetForm();
            await refreshApex(this.wiredContactsResult);
        } catch (error) {
            this.showToast('Unable to save contact', this.getErrorMessage(error), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    handleCancel() {
        this.resetForm();
    }

    async handleRowAction(event) {
        const { action, row } = event.detail;

        if (action.name === 'edit') {
            this.contact = {
                Id: row.Id,
                FirstName: row.FirstName || '',
                LastName: row.LastName || '',
                Email: row.Email || '',
                Phone: row.Phone || ''
            };
            return;
        }

        if (action.name === 'delete') {
            await this.confirmAndDelete(row);
        }
    }

    async confirmAndDelete(row) {
        const confirmed = await LightningConfirm.open({
            label: 'Delete Contact',
            message: `Delete ${row.FirstName || ''} ${row.LastName}?`.trim(),
            variant: 'headerless'
        });

        if (!confirmed) {
            return;
        }

        this.isLoading = true;

        try {
            await deleteContact({ contactId: row.Id });
            this.showToast('Success', 'Contact deleted.', 'success');

            if (this.contact.Id === row.Id) {
                this.resetForm();
            }

            await refreshApex(this.wiredContactsResult);
        } catch (error) {
            this.showToast('Unable to delete contact', this.getErrorMessage(error), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    resetForm() {
        this.contact = { ...EMPTY_CONTACT };
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    getErrorMessage(error) {
        if (Array.isArray(error?.body)) {
            return error.body.map((item) => item.message).join(', ');
        }

        return error?.body?.message || error?.message || 'An unexpected error occurred.';
    }
}
