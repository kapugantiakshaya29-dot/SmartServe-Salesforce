import { LightningElement, wire } from 'lwc';

import getDashboardData
    from '@salesforce/apex/SmartServeDashboardController.getDashboardData';

import { refreshApex } from '@salesforce/apex';

const COLUMNS = [
    {
        label: 'Case Number',
        fieldName: 'CaseNumber',
        type: 'text'
    },
    {
        label: 'Subject',
        fieldName: 'Subject',
        type: 'text'
    },
    {
        label: 'Priority',
        fieldName: 'Priority',
        type: 'text'
    },
    {
        label: 'Status',
        fieldName: 'Status',
        type: 'text'
    },
    {
        label: 'Created Date',
        fieldName: 'CreatedDate',
        type: 'date'
    }
];

export default class AgentDashboard extends LightningElement {

    dashboard;
    recentCases = [];
    error;

    columns = COLUMNS;

    wiredDashboardResult;

    @wire(getDashboardData)
    wiredDashboard(result) {

        this.wiredDashboardResult = result;

        if (result.data) {

            this.dashboard = result.data;

            this.recentCases =
                result.data.recentCases || [];

            this.error = undefined;

        } else if (result.error) {

            this.error = result.error;

            this.dashboard = undefined;
            this.recentCases = [];
        }
    }

    handleRefresh() {

        refreshApex(this.wiredDashboardResult);
    }
}