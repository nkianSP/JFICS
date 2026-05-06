public class JFICSClaimWrapper {

    public class claimWrapperRequest {
        public Map<Id,JFB_Bulk_Request__c> brIdMap;
        public List<JFB_Citation_Code__c> validCitationCodes; 
        public Map<String , List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>> paramMap;
        public Map<id, List<ContentVersion>> jsonContentVersionMap;
        public Map<id, List<ContentVersion>> pdfContentVersionMap;
    }

    public class claimWrapperResponse{}
}