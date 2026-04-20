public with sharing class DataRaptorDependencyParser {
    
    public static Map<String, List<String>> parseDependencies(String dataRaptorId) {
        Map<String, List<String>> dependencies = new Map<String, List<String>>();
        List<String> uses = new List<String>();
        List<String> usedBy = new List<String>();
        
        try {
            // Get the DataRaptor record
            List<OmniDataTransform> records = [
                SELECT Id, Name, Type
                FROM OmniDataTransform
                WHERE Id = :dataRaptorId
                LIMIT 1
            ];
            
            if (!records.isEmpty()) {
                OmniDataTransform dr = records[0];
                String drName = dr.Name;
                String drType = dr.Type;
                
                // DataRaptors typically reference objects
                uses.add('Queries/Updates Salesforce Objects');
            }
            
            // Find components that reference this DataRaptor
            findUsedByComponents(dataRaptorId, usedBy);
            
        } catch (Exception e) {
            System.debug('Error parsing DataRaptor dependencies: ' + e.getMessage());
        }
        
        dependencies.put('uses', uses);
        dependencies.put('usedBy', usedBy);
        return dependencies;
    }
    
    private static void findUsedByComponents(String dataRaptorId, List<String> usedBy) {
        try {
            // Get DataRaptor name to search for it in other components
            List<OmniDataTransform> drRecords = [
                SELECT Id, Name 
                FROM OmniDataTransform 
                WHERE Id = :dataRaptorId
                LIMIT 1
            ];
            
            if (drRecords.isEmpty()) {
                return;
            }
            
            String drName = drRecords[0].Name;
            
            // Check Integration Procedures
            List<OmniProcess> ips = [
                SELECT Id, Name, PropertySetConfig
                FROM OmniProcess
                WHERE IsActive = true AND OmniProcessType = 'Integration Procedure'
                LIMIT 1000
            ];
            
            for (OmniProcess ip : ips) {
                String propertySetConfig = ip.PropertySetConfig;
                if (String.isNotBlank(propertySetConfig) && 
                    (propertySetConfig.contains(dataRaptorId) || propertySetConfig.contains(drName))) {
                    usedBy.add('Integration Procedure: ' + ip.Name);
                }
            }
            
            // Check OmniScripts
            List<OmniProcess> omniscripts = [
                SELECT Id, Name, PropertySetConfig
                FROM OmniProcess
                WHERE IsActive = true AND OmniProcessType = 'OmniScript'
                LIMIT 1000
            ];
            
            for (OmniProcess os : omniscripts) {
                String propertySetConfig = os.PropertySetConfig;
                if (String.isNotBlank(propertySetConfig) && 
                    (propertySetConfig.contains(dataRaptorId) || propertySetConfig.contains(drName))) {
                    usedBy.add('OmniScript: ' + os.Name);
                }
            }
            
            // Only show manual check reminder if no dependencies were found
            if (usedBy.isEmpty()) {
                usedBy.add('No dependencies detected - this DataRaptor may be unused or used in custom code');
            }
            
        } catch (Exception e) {
            System.debug('Error finding DataRaptor references: ' + e.getMessage());
        }
    }
}
