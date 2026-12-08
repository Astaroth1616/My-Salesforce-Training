import { LightningElement } from 'lwc';

export default class MyTestLwc extends LightningElement {
    name = '';

    get greeting() {
        return this.name ? `Hello, ${this.name}!` : 'Hello! Enter your name above.';
    }

    get isResetDisabled() {
        return !this.name;
    }

    handleNameChange(event) {
        this.name = event.detail.value.trim();
    }

    handleReset() {
        this.name = '';
    }
}
