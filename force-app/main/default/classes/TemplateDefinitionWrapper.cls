public class TemplateDefinitionWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String description;
        @AuraEnabled public String type;
        @AuraEnabled public String version;
        @AuraEnabled public List<ColumnDefinitionWrapper> columns;
    

    public class ColumnDefinitionWrapper {
        @AuraEnabled public Integer Id;
        @AuraEnabled public String name;
        public String targetObject;
        public String targetField;
        public String defaultVal;
        public String colType;
    }
}