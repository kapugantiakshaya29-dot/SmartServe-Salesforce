import { LightningElement, wire } from 'lwc';

import submitComplaint from
    '@salesforce/apex/SmartServeComplaintController.submitComplaint';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';

import CASE_OBJECT from '@salesforce/schema/Case';
import PRIORITY_FIELD from '@salesforce/schema/Case.Priority';
import ORIGIN_FIELD from '@salesforce/schema/Case.Origin';

export default class CustomerComplaintForm extends LightningElement {

    isSubmitting = false;
    isSubmitted = false;

    createdCaseId = '';
    priorityOptions = [];
    originOptions = [];

    objectInfo;

    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    wiredObjectInfo({ data, error }) {
        if (data) {
            this.objectInfo = data;
        } else if (error) {
            this.showToast(
                'Error',
                'Unable to load Case information.',
                'error'
            );
        }
    }

    get defaultRecordTypeId() {
        return this.objectInfo?.defaultRecordTypeId;
    }

    @wire(getPicklistValues, {
        recordTypeId: '$defaultRecordTypeId',
        fieldApiName: PRIORITY_FIELD
    })
    wiredPriority({ data, error }) {
        if (data) {
            this.priorityOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            this.showToast(
                'Error',
                'Unable to load priority options.',
                'error'
            );
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$defaultRecordTypeId',
        fieldApiName: ORIGIN_FIELD
    })
    wiredOrigin({ data, error }) {
        if (data) {
            this.originOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            this.showToast(
                'Error',
                'Unable to load case origin options.',
                'error'
            );
        }
    }

    async handleSubmit() {

        const inputs = [
            ...this.template.querySelectorAll(
                'lightning-input, lightning-combobox, lightning-textarea'
            )
        ];

        const allValid = inputs.reduce((valid, input) => {
            input.reportValidity();
            return valid && input.checkValidity();
        }, true);

        if (!allValid) {
            this.showToast(
                'Missing Information',
                'Please complete all required fields.',
                'warning'
            );
            return;
        }

        const customerName =
            this.template.querySelector('[data-id="customerName"]').value;

        const customerEmail =
            this.template.querySelector('[data-id="customerEmail"]').value;

        const subject =
            this.template.querySelector('[data-id="subject"]').value;

        const priority =
            this.template.querySelector('[data-id="priority"]').value;

        const origin =
            this.template.querySelector('[data-id="origin"]').value;

        const description =
            this.template.querySelector('[data-id="description"]').value;

        this.isSubmitting = true;

        try {
            const result = await submitComplaint({
                customerName,
                customerEmail,
                subject,
                description,
                priority,
                origin
            });

            this.createdCaseId = result;
            this.isSubmitted = true;

            this.showToast(
                'Success',
                'Your complaint has been submitted successfully.',
                'success'
            );

        } catch (error) {
            const message =
                error.body?.message ||
                error.message ||
                'Something went wrong while submitting your complaint.';

            this.showToast('Submission Failed', message, 'error');

        } finally {
            this.isSubmitting = false;
        }
    }

    handleReset() {
        const inputs = this.template.querySelectorAll(
            'lightning-input, lightning-combobox, lightning-textarea'
        );

        inputs.forEach(input => {
            input.value = '';
        });
    }

    handleNewComplaint() {
        this.isSubmitted = false;
        this.createdCaseId = '';
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}