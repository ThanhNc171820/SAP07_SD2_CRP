class ZCL_FA25SAP07_LOGGER definition
  public
  final
  create public .

public section.

  types:
    ty_t_bapiret2 TYPE STANDARD TABLE OF bapiret2 WITH DEFAULT KEY .

  class-methods LOG_ACTION
    importing
      !IV_REQID type ZEFA25_REQ_ID optional
      !IV_ACTION type ZEFA25_ACTION
      !IV_MSG type ZEFA25_MESS optional
      !IV_STATUS type ZEFA25_STATUS optional
      !IV_MSGTY type SYMSGTY optional
      !IV_MSGID type SYMSGID optional
      !IV_MSGNO type SYMSGNO optional
      !IV_FIELDNAME type FIELDNAME optional
      !IV_FILENAME type ZEFA25_FILENAME optional
      !IV_COMMIT type ABAP_BOOL default ABAP_TRUE .
  class-methods LOG_BAPIRET2
    importing
      !IV_REQID type ZEFA25_REQ_ID
      !IV_ACTION type ZEFA25_ACTION
      !IV_STATUS type ZEFA25_STATUS
      !IT_RETURN type TY_T_BAPIRET2
      !IV_COMMIT type ABAP_BOOL default ABAP_TRUE .
  class-methods TRIM_FILENAME
    importing
      !IV_PATH type STRING
    returning
      value(RV_NAME) type STRING .
  class-methods CHA_ADD_LOG
    importing
      !IV_REQID type ZEFA25_REQ_ID
      !IV_ACTION type ZEFA25_ACTION
      !IV_TABNAME type TABNAME optional
      !IV_FIELDNAME type FIELDNAME optional
      !IV_OLD_VALUE type STRING optional
      !IV_NEW_VALUE type STRING optional
      !IV_MESSAGE type ZEFA25_MESS optional
      !IV_COMMIT type ABAP_BOOL default ABAP_TRUE .
  class-methods CHA_ADD_BAPIRET2
    importing
      !IV_REQID type ZEFA25_REQ_ID
      !IV_ACTION type ZEFA25_ACTION
      !IT_RETURN type TY_T_BAPIRET2
      !IV_COMMIT type ABAP_BOOL default ABAP_TRUE .
  class-methods CHA_GET_NEXT_SEQNO
    importing
      !IV_REQID type ZEFA25_REQ_ID
    returning
      value(RV_SEQNO) type ZEFA25_SEQ_NO .
  class-methods CHA_LOG_FIELD_CHANGE
    importing
      !IV_REQID type ZEFA25_REQ_ID
      !IV_ACTION type ZEFA25_ACTION
      !IV_TABNAME type TABNAME
      !IS_OLD type ANY
      !IS_NEW type ANY .
protected section.
private section.
ENDCLASS.



CLASS ZCL_FA25SAP07_LOGGER IMPLEMENTATION.


  METHOD cha_add_bapiret2.
    FIELD-SYMBOLS <m> TYPE bapiret2.

    LOOP AT it_return ASSIGNING <m>.
      cha_add_log(
        iv_reqid     = iv_reqid
        iv_action    = iv_action
        iv_fieldname = <m>-field
        iv_message   = CONV zefa25_mess( <m>-message )
        iv_commit    = abap_false ).
    ENDLOOP.

    IF iv_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.
  ENDMETHOD.


  METHOD cha_add_log.
    DATA: ls_log  TYPE zcust_bp_cha_log,
          lv_seq  TYPE zefa25_seq_no.

    "=== 1️⃣ Xác định SEQNO kế tiếp cho REQ_ID này ===
    lv_seq = cha_get_next_seqno( iv_reqid = iv_reqid ).

    "=== 2️⃣ Gán dữ liệu business ===
    ls_log-req_id      = iv_reqid.
    ls_log-seqno       = lv_seq.
    ls_log-tabname     = iv_tabname.
    ls_log-action      = iv_action.
    ls_log-fieldname   = iv_fieldname.
    ls_log-old_value   = iv_old_value.
    ls_log-new_value   = iv_new_value.
    ls_log-message     = iv_message.

    "=== 3️⃣ Dấu vết hệ thống ===
    ls_log-changed_by  = sy-uname.
    ls_log-change_date = sy-datum.
    ls_log-change_time = sy-uzeit.
    ls_log-progname     = sy-repid.

    TRY.
        INSERT zcust_bp_cha_log FROM @ls_log.
      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        MESSAGE lx_sql->get_text( ) TYPE 'E'.
    ENDTRY.

    "=== 5️⃣ Commit nếu cần ===
    IF iv_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

  ENDMETHOD.


  METHOD cha_get_next_seqno.
  DATA lv_max TYPE zefa25_seq_no.

  SELECT MAX( seqno ) INTO @lv_max
    FROM zcust_bp_cha_log
    WHERE req_id = @iv_reqid.

  IF sy-subrc <> 0 OR lv_max IS INITIAL.
    rv_seqno = 1.
  ELSE.
    rv_seqno = lv_max + 1.
  ENDIF.
ENDMETHOD.


METHOD cha_log_field_change.
  FIELD-SYMBOLS: <f1> TYPE any,
                 <f2> TYPE any.

  DATA: lv_field TYPE fieldname,
        lv_old   TYPE string,
        lv_new   TYPE string.

  "=== Lấy metadata của cấu trúc is_new ===
    DATA(lo_structdescr) = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( is_new ) ).
    DATA lt_components  TYPE ABAP_COMPDESCR_TAB.

    lt_components = lo_structdescr->components.

    LOOP AT lt_components INTO DATA(ls_comp).
      ASSIGN COMPONENT ls_comp-name OF STRUCTURE is_old TO <f1>.
      ASSIGN COMPONENT ls_comp-name OF STRUCTURE is_new TO <f2>.

      IF sy-subrc = 0 AND <f1> IS ASSIGNED AND <f2> IS ASSIGNED.
        IF <f1> <> <f2>.
          lv_field = ls_comp-name.
          lv_old   = <f1>.
          lv_new   = <f2>.

          cha_add_log(
            iv_reqid     = iv_reqid
            iv_action    = iv_action
            iv_tabname   = iv_tabname
            iv_fieldname = lv_field
            iv_old_value = lv_old
            iv_new_value = lv_new
            iv_message   = |Field { lv_field } changed ({ lv_old } -> { lv_new })|
            iv_commit    = abap_false ).
        ENDIF.
      ENDIF.
    ENDLOOP.

    COMMIT WORK AND WAIT.
ENDMETHOD.


  METHOD log_action.

    DATA: ls_log TYPE zcust_bp_log.

    "=== 1️⃣ Tự sinh GUID cho LOG_ID ===
    TRY.
        ls_log-log_id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error INTO DATA(lx_uuid).
        MESSAGE lx_uuid->get_text( ) TYPE 'E'.
    ENDTRY.

    "=== 2️⃣ Request info ===
    ls_log-req_id  = iv_reqid.

    "=== 3️⃣ Message / action info ===
    ls_log-msgtype   = iv_msgty.
    ls_log-msgid     = iv_msgid.
    ls_log-msgno     = iv_msgno.
    ls_log-fieldname = iv_fieldname.
    ls_log-message   = iv_msg.
    ls_log-status    = iv_status.
    ls_log-action    = iv_action.

    "=== 4️⃣ System info ===
    ls_log-created_at = sy-datum.
    ls_log-uname      = sy-uname.
    ls_log-utime      = sy-uzeit.
    ls_log-tcode      = sy-tcode.
    ls_log-progid     = sy-repid.
    ls_log-terminal   = sy-host.

    IF iv_filename IS NOT INITIAL.
      ls_log-filename = trim_filename( iv_path = CONV string( iv_filename ) ).
    ENDIF.

    "=== 5️⃣ Insert log record ===
    TRY.
        INSERT zcust_bp_log FROM @ls_log.
      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        MESSAGE lx_sql->get_text( ) TYPE 'E'.
    ENDTRY.

    IF iv_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

  ENDMETHOD.


  METHOD log_bapiret2.

    FIELD-SYMBOLS <m> TYPE bapiret2.

    LOOP AT it_return ASSIGNING <m>.
      log_action(
        iv_reqid     = iv_reqid
        iv_action    = iv_action
        iv_status    = iv_status
        iv_msgty     = <m>-type
        iv_msgid     = <m>-id
        iv_msgno     = <m>-number
        iv_msg       = CONV zefa25_mess( <m>-message )
        iv_commit    = abap_false ).
    ENDLOOP.

    IF iv_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

  ENDMETHOD.


  method TRIM_FILENAME.
    RV_NAME = IV_PATH.
    REPLACE REGEX '.*[\\/]' IN RV_NAME WITH ''.
  endmethod.
ENDCLASS.
