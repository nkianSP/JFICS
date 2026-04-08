public class JFICSZipProcessorBatch implements Database.Batchable<SObject> {

    private Set<Id> recordIds;

    public JFICSZipProcessorBatch(Set<Id> idsToProcess) {
        this.recordIds = idsToProcess;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select Id,VersionData from ContentVersion where contentDocumentId IN:recordIds]); 
    }

    public void execute(Database.BatchableContext bc, List<ContentVersion> scope) {
        for (ContentVersion cv : scope) {
            processZipAndCreateFiles(cv.VersionData); 
        }  
                  
    }

    public void finish(Database.BatchableContext bc) {
          System.debug('All ZIP files processed.');
    }
    
    public void processZipAndCreateFiles(Blob zipBlob) {
        JFB_Bulk_Request__c br = new JFB_Bulk_Request__c(JFB_Status__c='New', JFB_Description__c='Created from Batch - NK');
        insert br;
        try {
            Compression.ZipReader zipReader = new Compression.ZipReader(zipBlob);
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
                    
                    //if (fileName.toLowerCase().endsWith('.pdf')) {
                        ContentVersion cv = new ContentVersion();
                        cv.Title = fileName.contains('.') ? fileName.substring(0, fileName.lastIndexOf('.')) : fileName;
                        cv.PathOnClient = fileName;
                        cv.VersionData = fileData;
                        filesToInsert.add(cv);
                   // } else if (fileName.toLowerCase().endsWith('.json')) {
                       // System.enqueueJob(new JFICSProcessZipandCreateFilesQueue(fileData.toString())); 
                    //    parseNestedJSON(fileData.toString());
                 //  }

                     fileData = null;
                }
            }

            zipBlob = null;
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
             br.JFB_Status__c ='Succeed';
           
        } catch (Exception e) {
            br.JFB_Status__c ='Failed';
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
