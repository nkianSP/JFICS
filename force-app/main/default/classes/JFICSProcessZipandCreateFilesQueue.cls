public class JFICSProcessZipandCreateFilesQueue implements Queueable {
    private List<ContentVersion> contentVersions ;

    public JFICSProcessZipandCreateFilesQueue(List<ContentVersion> contentVersions) {
        this.contentVersions = contentVersions;
    }


     public void execute(QueueableContext context) {
        for (ContentVersion cv : contentVersions) {
            parseNestedJSON(cv.VersionData.toString()); 
        }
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
    


   
}