public class JFICSBulkClaimProcessorBatch implements Database.Batchable<SObject> {

    private Set<Id> recordIds;

    public JFICSBulkClaimProcessorBatch(Set<Id> idsToProcess) {
        this.recordIds = idsToProcess;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select id,JFB_Batch_Number__c,Name, JFB_Agency__c,JFB_Office__c,
                CreatedDate,JFB_Status__c from JFB_Bulk_Request__c where Id IN:recordIds and JFB_Status__c='Submitted']); 
    }

    public static Map<Id, List<ContentVersion>> getLinkedEntityToContentVersions(Set<Id> linkedEntityIds) {
        Map<Id, List<ContentVersion>> resultMap = new Map<Id, List<ContentVersion>>();

        List<ContentDocumentLink> cdlList = [
            SELECT LinkedEntityId, ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :linkedEntityIds
        ];

        if (cdlList.isEmpty()) {
            return resultMap; // No links found
        }

        Set<Id> contentDocIds = new Set<Id>();
        for (ContentDocumentLink cdl : cdlList) {
            contentDocIds.add(cdl.ContentDocumentId);
        }

        List<ContentVersion> cvList = [
            SELECT Id, Title, ContentDocumentId,FileType
            FROM ContentVersion
            WHERE (FileType ='JSON' OR FileType='PDF') AND ContentDocumentId IN :contentDocIds
            AND IsLatest = true
        ];

       
        Map<Id, List<ContentVersion>> docToVersions = new Map<Id, List<ContentVersion>>();
        for (ContentVersion cv : cvList) {
            if (!docToVersions.containsKey(cv.ContentDocumentId)) {
                docToVersions.put(cv.ContentDocumentId, new List<ContentVersion>());
            }
            docToVersions.get(cv.ContentDocumentId).add(cv);
        }

       
        for (ContentDocumentLink cdl : cdlList) {
            if (!resultMap.containsKey(cdl.LinkedEntityId)) {
                resultMap.put(cdl.LinkedEntityId, new List<ContentVersion>());
            }
            if (docToVersions.containsKey(cdl.ContentDocumentId)) {
                resultMap.get(cdl.LinkedEntityId).addAll(docToVersions.get(cdl.ContentDocumentId));
            }
        }

        return resultMap;
    }
    
    public Map<String,List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>> getparamMap(List<BulkLoadTemplateDefinitionWrapper.ParamWrapper> paramList) {
        Map<String,List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>> objectParamMap = new Map<String,List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>>();
        for (BulkLoadTemplateDefinitionWrapper.ParamWrapper param:paramList) {
            if (objectParamMap.get(param.sourceObject) !=null ) {
                objectParamMap.get(param.sourceObject).add(param);
            } else{
                objectParamMap.put(param.sourceObject, new List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>{param} );
            }
        }
            return objectParamMap;
    }

    public BulkLoadTemplateDefinitionWrapper getTemplateDef (String templateId) {
        BulkLoadTemplateDefinitionWrapper tplWrapper = new BulkLoadTemplateDefinitionWrapper();
        List<JFICS_Bulk_Load_Parameter__mdt> paramList = 
                JFICSTemplateCustomMetadataSelector.getParams(templateId); 
        List<BulkLoadTemplateDefinitionWrapper.ParamWrapper> paramWrpList = new List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>();
        for (JFICS_Bulk_Load_Parameter__mdt param: paramList) {
            BulkLoadTemplateDefinitionWrapper.ParamWrapper paramWrp = new BulkLoadTemplateDefinitionWrapper.ParamWrapper();
            paramWrp.sourceObject = param.Source_Object__c;
            paramWrp.name = param.Parameter_Name__c;
            paramWrp.targetObject = param.Salesforce_Object_API_Name__c;
            paramWrp.targetField = param.Salesforce_Field_API_Name__c;
            paramWrp.dataType = param.Data_Type__c;
            paramWrpList.add(paramWrp);
        }
       
        tplWrapper.params = paramWrpList;
       // system.debug('tplWrapper: ' + tplWrapper);
        return tplWrapper;
    }

    public void execute(Database.BatchableContext bc, List<JFB_Bulk_Request__c> scope) {
        Map<Id, JFB_Bulk_Request__c> brIds = new Map<Id, JFB_Bulk_Request__c>();
        
        for (JFB_Bulk_Request__c br : scope) {
           brIds.put(br.id,br);
        } 

        List<JFB_Citation_Code__c> validCitationCodes =[select id,JFB_Citation_Code_Description__c,JFB_Allow_Bulk_Uploads__c from JFB_Citation_Code__c where JFB_Allow_Bulk_Uploads__c =true];
        
        BulkLoadTemplateDefinitionWrapper tplDef = getTemplateDef('JFICS_Bulk_Load_Template_V1_7');
        Map<String , List<BulkLoadTemplateDefinitionWrapper.ParamWrapper>> paramMap = getparamMap(tplDef.params);

        Map<Id, List<ContentVersion>> filesMap = getLinkedEntityToContentVersions(brIds.keySet());
        Map<id, List<ContentVersion>> jsonContentVersionMap = new Map<id, List<ContentVersion>>();
        Map<id, List<ContentVersion>> pdfContentVersionMap = new Map<id, List<ContentVersion>>();
        
        for (Id recId : filesMap.keySet()) {
            List<ContentDocumentLink> cdls = [SELECT ContentDocumentId, LinkedEntityId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :recId];
            Set<Id> contentDocIds = new Set<Id>();
            for (ContentDocumentLink cdl : cdls) {
                contentDocIds.add(cdl.ContentDocumentId);
            }
           
            List<ContentVersion> jsonContentVersion = [
                SELECT Id, Title, VersionData, CreatedDate, FileType, ContentDocumentId
                FROM ContentVersion
                WHERE FileType='JSON' AND ContentDocumentId IN :contentDocIds];
            
            List<ContentVersion> pdfContentVersions = [SELECT Id, Title, VersionData, CreatedDate, FileType, ContentDocumentId
                FROM ContentVersion
                WHERE FileType='PDF' AND ContentDocumentId IN :contentDocIds];
            
           
            pdfContentVersionMap.put(recId, pdfContentVersions);
            jsonContentVersionMap.put(recId, jsonContentVersion);
        }
        
        JFICSClaimWrapper.claimWrapperRequest request = new  JFICSClaimWrapper.claimWrapperRequest();
        
        request.brIdMap = brIds;
        request.validCitationCodes = validCitationCodes; 
        request.paramMap = paramMap;
        request.jsonContentVersionMap = jsonContentVersionMap;
        request.pdfContentVersionMap = pdfContentVersionMap;
            //process JSON
        System.enqueueJob(new JFICSProcessBulkClaimJsonFilesQueue(request)); 
        
    }
                

    public void finish(Database.BatchableContext bc) {
          System.debug('All files processed.');
    }
}