trigger PropertyTrigger on Property__c (after insert, before insert, before update) {
    if(trigger.isAfter && trigger.isInsert){
        PropertyTriggerHandler.handleCreateProperties(trigger.new);
    }
    if(trigger.isBefore && trigger.isInsert){
        PropertyTriggerHandler.handleBeforeProperties(trigger.new,null);
    }
    if(trigger.isBefore && trigger.isUpdate){
        PropertyTriggerHandler.handleBeforeProperties(trigger.new,trigger.oldMap);
    }
    
}