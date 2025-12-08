@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View:Registration Header'


define root view entity ZZI_CRP_HEADER
  as select from           zcust_bp_req_hdr as _Header

    left outer to one join zcust_bp_stg_gen as _GeneralData on _Header.req_id = _GeneralData.req_id




  composition [0..*] of ZZI_CRP_GEN as _General
  composition [0..*] of ZZI_CRP_SA  as _SalesArea
  composition [0..*] of ZZI_CRP_FI  as _Finance




{
  key _Header.req_id          as ReqId,
      _Header.requester       as Requester,
      _Header.req_type        as ReqType,
      _Header.submitted_on    as SubmittedOn,
      _Header.status          as Status,
      _Header.last_action     as LastAction,

      _GeneralData.bp_type    as BpType,
      case _GeneralData.bp_type
        when '1' then 'Person'
        when '2' then 'Organization'
        when '3' then 'Group'
        else ''
      end                     as BpTypeText,


      case _GeneralData.bp_type
        when '1' then concat_with_space( _GeneralData.first_name, _GeneralData.last_name, 1 )
        else          concat_with_space( _GeneralData.name1, _GeneralData.name2, 1 )
      end                     as FullName,
      _GeneralData.email      as Email,
      _GeneralData.tel_number as TelNumber,
      _GeneralData.sort1      as Sort1,
      _GeneralData.sort2      as Sort2,


      _General,
      _SalesArea,
      _Finance


}
