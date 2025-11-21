@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View: Request General'


define view entity ZZI_CRP_GEN as select from zcust_bp_stg_gen as _GeneralData  

left outer to one join t005t as _CountryText
    on  _GeneralData.country = _CountryText.land1
    and _CountryText.spras = 'E'
  
  left outer to one join t005u as _RegionText
    on  _GeneralData.country = _RegionText.land1
    and _GeneralData.region = _RegionText.bland
    and _RegionText.spras = 'E'
    
association to parent ZZI_CRP_HEADER as _Header
    on $projection.ReqId = _Header.ReqId
{
    key _GeneralData.req_id as ReqId,
        _GeneralData.status as Status,
        _GeneralData.bp_type as BpType,
        _GeneralData.grouping as Grouping,
        _GeneralData.customer_role as CustomerRole,
        _GeneralData.title as Title,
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
        
        _GeneralData.time_zone as Time,
        _GeneralData.taxjurcode as Taxjurcode,
        _GeneralData.langu as Langu,
        _GeneralData.tel_number as TelNumber,
        _GeneralData.mob_number as MobNumber,
        _GeneralData.fax_number as FaxNumber,
        _GeneralData.email as Email,
        _GeneralData.addr_valid_from as AddrValidFrom,
        _GeneralData.created_at as CreatedAt,
        _GeneralData.created_by as CreatedBy,
        _GeneralData.changed_by as ChangedBy,
        _GeneralData.changed_at as ChangedAt,
        
        
        _Header
}
