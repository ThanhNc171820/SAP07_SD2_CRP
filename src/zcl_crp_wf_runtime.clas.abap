class ZCL_CRP_WF_RUNTIME definition
  public
  inheriting from CL_SWF_FLEX_IFS_RUN_APPL_BASE
  final
  create public .

public section.

  constants:
    "--- Constants ---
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
  constants:
    BEGIN OF gc_action_text,
        approved TYPE string VALUE 'Approved',
        rejected TYPE string VALUE 'Rejected',
        reworked TYPE string VALUE 'Reworked',
      END OF gc_action_text .
  constants GC_APPROVAL_TASK_ID type SWW_TASK value 'TS92400029' ##NO_TEXT.
  constants:
    gc_agent_prefix TYPE c LENGTH 2 value 'US' ##NO_TEXT.

    "--- Public Methods ---
  methods APPROVE
    importing
      !IV_DECISION_REASON type STRING optional
      !IV_ACTUAL_AGENT type SYUNAME optional
    exporting
      !ES_RETURN type BAPIRET2 .
  methods REJECT
    importing
      !IV_DECISION_REASON type STRING optional
      !IV_ACTUAL_AGENT type SYUNAME optional
    exporting
      !ES_RETURN type BAPIRET2 .
  methods REWORK
    importing
      !IV_DECISION_REASON type STRING optional
      !IV_ACTUAL_AGENT type SYUNAME optional
    exporting
      !ES_RETURN type BAPIRET2 .

  methods IF_SWF_FLEX_IFS_RUN_APPL_STEP~AFTER_COMPLETION_CALLBACK
    redefinition .
  PROTECTED SECTION.

private section.

  data MO_LEADING_OBJECT type ref to ZCL_CRP_WF_LEAD_OBJ .
  data MV_REQUEST_ID type ZCUST_BP_REQ_HDR-REQ_ID .

    "--- Private Helper Methods ---
  methods GET_LEADING_OBJECT
    importing
      !IO_CONTEXT type ref to IF_SWF_FLEX_RUN_CONTEXT
    returning
      value(RO_LEADING) type ref to ZCL_CRP_WF_LEAD_OBJ
    raising
      CX_SWF_FLEX_IFS_RUN_EXCEPTION .
  methods GET_TASK_RESULT
    importing
      !IO_ACTIVITY type ref to IF_SWF_FLEX_IFS_RUN_ACTIVITY
      !IO_CONTEXT type ref to IF_SWF_FLEX_RUN_CONTEXT
    exporting
      !EV_OUTCOME type STRING
      !EV_COMMENT type STRING
      !EV_ACTUAL_AGENT type SYUNAME
    raising
      CX_SWF_FLEX_IFS_RUN_EXCEPTION .
  methods PROCESS_OUTCOME
    importing
      !IV_OUTCOME type STRING
      !IV_COMMENT type STRING
      !IV_ACTUAL_AGENT type SYUNAME
    exporting
      !ES_RETURN type BAPIRET2
    raising
      CX_SWF_FLEX_IFS_RUN_EXCEPTION .
  methods SEND_NOTIFICATION
    importing
      !IV_ACTION type STRING
      !IV_BP_NUMBER type BU_PARTNER optional
      !IV_AGENT type SYUNAME
      !IS_RETURN type BAPIRET2 .
  methods UPDATE_REQUEST_STATUS
    importing
      !IV_STATUS type STRING
      !IV_DECISION_REASON type STRING optional
      !IV_ACTUAL_AGENT type SYUNAME optional
      !IV_BP_NUMBER type BU_PARTNER optional
    exporting
      !ES_RETURN type BAPIRET2 .
  methods CREATE_BUSINESS_PARTNER
    exporting
      !EV_PARTNER type BU_PARTNER
      !ES_RETURN type BAPIRET2 .
  methods NORMALIZE_AGENT_NAME
    importing
      !IV_AGENT_RAW type STRING
    returning
      value(RV_USER) type SYUNAME .
  methods RAISE_WORKFLOW_EXCEPTION
    importing
      !IV_MESSAGE type STRING
    raising
      CX_SWF_FLEX_IFS_RUN_EXCEPTION .
ENDCLASS.



CLASS ZCL_CRP_WF_RUNTIME IMPLEMENTATION.


  METHOD approve.
    DATA: lv_partner TYPE bu_partner.

    DATA(lv_decider) = COND syuname( WHEN iv_actual_agent IS NOT INITIAL
                                     THEN iv_actual_agent
                                     ELSE sy-uname ).

    "--- 1. Create Business Partner ---
    create_business_partner(
      IMPORTING ev_partner = lv_partner
                es_return = es_return
    ).

    CHECK es_return-type = 'S'. "Exit if BP creation failed

    "--- 2. Update request status to APPROVED ---
    update_request_status(
      EXPORTING iv_status = gc_status-approved
                iv_decision_reason = iv_decision_reason
                iv_actual_agent = lv_decider
                iv_bp_number = lv_partner
      IMPORTING es_return = es_return
    ).

    IF es_return-type = 'S'.
      "--- 3. Update leading object in memory ---
      IF mo_leading_object IS BOUND.
        mo_leading_object->ms_header-bp_number = lv_partner.
        mo_leading_object->ms_header-status = gc_status-approved.
        mo_leading_object->ms_header-decision_comments = iv_decision_reason.
        mo_leading_object->ms_header-decided_on = sy-uzeit.
        mo_leading_object->ms_header-decided_by = lv_decider.
      ENDIF.

      es_return-message = |Request { mv_request_id } approved. BP { lv_partner } created.|.
    ENDIF.

  ENDMETHOD.


  METHOD if_swf_flex_ifs_run_appl_step~after_completion_callback.
    DATA: ls_return TYPE bapiret2,
          lv_outcome TYPE string,
          lv_comment TYPE string,
          lv_agent TYPE syuname.

    "--- Set default action ---
    ev_action = if_swf_flex_ifs_run_appl_step=>c_action_default.

    "--- Only process approval task ---
    DATA(lv_task_id) = io_current_activity->get_task_id( ).
    CHECK lv_task_id = gc_approval_task_id.

    "--- Cancel workflow continuation (we handle completion manually) ---
    ev_action = if_swf_flex_component=>c_action_cancel.

    TRY.
        "--- 1. Get leading object ---
        me->mo_leading_object = get_leading_object( io_context ).
        DATA(ls_lpor) = io_context->get_leading_object_reference( ).
        me->mv_request_id = ls_lpor-instid.

        "--- 2. Get task result (outcome, comment, agent) ---
        get_task_result(
          EXPORTING io_activity = io_current_activity
                    io_context = io_context
          IMPORTING ev_outcome = lv_outcome
                    ev_comment = lv_comment
                    ev_actual_agent = lv_agent
        ).

        "--- 3. Process outcome (approve/reject/rework) ---
        process_outcome(
          EXPORTING iv_outcome = lv_outcome
                    iv_comment = lv_comment
                    iv_actual_agent = lv_agent
          IMPORTING es_return = ls_return
        ).

        "--- 4. Raise exception if error ---
        IF ls_return-type CA 'EA'.
          RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
            EXPORTING t100_msg = CORRESPONDING #( ls_return ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_root).
        RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
          EXPORTING previous = lx_root.
    ENDTRY.

  ENDMETHOD.


  METHOD create_business_partner.
    DATA: lv_guid TYPE guid_32,
          lt_return TYPE bapiret2_t.

    CALL FUNCTION 'ZFM_CRP_CREATE_BP'
      EXPORTING
        iv_request_id = mv_request_id
      IMPORTING
        ev_guid = lv_guid
        et_return = lt_return.

    "--- Check for errors ---
    IF line_exists( lt_return[ type = 'E' ] ) OR line_exists( lt_return[ type = 'A' ] ).
      es_return = VALUE #( lt_return[ type = 'E' ] OPTIONAL ).
      IF es_return IS INITIAL.
        es_return = VALUE #( type = 'E' message = 'Error creating Business Partner' ).
      ENDIF.
      RETURN.
    ENDIF.

    "--- Validate GUID ---
    IF lv_guid IS INITIAL.
      es_return = VALUE #( type = 'E' message = 'No GUID returned from BP creation' ).
      RETURN.
    ENDIF.

    "--- Get partner number from GUID ---
    SELECT SINGLE partner
      FROM but000
      INTO @ev_partner
      WHERE partner_guid = @lv_guid.

    IF sy-subrc <> 0.
      es_return = VALUE #( type = 'E'
                           message = |Fatal: BP created but partner not found for GUID { lv_guid }| ).
      RETURN.
    ENDIF.

    es_return = VALUE #( type = 'S' message = |Business Partner { ev_partner } created successfully| ).

  ENDMETHOD.


  METHOD reject.
    DATA(lv_decider) = COND syuname( WHEN iv_actual_agent IS NOT INITIAL
                                     THEN iv_actual_agent
                                     ELSE sy-uname ).

    update_request_status(
      EXPORTING iv_status = gc_status-rejected
                iv_decision_reason = iv_decision_reason
                iv_actual_agent = lv_decider
      IMPORTING es_return = es_return
    ).

    IF es_return-type = 'S'.
      es_return-message = |Request { mv_request_id } has been rejected|.
    ENDIF.

  ENDMETHOD.


  METHOD rework.
    DATA(lv_decider) = COND syuname( WHEN iv_actual_agent IS NOT INITIAL
                                     THEN iv_actual_agent
                                     ELSE sy-uname ).

    update_request_status(
      EXPORTING iv_status = gc_status-rework
                iv_decision_reason = iv_decision_reason
                iv_actual_agent = lv_decider
      IMPORTING es_return = es_return
    ).

    IF es_return-type = 'S'.
      es_return-message = |Request { mv_request_id } sent back for rework|.
    ENDIF.

  ENDMETHOD.


  METHOD get_leading_object.
    DATA: ls_lpor TYPE sibflpor,
          lo_object TYPE REF TO bi_persistent.

    ls_lpor = io_context->get_leading_object_reference( ).
    IF ls_lpor IS INITIAL.
      raise_workflow_exception( 'Could not get leading object reference' ).
    ENDIF.

    lo_object = zcl_crp_wf_lead_obj=>bi_persistent~find_by_lpor( ls_lpor ).
    ro_leading ?= lo_object.

    IF ro_leading IS NOT BOUND.
      raise_workflow_exception( 'Cannot find or cast leading object from LPOR' ).
    ENDIF.

  ENDMETHOD.


  METHOD get_task_result.
    DATA: lv_wf_agent_str TYPE string,
          lo_task_container TYPE REF TO if_swf_ifs_parameter_container.

    "--- Get execution results ---
    DATA(lt_results) = io_activity->get_execution_results( ).
    IF NOT line_exists( lt_results[ 1 ] ).
      raise_workflow_exception( 'No execution result found' ).
    ENDIF.

    "--- Extract outcome ---
    ev_outcome = lt_results[ 1 ]-result.

    "--- Extract actual agent ---
    lv_wf_agent_str = lt_results[ 1 ]-processor.
    ev_actual_agent = normalize_agent_name( lv_wf_agent_str ).

    "--- Extract comment from task container ---
    TRY.
        lo_task_container = io_context->get_task_container( ).
        IF lo_task_container IS BOUND.
          lo_task_container->get(
            EXPORTING name = 'ACTION_COMMENTS'
            IMPORTING value = ev_comment
          ).
        ENDIF.
      CATCH cx_swf_cnt_container.
        CLEAR ev_comment.
    ENDTRY.

  ENDMETHOD.


  METHOD normalize_agent_name.
    "--- Remove 'US' prefix if present ---
    rv_user = COND #( WHEN iv_agent_raw(2) = gc_agent_prefix
                      THEN iv_agent_raw+2
                      ELSE CONV #( iv_agent_raw ) ).
  ENDMETHOD.


  METHOD process_outcome.
    DATA: lv_action TYPE string.

    CASE iv_outcome.
      WHEN gc_outcome-approve.
        approve(
          EXPORTING iv_decision_reason = iv_comment
                    iv_actual_agent = iv_actual_agent
          IMPORTING es_return = es_return
        ).
        lv_action = gc_action_text-approved.

      WHEN gc_outcome-reject.
        reject(
          EXPORTING iv_decision_reason = iv_comment
                    iv_actual_agent = iv_actual_agent
          IMPORTING es_return = es_return
        ).
        lv_action = gc_action_text-rejected.

      WHEN gc_outcome-rework.
        rework(
          EXPORTING iv_decision_reason = iv_comment
                    iv_actual_agent = iv_actual_agent
          IMPORTING es_return = es_return
        ).
        lv_action = gc_action_text-reworked.

      WHEN OTHERS.
        raise_workflow_exception( |Invalid outcome: { iv_outcome }| ).
    ENDCASE.

    "--- Send notification if success ---
    IF es_return-type = 'S'.
      DATA(lv_bp_number) = COND #( WHEN iv_outcome = gc_outcome-approve
                                    THEN mo_leading_object->ms_header-bp_number ).
      send_notification(
        iv_action = lv_action
        iv_bp_number = lv_bp_number
        iv_agent = iv_actual_agent
        is_return = es_return
      ).
    ENDIF.

  ENDMETHOD.


  METHOD raise_workflow_exception.
    MESSAGE e001(00) WITH iv_message INTO DATA(lv_dummy).
    RAISE EXCEPTION TYPE cx_swf_flex_ifs_run_exception
      EXPORTING textid = VALUE #( msgid = sy-msgid msgno = sy-msgno ).
  ENDMETHOD.


  METHOD send_notification.
    DATA: lv_bp_noti TYPE bu_partner,
          lv_requester TYPE syuname.

    CHECK is_return-type = 'S'. "Only send if action was successful

    "--- Get BP number for notification ---
    lv_bp_noti = COND #( WHEN iv_bp_number IS NOT INITIAL
                         THEN iv_bp_number
                         ELSE COND #( WHEN mo_leading_object IS BOUND
                                      THEN mo_leading_object->ms_header-bp_number ) ).

    "--- Fallback: get from DB if still empty ---
    IF lv_bp_noti IS INITIAL AND iv_action = gc_action_text-approved.
      SELECT SINGLE bp_number
        FROM zcust_bp_req_hdr
        INTO @lv_bp_noti
        WHERE req_id = @mv_request_id.
    ENDIF.

    "--- Get requester ---
    lv_requester = COND #( WHEN mo_leading_object IS BOUND
                           THEN mo_leading_object->ms_header-created_by
                           ELSE space ).

    "--- Send notification asynchronously ---
    CALL FUNCTION 'ZZ_CRP_PUSH_NOTI_AFTER_ACTION'
      STARTING NEW TASK 'PUSH_NOTI_RT'
      DESTINATION 'NONE'
      EXPORTING
        iv_requester = lv_requester
        iv_request_id = mv_request_id
        iv_bp_number = lv_bp_noti
        iv_action = iv_action
        iv_agent_name = iv_agent
      EXCEPTIONS
        communication_failure = 1
        system_failure = 2
        resource_failure = 3
        OTHERS = 4.

    IF sy-subrc <> 0.
      "--- Log error but don't fail workflow ---
      MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
        WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDMETHOD.


  METHOD update_request_status.
    DATA(lv_decider) = COND syuname( WHEN iv_actual_agent IS NOT INITIAL
                                     THEN iv_actual_agent
                                     ELSE sy-uname ).
    DATA lv_decided_datetime TYPE char19.

    DATA lv_date TYPE char10.
    DATA lv_time TYPE char08.

    WRITE sy-datum TO lv_date DD/MM/YYYY.
    WRITE sy-uzeit TO lv_time.

    CONCATENATE lv_date lv_time INTO lv_decided_datetime SEPARATED BY space.

    UPDATE zcust_bp_req_hdr
      SET status = @iv_status,
          decision_comments = @iv_decision_reason,
          decided_by = @lv_decider,
          decided_on = @lv_decided_datetime,
          bp_number = @iv_bp_number
      WHERE req_id = @mv_request_id.

    DATA(lv_subrc_hdr) = sy-subrc.

    IF lv_subrc_hdr = 0.

      UPDATE zcust_bp_stg_cr
        SET status = @iv_status
        WHERE req_id = @mv_request_id.

      UPDATE zcust_bp_stg_fi
        SET status = @iv_status
        WHERE req_id = @mv_request_id.

      UPDATE zcust_bp_stg_gen
        SET status = @iv_status
        WHERE req_id = @mv_request_id.

      UPDATE zcust_bp_stg_sa
        SET status = @iv_status
        WHERE req_id = @mv_request_id.

      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait = abap_true.

      es_return = VALUE #( type = 'S'
                           message = |Request { mv_request_id } updated to { iv_status } status| ).
    ELSE.
      es_return = VALUE #( type = 'E'
                           message = |Error updating request { mv_request_id } to { iv_status } status| ).
    ENDIF.

  ENDMETHOD.
ENDCLASS.
