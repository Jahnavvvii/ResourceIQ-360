import { LightningElement, api } from 'lwc';

export default class ResourceIQMatchSummary extends LightningElement {
    @api totalCount = 0;
    @api eligibleCount = 0;
    @api disabled = false;

    handleRefresh() {
        this.dispatchEvent(new CustomEvent('refreshmatches'));
    }
}