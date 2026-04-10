public with sharing class JFICSBulkRequestStatusController {
  
    @AuraEnabled
    public static List<JFICSBulkRequestResponseWrapper> getBulkRequests() {
       List<JFB_Bulk_Request__c> BrList = [Select id,Name,JFB_Batch_Number__c,JFB_Office__c,JFB_Description__c,CreatedDate,JFB_Status__c from JFB_Bulk_Request__c where JFB_Status__c!='New'];

       List<JFICSBulkRequestResponseWrapper> rsWapperList = new List<JFICSBulkRequestResponseWrapper>();

        for (JFB_Bulk_Request__c br: BrList) {
            JFICSBulkRequestResponseWrapper brWrapper = new JFICSBulkRequestResponseWrapper();
            brWrapper.id = br.id;
            brWrapper.name = br.Name;
            brWrapper.batchNumber = br.JFB_Batch_Number__c;
            brWrapper.status = br.JFB_Status__c;
            brWrapper.submittedDate = br.CreatedDate;
             brWrapper.description = br.JFB_Description__c;
            brWrapper.loadIParamId = br.id;
            brWrapper.paymentParamId = br.id;
            brWrapper.error = false;
            rsWapperList.add(brWrapper);
        }

        return rsWapperList;
    }

    
}