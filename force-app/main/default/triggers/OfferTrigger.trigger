trigger OfferTrigger on Offer__c (after insert, after update, before update) {
     if(Trigger.isBefore){
        if(Trigger.isUpdate){
            OfferTriggerHandler.validateOfferAcceptance(Trigger.new, Trigger.oldMap);
        }
    }

    if(Trigger.isAfter){
        if(Trigger.isInsert){
            OfferTriggerHandler.recalculateHighestOffers(Trigger.new, null);
        }
        if(Trigger.isUpdate){
            OfferTriggerHandler.recalculateHighestOffers(Trigger.new, Trigger.oldMap);
        }
    }

}