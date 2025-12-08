@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: Header'
@Metadata.allowExtensions: true


define root view entity ZZC_CRP_HEADER
  provider contract transactional_query
  as projection on ZZI_CRP_HEADER
  association [0..*] to ZZC_CRP_GEN as _General   on $projection.ReqId = _General.ReqId
  association [0..*] to ZZC_CRP_SA  as _SalesArea on $projection.ReqId = _SalesArea.ReqId
  association [0..*] to ZZC_CRP_FI  as _Finance   on $projection.ReqId = _Finance.ReqId
{

  key ReqId,

      //Col 1
      Requester,
      ReqType,

      //Col 2
      SubmittedOn,
      Status,
      LastAction,
      //Col 3
      BpTypeText,
      FullName,
      Email,
      TelNumber,
      Sort1,
      Sort2,
      /* Associations */
      _Finance,
      _General,
      _SalesArea

}
