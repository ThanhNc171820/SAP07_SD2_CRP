CLASS zcl_crp_wf_exit DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPE-POOLS swapi .
    TYPE-POOLS swr .
    TYPE-POOLS swrco .

    INTERFACES if_swf_ifs_workitem_exit .

    ALIASES event_raised
      FOR if_swf_ifs_workitem_exit~event_raised .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CRP_WF_EXIT IMPLEMENTATION.


  METHOD if_swf_ifs_workitem_exit~event_raised.


    DATA: lv_result        TYPE swd_lines-returncode,
          lv_result_action TYPE string,
          lv_requester     TYPE syuname,
          lv_request_id    TYPE zzel_req_id,
          lv_bp_number     TYPE bu_partner,
          lv_agent_name    TYPE string,
          lv_note_reason TYPE STRING ,
          ls_fm_return     TYPE bapiret2.


    DATA: lo_leading_object TYPE REF TO zcl_crp_wf_lead_obj.


    DATA: lo_container TYPE REF TO if_swf_ifs_parameter_container,
          lx_container TYPE REF TO cx_swf_cnt_container.



    "--- 1. Chỉ trigger sau khi thực thi ---"
    IF im_event_name <> if_swf_ifs_workitem_exit~c_evttyp_after_execution.
      RETURN.
    ENDIF.


    "--- 2. Lấy Container Object ---"
    TRY.
        lo_container = im_workitem_context->get_wi_container( ).
      CATCH cx_wapi_exception.
        MESSAGE |Không lấy được container object từ context| TYPE 'W'.
        RETURN.
    ENDTRY.

    "--- 3. Lấy Leading Object (CustomerRequest) ---"
    TRY.
        CALL METHOD lo_container->get
          EXPORTING
            name  = 'CustomerRequest'
          IMPORTING
            value = lo_leading_object.
      CATCH cx_swf_cnt_container INTO lx_container.
        MESSAGE |Lỗi khi đọc 'CustomerRequest': { lx_container->get_text( ) }| TYPE 'W'.
        RETURN.
    ENDTRY.

    IF lo_leading_object IS NOT BOUND.
      MESSAGE |Leading Object 'CustomerRequest' rỗng| TYPE 'W'.
      RETURN.
    ENDIF.

    "--- 4. Lấy KẾT QUẢ (_WI_Result) ---"

    TRY.
        CALL METHOD lo_container->get
          EXPORTING
            name  = '_WI_Result'
          IMPORTING
            value = lv_result. " Truyền vào biến kết quả
      CATCH cx_swf_cnt_container INTO lx_container.
        MESSAGE |Lỗi khi đọc '_WI_Result': { lx_container->get_text( ) }| TYPE 'W'.
        RETURN.
    ENDTRY.

    IF lv_result IS INITIAL.
      MESSAGE |Không đọc được _WI_Result từ container| TYPE 'W'.
      RETURN.
    ENDIF.

    "--- 5. Lấy dữ liệu từ Object (ĐÚNG) ---"
    TRY.
        lv_request_id = lo_leading_object->mv_request_id.
        lv_requester  = lo_leading_object->ms_header-created_by.
        lv_note_reason = lo_leading_object->ms_header-DECISION_COMMENTS.
        "lv_bp_number  = lo_leading_object->ms_header-bp_number.
      CATCH cx_root.
        MESSAGE |Lỗi khi đọc attributes (MV_REQUEST_ID...) từ class| TYPE 'W'.
        RETURN.
    ENDTRY.

    TRY.
        lo_container->get(
          EXPORTING name  = 'BP_NUMBER'
          IMPORTING value = lv_bp_number
        ).
    CATCH cx_swf_cnt_container.

    ENDTRY.

    "--- 6. Xác định văn bản hành động (Action Text) ---"
    CASE lv_result.
      WHEN '0001'. lv_result_action = 'APPROVED'.
      WHEN '0002'. lv_result_action = 'REJECTED'.
      WHEN '0003'. lv_result_action = 'REWORKED'.
      WHEN OTHERS. lv_result_action = 'PROCESSED'.
    ENDCASE.


    "--- 7. Lấy tên người thực hiện ---"
 lv_agent_name = sy-uname.

        "IF lv_agent_name+0(2) <> 'US'.
             "lv_agent_name = |US{ lv_agent_name }|.
                " ENDIF.




   CALL FUNCTION 'ZZ_CRP_SENDMAIL'
        STARTING NEW TASK 'MAIL_NOTI_TASK'
        EXPORTING
          iv_request_id = lv_request_id
          iv_reason     = lv_note_reason
          iv_agent   = lv_agent_name
          iv_requester  = lv_requester
          iv_result     = lv_result   .



   CALL FUNCTION 'ZFM_CRP_CHA_LOG'
     DESTINATION 'NONE'
     EXPORTING
       iv_req_id        = lv_request_id
       iv_action        = lv_result_action
       iv_user          =  lv_agent_name
       iv_message       = 'Workflow Action Log'.
             .


  ENDMETHOD.
ENDCLASS.
