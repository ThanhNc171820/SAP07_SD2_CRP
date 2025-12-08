class ZCL_CRP_WF_LEAD_OBJ definition
  public
  create public .

public section.
  type-pools SWC .

  interfaces BI_OBJECT .
  interfaces BI_PERSISTENT .
  interfaces IF_WORKFLOW .

  constants CO_WF_TASK_RESULT_APPROVED type SWF_FLEX_RETVAL value 'APPROVED' ##NO_TEXT.
  constants CO_WF_TASK_RESULT_REJECTED type SWF_FLEX_RETVAL value 'REJECTED' ##NO_TEXT.
  constants CO_CLASSNAME type SEOCLSNAME value 'ZCL_CRP_WF_LEAD_OBJ' ##NO_TEXT.
  data MV_REQUEST_ID type ZZEL_REQ_ID .
  data MS_HEADER type ZCUST_BP_REQ_HDR .
  data MS_GENERAL type ZCUST_BP_STG_GEN .
  data MT_FI type ZTT_CRP_FI .
  data MT_SA type ZTT_CRP_SA .

  events CREATED
    exporting
      value(IV_APPROVER) type SYUNAME .

  methods CONSTRUCTOR
    importing
      !IV_REQUEST_ID type ZZEL_REQ_ID .
  class-methods RAISE_EVENT_CREATED
    importing
      !IV_REQUEST_ID type ZZEL_REQ_ID
      !IV_APPROVER type SYUNAME optional
    exporting
      !ES_RETURN type BAPIRET2 .
protected section.
private section.

  data MS_LPOR type SIBFLPOR .
ENDCLASS.



CLASS ZCL_CRP_WF_LEAD_OBJ IMPLEMENTATION.


  method BI_OBJECT~DEFAULT_ATTRIBUTE_VALUE.
  endmethod.


  method BI_OBJECT~EXECUTE_DEFAULT_METHOD.
  endmethod.


  method BI_OBJECT~RELEASE.
  endmethod.


METHOD bi_persistent~find_by_lpor.
  DATA: lv_req_id   TYPE zzel_req_id,
        lo_instance TYPE REF TO zcl_crp_wf_lead_obj,
        ls_fi       TYPE zcust_bp_stg_fi,
        ls_sa       TYPE zcust_bp_stg_sa.

  lv_req_id = lpor-instid.

  SELECT SINGLE * FROM zcust_bp_req_hdr
    INTO @DATA(ls_header)
    WHERE req_id = @lv_req_id.

  IF sy-subrc <> 0.

  ENDIF.

  CREATE OBJECT lo_instance
    EXPORTING
      iv_request_id = lv_req_id.

  lo_instance->ms_header = ls_header.

  SELECT SINGLE * FROM zcust_bp_stg_gen INTO lo_instance->ms_general WHERE req_id = lv_req_id.
  SELECT  * FROM zcust_bp_stg_fi INTO TABLE lo_instance->mt_fi WHERE req_id = lv_req_id.
  SELECT  * FROM zcust_bp_stg_sa INTO TABLE lo_instance->mt_sa WHERE req_id = lv_req_id.


*  lo_instance->requester = lo_instance->ms_header-requester.
*
*  READ TABLE lo_instance->mt_fi INTO ls_fi INDEX 1.
*  IF sy-subrc = 0.
*    lo_instance->company_code = ls_fi-bukrs.
*  ENDIF.
*
*  READ TABLE lo_instance->mt_sa INTO ls_sa INDEX 1.
*  IF sy-subrc = 0.
*    lo_instance->sales_org = ls_sa-vkorg.
*  ENDIF.

  lo_instance->ms_lpor = lpor.

  result = lo_instance.

ENDMETHOD.


  method BI_PERSISTENT~LPOR.
    result = me->ms_lpor.
  endmethod.


  method BI_PERSISTENT~REFRESH.
  endmethod.


  method CONSTRUCTOR.
     me->mv_request_id = iv_request_id.
  endmethod.


METHOD RAISE_EVENT_CREATED.
  DATA: lo_event_parameters TYPE REF TO if_swf_ifs_parameter_container,
        lx_exception        TYPE REF TO cx_swf_evt_exception.

  TRY.

      lo_event_parameters = cl_swf_evt_event=>get_event_container(
        im_objcateg = cl_swf_evt_event=>mc_objcateg_cl
        im_objtype  = co_classname
        im_event    = 'CREATED'
      ).

      "--- Đặt parameter người duyệt vào container ---
      lo_event_parameters->set(
        name  = 'IV_APPROVER'
        value = iv_approver
      ).

    CATCH cx_swf_cnt_container.
      es_return-type = 'E'.
      es_return-message = 'Error: Could not set event parameter for Approver.'.
      RETURN.
  ENDTRY.

  TRY.

      cl_swf_evt_event=>raise(
        im_objcateg        = cl_swf_evt_event=>mc_objcateg_cl
        im_objtype         = co_classname
        im_event           = 'CREATED'
        im_objkey          = iv_request_id
        im_event_container = lo_event_parameters
      ).

    CATCH cx_swf_evt_exception INTO lx_exception.
      es_return-type = 'E'.
      es_return-message = lx_exception->get_text( ).
  ENDTRY.
ENDMETHOD.
ENDCLASS.
