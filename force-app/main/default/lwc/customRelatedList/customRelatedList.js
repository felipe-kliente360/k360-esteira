import { LightningElement, api, track } from 'lwc';
import getRelatedRecords from "@salesforce/apex/CustomRelatedListController.getRelatedRecords";

export default class CustomRelatedList extends LightningElement {

  @api recordId;
  @api iconName;
  @api relatedListTitle;
  @api targetObjectApiName;
  @api fieldsToQuery;
  @api columnsSize;
  @api leadRelationshipField;
  @api campaignRelationshipField;

  columnSizeMap = {};
  showLoading = true;
  @track data = [];
  @track columns = [];
  maxCellheight = 400; // in (px)
  maxTableHeight = 70; // in (vh)
  cellScrollbarWidth = 9; // in (px)

  connectedCallback() {
    this.getRecordsList();
  }

  renderedCallback() {
      //if (!this.styleAdded) this.loadStyle();
  }

  loadStyle() {
      let e = this.template.querySelector(".related-list-style-div");
      if (e) {
        let x = "<style>";
        // Scrollable cell styles
        x += ".related-list-body tbody td span {  max-height: " + this.maxCellheight + "px !important;  overflow-y: auto !important;  white-space: normal !important;  word-wrap: break-word !important;}";
        // Scrollable table styles
        x += ".related-list-body div.slds-scrollable_y { max-height: "+ this.maxTableHeight +"vh !important; }";
        // Scroll bar styles (only for cell scroll)
        x += ".related-list-body tbody td span::-webkit-scrollbar { width: " + this.cellScrollbarWidth + "px; height: " + this.cellScrollbarWidth + "px; }.related-list-body tbody td span::-webkit-scrollbar-track {border: 1px solid rgb(196, 196, 196);border-radius: 10px;}.related-list-body tbody td span::-webkit-scrollbar-thumb {background: #949494;border-radius: 10px;}";
        // For accurate calculation of row numbers
        x += ".related-list-body table > tbody > tr.slds-hint-parent { counter-increment: row-number1; } .related-list-body .slds-table .slds-row-number:after { content: counter(row-number1); }";
        // To disable row hover
        x += ".related-list-body tr:hover > * { background-color: #fff !important; }";
        x += "</style>";
        e.innerHTML = x;
        this.styleAdded = true;
      }
  }

  getRecordsList(){
    getRelatedRecords({
      recordId:this.recordId,
      targetObjectApiName: this.targetObjectApiName,
      leadRelationshipField: this.leadRelationshipField,
      campaignRelationshipField: this.campaignRelationshipField,
      queryfields: this.fieldsToQuery

    }).then(result => {
      if(result){
        this.data = result.data;
        const columnResult = result.columns;
        //columnsSize
        const fieldList = this.fieldsToQuery.split(",");
        const sizeList = this.columnsSize.split(",");

        for (const index in fieldList) {
          this.columnSizeMap[fieldList[index]] = sizeList[index];
        }

        const rawColumns =[];
        result.columns.forEach(col => {
          rawColumns.push({
            label:col.label,
            fieldName:col.fieldName,
            type: this.getType(col.type),
            initialWidth: Number(this.columnSizeMap[col.fieldName]),
            sortable:true,
            wrapText: true
          });
        });

        this.columns = rawColumns;
        this.showLoading = false

      }
    }).catch(error => {
      console.log("Error while getting values from class", error);
    });
  }

  getType(type){
    if (type === "STRING" || type === "TEXTAREA") {
      return 'text';
    } else {
      return type;
    }
  }

  handleSort(event) {
    this.forceRefresh = true;
    this.sortedBy = event.detail.fieldName;
    this.sortDirection = event.detail.sortDirection;
  }

  get sortBy() {
    let x = this.noteObjectApiName + ".";
    let z = this.dataTableColumnsMap ? this.dataTableColumnsMap[this.sortedBy] : null;
    x = z && z.type === "url" ? x + z.typeAttributes.label.fieldName : x + this.sortedBy;
    let y = this.sortDirection === "asc" ? x : "-" + x;
    return [y];
  }

  get recordCount() {
    return this.data ? this.data.length : 0;
  }

  get showListMeta() {
    return this.recordCount > 1;
  }

  get recordCountMeta() {
    return this.data ? this.data.length : 0;
  }

}