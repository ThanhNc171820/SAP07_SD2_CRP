@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: Sale'
@Metadata.allowExtensions: true
define view entity ZZC_CRP_SA
  provider contract transactional_query
  as projection on ZZI_CRP_SA
{
  key ReqId,
  key Vkorg,
  key Vtweg,
  key Spart,

      // Orders
      SaVkorgText,
      SaVtwegText,
      SaSpartText,
      SaVkburText,
      SaWaersText,

      // Shipping
      SaKzazu,
      SaLprioText,
      SaVwerkText,
      SaVsbedText,
      SaKztlfText,

      // Billing
      SaInco1Text,
      SaInco2L,
      SaZtermText,

      /* Associations */
      _Header

}
