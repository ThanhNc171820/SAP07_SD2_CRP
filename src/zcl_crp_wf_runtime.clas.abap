class ZCL_CRP_WF_RUNTIME definition
  public
  inheriting from CL_SWF_FLEX_IFS_RUN_APPL_BASE
  final
  create public .

public section.

  constants:
    BEGIN OF gc_outcome,
        approve TYPE string VALUE 'APPROVE',
        reject  TYPE string VALUE 'REJECT',
        rework  TYPE string VALUE 'REWORK',
      END OF gc_outcome .
  constants:
    BEGIN OF gc_status,
        approved TYPE string VALUE 'APPROVED',
        rejected TYPE string VALUE 'REJECTED',
        rework   TYPE string VALUE 'REWORK',
      END OF gc_status .

  methods APPROVE
    importing
      !IV_DECISION_REASON type STRING optional
    exporting
      !ES_RETURN type BAPIRET2 .
  methods REJECT
    importing
      !IV_DECISION_REASON type STRING optional
    exporting
      !ES_RETURN type BAPIRET2 .
  methods REWORK
    importing
      !IV_DECISION_REASON type STRING optional
    exporting
      !ES_RETURN type BAPIRET2 .

  methods IF_SWF_FLEX_IFS_RUN_APPL_STEP~AFTER_COMPLETION_CALLBACK
    redefinition .
  methods IF_SWF_FLEX_IFS_RUN_APPL~ON_RESTART_CALLBACK
    redefinition .
  methods IF_SWF_FLEX_IFS_RUN_APPL~RESULT_CALLBACK
    redefinition .
  PROTECTED SECTION.
private section.

  data MO_LEADING_OBJECT type ref to ZCL_CRP_WF_LEAD_OBJ .
  data MV_REQUEST_ID type ZCUST_BP_REQ_HDR-REQ_ID .
ENDCLASS.



CLASS ZCL_CRP_WF_RUNTIME IMPLEMENTATION.


METHOD approve.
    DATA: lv_guid    TYPE guid_32,
          lv_partner TYPE bu_partner,
          lt_return  TYPE bapiret2_t,
          lv_time    TYPE tims.

    DATA(lv_req_id) = me->mv_request_id.


    CALL FUNCTION 'ZFM_CRP_CREATE_BP'
      EXPORTING
        iv_request_id = lv_req_id
      IMPORTING
        ev_guid       = lv_guid
        et_return     = lt_return.


    IF line_exists( lt_return[ type = 'E' ] ) OR line_exists( lt_return[ type = 'A' ] ).
      es_return = VALUE #( lt_return[ type = 'E' ] OPTIONAL ).
      IF es_return IS INITIAL.
        es_return-type = 'E'.
        es_return-message = 'Error creating Business Partner'.
      ENDIF.
      RETURN.
    ENDIF.

    IF lv_guid IS NOT INITIAL.

      SELECT SINGLE partner
        FROM but000
        INTO @lv_partner
        WHERE partner_guid = @lv_guid.

      IF sy-subrc <> 0.
        es_return-type = 'E'.
        es_return-message = |Fatal: BP created but partner not found for GUID { lv_guid }|.
        RETURN.
      ENDIF.
    ELSE.
      es_return-type = 'E'.
      es_return-message = 'No GUID returned from BP creation'.
      RETURN.
    ENDIF.


    IF lv_partner IS NOT INITIAL.
      lv_time = sy-uzeit.

      UPDATE zcust_bp_req_hdr SET
        status            = @gc_status-approved,
        bp_number         = @lv_partner,
        decision_comments = @iv_decision_reason,
        decided_on        = @lv_time,
        decided_by        = @sy-uname
      WHERE req_id = @lv_req_id.

      IF sy-subrc = 0.

        IF me->mo_leading_object IS BOUND.
          me->mo_leading_object->ms_header-bp_number         = lv_partner.
          me->mo_leading_object->ms_header-status            = gc_status-approved.
          me->mo_leading_object->ms_header-decision_comments = iv_decision_reason.
          me->mo_leading_object->ms_header-decided_on        = lv_time.
          me->mo_leading_object->ms_header-decided_by        = sy-uname.
        ENDIF.


        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
          EXPORTING
            wait = abap_true.

        es_return-type = 'S'.
        es_return-message = |Request { lv_req_id } approved. BP { lv_partner } created.|.
      ELSE.
        es_return-type = 'E'.
        es_return-message = |Error updating request { lv_req_id } to APPROVED status.|.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD IF_SWF_FLEX_IFS_RUN_APPL_STEP~AFTER_COMPLETION_CALLBACK.
    DATA: ls_return       TYPE bapiret2,
          lv_comment_str  TYPE string,
          ls_lpor         TYPE sibflpor,
          lo_object       TYPE REF TO bi_persistent,
          lx_root         TYPE REF TO cx_root,
          lv_dummy_msg    TYPE bapi_msg.

    DATA: lv_bp_number_noti TYPE bu_partner,
          lv_actual_agent   TYPE syuname,
          lv_wf_agent_str   TYPE swp_agent.


    ev_action = if_swf_flex_ifs_run_appl_step=>c_action_default.

    "--- KIỂM TRA TASK ID ---
    DATA(lv_task_id) = io_current_activity->get_task_id( ).

    " Chỉ chạy logic khi step vừa xong LÀ step 'Approve'
    IF lv_task_id = 'TS92400029'.

      "--- ĐẶT HỦY  ---
      ev_action = if_swf_flex_component=>c_action_cancel.

      TRY.
          "--- Logic Approve/Reject ---
          ls_lpor = io_context->get_leading_object_reference( ).
          IF ls_lpor IS INITIAL.
            MESSAGE e001(00) WITH 'Could not get leading object reference' INTO lv_dummy_msg.
            RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
              EXPORTING textid = VALUE #( msgid = sy-msgid msgno = sy-msgno ).
          ENDIF.

          lo_object = ZCL_CRP_WF_LEAD_OBJ=>bi_persistent~find_by_lpor( ls_lpor ).
          me->mo_leading_object ?= lo_object.

          IF me->mo_leading_object IS NOT BOUND.
            MESSAGE e001(00) WITH 'Cannot find or cast leading object from LPOR' INTO lv_dummy_msg.
            RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
              EXPORTING textid = VALUE #( msgid = sy-msgid msgno = sy-msgno ).
          ENDIF.
          me->mv_request_id = ls_lpor-instid.

          DATA(lt_results) = io_current_activity->get_execution_results( ).
          IF NOT line_exists( lt_results[ 1 ] ).
            MESSAGE e001(00) WITH 'No execution result found' INTO lv_dummy_msg.
            RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
              EXPORTING textid = VALUE #( msgid = sy-msgid msgno = sy-msgno ).
          ENDIF.
          DATA(lv_outcome) = lt_results[ 1 ]-result.


          IF line_exists( lt_results[ 1 ] ).

            lv_wf_agent_str = lt_results[ 1 ]-processor.

            " Cắt bỏ tiền tố 'US'
            IF lv_wf_agent_str(2) = 'US'.
              lv_actual_agent = lv_wf_agent_str+2.
            ELSE.
              lv_actual_agent = lv_wf_agent_str.
            ENDIF.
          ENDIF.



          TRY.
              DATA(lo_task_container) = io_context->get_task_container( ).
              IF lo_task_container IS BOUND.
                lo_task_container->get( EXPORTING name = 'ACTION_COMMENTS'
                                        IMPORTING value = lv_comment_str ).
              ENDIF.
            CATCH cx_swf_cnt_container.
              CLEAR lv_comment_str.
          ENDTRY.

          CASE lv_outcome.
            WHEN gc_outcome-approve.
              me->approve( EXPORTING iv_decision_reason = lv_comment_str
                           IMPORTING es_return = ls_return ).
*
              " BẮN NOTI
          IF ls_return-type = 'S'.

             IF me->mo_leading_object IS BOUND.
                lv_bp_number_noti = me->mo_leading_object->ms_header-bp_number.
             ENDIF.

             IF lv_bp_number_noti IS INITIAL.
                SELECT SINGLE bp_number FROM zcust_bp_req_hdr
                  INTO lv_bp_number_noti
                  WHERE req_id = me->mv_request_id.
             ENDIF.


             IF lv_bp_number_noti IS NOT INITIAL.

                 " Lấy thêm thông tin agent nếu cần
                 DATA(lv_agent_noti) = sy-uname.

                 CALL FUNCTION 'ZZ_CRP_PUSH_NOTI_AFTER_ACTION'
                    STARTING NEW TASK 'PUSH_NOTI_RT'
                    DESTINATION 'NONE'
                    EXPORTING
                      iv_requester  = me->mo_leading_object->ms_header-created_by
                      iv_request_id = me->mv_request_id
                      iv_bp_number  = lv_bp_number_noti
                      iv_action     = 'Approved'
                      iv_agent_name = lv_actual_agent
                    EXCEPTIONS
                      OTHERS        = 1.
             ENDIF.

          ENDIF.
            WHEN gc_outcome-reject.
              me->reject( EXPORTING iv_decision_reason = lv_comment_str
                          IMPORTING es_return = ls_return ).
              IF ls_return-type = 'S'.
                  CALL FUNCTION 'ZZ_CRP_PUSH_NOTI_AFTER_ACTION'
                    STARTING NEW TASK 'PUSH_NOTI_RT'
                    DESTINATION 'NONE'
                    EXPORTING
                      iv_requester  = me->mo_leading_object->ms_header-created_by
                      iv_request_id = me->mv_request_id
                      iv_bp_number  = ' '
                      iv_action     = 'Rejected'
                      iv_agent_name = lv_actual_agent
                    EXCEPTIONS
                      OTHERS        = 1.
               ENDIF.

            WHEN gc_outcome-rework.
              me->rework( EXPORTING iv_decision_reason = lv_comment_str
                          IMPORTING es_return = ls_return ).
                   IF ls_return-type = 'S'.
                  CALL FUNCTION 'ZZ_CRP_PUSH_NOTI_AFTER_ACTION'
                    STARTING NEW TASK 'PUSH_NOTI_RT'
                    DESTINATION 'NONE'
                    EXPORTING
                      iv_requester  = me->mo_leading_object->ms_header-created_by
                      iv_request_id = me->mv_request_id
                      iv_bp_number  = ' '
                      iv_action     = 'Reworked'
                      iv_agent_name = lv_actual_agent
                    EXCEPTIONS
                      OTHERS        = 1.
               ENDIF.
            WHEN OTHERS.
              MESSAGE e001(00) WITH 'Invalid outcome:' lv_outcome INTO lv_dummy_msg.
              RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
                EXPORTING textid = VALUE #( msgid = sy-msgid msgno = sy-msgno ).
          ENDCASE.

          IF ls_return-type CA 'EA'.
            RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
              EXPORTING t100_msg = CORRESPONDING #( ls_return ).
          ENDIF.

        CATCH cx_root INTO lx_root.
          RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
            EXPORTING previous = lx_root.
      ENDTRY.

    ENDIF.

  ENDMETHOD.


  METHOD IF_SWF_FLEX_IFS_RUN_APPL~ON_RESTART_CALLBACK.

  ENDMETHOD.


  METHOD IF_SWF_FLEX_IFS_RUN_APPL~RESULT_CALLBACK.

  ENDMETHOD.


  METHOD reject.
    DATA(lv_req_id) = me->mv_request_id.

    UPDATE zcust_bp_req_hdr SET
      status          = @gc_status-rejected,
      decision_comments = @iv_decision_reason,
      decided_by    = @sy-uname
    WHERE req_id = @lv_req_id.

    IF sy-subrc = 0.
      es_return-type = 'S'.
      es_return-message = |Request { lv_req_id } has been rejected|.
    ELSE.
      es_return-type = 'E'.
      es_return-message = |Error updating request { lv_req_id } to REJECTED status|.
    ENDIF.
  ENDMETHOD.


  METHOD rework.
    DATA(lv_req_id) = me->mv_request_id.

    UPDATE zcust_bp_req_hdr SET
      status          = @gc_status-rework,
      decision_comments = @iv_decision_reason,
      decided_by     = @sy-uname
    WHERE req_id = @lv_req_id.

    IF sy-subrc = 0.
      es_return-type = 'S'.
      es_return-message = |Request { lv_req_id } sent back for rework|.
    ELSE.
      es_return-type = 'E'.
      es_return-message = |Error updating request { lv_req_id } to REWORK status|.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
