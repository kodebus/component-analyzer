import { LightningElement, track } from 'lwc';
import getOmniScripts from '@salesforce/apex/ComponentAnalyzerController.getOmniScripts';
import getDataRaptors from '@salesforce/apex/ComponentAnalyzerController.getDataRaptors';
import getIntegrationProcedures from '@salesforce/apex/ComponentAnalyzerController.getIntegrationProcedures';
import getFlexCards from '@salesforce/apex/ComponentAnalyzerController.getFlexCards';
import getLightningWebComponents from '@salesforce/apex/ComponentAnalyzerController.getLightningWebComponents';
import getFlows from '@salesforce/apex/ComponentAnalyzerController.getFlows';
import getNetworks from '@salesforce/apex/ComponentAnalyzerController.getNetworks';
import getComponentDependencies from '@salesforce/apex/ComponentAnalyzerController.getComponentDependencies';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ComponentAnalyzer extends LightningElement {
    @track selectedTab = 'overview';
    @track isLoading = false;
    @track components = {
        omniscripts: [],
        dataraptors: [],
        integrationProcedures: [],
        flexcards: [],
        lwc: [],
        flows: [],
        networks: []
    };
    @track selectedComponent = null;
    @track dependencies = null;
    @track searchTerm = '';
    @track filterType = 'all';
    @track currentPage = 1;
    @track itemsPerPage = 25;

    // Component type options for filter
    get componentTypeOptions() {
        return [
            { label: 'All Components', value: 'all' },
            { label: 'OmniScripts', value: 'omniscripts' },
            { label: 'DataRaptors', value: 'dataraptors' },
            { label: 'Integration Procedures', value: 'integrationProcedures' },
            { label: 'FlexCards', value: 'flexcards' },
            { label: 'Lightning Web Components', value: 'lwc' },
            { label: 'Flows', value: 'flows' },
            { label: 'Experience Sites', value: 'networks' }
        ];
    }

    // Items per page options
    get itemsPerPageOptions() {
        return [
            { label: '10', value: 10, class: this.itemsPerPage === 10 ? 'active' : '' },
            { label: '25', value: 25, class: this.itemsPerPage === 25 ? 'active' : '' },
            { label: '50', value: 50, class: this.itemsPerPage === 50 ? 'active' : '' },
            { label: '100', value: 100, class: this.itemsPerPage === 100 ? 'active' : '' }
        ];
    }

    // Computed classes for stat cards (adds 'active' class when filtered)
    get omniscriptCardClass() {
        return this.filterType === 'omniscripts' ? 'stat-card omniscript active' : 'stat-card omniscript';
    }
    
    get dataraptorsCardClass() {
        return this.filterType === 'dataraptors' ? 'stat-card dataraptors active' : 'stat-card dataraptors';
    }
    
    get integrationCardClass() {
        return this.filterType === 'integrationProcedures' ? 'stat-card integration active' : 'stat-card integration';
    }
    
    get flexcardsCardClass() {
        return this.filterType === 'flexcards' ? 'stat-card flexcards active' : 'stat-card flexcards';
    }
    
    get lwcCardClass() {
        return this.filterType === 'lwc' ? 'stat-card lwc active' : 'stat-card lwc';
    }
    
    get flowsCardClass() {
        return this.filterType === 'flows' ? 'stat-card flows active' : 'stat-card flows';
    }

    get networksCardClass() {
        return this.filterType === 'networks' ? 'stat-card networks active' : 'stat-card networks';
    }

    // Computed classes for filter buttons
    get allFilterClass() {
        return this.filterType === 'all' ? 'filter-btn active' : 'filter-btn';
    }
    
    get omniscriptsFilterClass() {
        return this.filterType === 'omniscripts' ? 'filter-btn active' : 'filter-btn';
    }
    
    get dataraptorsFilterClass() {
        return this.filterType === 'dataraptors' ? 'filter-btn active' : 'filter-btn';
    }
    
    get integrationFilterClass() {
        return this.filterType === 'integrationProcedures' ? 'filter-btn active' : 'filter-btn';
    }
    
    get flexcardsFilterClass() {
        return this.filterType === 'flexcards' ? 'filter-btn active' : 'filter-btn';
    }
    
    get lwcFilterClass() {
        return this.filterType === 'lwc' ? 'filter-btn active' : 'filter-btn';
    }
    
    get flowsFilterClass() {
        return this.filterType === 'flows' ? 'filter-btn active' : 'filter-btn';
    }

    get networksFilterClass() {
        return this.filterType === 'networks' ? 'filter-btn active' : 'filter-btn';
    }

    // Computed property for filtered components (all results)
    get filteredComponents() {
        let allComponents = [];
        
        // Combine all component types with type identifier
        if (this.filterType === 'all' || this.filterType === 'omniscripts') {
            allComponents = [...allComponents, ...this.components.omniscripts.map(c => ({
                ...c, 
                componentType: 'OmniScript',
                typeClass: 'component-type type-omniscript',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }
        if (this.filterType === 'all' || this.filterType === 'dataraptors') {
            allComponents = [...allComponents, ...this.components.dataraptors.map(c => ({
                ...c, 
                componentType: 'DataRaptor',
                typeClass: 'component-type type-dataraptors',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }
        if (this.filterType === 'all' || this.filterType === 'integrationProcedures') {
            allComponents = [...allComponents, ...this.components.integrationProcedures.map(c => ({
                ...c, 
                componentType: 'Integration Procedure',
                typeClass: 'component-type type-integration',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }
        if (this.filterType === 'all' || this.filterType === 'flexcards') {
            allComponents = [...allComponents, ...this.components.flexcards.map(c => ({
                ...c, 
                componentType: 'FlexCard',
                typeClass: 'component-type type-flexcards',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }
        if (this.filterType === 'all' || this.filterType === 'lwc') {
            allComponents = [...allComponents, ...this.components.lwc.map(c => ({
                ...c, 
                componentType: 'Lightning Web Component',
                typeClass: 'component-type type-lwc',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }
        if (this.filterType === 'all' || this.filterType === 'flows') {
            allComponents = [...allComponents, ...this.components.flows.map(c => ({
                ...c, 
                componentType: 'Flow',
                typeClass: 'component-type type-flows',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }
        if (this.filterType === 'all' || this.filterType === 'networks') {
            allComponents = [...allComponents, ...this.components.networks.map(c => ({
                ...c, 
                componentType: 'Experience Site',
                typeClass: 'component-type type-networks',
                isSelected: this.selectedComponent && this.selectedComponent.id === c.id
            }))];
        }

        // Apply search filter
        if (this.searchTerm) {
            const searchLower = this.searchTerm.toLowerCase();
            allComponents = allComponents.filter(c => 
                c.name?.toLowerCase().includes(searchLower) ||
                c.type?.toLowerCase().includes(searchLower) ||
                c.description?.toLowerCase().includes(searchLower) ||
                c.componentType?.toLowerCase().includes(searchLower)
            );
        }

        return allComponents;
    }

    // Paginated components (only current page)
    get paginatedComponents() {
        const filtered = this.filteredComponents;
        const start = (this.currentPage - 1) * this.itemsPerPage;
        const end = start + this.itemsPerPage;
        return filtered.slice(start, end);
    }

    // Total pages
    get totalPages() {
        return Math.ceil(this.filteredComponents.length / this.itemsPerPage);
    }

    // Total filtered count
    get totalFilteredCount() {
        return this.filteredComponents.length;
    }

    // Showing range text
    get showingRangeText() {
        if (this.totalFilteredCount === 0) return 'No components';
        const start = (this.currentPage - 1) * this.itemsPerPage + 1;
        const end = Math.min(this.currentPage * this.itemsPerPage, this.totalFilteredCount);
        return `Showing ${start}-${end} of ${this.totalFilteredCount}`;
    }

    // Has previous page
    get hasPreviousPage() {
        return this.currentPage > 1;
    }

    // Has next page
    get hasNextPage() {
        return this.currentPage < this.totalPages;
    }

    // Disabled states for buttons
    get previousDisabled() {
        return !this.hasPreviousPage;
    }

    get nextDisabled() {
        return !this.hasNextPage;
    }

    // Page numbers for display (smart pagination)
    get pageNumbers() {
        const pages = [];
        const total = this.totalPages;
        const current = this.currentPage;

        if (total <= 7) {
            // Show all pages
            for (let i = 1; i <= total; i++) {
                pages.push({ number: i, isCurrent: i === current });
            }
        } else {
            // Smart pagination: 1 ... 4 5 6 ... 10
            pages.push({ number: 1, isCurrent: current === 1 });
            
            if (current > 3) {
                pages.push({ isEllipsis: true });
            }
            
            const start = Math.max(2, current - 1);
            const end = Math.min(total - 1, current + 1);
            
            for (let i = start; i <= end; i++) {
                pages.push({ number: i, isCurrent: i === current });
            }
            
            if (current < total - 2) {
                pages.push({ isEllipsis: true });
            }
            
            pages.push({ number: total, isCurrent: current === total });
        }

        return pages;
    }

    // Statistics
    get omniscriptsCount() {
        return this.components.omniscripts.length;
    }

    get dataraptorsCount() {
        return this.components.dataraptors.length;
    }

    get integrationProceduresCount() {
        return this.components.integrationProcedures.length;
    }

    get flexcardsCount() {
        return this.components.flexcards.length;
    }

    get lwcCount() {
        return this.components.lwc.length;
    }

    get flowsCount() {
        return this.components.flows.length;
    }

    get networksCount() {
        return this.components.networks.length;
    }

    connectedCallback() {
        this.loadAllComponents();
    }

    async loadAllComponents() {
        this.isLoading = true;
        this.error = null;

        try {
            const [omniscripts, dataraptors, ips, flexcards, lwc, flows, networks] = await Promise.all([
                getOmniScripts(),
                getDataRaptors(),
                getIntegrationProcedures(),
                getFlexCards(),
                getLightningWebComponents(),
                getFlows(),
                getNetworks()
            ]);

            this.components = {
                omniscripts: omniscripts || [],
                dataraptors: dataraptors || [],
                integrationProcedures: ips || [],
                flexcards: flexcards || [],
                lwc: lwc || [],
                flows: flows || [],
                networks: networks || []
            };
        } catch (error) {
            this.error = 'Failed to load components: ' + (error.body?.message || error.message);
            this.showToast('Error', this.error, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    handleSearch(event) {
        this.searchTerm = event.target.value;
        this.currentPage = 1; // Reset to first page on search
    }

    handleFilterChange(event) {
        this.filterType = event.target.dataset.value || event.target.value;
        this.selectedComponent = null;
        this.currentPage = 1; // Reset to first page on filter
    }

    handleItemsPerPageChange(event) {
        this.itemsPerPage = parseInt(event.target.dataset.value);
        this.currentPage = 1; // Reset to first page
    }

    handlePreviousPage() {
        if (this.hasPreviousPage) {
            this.currentPage--;
            this.scrollToTop();
        }
    }

    handleNextPage() {
        if (this.hasNextPage) {
            this.currentPage++;
            this.scrollToTop();
        }
    }

    handlePageClick(event) {
        const pageNumber = parseInt(event.target.dataset.page);
        if (pageNumber && pageNumber !== this.currentPage) {
            this.currentPage = pageNumber;
            this.scrollToTop();
        }
    }

    scrollToTop() {
        const componentsSection = this.template.querySelector('.components-section');
        if (componentsSection) {
            componentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    }

    // NEW: Handle stat card clicks
    handleStatCardClick(event) {
        const cardType = event.currentTarget.dataset.type;
        
        // Toggle filter - if clicking the same card, show all
        if (this.filterType === cardType) {
            this.filterType = 'all';
        } else {
            this.filterType = cardType;
        }
        
        this.selectedComponent = null;
        
        // Scroll to components section
        const componentsSection = this.template.querySelector('.components-section');
        if (componentsSection) {
            componentsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    }

    async handleComponentClick(event) {
        const componentId = event.currentTarget.dataset.id;
        const componentType = event.currentTarget.dataset.type;
        
        // Find the selected component
        let component = null;
        const allComponents = [
            ...this.components.omniscripts,
            ...this.components.dataraptors,
            ...this.components.integrationProcedures,
            ...this.components.flexcards,
            ...this.components.lwc,
            ...this.components.flows
        ];
        
        component = allComponents.find(c => c.id === componentId);
        
        if (component) {
            this.selectedComponent = {...component, componentType};
            
            // Load dependencies
            try {
                this.dependencies = await getComponentDependencies({
                    componentId: componentId,
                    componentType: componentType
                });
            } catch (error) {
                console.error('Error loading dependencies:', error);
                this.dependencies = { uses: [], usedBy: [] };
            }
        }
    }

    closeDetails() {
        this.selectedComponent = null;
        this.dependencies = null;
    }

    exportToCSV() {
        try {
            let csv = 'Name,Type,SubType,Language,Status,Description,Last Modified,Last Modified By\n';
            
            const allComponents = this.filteredComponents;
            
            allComponents.forEach(component => {
                const row = [
                    this.escapeCsvValue(component.name || ''),
                    this.escapeCsvValue(component.componentType || ''),
                    this.escapeCsvValue(component.subType || ''),
                    this.escapeCsvValue(component.language || ''),
                    this.escapeCsvValue(component.status || ''),
                    this.escapeCsvValue(component.description || ''),
                    this.escapeCsvValue(component.lastModified || ''),
                    this.escapeCsvValue(component.lastModifiedBy || '')
                ];
                csv += row.join(',') + '\n';
            });

            // Use data URI instead of Blob for Lightning Web Security compatibility
            const encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
            const link = document.createElement('a');
            link.setAttribute('href', encodedUri);
            link.setAttribute('download', `component-inventory-${new Date().toISOString().split('T')[0]}.csv`);
            link.style.visibility = 'hidden';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);

            this.showToast('Success', 'Component inventory exported successfully', 'success');
        } catch (error) {
            this.showToast('Error', 'Failed to export: ' + error.message, 'error');
            console.error('Export error:', error);
        }
    }

    escapeCsvValue(value) {
        if (value === null || value === undefined) return '';
        const stringValue = String(value);
        // Escape quotes and wrap in quotes if contains comma, quote, or newline
        if (stringValue.includes(',') || stringValue.includes('"') || stringValue.includes('\n')) {
            return '"' + stringValue.replace(/"/g, '""') + '"';
        }
        return stringValue;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }

    // Helper to get CSS class for component type badge
    getComponentTypeClass(type) {
        const typeMap = {
            'OmniScript': 'type-omniscript',
            'DataRaptor': 'type-dataraptors',
            'Integration Procedure': 'type-integration',
            'FlexCard': 'type-flexcards',
            'Lightning Web Component': 'type-lwc',
            'Flow': 'type-flows'
        };
        return typeMap[type] || 'type-default';
    }
}
