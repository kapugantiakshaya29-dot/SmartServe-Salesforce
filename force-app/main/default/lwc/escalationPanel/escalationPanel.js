import { LightningElement, api, wire } from 'lwc';

import getEscalationHistory from
    '@salesforce/apex/SmartServeEscalationController.getEscalationHistory';

export default class EscalationPanel extends LightningElement {

    @api recordId;

    escalations = [];
    isLoading = true;
    error;

    @wire(getEscalationHistory, { caseId: '$recordId' })
    wiredEscalations({ data, error }) {

        this.isLoading = false;

        if (data) {
            this.escalations = data.map(record => ({
                ...record,
                assignedUser: record.Escalated_To__r
                    ? record.Escalated_To__r.Name
                    : 'Not Assigned'
            }));

            this.error = undefined;

        } else if (error) {
            this.error = error;
            this.escalations = [];

            console.error(
                'Escalation History Error:',
                error
            );
        }
    }

    get hasRecords() {
        return this.escalations.length > 0;
    }

    get recordCount() {
        return this.escalations.length;
    }
}