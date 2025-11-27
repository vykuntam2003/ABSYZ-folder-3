public class CommissionController {

    @AuraEnabled(cacheable=true)
    public static List<Commission__c> getCommissions() {

        
        User u = [
            SELECT Id, UserRole.Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
        ];

        String roleName = u.UserRole != null ? u.UserRole.Name : '';
   
        String region = '';

        if (roleName.contains('-')) {
            region = roleName.split('-')[1].trim();
        }

        System.debug('Detected Region = ' + region);

        
        return [
            SELECT Id,
                   Property__c,
                   Property__r.Name,
                   Property__r.Region__c,
                   Agent__c,
                   Agent__r.Name,
                   Commission_Type__c,
                   Base_Commission_Amount__c,
                   Bonus_Amount__c,
                   Net_Commission__c,
                   Commission_Status__c
            FROM Commission__c
            WHERE Property__r.Region__c = :region
        ];
    }



    @AuraEnabled
    public static void updateCommissions(List<Commission__c> commissionToUpdate) {
        update commissionToUpdate;
        //demo change
    }


    @AuraEnabled
    public static void approveCommission(Id commissionId) {

        Commission__c c = [
            SELECT Id, Bonus_Amount__c, Commission_Status__c
            FROM Commission__c
            WHERE Id = :commissionId
        ];

       

        c.Commission_Status__c = 'Approved';
        update c;
    }
}