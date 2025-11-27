public class OfferTriggerHandler {
    public static void validateOfferAcceptance(List<Offer__c> newList, Map<Id, Offer__c> oldMap){

        Set<Id> offerIdsToCheck = new Set<Id>();

 
        for(Offer__c o : newList){
            Offer__c oldRec = oldMap.get(o.Id);

            if(
                o.Status__c == 'Accepted' &&
                oldRec.Status__c != 'Accepted' &&           
                o.Financing_Type__c == 'Cash'               
            ){
                offerIdsToCheck.add(o.Id);
            }
        }

        if(offerIdsToCheck.isEmpty()) return;


        Map<Id, Boolean> offerHasProof = new Map<Id, Boolean>();

        for(ContentDocumentLink cdl : [
            SELECT LinkedEntityId,
                   ContentDocument.Title
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :offerIdsToCheck
        ]){

            if(cdl.ContentDocument.Title.toLowerCase().contains('proof of funds')){
                offerHasProof.put(cdl.LinkedEntityId, true);
            }
        }

        for(Offer__c o : newList){
            if(offerIdsToCheck.contains(o.Id)){

                if(!offerHasProof.containsKey(o.Id)){
                    o.addError('Offer cannot be accepted. Upload a "Proof of Funds" document before accepting.');
                }
            }
        }
    }
    
     public static void recalculateHighestOffers(List<Offer__c> offerList, Map<Id, Offer__c> oldMap) {

        Set<Id> propertyIds = new Set<Id>();
        for(Offer__c o : offerList){
            propertyIds.add(o.Property__c);
        }

        List<Offer__c> allOffers = [
            SELECT Id, Property__c, Offer_Amount__c, Is_Highest_Offer__c
            FROM Offer__c
            WHERE Property__c IN :propertyIds
            ORDER BY Property__c, Offer_Amount__c DESC
        ];

        Map<Id, Offer__c> highestByProperty = new Map<Id, Offer__c>();

        for(Offer__c o : allOffers){
            if(!highestByProperty.containsKey(o.Property__c)){
                highestByProperty.put(o.Property__c, o);
            }
        }

        List<Offer__c> updates = new List<Offer__c>();

        for(Offer__c o : allOffers){
            Offer__c highest = highestByProperty.get(o.Property__c);
            if(o.Id == highest.Id && !o.Is_Highest_Offer__c){
                o.Is_Highest_Offer__c = true;
                updates.add(o);
            }
            else if(o.Id != highest.Id && o.Is_Highest_Offer__c){
                o.Is_Highest_Offer__c = false;
                updates.add(o);
            }
        }

        if(!updates.isEmpty()){
            update updates;
        }
    }
    
}