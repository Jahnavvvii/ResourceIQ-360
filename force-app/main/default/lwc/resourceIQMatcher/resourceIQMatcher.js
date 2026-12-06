import { refreshApex } from '@salesforce/apex';
import { LightningElement, api, wire } from 'lwc';
import recommend from '@salesforce/apex/RIQMatchingEngine.recommend';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class ResourceIQMatcher
    extends NavigationMixin(LightningElement) {

    @api recordId;

    projectId;
    results = [];
    searchTerm = '';
    eligibleOnly = false;
    loading = false;
    error;
    requestNumber = 0;

    connectedCallback() {
        if (this.recordId) {
            this.projectId = this.recordId;
        }
    }

    get disableSearch() {
        return !this.projectId || this.loading;
    }

    get hasResults() {
        return this.results.length > 0;
    }

    get showEmpty() {
        return !this.loading && !this.error;
    }

    get totalCount() {
        return this.results.length;
    }

    get eligibleCount() {
        return this.results.filter(r => r.eligible).length;
    }

    get bestScore() {
        const eligible = this.results.filter(r => r.eligible);
        return eligible.length
            ? Math.max(...eligible.map(r => Number(r.matchScore)))
            : 0;
    }

    get filteredResults() {
        const term = this.searchTerm.toLowerCase();

        return this.results.filter(r => {
            const matchesText =
                (r.consultantName || '').toLowerCase().includes(term) ||
                (r.region || '').toLowerCase().includes(term);

            return matchesText &&
                (!this.eligibleOnly || r.eligible);
        });
    }

    get noFilteredResults() {
        return this.filteredResults.length === 0;
    }

    handleProject(event) {
        this.requestNumber++;
        this.projectId = event.detail.recordId; this.wiredProjectId = this.projectId;
        this.results = [];
        this.error = undefined;
        this.loading = false;
    }

    handleSearch(event) {
        this.searchTerm = event.target.value || '';
    }

    handleFilter(event) {
        this.eligibleOnly = event.target.checked;
    }

    async loadMatches() {
        if (!this.projectId) return;

        const request = ++this.requestNumber;

        this.loading = true;
        this.error = undefined;
        this.results = [];

        try {
            const data = await recommend({
                projectId: this.projectId
            });

            if (request !== this.requestNumber) return;

            this.results = data.map(item => ({
                ...item,
                statusLabel: item.eligible
                    ? 'Eligible' : 'Not Eligible',
                statusClass: item.eligible
                    ? 'status eligible' : 'status ineligible'
            }));

            this.dispatchEvent(new ShowToastEvent({
                title: 'Matching Complete',
                message: `${this.results.length} consultants evaluated.`,
                variant: 'success'
            }));

        } catch (error) {
            if (request !== this.requestNumber) return;

            this.error = error?.body?.message ||
                error?.message ||
                'Unable to retrieve recommendations.';

            this.dispatchEvent(new ShowToastEvent({
                title: 'Matching Error',
                message: this.error,
                variant: 'error'
            }));

        } finally {
            if (request === this.requestNumber) {
                this.loading = false;
            }
        }
    }

    wiredProjectId;
    wiredResult;

    @wire(recommend, { projectId: '$wiredProjectId' })
    wiredRecommendations(value) {
        this.wiredResult = value;
    }

    async refreshMatches() {
        if (!this.projectId) return;

        this.wiredProjectId = this.projectId;

        try {
            if (this.wiredResult) {
                await refreshApex(this.wiredResult);
            }
            await this.loadMatches();
        } catch (error) {
            this.error = error?.body?.message ||
                'Unable to refresh recommendations.';
        }
    }
    viewConsultant(event) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.currentTarget.dataset.id,
                objectApiName: 'Consultant__c',
                actionName: 'view'
            }
        });
    }
}