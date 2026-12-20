import { LightningElement, api, wire } from 'lwc';

import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

import SLA_DEADLINE_FIELD
    from '@salesforce/schema/Case.SLA_Deadline__c';

const FIELDS = [SLA_DEADLINE_FIELD];

export default class SlaIndicator extends LightningElement {

    @api recordId;

    deadline;
    error;
    isLoading = true;
    currentTime = Date.now();
    timerId;

    @wire(getRecord, {
        recordId: '$recordId',
        fields: FIELDS
    })
    wiredCase({ data, error }) {

        if (data) {
            this.deadline = getFieldValue(
                data,
                SLA_DEADLINE_FIELD
            );

            this.error = undefined;
            this.isLoading = false;

        } else if (error) {
            this.error = error;
            this.deadline = undefined;
            this.isLoading = false;
        }
    }

    connectedCallback() {
        this.timerId = setInterval(() => {
            this.currentTime = Date.now();
        }, 1000);
    }

    disconnectedCallback() {
        if (this.timerId) {
            clearInterval(this.timerId);
        }
    }

    get hasDeadline() {
        return !!this.deadline && !this.error;
    }

    get noDeadline() {
        return !this.isLoading &&
               !this.error &&
               !this.deadline;
    }

    get remainingMilliseconds() {
        if (!this.deadline) {
            return 0;
        }

        return new Date(this.deadline).getTime()
            - this.currentTime;
    }

    get isBreached() {
        return this.remainingMilliseconds <= 0;
    }

    get remainingTime() {

        if (this.isBreached) {
            return 'SLA BREACHED';
        }

        const totalSeconds = Math.floor(
            this.remainingMilliseconds / 1000
        );

        const days = Math.floor(totalSeconds / 86400);
        const hours = Math.floor(
            (totalSeconds % 86400) / 3600
        );
        const minutes = Math.floor(
            (totalSeconds % 3600) / 60
        );
        const seconds = totalSeconds % 60;

        if (days > 0) {
            return `${days}d ${hours}h ${minutes}m`;
        }

        return `${hours}h ${minutes}m ${seconds}s`;
    }

    get statusLabel() {
        return this.isBreached
            ? 'Breached'
            : 'Within SLA';
    }

    get statusClass() {
        return this.isBreached
            ? 'status-badge breached'
            : 'status-badge active';
    }

    get statusDescription() {
        return this.isBreached
            ? 'The SLA deadline has passed.'
            : 'Time remaining before the SLA deadline.';
    }
}