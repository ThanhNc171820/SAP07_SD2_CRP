@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View : Sales Area'

define view entity ZZI_CRP_SA
  as select from    zcust_bp_stg_sa as _SalesAreaData
    left outer join dd07t           as _PartialDeliveryText on  _PartialDeliveryText.domname    = 'KZTLF'
                                                            and _PartialDeliveryText.ddlanguage = 'E'
                                                            and _PartialDeliveryText.as4local   = 'A'
                                                            and _PartialDeliveryText.domvalue_l = _SalesAreaData.kztlf

  association [0..1] to tvkot                 as _SalesOrgText         on  _SalesOrgText.vkorg = _SalesAreaData.vkorg
                                                                       and _SalesOrgText.spras = 'E'


  association [0..1] to tvtwt                 as _DistChannelText      on  _DistChannelText.vtweg = _SalesAreaData.vtweg
                                                                       and _DistChannelText.spras = 'E'


  association [0..1] to tspat                 as _DivisionText         on  _DivisionText.spart = _SalesAreaData.spart
                                                                       and _DivisionText.spras = 'E'


  association [0..1] to tvkbt                 as _SalesOfficeText      on  _SalesOfficeText.vkbur = _SalesAreaData.vkbur
                                                                       and _SalesOfficeText.spras = 'E'


  association [0..1] to tcurt                 as _CurrencyText         on  _CurrencyText.waers = _SalesAreaData.waers
                                                                       and _CurrencyText.spras = 'E'


  association [0..1] to tprit                 as _DeliveryPriorityText on  _DeliveryPriorityText.lprio = _SalesAreaData.lprio
                                                                       and _DeliveryPriorityText.spras = 'E'


  association [0..1] to t001w                 as _PlantText            on  _PlantText.werks = _SalesAreaData.vwerk


  association [0..1] to tvsbt                 as _ShippingCondText     on  _ShippingCondText.vsbed = _SalesAreaData.vsbed
                                                                       and _ShippingCondText.spras = 'E'

  association [0..1] to tinct                 as _IncotermsText        on  _IncotermsText.inco1 = _SalesAreaData.inco1
                                                                       and _IncotermsText.spras = 'E'

  association [0..1] to tvzbt                 as _PaymentTermText      on  _PaymentTermText.zterm = _SalesAreaData.zterm
                                                                       and _PaymentTermText.spras = 'E'




  association        to parent ZZI_CRP_HEADER as _Header               on  $projection.ReqId = _Header.ReqId
{
  key _SalesAreaData.req_id                                              as ReqId,
  key _SalesAreaData.vkorg                                               as Vkorg,
  key _SalesAreaData.vtweg                                               as Vtweg,
  key _SalesAreaData.spart                                               as Spart,

      //Orders
      concat_with_space( _SalesOrgText.vtext,
         concat( '(', concat( _SalesAreaData.vkorg, ')' ) ), 1 )         as SaVkorgText,

      concat_with_space( _DistChannelText.vtext,
        concat( '(', concat( _SalesAreaData.vtweg, ')' ) ), 1 )          as SaVtwegText,

      concat_with_space( _DivisionText.vtext,
        concat( '(', concat( _SalesAreaData.spart, ')' ) ), 1 )          as SaSpartText,

      concat_with_space( _SalesOfficeText.bezei,
        concat( '(', concat( _SalesAreaData.vkbur, ')' ) ), 1 )          as SaVkburText,

      concat_with_space( _CurrencyText.ltext,
        concat( '(', concat( _SalesAreaData.waers, ')' ) ), 1 )          as SaWaersText,

      //Shipping
      'X'                                                                as SaKzazu,

      concat_with_space(_DeliveryPriorityText.bezei,
                        concat(concat('(',_SalesAreaData.lprio),')'), 1) as SaLprioText,


      concat_with_space(_PlantText.name1,
                        concat(concat('(',_SalesAreaData.vwerk),')'), 1) as SaVwerkText,


      concat_with_space(_ShippingCondText.vtext,
                        concat(concat('(',_SalesAreaData.vsbed),')'), 1) as SaVsbedText,


      concat_with_space(_PartialDeliveryText.ddtext,
                        concat(concat('(',_SalesAreaData.kztlf),')'), 1) as SaKztlfText,

      //Billing
      concat_with_space(_IncotermsText.bezei,
                        concat(concat('(',_SalesAreaData.inco1),')'), 1) as SaInco1Text,

      _SalesAreaData.inco2_l                                             as SaInco2L,

      concat_with_space(_PaymentTermText.vtext,
                       concat(concat('(',_SalesAreaData.zterm),')'), 1)  as SaZtermText,

      /* Associations */
      _Header
}
