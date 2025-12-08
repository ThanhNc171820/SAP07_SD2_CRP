@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View: Request FI'

define view entity ZZI_CRP_FI
  as select from    zcust_bp_stg_fi as _Fi

    left outer join zcust_bp_stg_cr as _CreditData       on _Fi.req_id = _CreditData.req_id

    left outer join ukmcred_sgm0c   as _CreditSegmentRef on _CreditData.segment = _CreditSegmentRef.credit_sgmnt

  association [0..1] to I_CompanyCode         as _CompanyCode   on  $projection.Bukrs = _CompanyCode.CompanyCode

  association [0..1] to I_CreditRiskClassText as _RiskClassText on  $projection.RiskClass   = _RiskClassText.CreditRiskClass
                                                                and _RiskClassText.Language = 'E'

  association        to parent ZZI_CRP_HEADER as _Header        on  $projection.ReqId = _Header.ReqId
{

  key _Fi.req_id                   as ReqId,
  key _Fi.bukrs                    as Bukrs,


      _Fi.akont                    as Akont,
      _Fi.created_at               as CreatedAt,
      _CompanyCode.CompanyCodeName as BukrsText,


      _CreditData.segment          as Segment,
      _CreditData.limit_rule       as LimitRule,
      _CreditData.score            as Score,
      _CreditData.lim_val_date_req as LimValDateReq,
      _CreditData.risk_class       as RiskClass,


      concat_with_space(
        _RiskClassText.CreditRiskClassName,
        concat( '(', concat( _CreditData.risk_class, ')' ) ),
        1
      )                            as RiskClassWithText,

      _CreditSegmentRef.currency   as LimitCurrency,

      @Semantics.amount.currencyCode: 'LimitCurrency'
      cast( ( cast( _CreditData.limit as abap.dec( 23, 2 ) ) / 100 )
            as abap.dec( 23, 2 ) ) as LimitCredit,

      /* Associations */
      _Header
}
