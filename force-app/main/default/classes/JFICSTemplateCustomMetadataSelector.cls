public class JFICSTemplateCustomMetadataSelector {

    /**
     * Get template by name
     * @param templateName Name of the template
     * @return JFICS_Bulk_Load_Template__mdt record
     */
    public static JFICS_Bulk_Load_Template__mdt getFileTemplate(String templateId) {
        return JFICS_Bulk_Load_Template__mdt.getInstance(templateId);
    }

    
     /**
     * Get All Templates with all thier params
     * @return All parameters 
     */
    public static Map<String,JFICS_Bulk_Load_Parameter__mdt> getParams() {
       return JFICS_Bulk_Load_Parameter__mdt.getAll();
    }


    /**
     * Get list of all params for given template
     * @return Map selected Template with all params, 
     * Map key is source Object
     */

    public static List<JFICS_Bulk_Load_Parameter__mdt> getParams(String templateId) {

        Map<String,JFICS_Bulk_Load_Parameter__mdt> allParams=  JFICS_Bulk_Load_Parameter__mdt.getAll();
        List<JFICS_Bulk_Load_Parameter__mdt> paramList = new List<JFICS_Bulk_Load_Parameter__mdt>();
       
        for (String key : allParams.keySet()) {
            paramList.add(allParams.get(key));
        }
      
        system.debug('paramList: '+paramList);
        return paramList;
    
    }

    
    public class JFICSTemplateCustomMetadataException extends Exception {}
}