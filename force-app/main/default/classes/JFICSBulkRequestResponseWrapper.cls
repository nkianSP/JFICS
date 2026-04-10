public class JFICSBulkRequestResponseWrapper {
    @AuraEnabled public Id id{get;set;}
    @AuraEnabled public String name{get;set;}
    @AuraEnabled public String status{get;set;}
     @AuraEnabled public String description{get;set;}
    @AuraEnabled public String batchNumber{get;set;}
    @AuraEnabled public Boolean error{get;set;}
    @AuraEnabled public String message{get;set;}
    @AuraEnabled public DateTime submittedDate{get;set;}
    @AuraEnabled public String loadIParamId{get;set;}
    @AuraEnabled public String paymentParamId{get;set;}
}