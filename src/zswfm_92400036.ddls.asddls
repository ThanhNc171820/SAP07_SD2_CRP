@ClientDependent: false
@AccessControl.authorizationCheck: #PRIVILEGED_ONLY
@EndUserText.label: 'Generated: Flex Workflow CDS for scenario WS92400036'
define table function ZSWFM_92400036
with parameters wf_id:sww_wiid
returns {
  key WorkflowId : sww_wiid;
  _WF_INITIATOR : SWP_INITIA;
  _WF_PRIORITY : SWW_PRIO;
  _WF_VERSION : SWD_VERSIO;
  APPROVER : SYST_UNAME;
  I_VKORG : VKORG;
  I_SPART : SPART;
  I_VTWEG : VTWEG;
  __KEY1 : ZZEL_REQ_ID;

}
implemented by method ZCL_SWF_92400036=>read_meta;
