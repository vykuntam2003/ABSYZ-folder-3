import { LightningElement, api, track } from 'lwc';
import getDraftOffersForProperty from '@salesforce/apex/OfferRecords.getDraftOffersForProperty';
import mergeOffers from '@salesforce/apex/OfferRecords.mergeOffers';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS = [
    { label: 'Name', fieldName: 'name' },
    { label: 'Amount', fieldName: 'amount', type: 'currency' },
    { label: 'Status', fieldName: 'status' },
    { label: 'Agent', fieldName: 'agentId' },
    { label: 'Financing Type', fieldName: 'financingType' },
    { label: 'Submission Date', fieldName: 'submissionDate', type: 'date' }
];

export default class OfferMergeFlowLwc extends LightningElement {
    @api recordId; 
    @track offers = [];
    @track loading = true;
    @track selectedRows = [];
    columns = COLUMNS;
    proceedDisabled = true;

    showPrimaryPicker = false;
    primaryOptions = [];
    primarySelected;

    connectedCallback() {
        this.loadOffers();
    }

    loadOffers() {
        this.loading = true;

        getDraftOffersForProperty({ propertyId: this.recordId })
            .then(result => {
                this.offers = result.map(r => ({
                    Id: r.Id,
                    name: r.Name,
                    amount: r.Offer_Amount__c,
                    status: r.Status__c,
                    agentId: r.Agent__c,
                    financingType: r.Financing_Type__c,
                    submissionDate: r.Submission_Date__c
                }));
                this.loading = false;
            })
            .catch(error => {
                this.loading = false;
                this.showToast('Error', 'Failed to load offers', 'error');
            });
    }

    handleRowSelection(event) {
        this.selectedRows = event.detail.selectedRows;
        this.proceedDisabled = !(this.selectedRows.length === 2);
    }

    handleProceed() {
        this.primaryOptions = this.selectedRows.map(s => ({
            label: s.name + ' (' + s.amount + ')',
            value: s.Id
        }));
        this.showPrimaryPicker = true;
    }

    handlePrimaryChange(event) {
        this.primarySelected = event.detail.value;
    }

    handleCancelPrimary() {
        this.showPrimaryPicker = false;
    }

    handleMerge() {
        const primId = this.primarySelected;
        const duplicateId = this.selectedRows.find(r => r.Id !== primId).Id;

        mergeOffers({ primaryId: primId, duplicateId: duplicateId })
            .then(res => {
                if (res.success) {
                    this.showToast('Success', 'Offers Merged Successfully', 'success');
                    this.showPrimaryPicker = false;
                    this.loadOffers();
                } else {
                    this.showToast('Error', res.message, 'error');
                }
            })
            .catch(error => {
                this.showToast('Error', 'Merging Failed', 'error');
            });
    }

    showToast(title, message, variant){
        this.dispatchEvent(
            new ShowToastEvent({
                title, message, variant
            })
        );
    }
}
