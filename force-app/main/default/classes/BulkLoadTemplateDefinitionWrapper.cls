public class BulkLoadTemplateDefinitionWrapper {
    public String name;
    public String description;
    public String type;
    public String version;
    public List<ParamWrapper> params;
    
    public class ParamWrapper {
        public String sourceObject;
        public String name;
        public String targetObject;
        public String targetField;
        public String defaultVal;
        public String dataType;
    }

}