public class PropertyTriggerHandler {
    public static void handleCreateProperties(list<Property__c> newPropertyList){
        list<Task> insertTaskList = new List<Task>();
        for(Property__c property: newPropertyList){
            Task newTask = new Task();
            newTask.WhatId = property.Id;
            newTask.Description ='check wether the property photographs are captured';
            newTask.Subject = 'Capture Latest Property Photographs';
            newTask.OwnerId = property.Listed_By__c;
            newTask.Status = 'Not Started';
            newTask.ActivityDate = Date.today().addDays(2);
            insertTaskList.add(newTask);

            Task newTask1 = new Task();
            newTask1.WhatId = property.Id;
            newTask1.Subject = 'Update Property Address';
            newTask1.Description ='check wether the property address is updated';
            newTask1.OwnerId = property.Listed_By__c;
            newTask1.Status = 'Not Started';
            newTask.ActivityDate = Date.today().addDays(2);
            insertTaskList.add(newTask1);


        }
        if(insertTaskList.size() > 0){
            insert insertTaskList;
        }
    }
    public static void handleBeforeProperties(List<Property__c> newList, Map<Id, Property__c> oldMap) {

    Set<Id> userIds = new Set<Id>();
    
    
    for (Property__c p : newList) {
        if (p.Listed_By__c != null) {
            userIds.add(p.Listed_By__c);
        }
    }

    if (userIds.isEmpty()) return;

    
    Map<Id, User> userMap = new Map<Id, User>([
        SELECT Id, Regional_Office__c
        FROM User
        WHERE Id IN :userIds
    ]);

    
    Set<Id> regionalOfficeIds = new Set<Id>();
    for (User u : userMap.values()) {
        if (u.Regional_Office__c != null) {
            regionalOfficeIds.add(u.Regional_Office__c);
        }
    }

    
    Map<Id, Regional_Office__c> officeMap = new Map<Id, Regional_Office__c>([
        SELECT Id, Region__c
        FROM Regional_Office__c
        WHERE Id IN :regionalOfficeIds
    ]);

    
    for (Property__c p : newList) {
        User listingUser = userMap.get(p.Listed_By__c);
        if (listingUser == null || listingUser.Regional_Office__c == null) {
            continue;
        }

        Regional_Office__c office = officeMap.get(listingUser.Regional_Office__c);

        if (office != null) {
            p.Regional_Office__c = office.Id;       
            p.Region__c = office.Region__c;         
        }
    }
}

}