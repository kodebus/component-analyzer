public with sharing class IntegrationProcedureDependencyParser {
    
    public static Map<String, List<String>> parseDependencies(String ipId) {
        Map<String, List<String>> dependencies = new Map<String, List<String>>();
        List<String> uses = new List<String>();
        List<String> usedBy = new List<String>();
        
        try {
            // Get the Integration Procedure record
            List<OmniProcess> records = [
                SELECT Id, Name, PropertySetConfig
                FROM OmniProcess
                WHERE Id = :ipId AND OmniProcessType = 'Integration Procedure'
                LIMIT 1
            ];
            
            if (!records.isEmpty()) {
                OmniProcess ip = records[0];
                String propertySetConfig = ip.PropertySetConfig;
                
                if (String.isNotBlank(propertySetConfig)) {
                    Map<String, Object> config = (Map<String, Object>)JSON.deserializeUntyped(propertySetConfig);
                    parseIPElements(config, uses);
                }
            }
            
            // Find components that reference this Integration Procedure
            findUsedByComponents(ipId, usedBy);
            
        } catch (Exception e) {
            System.debug('Error parsing Integration Procedure dependencies: ' + e.getMessage());
        }
        
        dependencies.put('uses', uses);
        dependencies.put('usedBy', usedBy);
        return dependencies;
    }
    
    private static void parseIPElements(Map<String, Object> config, List<String> uses) {
        // Look for DataRaptor Extract actions
        if (config.containsKey('elementType') && config.get('elementType') == 'DataRaptor Extract Action') {
            String drBundle = (String)config.get('bundle');
            if (String.isNotBlank(drBundle)) {
                uses.add('DataRaptor Extract: ' + drBundle);
            }
        }
        
        // Look for DataRaptor Transform actions
        if (config.containsKey('elementType') && config.get('elementType') == 'DataRaptor Transform Action') {
            String drBundle = (String)config.get('bundle');
            if (String.isNotBlank(drBundle)) {
                uses.add('DataRaptor Transform: ' + drBundle);
            }
        }
        
        // Look for DataRaptor Load actions
        if (config.containsKey('elementType') && config.get('elementType') == 'DataRaptor Load Action') {
            String drBundle = (String)config.get('bundle');
            if (String.isNotBlank(drBundle)) {
                uses.add('DataRaptor Load: ' + drBundle);
            }
        }
        
        // Look for Remote Action calls
        if (config.containsKey('elementType') && 
            (config.get('elementType') == 'Remote Action' || config.get('elementType') == 'Apex Remote Action')) {
            String apexClass = (String)config.get('remoteClass');
            if (String.isNotBlank(apexClass)) {
                uses.add('Apex Class: ' + apexClass);
            }
        }
        
        // Look for nested Integration Procedure calls
        if (config.containsKey('elementType') && config.get('elementType') == 'Integration Procedure Action') {
            String nestedIP = (String)config.get('integrationProcedureKey');
            if (String.isNotBlank(nestedIP)) {
                uses.add('Integration Procedure: ' + nestedIP);
            }
        }
        
        // Look for HTTP Action (REST calls)
        if (config.containsKey('elementType') && config.get('elementType') == 'HTTP Action') {
            String httpMethod = (String)config.get('httpMethod');
            String httpPath = (String)config.get('path');
            if (String.isNotBlank(httpPath)) {
                uses.add('REST Callout: ' + httpMethod + ' ' + httpPath);
            }
        }
        
        // Recursively check child elements
        if (config.containsKey('childElements') && config.get('childElements') instanceof List<Object>) {
            List<Object> children = (List<Object>)config.get('childElements');
            for (Object child : children) {
                if (child instanceof Map<String, Object>) {
                    parseIPElements((Map<String, Object>)child, uses);
                }
            }
        }
        
        // Check elements in responseJSONPath
        if (config.containsKey('responseJSONPath') && config.get('responseJSONPath') instanceof Map<String, Object>) {
            Map<String, Object> responseMap = (Map<String, Object>)config.get('responseJSONPath');
            for (String key : responseMap.keySet()) {
                Object value = responseMap.get(key);
                if (value instanceof Map<String, Object>) {
                    parseIPElements((Map<String, Object>)value, uses);
                }
            }
        }
    }
    
    private static void findUsedByComponents(String ipId, List<String> usedBy) {
        try {
            // Check OmniScripts that call this Integration Procedure
            List<OmniProcess> omniscripts = [
                SELECT Id, Name, PropertySetConfig
                FROM OmniProcess
                WHERE IsActive = true AND OmniProcessType = 'OmniScript'
                LIMIT 1000
            ];
            
            for (OmniProcess os : omniscripts) {
                String propertySetConfig = os.PropertySetConfig;
                if (String.isNotBlank(propertySetConfig) && propertySetConfig.contains(ipId)) {
                    usedBy.add('OmniScript: ' + os.Name);
                }
            }
            
            // Check other Integration Procedures that call this one
            List<OmniProcess> otherIPs = [
                SELECT Id, Name, PropertySetConfig
                FROM OmniProcess
                WHERE Id != :ipId AND IsActive = true AND OmniProcessType = 'Integration Procedure'
                LIMIT 1000
            ];
            
            for (OmniProcess otherIP : otherIPs) {
                String propertySetConfig = otherIP.PropertySetConfig;
                if (String.isNotBlank(propertySetConfig) && propertySetConfig.contains(ipId)) {
                    usedBy.add('Integration Procedure: ' + otherIP.Name);
                }
            }
            
            // Only show manual check reminder if no dependencies were found
            if (usedBy.isEmpty()) {
                usedBy.add('No dependencies detected - this Integration Procedure may be used in FlexCards or Experience Sites');
            }
            
        } catch (Exception e) {
            System.debug('Error finding Integration Procedure references: ' + e.getMessage());
        }
    }
}
