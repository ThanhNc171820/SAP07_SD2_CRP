@AbapCatalog.sqlViewName: 'ZSWF92400036'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #PRIVILEGED_ONLY
@EndUserText.label: 'Generated: Flex Workflow CDS for scenario WS92400036'
@ObjectModel: {
  usageType.serviceQuality: #X,
  usageType.sizeCategory: #S,
  usageType.dataClass: #MASTER
}
@ClientHandling.algorithm: #SESSION_VARIABLE
define view ZSWFC_92400036
with parameters wf_id:sww_wiid
as select from ZSWFM_92400036(wf_id:$parameters.wf_id) as MetaData
association [0..1] to ZZI_CRP_HEADER as __LEADING_OBJECT on
  __LEADING_OBJECT.REQID = $projection.S____KEY1
association [0..1] to ZZI_CRP_HEADER as _CUSTOMERREQUEST on
  _CUSTOMERREQUEST.REQID = $projection.S____KEY1


{
  key MetaData.WorkflowId
  , MetaData._WF_INITIATOR AS S___WF_INITIATOR
  , MetaData._WF_PRIORITY AS S___WF_PRIORITY
  , MetaData._WF_VERSION AS S___WF_VERSION
  , MetaData.APPROVER AS APPROVER
  , MetaData.I_VKORG AS I_VKORG
  , MetaData.I_SPART AS I_SPART
  , MetaData.I_VTWEG AS I_VTWEG
  , __LEADING_OBJECT
  , _CUSTOMERREQUEST
  , MetaData.__KEY1 as S____KEY1 // CUSTOMERREQUEST.REQID
}
where MetaData.WorkflowId = $parameters.wf_id;
