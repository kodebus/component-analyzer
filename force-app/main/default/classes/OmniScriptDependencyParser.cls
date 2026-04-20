public with sharing class OmniScriptDependencyParser {
    
    public static Map<String, List<String>> parseDependencies(String omniscriptId) {
        Map<String, List<String>> dependencies = new Map<String, List<String>>();
        List<String> uses = new List<String>();
        List<String> usedBy = new List<String>();
        
        try {
            // Get the OmniScript record
            List<OmniProcess> records = [
                SELECT Id, Name, PropertySetConfig
                FROM OmniProcess
                WHERE Id = :omniscriptId AND OmniProcessType = 'OmniScript'
                LIMIT 1
            ];
            
            if (!records.isEmpty()) {
                OmniProcess omniscript = records[0];
                String propertySetConfig = omniscript.PropertySetConfig;
                
                if (String.isNotBlank(propertySetConfig)) {
                    Map<String, Object> config = (Map<String, Object>)JSON.deserializeUntyped(propertySetConfig);
                    parseOmniScriptElements(config, uses);
                }
            }
            
            // Find components that reference this OmniScript
            findUsedByComponents(omniscriptId, usedBy);
            
        } catch (Exception e) {
            System.debug('Error parsing OmniScript dependencies: ' + e.getMessage());
        }
        
        dependencies.put('uses', uses);
        dependencies.put('usedBy', usedBy);
        return dependencies;
    }
    
    private static void parseOmniScriptElements(Map<String, Object> config, List<String> uses) {
        // Look for Integration Procedure calls
        if (config.containsKey('bpType') && config.get('bpType') == 'Integration Procedure') {
            String ipName = (String)config.get('bpTarget');
            if (String.isNotBlank(ipName)) {
                uses.add('Integration Procedure: ' + ipName);
            }
        }
        
        // Look for DataRaptor references
        if (config.containsKey('bundle')) {
            String drBundle = (String)config.get('bundle');
            if (String.isNotBlank(drBundle)) {
                uses.add('DataRaptor: ' + drBundle);
            }
        }
        
        // Look for remote actions
        if (config.containsKey('remoteClass')) {
            String remoteClass = (String)config.get('remoteClass');
            if (String.isNotBlank(remoteClass)) {
                uses.add('Apex Class: ' + remoteClass);
            }
        }
        
        // Recursively check child elements
        if (config.containsKey('children') && config.get('children') instanceof List<Object>) {
            List<Object> children = (List<Object>)config.get('children');
            for (Object child : children) {
                if (child instanceof Map<String, Object>) {
                    parseOmniScriptElements((Map<String, Object>)child, uses);
                }
            }
        }
        
        // Check elements array
        if (config.containsKey('propSetMap') && config.get('propSetMap') instanceof Map<String, Object>) {
            Map<String, Object> propSetMap = (Map<String, Object>)config.get('propSetMap');
            if (propSetMap.containsKey('elements') && propSetMap.get('elements') instanceof List<Object>) {
                List<Object> elements = (List<Object>)propSetMap.get('elements');
                for (Object element : elements) {
                    if (element instanceof Map<String, Object>) {
                        parseOmniScriptElements((Map<String, Object>)element, uses);
                    }
                }
            }
        }
    }
    
    private static void findUsedByComponents(String omniscriptId, List<String> usedBy) {
        // Try to find actual references first
        // (Future enhancement: parse FlexCard JSON, check Lightning Pages, etc.)
        
        // Only show manual check reminders if no dependencies were found
        if (usedBy.isEmpty()) {
            usedBy.add('No automatic dependencies detected - check FlexCards and Experience Site pages manually');
        }
    }
}
