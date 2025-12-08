@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: Finance'
@Metadata.allowExtensions: true

define view entity ZZC_CRP_FI
  provider contract transactional_query
  as projection on ZZI_CRP_FI
{
  key ReqId,
  key Bukrs,
      BukrsText,
      Akont,
      Segment,
      LimitRule,
      Score,
      RiskClassWithText,
      LimitCurrency,
      LimitCredit,
      CreatedAt,
      LimValDateReq,

      /* Associations */
      _Header
}
