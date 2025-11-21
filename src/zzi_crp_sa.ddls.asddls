

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View : Sales Area'

define view entity ZZI_CRP_SA
  as select from zcust_bp_stg_sa as _SalesAreaData
  
  association [0..1] to tvkot as _SalesOrgText
    on  _SalesOrgText.vkorg = _SalesAreaData.vkorg
    and _SalesOrgText.spras = 'E'  
    
  // Distribution Channel Text
  association [0..1] to tvtwt as _DistChannelText
    on  _DistChannelText.vtweg = _SalesAreaData.vtweg
    and _DistChannelText.spras = 'E'
    
  // Division Text
  association [0..1] to tspat as _DivisionText
    on  _DivisionText.spart = _SalesAreaData.spart
    and _DivisionText.spras = 'E'
    
  // Sales District Text
  association [0..1] to t171t as _SalesDistrictText
    on  _SalesDistrictText.bzirk = _SalesAreaData.bzirk
    and _SalesDistrictText.spras = 'E'
    
  // Customer Group Text
  association [0..1] to t151t as _CustomerGroupText
    on  _CustomerGroupText.kdgrp = _SalesAreaData.kdgrp
    and _CustomerGroupText.spras = 'E'
    
  // Sales Office Text
  association [0..1] to tvkbt as _SalesOfficeText
    on  _SalesOfficeText.vkbur = _SalesAreaData.vkbur
    and _SalesOfficeText.spras = 'E'
    
  // Currency Text
  association [0..1] to tcurt as _CurrencyText
    on  _CurrencyText.waers = _SalesAreaData.waers
    and _CurrencyText.spras = 'E'
  
  // Delivery Priority Text (LPRIO - từ domain)
  //association [0..1] to dd07t as _DeliveryPriorityText
    //on  _DeliveryPriorityText.domname    = 'LPRIO'
    //and _DeliveryPriorityText.ddlanguage = 'E'
    //and _DeliveryPriorityText.domvalue_l = _SalesAreaData.lprio
    //and _DeliveryPriorityText.as4local   = 'A'
 association [0..1] to tprit as _DeliveryPriorityText
  on  _DeliveryPriorityText.lprio = _SalesAreaData.lprio 
  and _DeliveryPriorityText.spras = 'E'
    
  // Delivering Plant Text
  association [0..1] to t001w as _PlantText
    on _PlantText.werks = _SalesAreaData.vwerk
    
  // Shipping Conditions Text
  association [0..1] to tvsbt as _ShippingCondText
      on  _ShippingCondText.vsbed = _SalesAreaData.vsbed
      and _ShippingCondText.spras = 'E'
    
  // Incoterms Text
  association [0..1] to tinct as _IncotermsText
    on  _IncotermsText.inco1 = _SalesAreaData.inco1
    and _IncotermsText.spras = 'E'
    
    
  association to parent ZZI_CRP_HEADER as _Header
    on $projection.ReqId = _Header.ReqId
{
  key req_id as ReqId,
  key vkorg as Vkorg,
  key vtweg as Vtweg,
  key spart as Spart,
  
      status as Status,
      // === ORDERS TAB ===
      bzirk     as Bzirk,           // Sales District
      kdgrp     as Kdgrp,           // Customer Group
      vkbur     as Vkbur,           // Sales Office
      awahr     as Awahr,           // Order Probability
      waers     as Waers,           // Currency
      kalks     as Kalks,           // Pricing Procedure
      ktgrd     as Ktgrd,           // Account Assignment Group
      
      // === SHIPPING TAB ===
      lprio     as Lprio,           // Delivery Priority
      vwerk     as Vwerk,           // Delivering Plant
      vsbed     as Vsbed,           // Shipping Conditions
      kztlf     as Kztlf,           // Partial Delivery
      
      // === BILLING TAB ===
      inco1     as Inco1,           // Incoterms
      inco2_l   as Inco2L,          // Incoterms Location
      //aland as Aland,
      // tatyp as Tatyp,
      //taxkd as Taxkd,
      created_by as CreatedBy,
      created_at as CreatedAt,
      changed_by as ChangedBy,
      changed_at as ChangedAt,
      
      _SalesAreaData.vkorg  as SaVkorg,
      concat_with_space(_SalesOrgText.vtext, 
                        concat(concat('(',_SalesAreaData.vkorg),')'), 1) as SaVkorgText,
                        
      _SalesAreaData.vtweg  as SaVtweg,
      concat_with_space(_DistChannelText.vtext, 
                        concat(concat('(',_SalesAreaData.vtweg),')'), 1) as SaVtwegText,
                        
      _SalesAreaData.spart  as SaSpart,
      concat_with_space(_DivisionText.vtext, 
                        concat(concat('(',_SalesAreaData.spart),')'), 1) as SaSpartText,
                        
      _SalesAreaData.bzirk  as SaBzirk,
      concat_with_space(_SalesDistrictText.bztxt, 
                        concat(concat('(',_SalesAreaData.bzirk),')'), 1) as SaBzirkText,
                        
      _SalesAreaData.kdgrp  as SaKdgrp,
      concat_with_space(_CustomerGroupText.ktext, 
                        concat(concat('(',_SalesAreaData.kdgrp),')'), 1) as SaKdgrpText,
                        
      _SalesAreaData.vkbur  as SaVkbur,
      concat_with_space(_SalesOfficeText.bezei, 
                        concat(concat('(',_SalesAreaData.vkbur),')'), 1) as SaVkburText,
                        
      _SalesAreaData.awahr  as SaAwahr,
      
      _SalesAreaData.waers  as SaWaers,
      concat_with_space(_CurrencyText.ltext, 
                        concat(concat('(',_SalesAreaData.waers),')'), 1) as SaWaersText,
                        
      _SalesAreaData.kalks  as SaKalks,
      
      
      _SalesAreaData.ktgrd  as SaKtgrd,
      
      // Shipping Tab
      _SalesAreaData.lprio  as SaLprio,
      concat_with_space(_DeliveryPriorityText.bezei, 
                        concat(concat('(',_SalesAreaData.lprio),')'), 1) as SaLprioText,
                        
      _SalesAreaData.vwerk  as SaVwerk,
      concat_with_space(_PlantText.name1, 
                        concat(concat('(',_SalesAreaData.vwerk),')'), 1) as SaVwerkText,
                        
      _SalesAreaData.vsbed  as SaVsbed,
      concat_with_space(_ShippingCondText.vtext, 
                        concat(concat('(',_SalesAreaData.vsbed),')'), 1) as SaVsbedText,
                        
      _SalesAreaData.kztlf  as SaKztlf,
      
      // Billing Tab
      _SalesAreaData.inco1    as SaInco1,
      concat_with_space(_IncotermsText.bezei, 
                        concat(concat('(',_SalesAreaData.inco1),')'), 1) as SaInco1Text,
                        
      _SalesAreaData.inco2_l  as SaInco2L,
  
      _Header
}


