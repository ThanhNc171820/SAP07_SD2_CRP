@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View: Request FI'


define view entity ZZI_CRP_FI as select from zcust_bp_stg_fi as _Fi

left outer join zcust_bp_stg_cr as _CreditData
    on _Fi.req_id = _CreditData.req_id
    
left outer join ukmcred_sgm0c as _CreditSegmentRef
    on _CreditData.segment = _CreditSegmentRef.credit_sgmnt
    
association [0..1] to I_CompanyCode as _CompanyCode
    on $projection.Bukrs = _CompanyCode.CompanyCode
    
association [0..1] to I_CreditRiskClassText as _RiskClassText
    on $projection.RiskClass = _RiskClassText.CreditRiskClass
    and _RiskClassText.Language = 'E'
    
association to parent ZZI_CRP_HEADER as _Header
    on $projection.ReqId = _Header.ReqId
{
    key _Fi.req_id as ReqId,
    key _Fi.bukrs as Bukrs,
        _Fi.status as Status,
        _Fi.kunnr as Kunnr,
        _Fi.akont as Akont,
        _Fi.created_by as CreatedBy,
        _Fi.created_at as CreatedAt,
        _Fi.changed_by as ChangedBy,
        _Fi.changed_at as ChangedAt,
        
    
        _CreditData.partner as Partner,
        _CreditData.limit_rule as LimitRule,
        _CreditData.segment as Segment,
        _CreditData.check_rule as CheckRule,
        _CreditData.valid_to as ValidTo,
        _CreditData.rating_chg_date as RatingChgDate,
        _CreditData.risk_class as RiskClass,
        concat_with_space( 
                                    _RiskClassText.CreditRiskClassName, // Tham số 1: Text
                                    concat( '(', concat( _CreditData.risk_class, ')' ) ), // Tham số 2: (ID)
                                    1 // Tham số 3: Số dấu cách
                                 ) as RiskClassWithText,
        
        
        _CreditData.scoring_rule as ScoringRule,
        _CreditData.score as Score,
        _CreditData.credit_group as CreditGroup,
        _CreditData.changed_on as ChangedOn,
        _CreditData.limit_not_defined as LimitNotDefined,
        _CreditData.limit_defined as LimitDefined,
        _CreditData.x_limit_zero as XLimitZero,
        
        _CreditSegmentRef.currency as LimitCurrency,
        
        
      
        @Semantics.amount.currencyCode: 'LimitCurrency'
        //cast( _CreditData.limit as abap.dec( 23, 2 ) ) / 100 as LimitCredit,
        cast( ( cast( _CreditData.limit as abap.dec( 23, 2 ) ) / 100 ) as abap.dec( 23, 2 ) ) as LimitCredit,
           
        _CreditData.lim_val_date_req as LimValDateReq,
        _CreditData.xcritical as Xcritical,
        _CreditData.xblocked as Xblocked,
        _CreditData.block_reason as BlockReason,
        _CreditData.resubmission_on as ResubmissionOn,
    
        _CompanyCode.CompanyCodeName as BukrsText,
        
        _CompanyCode,
        _RiskClassText,
        _Header
}
