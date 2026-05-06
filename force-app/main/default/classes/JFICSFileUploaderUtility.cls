public class JFICSFileUploaderUtility {

    public static Map<String, Schema.SObjectField> getFieldMap(String objectName) {
        Schema.SObjectType objectType = Schema.getGlobalDescribe().get(objectName);
       
        if (objectType == null) {
            return new Map<String, Schema.SObjectField>();
        }
        //system.debug('objectName: ' + objectName + ' objectType: ' + objectType.getDescribe().fields.getMap());
        return objectType.getDescribe().fields.getMap();
    }

    public static Schema.DisplayType getFieldType(Map<String, Schema.SObjectField> fieldMap, String fieldName) {
        if (fieldMap.containsKey(fieldName)) {
            return fieldMap.get(fieldName).getDescribe().getType();
        }

        return null;
    }


     public static Object convertValueToFieldType(Object obj,  String dataTypeHint) {
        
        if (obj == null) {
             System.debug('Object is null.');
            return null;
        }
        
        try {
            switch on dataTypeHint.toUpperCase() {
                when 'INTEGER' {
                     return (Integer)obj;
                
                }
                when 'NUMBER', 'CURRENCY', 'PERCENT' {
                    // Decimal field
                    return (Decimal)obj;
                }
                when 'BOOLEAN' {
                    if ((boolean)obj ) {
                        return true;
                    } else {
                        return false;
                    }
                }
                when 'DATE' {
                    String value = (String)obj;
                    if (isValidDate(value)) {
                        String day = value.substring(2,4);
                        String month = value.substring(0,2);
                        String year= value.substring(4);
                        return Date.valueOf( year + '-' + month + '-' + day) ;
                    } else if(isValidDateSeperator(value)) {
                        List<String> datespr = value.split('/');
                        String month = datespr[0];
                        String day = datespr[1];
                        String year = datespr[2];
                        //system.debug('ymd:  '+ year + '-' + month + '-' + day);
                        return Date.valueOf( year + '-' + month + '-' + day) ;

                    } 

                    return Date.valueOf(value);
                }
                when 'DATETIME' {
                     String value = (String)obj;
                    if(isValidDateTime(value)) {
                        List<String> dateTimespr = value.split(' ');
                        List<String> dateSpr = dateTimespr[0].split('/');
                        String month = dateSpr[0];
                        String day = dateSpr[1];
                        String year = dateSpr[2];
                        List<String> timeSpr = dateTimespr[1].split(':');
                        String hr = timeSpr[0];
                        String m = timeSpr[1];
                       
                       // system.debug('ymd:  '+ year + '-' + month + '-' + day + ' ' + timeSpr[0]+', '+timeSpr[1]);
                        return DateTime.newInstance(Integer.valueOf(year), Integer.valueOf(month), Integer.valueOf(day), Integer.valueOf(hr),Integer.valueOf(m),0);
                    }
                    return DateTime.valueOf(value);
                }
                when 'PHONE', 'EMAIL', 'URL', 'STRING', 'TEXTAREA', 'PICKLIST', 'MULTIPICKLIST', 'ID', 'REFERENCE' {
                    // String-based fields
                    return (String)obj;
                }
                when else {
                    // For any other types, return the string value
                    return (String)obj;
                }
            }} catch (Exception ex) {
                    throw ex;
            }
    }

    public static Object convertValueToFieldType(String value, Schema.DisplayType fieldType, String dataTypeHint) {
        if (String.isBlank(value)) {
            return null;
        }
        
        value = value.trim();
        try {
            switch on fieldType {
                when INTEGER {
                    // Integer field (like NumberOfEmployees)
                    if (value.contains('.')) {
                        Decimal decValue = Decimal.valueOf(value);
                        return Integer.valueOf(decValue.longValue());
                    } else {
                        return Integer.valueOf(value);
                    }
                }
                when DOUBLE, CURRENCY, PERCENT {
                    // Decimal field
                    return Decimal.valueOf(value);
                }
                when BOOLEAN {
                    if (value.equalsIgnoreCase('true') || value.equalsIgnoreCase('yes') || value.equals('1')) {
                        return true;
                    } else if (value.equalsIgnoreCase('false') || value.equalsIgnoreCase('no') || value.equals('0')) {
                        return false;
                    }
                    return null;
                }
                when DATE {
                    //system.debug('date: ' + value);
                    //system.debug('date: ' + value);
                    if (isValidDate(value)) {
                        String day = value.substring(2,4);
                        String month = value.substring(0,2);
                        String year= value.substring(4);
                        return Date.valueOf( year + '-' + month + '-' + day) ;
                    } else if(isValidDateSeperator(value)) {
                        List<String> datespr = value.split('/');
                        String month = datespr[0];
                        String day = datespr[1];
                        String year = datespr[2];
                        //system.debug('ymd:  '+ year + '-' + month + '-' + day);
                        return Date.valueOf( year + '-' + month + '-' + day) ;

                    } 

                    return Date.valueOf(value);
                }
                when DATETIME {
                    if(isValidDateTime(value)) {
                        List<String> dateTimespr = value.split(' ');
                        List<String> dateSpr = dateTimespr[0].split('/');
                        String month = dateSpr[0];
                        String day = dateSpr[1];
                        String year = dateSpr[2];
                        List<String> timeSpr = dateTimespr[1].split(':');
                        String hr = timeSpr[0];
                        String m = timeSpr[1];
                       
                       // system.debug('ymd:  '+ year + '-' + month + '-' + day + ' ' + timeSpr[0]+', '+timeSpr[1]);
                        return DateTime.newInstance(Integer.valueOf(year), Integer.valueOf(month), Integer.valueOf(day), Integer.valueOf(hr),Integer.valueOf(m),0);
                    }
                    return DateTime.valueOf(value);
                }
                when PHONE, EMAIL, URL, STRING, TEXTAREA, PICKLIST, MULTIPICKLIST, ID, REFERENCE {
                    // String-based fields
                    return value;
                }
                when else {
                    // For any other types, return the string value
                    return value;
                }
            }
        } catch (Exception ex) {
            // If conversion with field type fails, try using dataTypeHint as a fallback
            if (String.isNotBlank(dataTypeHint)) {
                try {
                    switch on dataTypeHint {
                        when 'String' {
                            return value;
                        }
                        when 'Number' {
                            return Decimal.valueOf(value);
                        }
                        when 'Integer' {
                            return Integer.valueOf(value);
                        }
                        when 'Boolean' {
                            if (value.equalsIgnoreCase('true') || value.equalsIgnoreCase('yes') || value.equals('1')) {
                                return true;
                            } else if (value.equalsIgnoreCase('false') || value.equalsIgnoreCase('no') || value.equals('0')) {
                                return false;
                            }
                            return null;
                        }
                        when 'Date' {
                            return Date.valueOf(value);
                        }
                        when 'DateTime' {
                            return DateTime.valueOf(value);
                        }
                        when else {
                            return value;
                        }
                    }
                } catch (Exception fallbackEx) {
                    throw ex;
                }
            } else {
                throw ex;
            }
        }
    }

    
    /**
     * Cleans and normalizes a base64 string
     * @param base64String The base64 string to clean
     * @return Cleaned base64 string
     */
    private static String cleanBase64String(String base64String) {
        if (String.isBlank(base64String)) {
            return '';
        }
        
        // If it's a data URI, extract just the base64 part
        if (base64String.contains(';base64,')) {
            base64String = base64String.substring(base64String.indexOf(';base64,') + 8);
        }
        
        return base64String;
    }


    private static boolean isValidDate(String input) { 
        // Regular expression for mmddyyyy format
        String regex = '^(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])\\d{4}$';
        return Pattern.matches(regex, input);
    }

    private static boolean isValidDateSeperator(String input) { 
        // Regular expression for mm/dd/yyyy format
        String regex = '\\d{1,2}/\\d{1,2}/\\d{2,4}';
        return Pattern.matches(regex, input);
    }

    private static boolean isValidDateTime(String input) { 
        // Regular expression for mm/dd/yyyy hh:mm format
        String regex = '\\d{1,2}/\\d{1,2}/\\d{2,4} \\d{1,2}:\\d{2}';
        return Pattern.matches(regex, input);
    }
}