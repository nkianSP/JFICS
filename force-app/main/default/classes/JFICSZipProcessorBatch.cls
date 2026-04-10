public class JFICSZipProcessorBatch implements Database.Batchable<SObject> {

    private Set<Id> recordIds;

    public JFICSZipProcessorBatch(Set<Id> idsToProcess) {
        this.recordIds = idsToProcess;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select id,JFB_Batch_Number__c,Name, JFB_Agency__c,JFB_Office__c,
                CreatedDate,JFB_Status__c from JFB_Bulk_Request__c where Id IN:recordIds]); 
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
            SELECT Id, Title, VersionData, ContentDocumentId
            FROM ContentVersion
            WHERE ContentDocumentId IN :contentDocIds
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
    
    public void execute(Database.BatchableContext bc, List<JFB_Bulk_Request__c> scope) {
        Map<Id, JFB_Bulk_Request__c> brIds = new Map<Id, JFB_Bulk_Request__c>();
        
        for (JFB_Bulk_Request__c br : scope) {
           brIds.put(br.id,br);
        } 

        Map<Id, List<ContentVersion>> filesMap = getLinkedEntityToContentVersions(brIds.keySet());
        
        for (Id recId : filesMap.keySet()) {
            for (ContentVersion cv : filesMap.get(recId)) {
                System.debug(' - File: ' + cv.Title + 'proccessing');
                 processZipAndCreateFiles(brIds.get(recId), cv);  
            }

            List<ContentDocumentLink> cdls = [SELECT ContentDocumentId, LinkedEntityId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :recId];
            Set<Id> contentDocIds = new Set<Id>();
            for (ContentDocumentLink cdl : cdls) {
                contentDocIds.add(cdl.ContentDocumentId);
            }
           
            List<ContentVersion> jsonContentVersions = [
                SELECT Id, Title, VersionData, CreatedDate, FileType, ContentDocumentId
                FROM ContentVersion
                WHERE FileType='JSON' AND ContentDocumentId IN :contentDocIds];
            
            //process JSON
             System.enqueueJob(new JFICSProcessZipandCreateFilesQueue(jsonContentVersions)); 
        }
                  
    }

    public void finish(Database.BatchableContext bc) {
          System.debug('All ZIP files processed.');
    }
    
    public void processZipAndCreateFiles(JFB_Bulk_Request__c br, ContentVersion zipFile) {
        List<String> jsonFilescontent = new List<String>();
        try {
            Compression.ZipReader zipReader = new Compression.ZipReader(zipFile.VersionData);
            List<ContentVersion> filesToInsert = new List<ContentVersion>();
            List<Id> fileInsertedIds = new List<Id>();

           
            // Iterate through each file entry in the ZIP
            for (Compression.ZipEntry entry : zipReader.getEntries()) {
                String fileName = entry.getName();

                // Only process PDF and JSON files
                if (fileName != null  && !fileName.endsWith('/') &&
                        (fileName.toLowerCase().endsWith('.pdf') || 
                        fileName.toLowerCase().endsWith('.json'))) {
                    Blob fileData = zipReader.extract(entry);
                    
                   ContentVersion cv = new ContentVersion();
                    cv.Title = fileName.contains('.') ? fileName.substring(0, fileName.lastIndexOf('.')) : fileName;
                    cv.PathOnClient = fileName;
                    cv.VersionData = fileData;
                    filesToInsert.add(cv);
                     fileData = null;
                }
            }

            zipReader = null;

            if (!filesToInsert.isEmpty()) {
                insert filesToInsert;
            } else {
                System.debug('No PDF or JSON files found in ZIP.');
            }

            for (ContentVersion file: filesToInsert){
                fileInsertedIds.add(file.Id);
            }

            
            filesToInsert =null;

            Id recordId = br.Id;
            list<ContentDocumentLink> cdLinkList = new List<ContentDocumentLink>();
            List<ContentVersion> newFiles = new List<ContentVersion>();
            newFiles = [Select id,ContentDocumentId from ContentVersion where id IN:fileInsertedIds];
            for (ContentVersion cv: newFiles) {
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.ContentDocumentId = cv.ContentDocumentId;
                cdl.LinkedEntityId = recordId; 
                cdl.ShareType = 'V'; 
                cdl.Visibility = 'AllUsers';
                cdLinkList.add(cdl); 
            }
            newFiles =null;
            insert cdLinkList;

            // br.JFB_Status__c ='Succeed';
           
        } catch (Exception e) {
           // br.JFB_Status__c ='Failed';
            System.debug('Error processing ZIP: ' + e.getMessage());
        }

        update br;
    }


    public  void parseNestedJSON(String jsonString) {
        try {
            // Deserialize JSON into Apex object
            JFICSClaimWrapper wrapper = (JFICSClaimWrapper) JSON.deserialize(jsonString, JFICSClaimWrapper.class);

            
            for (JFICSClaimWrapper.Settlements settlement : wrapper.settlements) {
                System.debug('Agent Detail: ' + settlement.agency);
                System.debug('Claim Detail: ' + settlement.claim);
                

                for (JFICSClaimWrapper.ClaimantDetails claimantDetail : settlement.claimants) {
                    System.debug('Claimant Detail: ' + claimantDetail);
                    System.debug('payment Detail: ' + claimantDetail.payment);
                }
                

               
            }
          
        } catch (Exception e) {
            System.debug('Error parsing JSON: ' + e.getMessage());
        }
    }
    
    public ContentVersion compressFiles(List<Id> fileIds) {
        List<ContentVersion> versions = [SELECT PathOnClient, VersionData FROM 
                                        ContentVersion WHERE ContentDocumentId IN :fileIds];
        Compression.ZipWriter writer = new Compression.ZipWriter();

        for (ContentVersion cv : versions) {
            writer.addEntry(cv.PathOnClient, cv.VersionData);
        }

        Blob zipBlob = writer.getArchive();
        String fileName = 'TestBatchClaim.zip';

        ContentVersion zipCV = new ContentVersion(
                Title = fileName,
                PathOnClient = fileName,
                VersionData = zipBlob
        );
        insert zipCV;
        return zipCV;
  }
}