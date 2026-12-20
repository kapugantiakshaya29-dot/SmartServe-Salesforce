import { LightningElement } from 'lwc';

import getCases from
    '@salesforce/apex/SmartServeCaseListController.getCases';

import { NavigationMixin } from 'lightning/navigation';

const COLUMNS = [
    {
        label: 'Case Number',
        fieldName: 'CaseNumber',
        type: 'text',
        sortable: true
    },
    {
        label: 'Subject',
        fieldName: 'Subject',
        type: 'text',
        sortable: true
    },
    {
        label: 'Status',
        fieldName: 'Status',
        type: 'text',
        sortable: true
    },
    {
        label: 'Priority',
        fieldName: 'Priority',
        type: 'text',
        sortable: true
    },
    {
        label: 'Origin',
        fieldName: 'Origin',
        type: 'text'
    },
    {
        label: 'Owner',
        fieldName: 'ownerName',
        type: 'text'
    },
    {
        label: 'Created Date',
        fieldName: 'CreatedDate',
        type: 'date',
        sortable: true
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View Case', name: 'view' }
            ]
        }
    }
];

export default class CaseList extends NavigationMixin(LightningElement) {

    cases = [];
    columns = COLUMNS;

    searchTerm = '';
    selectedStatus = '';
    selectedPriority = '';

    isLoading = false;
    error;

    sortedBy = 'CreatedDate';
    sortedDirection = 'desc';

    statusOptions = [
        { label: 'All Statuses', value: '' },
        { label: 'New', value: 'New' },
        { label: 'Working', value: 'Working' },
        { label: 'Escalated', value: 'Escalated' },
        { label: 'Closed', value: 'Closed' }
    ];

    priorityOptions = [
        { label: 'All Priorities', value: '' },
        { label: 'Critical', value: 'Critical' },
        { label: 'High', value: 'High' },
        { label: 'Medium', value: 'Medium' },
        { label: 'Low', value: 'Low' }
    ];

    connectedCallback() {
        this.loadCases();
    }

    get caseCount() {
        return this.cases.length;
    }

    get noCases() {
        return !this.isLoading &&
            !this.error &&
            this.cases.length === 0;
    }

    async loadCases() {
        this.isLoading = true;
        this.error = undefined;

        try {
            const result = await getCases({
                searchKey: this.searchTerm,
                statusFilter: this.selectedStatus,
                priorityFilter: this.selectedPriority
            });

            this.cases = result.map(record => ({
                ...record,
                ownerName: record.Owner
                    ? record.Owner.Name
                    : 'Unassigned'
            }));

            this.sortData(
                this.sortedBy,
                this.sortedDirection
            );

        } catch (error) {
            this.error = error;
            this.cases = [];
            console.error('Case List Error:', error);

        } finally {
            this.isLoading = false;
        }
    }

    handleSearch(event) {
        this.searchTerm = event.target.value;
        this.loadCases();
    }

    handleStatusChange(event) {
        this.selectedStatus = event.detail.value;
        this.loadCases();
    }

    handlePriorityChange(event) {
        this.selectedPriority = event.detail.value;
        this.loadCases();
    }

    handleReset() {
        this.searchTerm = '';
        this.selectedStatus = '';
        this.selectedPriority = '';
        this.loadCases();
    }

    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;

        this.sortData(
            this.sortedBy,
            this.sortedDirection
        );
    }

    sortData(fieldName, direction) {
        const isAscending = direction === 'asc';

        const sortedRecords = [...this.cases].sort((a, b) => {

            let valueA = a[fieldName] || '';
            let valueB = b[fieldName] || '';

            if (typeof valueA === 'string') {
                valueA = valueA.toLowerCase();
            }

            if (typeof valueB === 'string') {
                valueB = valueB.toLowerCase();
            }

            if (valueA > valueB) {
                return isAscending ? 1 : -1;
            }

            if (valueA < valueB) {
                return isAscending ? -1 : 1;
            }

            return 0;
        });

        this.cases = sortedRecords;
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'view') {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: row.Id,
                    objectApiName: 'Case',
                    actionName: 'view'
                }
            });
        }
    }
}