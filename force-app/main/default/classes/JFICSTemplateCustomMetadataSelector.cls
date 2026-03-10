public class JFICSTemplateCustomMetadataSelector {

    /**
     * Get template by name
     * @param templateName Name of the template
     * @return JFICS_Bulk_Load_Template__mdt record
     */
    public static JFICS_Bulk_Load_Template__mdt getFileTemplate(String templateName) {
        return JFICS_Bulk_Load_Template__mdt.getInstance(templateName);
    }


    /**
     * Get Templates with all columns
     * @return Map Templates with all columns
     */

    public static Map<String,List<JFICS_Bulk_Load_Parameter__mdt>> getColumns() {

        Map<String,List<JFICS_Bulk_Load_Parameter__mdt>> paramMap = new Map<String,List<JFICS_Bulk_Load_Parameter__mdt>>();
        Map<String,JFICS_Bulk_Load_Parameter__mdt> allParams=  JFICS_Bulk_Load_Parameter__mdt.getAll();

        for (JFICS_Bulk_Load_Parameter__mdt param:allParams.values()) {
            if (paramMap.containsKey(param.Parent_Name__c)) {
                paramMap.get(param.Parent_Name__c).add(param);
            } else {
                paramMap.put(param.Parent_Name__c,new List<JFICS_Bulk_Load_Parameter__mdt>{param});
            }
        }
     
        return paramMap;
    
    }

    
    public class JFICSTemplateCustomMetadataException extends Exception {}
}