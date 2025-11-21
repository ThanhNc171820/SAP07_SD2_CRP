@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: Finance'
@Metadata.allowExtensions: true

define view entity ZZC_CRP_FI as projection on ZZI_CRP_FI
{
    key ReqId,
    key Bukrs,
    BukrsText,
    Status,
    Kunnr,
    Akont,
    CreatedBy,
    CreatedAt,
    ChangedBy,
    ChangedAt,
    
    
    Partner,
    LimitRule,
    Segment,
    CheckRule,
    ValidTo,
    RatingChgDate,
    RiskClass,
    RiskClassWithText,
    ScoringRule,
    Score,
    CreditGroup,
    ChangedOn,
    LimitNotDefined,
    LimitDefined,
    XLimitZero,
    LimitCredit,
    LimitCurrency,
    LimValDateReq,
    Xcritical,
    Xblocked,
    BlockReason,
    ResubmissionOn,

    /* Associations */
    _CompanyCode,
    _Header
}
