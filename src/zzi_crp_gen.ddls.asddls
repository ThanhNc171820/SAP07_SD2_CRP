@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View: Request General'


define view entity ZZI_CRP_GEN
  as select from           zcust_bp_stg_gen as _GeneralData

    left outer to one join t005t            as _CountryText on  _GeneralData.country = _CountryText.land1
                                                            and _CountryText.spras   = 'E'

    left outer to one join t005u            as _RegionText  on  _GeneralData.country = _RegionText.land1
                                                            and _GeneralData.region  = _RegionText.bland
                                                            and _RegionText.spras    = 'E'

  association to parent ZZI_CRP_HEADER as _Header on $projection.ReqId = _Header.ReqId
{
  key _GeneralData.req_id    as ReqId,

      _GeneralData.street    as Street,
      _GeneralData.house_num as HouseNum,
      _GeneralData.city1     as City1,
      _GeneralData.post_code as PostCode,


      _CountryText.landx     as CountryName,
      _RegionText.bezei      as RegionName,

      /* Associations */
      _Header
}
