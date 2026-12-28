@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface for rfq print ITEM'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_RFQ_PRINT_ITM 
as select from I_RfqItem_Api01 as item
left outer join I_ProductDescription           as prod_desc on  item.Material = prod_desc.Product
                                                             and prod_desc.Language = $session.system_language
                                                             
association to parent ZI_RFQ_PRINT as _Header
on  $projection.RequestForQuotation = _Header.RequestForQuotation
{
    key item.RequestForQuotation ,
    key item.RequestForQuotationItem as Item,
    item.Material as Material,
    prod_desc.ProductDescription as MatDesc,
    item.MaterialGroup as MatGrp,
    item.OrderItemQtyToBaseQtyDnmntr as ScheduledQty,
    _Header
}
