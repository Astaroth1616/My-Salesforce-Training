import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getOppContactRoles from '@salesforce/apex/ContactViewController.getOppContactRoles';
import OpportunityContactRoleCreator from 'c/opportunityContactRoleCreator';

export default class OpportunityContactViewer extends LightningElement {

    @api recordId;

    wiredResult;
    oppContactRoleList = [];
    loading = true;
    errorMessage;
    error;

    @wire(getOppContactRoles, {oppId: '$recordId'})
    popList(result){
        this.wiredResult = result;

        const { data, error } = result;

        if(data){
            this.oppContactRoleList = data;
            this.errorMessage = undefined;
            this.error = false;
            this.loading = false;
        }else if(error){
            console.error(error)
            this.errorMessage = error.body?.message || 'Unable to load contacts.';
            this.error = true;
            this.loading = false
            this.oppContactRoleList = [];
        }

    }

    get hasContacts(){
        return this.oppContactRoleList.length > 0;
    }

    async handleRefresh(){
        this.loading = true;
        try{
            await refreshApex(this.wiredResult);
        }catch(error){
            this.error = true;
            this.errorMessage = error.body?.message || 'Unable to refresh contacts.';
        }finally{
            this.loading = false;
        }
    }

    async handleOpenModal() {
        try {
            const result = await OpportunityContactRoleCreator.open({
                size: 'medium',
                recordId: this.recordId
            });

            if (result?.success) {
                await this.handleRefresh();
            }
        } catch (error) {
            this.error = true;
            this.errorMessage = error.body?.message || error.message || 'Unable to open the contact role form.';
        }
    }

}
