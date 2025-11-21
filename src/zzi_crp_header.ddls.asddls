@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View:Registration Header'


define root view entity ZZI_CRP_HEADER
  as select from zcust_bp_req_hdr as _Header
  
   left outer to one join zcust_bp_stg_gen as _GeneralData  
    on _Header.req_id = _GeneralData.req_id
    
   left outer to one join zcust_bp_stg_sa as _SalesAreaData
    on _Header.req_id = _SalesAreaData.req_id
  
  left outer to one join t005t as _CountryText
    on  _GeneralData.country = _CountryText.land1
    and _CountryText.spras = cast('EN' as lang)
  
  left outer to one join t005u as _RegionText
    on  _GeneralData.country = _RegionText.land1
    and _GeneralData.region = _RegionText.bland
    and _RegionText.spras = cast('EN' as lang)
  
  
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
  association [0..1] to dd07t as _DeliveryPriorityText
    on  _DeliveryPriorityText.domname    = 'LPRIO'
    and _DeliveryPriorityText.ddlanguage = 'E'
    and _DeliveryPriorityText.domvalue_l = _SalesAreaData.lprio
    and _DeliveryPriorityText.as4local   = 'A'
    
  // Delivering Plant Text
  association [0..1] to t001w as _PlantText
    on _PlantText.werks = _SalesAreaData.vwerk
    
  // Shipping Conditions Text
  association [0..1] to tvkbt as _ShippingCondText
    on  _ShippingCondText.vkbur = _SalesAreaData.vsbed
    and _ShippingCondText.spras = 'E'
    
  // Incoterms Text
  association [0..1] to tinct as _IncotermsText
    on  _IncotermsText.inco1 = _SalesAreaData.inco1
    and _IncotermsText.spras = 'E'
  
 
  composition [0..1] of ZZI_CRP_GEN  as _General
  composition [0..1] of ZZI_CRP_SA as _SalesArea
  composition [0..*] of ZZI_CRP_FI   as _Finance
{
  key _Header.req_id as ReqId,
      _Header.req_type as ReqType,
      _Header.title as Title,
      _Header.description as Description,
      _Header.requester as Requester,
      _Header.submitted_on as SubmittedOn,
      _Header.status as Status,
      _Header.wf_wiid as WfWiid,
      _Header.last_action as LastAction,
      _Header.due_date as DueDate,
      _Header.decided_by as DecidedBy,
      _Header.decided_on as DecidedOn,
      _Header.decision_comments as DecisionComments,
      _Header.bp_number as BpNumber,
      _Header.created_by as CreatedBy,
      _Header.created_at as CreatedAt,
        

      _GeneralData.bp_type as BpType,
      case _GeneralData.bp_type
        when '1' then 'Person'
        when '2' then 'Organization'
        when '3' then 'Group'
        else ''
      end                           as BpTypeText,
      
      _GeneralData.grouping as Grouping,
      _GeneralData.customer_role as CustomerRole,
      _GeneralData.first_name as FirstName,
      _GeneralData.last_name as LastName,
      _GeneralData.name1 as Name1,
      _GeneralData.name2 as Name2,
      _GeneralData.compliments as Compliments,
      _GeneralData.sort1 as Sort1,
      _GeneralData.sort2 as Sort2,
      _GeneralData.street as Street,
      _GeneralData.house_num as HouseNum,
      _GeneralData.city2 as City2,
      _GeneralData.post_code as PostCode,
      _GeneralData.city1 as City1,
      
      _GeneralData.country          as Country,
      _CountryText.landx            as CountryName,
      
      _GeneralData.region           as Region,
      _RegionText.bezei             as RegionName,
      
      _GeneralData.time_zone as TimeZoneData,
      _GeneralData.taxjurcode as Taxjurcode,
      _GeneralData.langu as Langu,
      _GeneralData.tel_number as TelNumber,
      _GeneralData.mob_number as MobNumber,
      _GeneralData.fax_number as FaxNumber,
      _GeneralData.email as Email,


      // Orders Tab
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
      concat_with_space(_DeliveryPriorityText.ddtext, 
                        concat(concat('(',_SalesAreaData.lprio),')'), 1) as SaLprioText,
                        
      _SalesAreaData.vwerk  as SaVwerk,
      concat_with_space(_PlantText.name1, 
                        concat(concat('(',_SalesAreaData.vwerk),')'), 1) as SaVwerkText,
                        
      _SalesAreaData.vsbed  as SaVsbed,
      concat_with_space(_ShippingCondText.bezei, 
                        concat(concat('(',_SalesAreaData.vsbed),')'), 1) as SaVsbedText,
                        
      _SalesAreaData.kztlf  as SaKztlf,
      
      // Billing Tab
      _SalesAreaData.inco1    as SaInco1,
      concat_with_space(_IncotermsText.bezei, 
                        concat(concat('(',_SalesAreaData.inco1),')'), 1) as SaInco1Text,
                        
      _SalesAreaData.inco2_l  as SaInco2L,

      _General,
      _SalesArea,
      _Finance
}


