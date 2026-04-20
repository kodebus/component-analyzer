public with sharing class ComponentAnalyzerController {
    
    /**
     * Retrieves all OmniScripts from the org
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getOmniScripts() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            List<OmniProcess> omniscripts = [
                SELECT Id, Name, Type, SubType, Language, IsActive, 
                       Description, VersionNumber, PropertySetConfig,
                       LastModifiedDate, LastModifiedById
                FROM OmniProcess
                WHERE OmniProcessType = 'OmniScript'
                ORDER BY Name
            ];
            
            // Collect all unique User IDs
            Set<String> userIds = new Set<String>();
            for (OmniProcess os : omniscripts) {
                if (String.isNotBlank(os.LastModifiedById)) {
                    userIds.add(os.LastModifiedById);
                }
            }
            
            // Query all Users at once
            Map<Id, User> usersMap = new Map<Id, User>([
                SELECT Id, Name 
                FROM User 
                WHERE Id IN :userIds
            ]);
            
            for (OmniProcess os : omniscripts) {
                ComponentWrapper wrapper = new ComponentWrapper();
                wrapper.id = os.Id;
                wrapper.name = os.Name;
                wrapper.type = os.Type;
                wrapper.subType = os.SubType;
                wrapper.language = os.Language;
                wrapper.status = os.IsActive ? 'Active' : 'Inactive';
                wrapper.lastModified = os.LastModifiedDate != null ? os.LastModifiedDate.format('MM/dd/yyyy') : '';
                
                // Get LastModifiedBy name from map
                if (String.isNotBlank(os.LastModifiedById) && usersMap.containsKey(os.LastModifiedById)) {
                    wrapper.lastModifiedBy = usersMap.get(os.LastModifiedById).Name;
                } else {
                    wrapper.lastModifiedBy = 'Unknown';
                }
                
                wrapper.description = 'OmniScript: ' + os.Type + '/' + os.SubType + '/' + os.Language + ' v' + os.VersionNumber;
                wrapper.configuration = os.PropertySetConfig;
                
                components.add(wrapper);
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving OmniScripts: ' + e.getMessage());
        }
        
        return components;
    }
    
    /**
     * Retrieves all DataRaptors from the org
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getDataRaptors() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            List<OmniDataTransform> dataRaptors = [
                SELECT Id, Name, Type, InputType, OutputType, IsActive,
                       Description, VersionNumber,
                       LastModifiedDate, LastModifiedById
                FROM OmniDataTransform
                ORDER BY Name
            ];
            
            // Collect all unique User IDs
            Set<String> userIds = new Set<String>();
            for (OmniDataTransform dr : dataRaptors) {
                if (String.isNotBlank(dr.LastModifiedById)) {
                    userIds.add(dr.LastModifiedById);
                }
            }
            
            // Query all Users at once
            Map<Id, User> usersMap = new Map<Id, User>([
                SELECT Id, Name 
                FROM User 
                WHERE Id IN :userIds
            ]);
            
            for (OmniDataTransform dr : dataRaptors) {
                ComponentWrapper wrapper = new ComponentWrapper();
                wrapper.id = dr.Id;
                wrapper.name = dr.Name;
                wrapper.type = dr.Type;
                wrapper.status = dr.IsActive ? 'Active' : 'Inactive';
                wrapper.lastModified = dr.LastModifiedDate != null ? dr.LastModifiedDate.format('MM/dd/yyyy') : '';
                
                // Get LastModifiedBy name from map
                if (String.isNotBlank(dr.LastModifiedById) && usersMap.containsKey(dr.LastModifiedById)) {
                    wrapper.lastModifiedBy = usersMap.get(dr.LastModifiedById).Name;
                } else {
                    wrapper.lastModifiedBy = 'Unknown';
                }
                
                String inputType = dr.InputType;
                String outputType = dr.OutputType;
                wrapper.description = 'DataRaptor ' + dr.Type + 
                    (inputType != null ? ' (In: ' + inputType + ')' : '') +
                    (outputType != null ? ' (Out: ' + outputType + ')' : '') +
                    ' v' + dr.VersionNumber;
                
                components.add(wrapper);
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving DataRaptors: ' + e.getMessage());
        }
        
        return components;
    }
    
    /**
     * Retrieves all Integration Procedures from the org
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getIntegrationProcedures() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            List<OmniProcess> ips = [
                SELECT Id, Name, Type, SubType, IsActive,
                       Description, VersionNumber, PropertySetConfig,
                       LastModifiedDate, LastModifiedById
                FROM OmniProcess
                WHERE OmniProcessType = 'Integration Procedure'
                ORDER BY Name
            ];
            
            // Collect all unique User IDs
            Set<String> userIds = new Set<String>();
            for (OmniProcess ip : ips) {
                if (String.isNotBlank(ip.LastModifiedById)) {
                    userIds.add(ip.LastModifiedById);
                }
            }
            
            // Query all Users at once
            Map<Id, User> usersMap = new Map<Id, User>([
                SELECT Id, Name 
                FROM User 
                WHERE Id IN :userIds
            ]);
            
            for (OmniProcess ip : ips) {
                ComponentWrapper wrapper = new ComponentWrapper();
                wrapper.id = ip.Id;
                wrapper.name = ip.Name;
                wrapper.type = ip.Type;
                wrapper.subType = ip.SubType;
                wrapper.status = ip.IsActive ? 'Active' : 'Inactive';
                wrapper.lastModified = ip.LastModifiedDate != null ? ip.LastModifiedDate.format('MM/dd/yyyy') : '';
                
                // Get LastModifiedBy name from map
                if (String.isNotBlank(ip.LastModifiedById) && usersMap.containsKey(ip.LastModifiedById)) {
                    wrapper.lastModifiedBy = usersMap.get(ip.LastModifiedById).Name;
                } else {
                    wrapper.lastModifiedBy = 'Unknown';
                }
                
                wrapper.description = 'Integration Procedure: ' + ip.Type + '/' + ip.SubType + ' v' + ip.VersionNumber;
                wrapper.configuration = ip.PropertySetConfig;
                
                components.add(wrapper);
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving Integration Procedures: ' + e.getMessage());
        }
        
        return components;
    }
    
    /**
     * Retrieves all FlexCards from the org
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getFlexCards() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            List<OmniUiCard> flexCards = [
                SELECT Id, Name, IsActive,
                       LastModifiedDate, LastModifiedById
                FROM OmniUiCard
                ORDER BY Name
            ];
            
            // Collect all unique User IDs
            Set<String> userIds = new Set<String>();
            for (OmniUiCard fc : flexCards) {
                if (String.isNotBlank(fc.LastModifiedById)) {
                    userIds.add(fc.LastModifiedById);
                }
            }
            
            // Query all Users at once
            Map<Id, User> usersMap = new Map<Id, User>([
                SELECT Id, Name 
                FROM User 
                WHERE Id IN :userIds
            ]);
            
            for (OmniUiCard fc : flexCards) {
                ComponentWrapper wrapper = new ComponentWrapper();
                wrapper.id = fc.Id;
                wrapper.name = fc.Name;
                wrapper.status = fc.IsActive ? 'Active' : 'Inactive';
                wrapper.lastModified = fc.LastModifiedDate != null ? fc.LastModifiedDate.format('MM/dd/yyyy') : '';
                
                // Get LastModifiedBy name from map
                if (String.isNotBlank(fc.LastModifiedById) && usersMap.containsKey(fc.LastModifiedById)) {
                    wrapper.lastModifiedBy = usersMap.get(fc.LastModifiedById).Name;
                } else {
                    wrapper.lastModifiedBy = 'Unknown';
                }
                
                wrapper.description = 'FlexCard';
                
                components.add(wrapper);
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving FlexCards: ' + e.getMessage());
        }
        
        return components;
    }
    
    /**
     * Retrieves Lightning Web Components using Metadata API
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getLightningWebComponents() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            // Use Metadata API REST endpoint to list LWC bundles
            String endpoint = URL.getOrgDomainUrl().toExternalForm() + 
                             '/services/data/v60.0/metadata/LightningComponentBundle';
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
            req.setHeader('Content-Type', 'application/json');
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('LWC Metadata API Status: ' + res.getStatusCode());
            System.debug('LWC Response: ' + res.getBody());
            
            if (res.getStatusCode() == 200) {
                // Parse the response
                List<Object> records = (List<Object>)JSON.deserializeUntyped(res.getBody());
                
                if (records != null && !records.isEmpty()) {
                    for (Object record : records) {
                        Map<String, Object> lwc = (Map<String, Object>)record;
                        ComponentWrapper wrapper = new ComponentWrapper();
                        wrapper.id = (String)lwc.get('fullName');
                        wrapper.name = (String)lwc.get('fullName');
                        wrapper.type = 'Lightning Web Component';
                        wrapper.status = 'Active';
                        wrapper.description = 'LWC Component';
                        
                        components.add(wrapper);
                    }
                    
                    System.debug('Found ' + components.size() + ' LWC components via Metadata API');
                } else {
                    System.debug('No LWC components in metadata response');
                }
            } else {
                System.debug('Metadata API failed. Status: ' + res.getStatusCode());
                System.debug('Error: ' + res.getBody());
            }
        } catch (Exception e) {
            System.debug('Error retrieving LWCs: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
        
        // If Metadata API doesn't work, return empty list with debug info
        if (components.isEmpty()) {
            System.debug('Unable to retrieve LWCs automatically.');
            System.debug('This org may have restricted API access.');
            System.debug('LWCs exist but cannot be queried programmatically.');
        }
        
        return components;
    }
    
    /**
     * Retrieves Networks (Experience Sites/Communities)
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getNetworks() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            List<Network> networks = [
                SELECT Id, Name, Status, UrlPathPrefix, Description
                FROM Network
                ORDER BY Name
            ];
            
            for (Network network : networks) {
                ComponentWrapper wrapper = new ComponentWrapper();
                wrapper.id = network.Id;
                wrapper.name = network.Name;
                wrapper.type = 'Experience Site';
                wrapper.status = network.Status;
                wrapper.description = network.Description != null ? network.Description : 
                                     'URL: /' + (network.UrlPathPrefix != null ? network.UrlPathPrefix : 'login');
                wrapper.subType = network.Status; // Store status in subType for display
                
                components.add(wrapper);
            }
            
            System.debug('Found ' + networks.size() + ' Networks/Experience Sites');
        } catch (Exception e) {
            System.debug('Error retrieving Networks: ' + e.getMessage());
        }
        
        return components;
    }
    
    /**
     * Retrieves Flows using FlowDefinitionView
     */
    @AuraEnabled(cacheable=false)
    public static List<ComponentWrapper> getFlows() {
        List<ComponentWrapper> components = new List<ComponentWrapper>();
        
        try {
            List<FlowDefinitionView> flows = [
                SELECT ApiName, Label, ProcessType, ActiveVersionId, LastModifiedDate
                FROM FlowDefinitionView
                ORDER BY Label
            ];
            
            for (FlowDefinitionView flow : flows) {
                ComponentWrapper wrapper = new ComponentWrapper();
                wrapper.id = flow.ActiveVersionId;
                wrapper.name = flow.Label;
                wrapper.type = flow.ProcessType;
                wrapper.status = flow.ActiveVersionId != null ? 'Active' : 'Inactive';
                wrapper.lastModified = flow.LastModifiedDate != null ? flow.LastModifiedDate.format('MM/dd/yyyy') : '';
                wrapper.description = 'Flow: ' + flow.ProcessType;
                
                components.add(wrapper);
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving Flows: ' + e.getMessage());
        }
        
        return components;
    }
    
    /**
     * Analyzes component dependencies
     */
    @AuraEnabled(cacheable=false)
    public static Map<String, List<String>> getComponentDependencies(String componentId, String componentType) {
        Map<String, List<String>> dependencies = new Map<String, List<String>>();
        dependencies.put('uses', new List<String>());
        dependencies.put('usedBy', new List<String>());
        
        try {
            if (componentType == 'OmniScript') {
                dependencies = OmniScriptDependencyParser.parseDependencies(componentId);
            } else if (componentType == 'Integration Procedure') {
                dependencies = IntegrationProcedureDependencyParser.parseDependencies(componentId);
            } else if (componentType == 'DataRaptor') {
                dependencies = DataRaptorDependencyParser.parseDependencies(componentId);
            }
        } catch (Exception e) {
            System.debug('Error parsing dependencies: ' + e.getMessage());
        }
        
        return dependencies;
    }
    
    /**
     * Wrapper class for component data
     */
    public class ComponentWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String type;
        @AuraEnabled public String subType;
        @AuraEnabled public String language;
        @AuraEnabled public String status;
        @AuraEnabled public String description;
        @AuraEnabled public String lastModified;
        @AuraEnabled public String lastModifiedBy;
        @AuraEnabled public String configuration;
    }
}
