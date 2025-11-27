import { LightningElement, track, wire } from 'lwc';
import getCommissions from '@salesforce/apex/CommissionController.getCommissions';
import updateCommissions from '@salesforce/apex/CommissionController.updateCommissions';
import approveCommission from '@salesforce/apex/CommissionController.approveCommission';

import Commission_Object from '@salesforce/schema/Commission__c';
import Type_Field from '@salesforce/schema/Commission__c.Commission_Type__c';
import Status_Field from '@salesforce/schema/Commission__c.Commission_Status__c';
import Property_Field from '@salesforce/schema/Commission__c.Property__c';

import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { refreshApex } from '@salesforce/apex';

export default class DisplayRegionalManagers extends LightningElement {

    @track commissions = [];
    @track draftValues = [];
    @track showForm = false;

    wiredData;

    commissionObject = Commission_Object;
    myFields = [Type_Field, Status_Field, Property_Field];


    openForm() {
        this.showForm = true;
    }

    closeForm() {
        this.showForm = false;
    }

    handleSuccess() {
        this.showToast("Success", "Commission created", "success");
        this.showForm = false;
        refreshApex(this.wiredData);
    }

 
    @wire(getCommissions)
    commissionWire(result) {
        this.wiredData = result;

        if (result.data) {
            this.commissions = result.data.map(com => ({
                ...com,
                PropertyName: com.Property__r?.Name,
                AgentName: com.Agent__r?.Name
            }));
        }
    }

 
    columns = [
        { label: 'Property', fieldName: 'PropertyName' },
        { label: 'Agent', fieldName: 'AgentName' },
        { label: 'Type', fieldName: 'Commission_Type__c' },
        { label: 'Base Amount', fieldName: 'Base_Commission_Amount__c', type: 'currency' },
        { label: 'Bonus', fieldName: 'Bonus_Amount__c', type: 'currency', editable: true },
        { label: 'Status', fieldName: 'Commission_Status__c' },
        {
            type: "action",
            typeAttributes: {
                rowActions: [{ label: 'Approve', name: 'approve' }]
            }
        }
    ];

    
    async handleSave(event) {
        const updated = event.detail.draftValues;

        
        updated.forEach(row => {
            const rec = this.commissions.find(x => x.Id === row.Id);
            row.Net_Commission__c = rec.Base_Commission_Amount__c + Number(row.Bonus_Amount__c);
        });

        try {
            await updateCommissions({ commissionToUpdate: updated });

            this.showToast("Success", "Bonus updated", "success");

            this.draftValues = [];
            await refreshApex(this.wiredData);

        } catch (err) {
            this.showToast("Error", err.body.message, "error");
        }
    }

 
    handleRowAction(event) {
        const action = event.detail.action.name;
        const row = event.detail.row;

        if (action === "approve") {
            this.processApproval(row);
        }
    }

  
    processApproval(row) {

      
        if (row.Bonus_Amount__c == null) {
            this.showToast("Warning", "Enter Bonus Amount before approval (0 allowed)", "warning");
            return;
        }

        approveCommission({ commissionId: row.Id })
            .then(() => {
                this.showToast("Success", "Commission Approved", "success");
                refreshApex(this.wiredData);
            })
            .catch(err => {
                this.showToast("Error", err.body.message, "error");
            });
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