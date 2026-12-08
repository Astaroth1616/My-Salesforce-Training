import { createElement } from '@lwc/engine-dom';
import MyTestLwc from 'c/myTestLwc';

describe('c-my-test-lwc', () => {
    afterEach(() => {
        // The jsdom instance is shared across test cases in a single file so reset the DOM
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    it('shows the default greeting', () => {
        const element = createElement('c-my-test-lwc', {
            is: MyTestLwc
        });
        document.body.appendChild(element);

        const greeting = element.shadowRoot.querySelector('[data-id="greeting"]');
        const resetButton = element.shadowRoot.querySelector('lightning-button');

        expect(greeting.textContent).toBe('Hello! Enter your name above.');
        expect(resetButton.disabled).toBe(true);
    });

    it('greets the user by name and resets the component', async () => {
        const element = createElement('c-my-test-lwc', {
            is: MyTestLwc
        });
        document.body.appendChild(element);

        const input = element.shadowRoot.querySelector('lightning-input');
        input.dispatchEvent(
            new CustomEvent('change', {
                detail: { value: 'Ada' }
            })
        );
        await Promise.resolve();

        const greeting = element.shadowRoot.querySelector('[data-id="greeting"]');
        const resetButton = element.shadowRoot.querySelector('lightning-button');
        expect(greeting.textContent).toBe('Hello, Ada!');
        expect(resetButton.disabled).toBe(false);

        resetButton.click();
        await Promise.resolve();

        expect(greeting.textContent).toBe('Hello! Enter your name above.');
        expect(resetButton.disabled).toBe(true);
    });
});
