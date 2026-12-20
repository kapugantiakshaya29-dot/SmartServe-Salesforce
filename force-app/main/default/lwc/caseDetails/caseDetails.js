import { LightningElement, api } from 'lwc';
import CASE_OBJECT from '@salesforce/schema/Case';

import CASE_NUMBER from '@salesforce/schema/Case.CaseNumber';
import SUBJECT from '@salesforce/schema/Case.Subject';
import STATUS from '@salesforce/schema/Case.Status';
import PRIORITY from '@salesforce/schema/Case.Priority';
import ORIGIN from '@salesforce/schema/Case.Origin';
import TYPE from '@salesforce/schema/Case.Type';
import DESCRIPTION from '@salesforce/schema/Case.Description';
import ACCOUNT from '@salesforce/schema/Case.AccountId';
import CONTACT from '@salesforce/schema/Case.ContactId';
import OWNER from '@salesforce/schema/Case.OwnerId';

import SUPPORT_CATEGORY from
    '@salesforce/schema/Case.Support_Category__c';

import SLA_POLICY from
    '@salesforce/schema/Case.SLA_Policy__c';

import SLA_DEADLINE from
    '@salesforce/schema/Case.SLA_Deadline__c';

import FIRST_RESPONSE_DATE from
    '@salesforce/schema/Case.First_Response_Date__c';

import IS_ESCALATED from
    '@salesforce/schema/Case.Is_Escalated__c';

import RESOLUTION_NOTES from
    '@salesforce/schema/Case.Resolution_Notes__c';

export default class CaseDetails extends LightningElement {

    @api recordId;

    objectApiName = CASE_OBJECT;

    mode = 'view';
    errorMessage = '';

    fields = [
        CASE_NUMBER,
        SUBJECT,
        STATUS,
        PRIORITY,
        TYPE,
        ORIGIN,
        ACCOUNT,
        CONTACT,
        OWNER,
        SUPPORT_CATEGORY,
        SLA_POLICY,
        SLA_DEADLINE,
        FIRST_RESPONSE_DATE,
        IS_ESCALATED,
        RESOLUTION_NOTES,
        DESCRIPTION
    ];

    get buttonLabel() {
        return this.mode === 'view' ? 'Edit Case' : 'View Mode';
    }

    handleEdit() {
        this.errorMessage = '';

        this.mode = this.mode === 'view'
            ? 'edit'
            : 'view';
    }

    handleSuccess() {
        this.mode = 'view';
        this.errorMessage = '';
    }

    handleCancel() {
        this.mode = 'view';
        this.errorMessage = '';
    }

    handleError(event) {
        this.errorMessage =
            event.detail?.detail ||
            'Unable to save the case. Check your permissions and field values.';
    }
}