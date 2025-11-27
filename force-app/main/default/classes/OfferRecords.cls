public class OfferRecords {

    @AuraEnabled(cacheable=true)
    public static List<Offer__c> getDraftOffersForProperty(Id propertyId) {

        return [
            SELECT Id,
                   Name,
                   Offer_Amount__c,
                   Status__c,
                   Agent__c,
                   Financing_Type__c,
                   Submission_Date__c
            FROM Offer__c
            WHERE Property__c = :propertyId
            AND Status__c = 'Draft'
        ];
    }

    @AuraEnabled
    public static void mergeOffers(Id primaryId, Id duplicateId) {

       

        


            Map<Id, Offer__c> offers = new Map<Id, Offer__c>([
                SELECT Id, Agent__c, Financing_Type__c, Submission_Date__c, Status__c
                FROM Offer__c
                WHERE Id IN :new Set<Id>{primaryId, duplicateId}
                FOR UPDATE
            ]);

            Offer__c primary = offers.get(primaryId);
            Offer__c duplicate = offers.get(duplicateId);

            Boolean changed = false;

            
            if(primary.Agent__c == null && duplicate.Agent__c != null){
                primary.Agent__c = duplicate.Agent__c;
                changed = true;
            }
            if((primary.Financing_Type__c == null || primary.Financing_Type__c == '') 
                && duplicate.Financing_Type__c != null){
                primary.Financing_Type__c = duplicate.Financing_Type__c;
                changed = true;
            }
            if(primary.Submission_Date__c == null && duplicate.Submission_Date__c != null){
                primary.Submission_Date__c = duplicate.Submission_Date__c;
                changed = true;
            }

            
            duplicate.Status__c = 'Discarded';

            List<Offer__c> updates = new List<Offer__c>();
            updates.add(duplicate);

            if(changed){
                updates.add(primary);
            }

            if(!updates.isEmpty()){
                 update updates;
            }



        
    }
}
