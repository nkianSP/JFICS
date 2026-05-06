public class JFICSProcessBulkClaimJsonFilesQueue implements Queueable {
   JFICSClaimWrapper.claimWrapperRequest claimWrapper;

    public JFICSProcessBulkClaimJsonFilesQueue(JFICSClaimWrapper.claimWrapperRequest claimWrapper) {
        this.claimWrapper = claimWrapper;
    }


    public void execute(QueueableContext context) {
        for (Id brId : claimWrapper.jsonContentVersionMap.keySet()) {
            parseJSON(claimWrapper.brIdMap.get(brId), claimWrapper.jsonContentVersionMap.get(brId)); 
        }
    }

    public  void parseJSON(JFB_Bulk_Request__c br, List<ContentVersion> jsonFiles) {
        try {
            List<Object> responseList = new List<Object>();
            Object claim =null;
            // Deserialize JSON into Apex object
            for (ContentVersion jsonFile: jsonFiles) {
                Object parsedData = JSON.deserializeUntyped(jsonFile.VersionData.toString());
                if (parsedData instanceof List<Object>) {
                    System.debug('claim List per JSON');
                    List<Object> claimList = (List<Object>) parsedData;
                    System.debug('List size: ' + claimList.size());
                }
                else if (parsedData instanceof Map<String, Object>) {
                    System.debug('one Claim per JSON');
                    Map<String, Object> claimMap = (Map<String, Object>) parsedData;
                    claim = parseclaimJson(br, claimMap);
                }
                else {
                    System.debug('JSON root is a PRIMITIVE value: ' + parsedData);
                }
                
                responseList.add(claim);
            }

            br.JFB_Status__c ='Processed';
            update br;

            for (Object res: responseList) {
                JFB_Bulk_Request_Load_Status__c loadStatusSuccess = new JFB_Bulk_Request_Load_Status__c(JFB_Bulk_Request__c=br.Id ,
                    JFB_External_ID__c=((Case)res).JFB_External_ID__c,
                    JFB_Status__c='Success');
                insert loadStatusSuccess;
            }
            
           //Json has been processed
           //link pdfs to claims
           //create status for success
          
        } catch (Exception e) {
            br.JFB_Status__c ='Processed';
            update br;
            System.debug('Error parsing JSON: ' + e.getMessage());
            //create status for error
            JFB_Bulk_Request_Load_Status__c loadStatusError = new JFB_Bulk_Request_Load_Status__c(JFB_Bulk_Request__c=br.Id, JFB_Error_Description__c=e.getMessage(),JFB_Status__c='Fail');
            insert loadStatusError;
        }
    }
    

        public Object parseclaimJson (JFB_Bulk_Request__c br, Map<String, Object> claimData) {  
            Map<String, Object> claimDetails = (Map<String, Object>) claimData.get('claim');
            System.Debug('claimDetails: ' + claimDetails);
            br.JFB_Batch_Number__c = String.valueof(claimDetails.get('fcs_batchnumber'));
            String paramName;
            String targetField;
            Object value ;
            
            //get case/claim information populated
            SObject caseObject = (SObject)Type.forName('Case').newInstance();
            String Status;
            for (BulkLoadTemplateDefinitionWrapper.ParamWrapper param: claimWrapper.paramMap.get('Claim')) {
                paramName = param.name;
                targetField = param.targetField;
                value = JFICSFileUploaderUtility.convertValueToFieldType(claimDetails.get(paramName), param.dataType);
                caseObject.put(targetField, value);
            }
            if ((Double)caseObject.get('JFB_Total_Award__c') >1000000)
                status ='Submitted';
            else 
                status='Approved';
            caseObject.put('Status',status);
            system.debug('caseObject:' + caseObject);
            insert (Case)caseObject;

             //get claimAgency information populated
            SObject claimAgencyObject = (SObject)Type.forName('JFB_Case_Agency__c').newInstance(); 
            Map<String, Object> agencyDetails = (Map<String, Object>) claimData.get('agency');
           
            for (BulkLoadTemplateDefinitionWrapper.ParamWrapper param: claimWrapper.paramMap.get('ClaimAgency')) {
                paramName = param.name;
                targetField = param.targetField;
                value = JFICSFileUploaderUtility.convertValueToFieldType(agencyDetails.get(paramName), param.dataType);
                claimAgencyObject.put(targetField, value);
            }
            system.debug('claimAgencyObject:' + claimAgencyObject);
            claimAgencyObject.put('JFB_Case__c',caseObject.id);
            insert (JFB_Case_Agency__c)claimAgencyObject;
            
            
            //get caimant populated
            List<Object> claimantList = (List<Object>) claimData.get('claimants');
            
            List<Sobject> claimantObjectList= new List<SObject>();
            for (Object claimant: claimantList) {
                Map<String, Object> claimantData = (Map<String, Object>) claimant;
                
                SObject claimantObject = (SObject)Type.forName('JFB_Claimant__c').newInstance(); 
                for (BulkLoadTemplateDefinitionWrapper.ParamWrapper param: claimWrapper.paramMap.get('Claimant')) {
                    paramName = param.name;
                    targetField = param.targetField;
                    value = JFICSFileUploaderUtility.convertValueToFieldType(claimantData.get(paramName), param.dataType);
                    claimantObject.put(targetField, value);
                    system.debug('claimantObject:' + claimantObject);
                }
                claimantObject.put('JFB_Case__c',caseObject.id);
                claimantObjectList.add(claimantObject);
            }
            system.debug('claimantObjectList:' + claimantObjectList);
            insert (List<JFB_Claimant__c>)claimantObjectList;

           
            return (Case)caseObject;
        }
   
}