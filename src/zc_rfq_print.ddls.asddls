@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for RFQ Print'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: {
  typeName: 'RFQ',
  typeNamePlural: 'RFQ',
  title: { type: #STANDARD, value: 'RequestForQuotation' }
}
define root view entity ZC_RFQ_PRINT
  provider contract transactional_query
  as projection on ZI_RFQ_PRINT
{
      @UI.facet: [{ id: 'DocInfo', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'Document Info', position: 10 }]
      
      @UI.lineItem:       [{ position: 10, label: 'Quotation No.' }]
      @UI.selectionField: [{ position: 10 }]
      @UI.identification: [{ position: 10, label: 'Quotation No.' }]
  key RequestForQuotation,

      @UI.lineItem:       [{ position: 30, label: 'Creation Date' }]
      @UI.identification: [{ position: 30, label: 'Creation Date' }]
       @UI.selectionField: [{ position: 20 }]
         @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: false }
      CreationDate,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_RFQ_PRINT_VE'
      virtual FileName  : abap.char( 50 ),

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_RFQ_PRINT_VE'
      @Semantics.mimeType: true
      virtual MimeType  : abap.char( 50 ),

      @UI.lineItem:       [{ position: 60, label: 'PDF Status' }]
      @UI.identification: [{ position: 60, label: 'PDF Status' }]
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_RFQ_PRINT_VE'
      virtual PdfStatus : abap.char( 255 ),

      @UI.lineItem: [{ position: 50, label: 'Preview PDF' }]
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_RFQ_PRINT_VE'
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      virtual Attachment : abap.rawstring( 0 )
}
