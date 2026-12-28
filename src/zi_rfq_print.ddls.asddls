@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface for rfq print'
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define root view entity ZI_RFQ_PRINT 
  as select from I_Requestforquotation_Api01 as Header
  composition [0..*] of ZI_RFQ_PRINT_ITM as _Items
{
  key Header.RequestForQuotation,

      cast( Header.CreationDate as abap.dats ) as CreationDate,
      cast( Header.LatestRegistrationDate as abap.dats )  as DeadDate,
      
      Header.DocumentCurrency as Currency,

      
      _Items
}
