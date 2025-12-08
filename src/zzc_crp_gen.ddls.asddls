@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: General'
@Metadata.allowExtensions: true
define view entity ZZC_CRP_GEN
  provider contract transactional_query
  as projection on ZZI_CRP_GEN

{
  key ReqId,
   
      Street,
      HouseNum,
      City1,
      PostCode,
      CountryName,
      RegionName,

      /* Associations */
      _Header
}
