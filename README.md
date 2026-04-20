# Component Analyzer - Complete Package

Complete Salesforce Lightning Web Component application for analyzing and tracking OmniStudio components.

## ✨ Features

- **Clickable Statistics Cards** - Click any card to filter components by type
- **Professional Color Scheme** - Modern, corporate-friendly design
- **Component Discovery** - Automatically finds all OmniScripts, DataRaptors, Integration Procedures, FlexCards, LWCs, and Flows
- **Search & Filter** - Powerful search and filtering capabilities
- **Dependency Analysis** - View what each component uses and what uses it
- **Export to CSV** - Download complete inventory for reporting
- **Governor Limit Safe** - Bulkified queries to avoid SOQL limits

## 📦 What's Included

### Apex Classes (4)
- `ComponentAnalyzerController.cls` - Main controller with bulkified queries
- `OmniScriptDependencyParser.cls` - Parses OmniScript dependencies
- `IntegrationProcedureDependencyParser.cls` - Parses Integration Procedure dependencies
- `DataRaptorDependencyParser.cls` - Parses DataRaptor dependencies

### Lightning Web Component (1)
- `componentAnalyzer` - Complete UI with clickable cards, search, filter, and export

### Custom Tab (1)
- `Component_Analyzer` - Pre-configured tab for easy access

## 🚀 Deployment Instructions

### Prerequisites
- Salesforce CLI installed
- Authenticated to your org

### Deploy via SFDX

```bash
# 1. Extract the package
cd ~/Desktop
unzip component-analyzer-complete.zip
cd component-analyzer-complete

# 2. Authenticate to your org (if not already)
sf org login web --alias YOUR_ORG_ALIAS

# 3. Deploy everything
sf project deploy start --source-dir force-app --target-org YOUR_ORG_ALIAS
```

### Add Tab to App

1. **Setup → App Manager**
2. **Edit** your Lightning App
3. Click **Navigation Items**
4. Add **"Component Analyzer"** to Selected Items
5. **Save**

### Open the App

1. Click the **App Launcher** (waffle icon)
2. Select your app
3. Click **Component Analyzer** tab
4. Wait 10-30 seconds for initial load

## 🎯 How to Use

### Statistics Cards (Clickable!)
- Click any card to filter components by that type
- Active card shows checkmark (✓) and highlights
- Click again to show all components

### Search
- Type in search box to filter by name, type, or description
- Search works across all component types

### Filter Buttons
- Click any button below the search to filter
- Active filter button highlights in blue

### Component Details
- Click any component in the list to see full details
- View dependencies (what it uses and what uses it)
- See metadata like last modified date and user

### Export
- Click "Export to CSV" to download inventory
- Opens in Excel or Google Sheets
- Includes all visible (filtered) components

## 🎨 Professional Color Scheme

- 🔵 **OmniScripts** - Salesforce Blue (#0176d3)
- 🟢 **DataRaptors** - Professional Green (#2e844a)
- 🟣 **Integration Procedures** - Modern Purple (#5867e8)
- 🟠 **FlexCards** - Professional Orange (#e9722e)
- 🔷 **LWCs** - Teal (#00a1e0)
- 💜 **Flows** - Deep Purple (#8a53a8)

## ✅ Verified Working On

- Industry Cloud orgs with standard OmniStudio objects
- Orgs using:
  - `OmniProcess` (for OmniScripts and Integration Procedures)
  - `OmniDataTransform` (for DataRaptors)
  - `OmniUiCard` (for FlexCards)
  - `FlowDefinitionView` (for Flows)

## 🔧 Technical Details

### Object Schema Used
- Uses base OmniStudio objects (no namespace prefix)
- Queries are bulkified to avoid governor limits
- Handles 100+ components per type without issues

### Permissions Required
- Read access to:
  - OmniProcess
  - OmniDataTransform
  - OmniUiCard
  - FlowDefinitionView
  - User (for LastModifiedBy names)

## 🆘 Troubleshooting

**Components not loading?**
- Check you have Read permissions on OmniStudio objects
- Wait 30 seconds for initial load
- Refresh the page (Ctrl+Shift+R)

**Too many SOQL queries error?**
- This should not happen with the bulkified version
- If it does, contact support

**Missing FlexCards/OmniScripts?**
- Ensure components are Active
- Check you have access to view them
- Try filtering by that specific type

## 📊 What You'll See

Based on your org, you should see:
- All active OmniScripts with Type/SubType/Language
- All DataRaptors with Input/Output types
- All Integration Procedures with Type/SubType
- All FlexCards (active and inactive)
- All Lightning Web Components
- All Flows (active versions)

## 🎉 Success!

Once deployed, you'll have a professional component inventory tool that:
- ✅ Displays all your OmniStudio components
- ✅ Allows one-click filtering by clicking stat cards
- ✅ Provides search and advanced filtering
- ✅ Shows component dependencies
- ✅ Exports to CSV for reporting
- ✅ Looks great with professional colors

Enjoy tracking your components! 🚀

---

**Version:** 1.0.0  
**Last Updated:** February 2026  
**Salesforce API Version:** 60.0
