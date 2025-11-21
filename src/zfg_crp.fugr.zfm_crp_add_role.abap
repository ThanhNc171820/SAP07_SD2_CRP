FUNCTION zfm_crp_add_role.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_USERNAME) TYPE  XUBNAME
*"     REFERENCE(IV_ROLE_NAME) TYPE  AGR_NAME
*"  EXPORTING
*"     REFERENCE(EV_MESSAGE) TYPE  STRING
*"  TABLES
*"      ET_RETURN STRUCTURE  BAPIRET2
*"  EXCEPTIONS
*"      USER_NOT_FOUND
*"      ROLE_ASSIGNMENT_FAILED
*"----------------------------------------------------------------------

  DATA: lt_roles         TYPE TABLE OF bapiagr,
        wa_roles         TYPE bapiagr,
        lt_current_roles TYPE TABLE OF bapiagr,
        lt_ret           TYPE TABLE OF bapiret2,
        lv_role_exists   TYPE abap_bool,
        lv_uname         TYPE sy-uname.

  " Initialize
  CLEAR: ev_message, et_return[].
  lv_uname = iv_username.

  " Validate input
  IF lv_uname IS INITIAL.
    ev_message = 'Username cannot be empty'.
    RAISE user_not_found.
  ENDIF.

  "*--- 1. Get current roles of user
  CALL FUNCTION 'SUSR_USER_AGR_ACTIVITYGR_GET'
    EXPORTING
      user_name           = lv_uname
    TABLES
      user_activitygroups = lt_current_roles
    EXCEPTIONS
      user_name_not_exist = 1
      OTHERS              = 2.

  IF sy-subrc <> 0.
    ev_message = |User { lv_uname } does not exist|.
    RAISE user_not_found.
  ENDIF.

  "*--- 2. Copy existing roles to new list
  APPEND LINES OF lt_current_roles TO lt_roles.

  "*--- 3. Check if role already exists
  lv_role_exists = abap_false.
  READ TABLE lt_roles WITH KEY agr_name = iv_role_name
                      TRANSPORTING NO FIELDS.
  IF sy-subrc = 0.
    lv_role_exists = abap_true.
    ev_message = |Role { iv_role_name } already assigned to user { lv_uname }|.
    RETURN. " Exit - role already exists
  ENDIF.

  "*--- 4. Add new role
  CLEAR wa_roles.
  wa_roles-agr_name = iv_role_name.
  wa_roles-from_dat = sy-datum.
  wa_roles-to_dat   = '99991231'.
  APPEND wa_roles TO lt_roles.

  "*--- 5. Call BAPI to assign roles
  CALL FUNCTION 'BAPI_USER_ACTGROUPS_ASSIGN'
    EXPORTING
      username       = lv_uname
    TABLES
      activitygroups = lt_roles
      return         = lt_ret.

  " Copy return messages
  et_return[] = lt_ret[].

  "*--- 6. Check for errors
  READ TABLE lt_ret WITH KEY type = 'E' TRANSPORTING NO FIELDS.
  IF sy-subrc = 0.
    ev_message = |Failed to assign role { iv_role_name } to user { lv_uname }|.

    " Get first error message
    READ TABLE lt_ret INTO DATA(wa_ret) WITH KEY type = 'E'.
    IF sy-subrc = 0.
      ev_message = |{ ev_message }: { wa_ret-message }|.
    ENDIF.

    RAISE role_assignment_failed.
  ELSE.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = 'X'.


    ev_message = |Role { iv_role_name } successfully assigned to user { lv_uname }|.
  ENDIF.

ENDFUNCTION.
