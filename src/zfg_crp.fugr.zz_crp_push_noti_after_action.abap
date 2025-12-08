FUNCTION ZZ_CRP_PUSH_NOTI_AFTER_ACTION.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_REQUESTER) TYPE  SYUNAME
*"     VALUE(IV_REQUEST_ID) TYPE  ZZEL_REQ_ID
*"     VALUE(IV_BP_NUMBER) TYPE  BU_PARTNER OPTIONAL
*"     VALUE(IV_ACTION) TYPE  STRING
*"     VALUE(IV_AGENT_NAME) TYPE  PA0001-ENAME
*"  EXPORTING
*"     VALUE(ES_RETURN) TYPE  BAPIRET2
*"  EXCEPTIONS
*"      SEND_FAILED
*"      INVALID_PARAMETER
*"----------------------------------------------------------------------

  DATA: lt_recipients     TYPE /iwngw/if_notif_provider=>ty_t_notification_recipient,
        ls_recipient      LIKE LINE OF lt_recipients,
        lt_parameter      TYPE /iwngw/if_notif_provider=>ty_t_notification_parameter,
        ls_parameter      LIKE LINE OF lt_parameter,
        lt_param_bundle   TYPE /iwngw/if_notif_provider=>ty_t_notification_param_bundle,
        ls_param_bundle   LIKE LINE OF lt_param_bundle,
        lt_notif          TYPE /iwngw/if_notif_provider=>ty_t_notification,
        ls_notif          TYPE /iwngw/if_notif_provider=>ty_s_notification,
        lv_provider_id    TYPE /iwngw/if_notif_provider=>ty_s_provider-id,
        lv_system_uuid    TYPE REF TO if_system_uuid,
        lx_api_exception  TYPE REF TO /iwngw/cx_notification_api,
        lx_uuid_error     TYPE REF TO cx_uuid_error.

  DATA: ls_nav_parameter     TYPE /iwngw/if_notif_provider=>ty_s_navigation_parameter,
        lt_nav_parameter     TYPE /iwngw/if_notif_provider=>ty_t_navigation_parameter.

  DATA: lv_bp_from_indx  TYPE bu_partner,
        lv_indx_key      TYPE char50.


  CLASS /iwngw/if_notif_provider DEFINITION LOAD. " Ensure types are loaded

  CLEAR es_return.

  "--- 1. Basic Input Validation ---"
  IF iv_requester IS INITIAL OR iv_request_id IS INITIAL OR iv_action IS INITIAL OR iv_agent_name IS INITIAL.
    es_return-type    = 'E'.
    es_return-message = 'Missing mandatory input parameters'.
    RAISE invalid_parameter.
    RETURN.
  ENDIF.

  IF iv_request_id IS NOT INITIAL.
    SELECT SINGLE bp_number
      FROM zcust_bp_req_hdr
      INTO iv_bp_number
      WHERE req_id = iv_request_id.

    IF sy-subrc <> 0 OR iv_bp_number IS INITIAL.
      es_return-type    = 'W'.
      es_return-message = |Warning: BP_NUMBER not found for Request { iv_request_id }|.
    ENDIF.
  ENDIF.

  "--- 2. Prepare Recipient Table ---"
  "ls_recipient-id = iv_requester.
  "APPEND ls_recipient TO lt_recipients.
  "CLEAR ls_recipient.

  " Người 1: Requester (Người tạo đơn)
  ls_recipient-id = iv_requester.
  APPEND ls_recipient TO lt_recipients.

  " Người 2: Agent (Người vừa bấm nút)
  " Check để tránh duplicate nếu người tạo tự approve đơn của mình
  IF iv_agent_name IS NOT INITIAL AND iv_agent_name <> iv_requester.
    ls_recipient-id = iv_agent_name.
    APPEND ls_recipient TO lt_recipients.
  ENDIF.

  CLEAR ls_recipient.

  "--- 3. Prepare Parameter Table  ---"

  " Parameter 1: REQUEST_ID "
  ls_parameter-name  = 'REQUEST_ID'.
  ls_parameter-value = iv_request_id.
  ls_parameter-type  = /iwngw/if_notif_provider=>gcs_parameter_types-type_string.
  APPEND ls_parameter TO lt_parameter.
  CLEAR ls_parameter.

  " Parameter 2: BP_NUMBER "
  ls_parameter-name  = 'BP_NUMBER'.
  IF iv_bp_number IS NOT INITIAL.
    ls_parameter-value = iv_bp_number.
  ELSE.
    ls_parameter-value = ''.
  ENDIF.
  ls_parameter-type  = /iwngw/if_notif_provider=>gcs_parameter_types-type_string.
  APPEND ls_parameter TO lt_parameter.
  CLEAR ls_parameter.

  " Parameter 3: ACTION "
  ls_parameter-name  = 'ACTION'.
  ls_parameter-value = iv_action.
  ls_parameter-type  = /iwngw/if_notif_provider=>gcs_parameter_types-type_string.
  APPEND ls_parameter TO lt_parameter.
  CLEAR ls_parameter.

  " Parameter 4: AGENT_NAME "
  ls_parameter-name  = 'AGENT_NAME'.
  ls_parameter-value = iv_agent_name.
  ls_parameter-type  = /iwngw/if_notif_provider=>gcs_parameter_types-type_string.
  APPEND ls_parameter TO lt_parameter.
  CLEAR ls_parameter.

  "--- 4. Prepare Parameter Bundle ---"
  IF lt_parameter IS INITIAL.
    es_return-type    = 'E'.
    es_return-message = 'Internal error: Parameter table is empty'.
    RAISE send_failed.
    RETURN.
  ENDIF.

  ls_param_bundle-language   = sy-langu.
  ls_param_bundle-parameters = lt_parameter.
  APPEND ls_param_bundle TO lt_param_bundle.
  CLEAR ls_param_bundle.

  "--- 5. Prepare Notification Structure ---"
  lv_provider_id = 'ZZ_CRP_AFTER_ACTION_EXECUTE'.

  " Create UUID for Notification ID
  TRY.
      lv_system_uuid = cl_uuid_factory=>create_system_uuid( ).
      ls_notif-id = lv_system_uuid->create_uuid_x16( ).
    CATCH cx_uuid_error INTO lx_uuid_error.
      es_return-type    = 'E'.
      es_return-message = lx_uuid_error->get_text( ).
      RAISE send_failed.
      RETURN.
  ENDTRY.

  ls_notif-type_key          = lv_provider_id.
  ls_notif-type_version      = '1'.
  ls_notif-priority          = /iwngw/if_notif_provider=>gcs_priorities-medium.
  ls_notif-actor_id          = sy-uname.
  ls_notif-actor_display_text = iv_agent_name.
  ls_notif-recipients        = lt_recipients.
  ls_notif-parameters        = lt_param_bundle.

  "intent
  " 1. Đặt Semantic Object và Action
  ls_notif-navigation_target_object = 'BusinessPartner'.
  ls_notif-navigation_target_action = 'manage'.

  " 2. Chuẩn bị bảng tham số điều hướng (chỉ khi có BP Number)
  IF iv_bp_number IS NOT INITIAL.
    CLEAR: ls_nav_parameter, lt_nav_parameter.

    ls_nav_parameter-name = 'BusinessPartner'.

    ls_nav_parameter-value = iv_bp_number.

    APPEND ls_nav_parameter TO lt_nav_parameter.

    ls_notif-navigation_parameters = lt_nav_parameter.
  ENDIF.

  APPEND ls_notif TO lt_notif.
  CLEAR ls_notif.

  "--- 6. Send Notification using the API ---"
  IF lt_notif IS INITIAL.
     es_return-type    = 'E'.
     es_return-message = 'Internal error: Notification table is empty before API call'.
     RAISE send_failed.
     RETURN.
  ENDIF.

  TRY.
      /iwngw/cl_notification_api=>create_notifications(
        EXPORTING
          iv_provider_id  = lv_provider_id
          it_notification = lt_notif
      ).
      es_return-type    = 'S'.
      es_return-message = |Notification sent successfully for Request { iv_request_id }|.

    CATCH /iwngw/cx_notification_api INTO lx_api_exception.
      es_return-type    = 'E'.
      es_return-message = lx_api_exception->get_text( ).

      RAISE send_failed.
      RETURN.
  ENDTRY.

  "--- 7. Commit ---"
  "COMMIT WORK.

ENDFUNCTION.
