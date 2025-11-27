public class QuarterlyBonusBatch implements Database.Batchable<SObject>, Database.Stateful {

    public List<Map<String, Object>> reportList = new List<Map<String, Object>>();

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Name
            FROM User
            WHERE UserRole.Name LIKE '%karthik%'
        ]);
    }

    public void execute(Database.BatchableContext bc, List<User> agents) {

        Date today = System.today();
        Integer currentQuarter = (today.month() - 1) / 3 + 1;
        Integer prevQuarter = currentQuarter == 1 ? 4 : currentQuarter - 1;
        Integer yearToUse = currentQuarter == 1 ? today.year() - 1 : today.year();

        Date startDate = Date.newInstance(yearToUse, ((prevQuarter - 1) * 3) + 1, 1);
        Date endDate = startDate.addMonths(3).addDays(-1);

      
        Set<Id> agentIds = new Set<Id>();
        for (User u : agents) {
            agentIds.add(u.Id);
        }

        
        Map<Id, List<Property__c>> propertiesByAgent = new Map<Id, List<Property__c>>();

        
        for (Property__c p : [
            SELECT Id, Listed_By__c, Sale_Price__c
            FROM Property__c
            WHERE Listed_By__c IN :agentIds
            AND Status__c = 'Sold'
            AND Close_Date__c >= :startDate
            AND Close_Date__c <= :endDate
        ]) {
            if (!propertiesByAgent.containsKey(p.Listed_By__c)) {
                propertiesByAgent.put(p.Listed_By__c, new List<Property__c>());
            }
            propertiesByAgent.get(p.Listed_By__c).add(p);
        }

        
        for (User ag : agents) {

            List<Property__c> sold = propertiesByAgent.containsKey(ag.Id)
                ? propertiesByAgent.get(ag.Id)
                : new List<Property__c>();

            Integer count = sold.size();
            Decimal totalSale = 0;
            Decimal propertyBonus = 0;

            
            for (Property__c p : sold) {
                totalSale += p.Sale_Price__c;

                if (p.Sale_Price__c < 50000)
                    propertyBonus += 0;
                else if (p.Sale_Price__c < 100000)
                    propertyBonus += 250;
                else if (p.Sale_Price__c < 250000)
                    propertyBonus += 500;
                else
                    propertyBonus += 1000;
            }

          
            Decimal milestoneBonus =
                count <= 5 ? 500 :
                count < 10 ? 1000 :
                2000;

            Decimal finalBonus = propertyBonus + milestoneBonus;
            Decimal avgSale = count == 0 ? 0 : (totalSale / count);

            Map<String, Object> row = new Map<String, Object>();
            row.put('agentName', ag.Name);
            row.put('propertyCount', count);
            row.put('totalSales', totalSale.setScale(2));
            row.put('avgSales', avgSale.setScale(2));
            row.put('bonus', finalBonus);

            reportList.add(row);
        }
    }

    public void finish(Database.BatchableContext bc) {

        String tableHtml =
            '<table border="1" cellpadding="6" style="border-collapse:collapse; background:#ff9900;">' +
            '<tr>' +
                '<th>Agent Name</th>' +
                '<th>Properties Sold</th>' +
                '<th>Total Sales Price</th>' +
                '<th>Avg Sales Price</th>' +
                '<th>Bonus Earned</th>' +
            '</tr>';

        for (Map<String, Object> a : reportList) {
            tableHtml +=
                '<tr>' +
                    '<td>' + a.get('agentName') + '</td>' +
                    '<td>' + a.get('propertyCount') + '</td>' +
                    '<td>$' + a.get('totalSales') + '</td>' +
                    '<td>$' + a.get('avgSales') + '</td>' +
                    '<td>$' + a.get('bonus') + '</td>' +
                '</tr>';
        }

        tableHtml += '</table>';

        User ceo = [
            SELECT Name, Email
            FROM User
            WHERE UserRole.Name = 'CEO'
            LIMIT 1
        ];

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[]{ ceo.Email });
        mail.setSubject('Quarter Sales Bonus - Agents Report');

        mail.setHtmlBody(
            'Hi ' + ceo.Name + ',<br/><br/>' +
            'Please find the detailed statistics for this Quarter Sales Bonus.<br/><br/>' +
            tableHtml +
            '<br/><br/>Best Regards,<br/>Support Team'
        );

        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{ mail });
    }
}
