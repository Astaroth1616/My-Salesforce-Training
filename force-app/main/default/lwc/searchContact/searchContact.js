import { LightningElement, wire } from 'lwc';
import getSearchedContacts from '@salesforce/apex/TestApex.getSearchedContacts';

export default class SearchContact extends LightningElement {

    contacts = [];
    name;

    handleNameChange(event){
        this.name = event.target.value;
    }

    handleSearch(){
        getSearchedContacts({name: this.name})
        .then(result => {
            this.contacts = result;
        })
        .catch(error => {
            console.error('Error', error);
        })
    }
}