*&---------------------------------------------------------------------*
*& Report  ZPG_FA25SAP07_CREDIT_CHECK
*&---------------------------------------------------------------------*
*& SAP Credit Management (FSCM) - Credit Check Simulation (Full)
*&  - Runs credit check (like UKM_SIMU)
*&  - Reads BAL logs (object UKM_CHECK) by IGUID of this run
*&  - Shows 2 ALVs: Check Result + Message Text
*&---------------------------------------------------------------------*
REPORT zpg_fa25sap07_credit_check.

TABLES: sscrfields.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
PARAMETERS: p_partn TYPE bu_partner     OBLIGATORY DEFAULT '6000000196',
            p_seg   TYPE ukm_credit_sgmnt         DEFAULT 'ZFU1',
            p_rule  TYPE ukm_check_rule           DEFAULT 'B2B-EXIST',
            p_curr  TYPE waers                    DEFAULT 'VND',
            p_amt   TYPE wrbtr                    DEFAULT '1000000'.
SELECTION-SCREEN END OF BLOCK b1.

"================= Types for ALV =================
TYPES: BEGIN OF ty_result,
         partner         TYPE bu_partner,
         credit_sgmnt    TYPE ukm_credit_sgmnt,
         risk_class      TYPE ukm_risk_class,
         limit           TYPE ukm_credit_limit,
         limit_crcy      TYPE waers,
         limit_valid_to  TYPE ukm_valid_date,
         blocked         TYPE xfeld,
         credit_horizon  TYPE ukm_credit_horizon,
       END OF ty_result.

TYPES: BEGIN OF ty_msg,
         msgty TYPE symsgty,
         msgid TYPE symsgid,
         msgno TYPE symsgno,
         text  TYPE string,
       END OF ty_msg.

"================= Data =================
DATA: lo_facade      TYPE REF TO cl_ukm_facade,
      lo_factory     TYPE REF TO cl_ukm_bupa_factory,
      lo_customizing TYPE REF TO if_ukm_customizing,
      lo_checker     TYPE REF TO cl_ukm_credit_checker.

DATA: ls_item        TYPE ukm_s_check_item,
      lt_denial      TYPE ukm_t_denial_reason,
      lv_passed      TYPE abap_bool,
      lv_horizon     TYPE ukm_credit_horizon.

DATA: lt_result TYPE STANDARD TABLE OF ty_result,
      ls_result TYPE ty_result,
      lt_msgs   TYPE STANDARD TABLE OF ty_msg,
      ls_msg    TYPE ty_msg.

START-OF-SELECTION.

  TRY.
      "============== Header =============="
      WRITE: / '==================================================',
             / '        SAP CREDIT CHECK SIMULATION (FSCM)',
             / '==================================================',
             / |Partner        : { p_partn }|,
             / |Credit Segment : { p_seg }|,
             / |Check Rule     : { p_rule }|,
             / |Currency       : { p_curr }|,
             / |Amount         : { p_amt }|,
             / '--------------------------------------------------'.

      "============== 1) Create context =============="
      lo_facade      = cl_ukm_facade=>create( i_activity = cl_ukm_cnst_eventing=>bp_maintenance ).
      lo_factory     = lo_facade->get_bupa_factory( ).
      lo_customizing = cl_ukm_customizing=>create( i_activity = cl_ukm_cnst_eventing=>bp_maintenance ).

      "============== 2) Create checker =============="
      "Commitment/CPBS puller có thể để INITIAL; class tự xử lý khi không truyền."
      lo_checker = cl_ukm_credit_checker=>create(
                      io_customizing       = lo_customizing
                      io_bupa_factory      = lo_factory
                      io_commitment_puller = VALUE #( )
                      io_cpbs_puller       = VALUE #( ) ).

      "============== 3) Prepare item =============="
      CLEAR ls_item.
      ls_item-partner      = p_partn.
      ls_item-credit_sgmnt = p_seg.
      ls_item-amount       = p_amt.
      ls_item-currency     = p_curr.
      ls_item-pguid        = cl_system_uuid=>create_uuid_x16_static( ).  "log reference

      "============== 4) Execute Credit Check =============="
      lo_checker->check_account(
        EXPORTING
          is_item      = ls_item
          i_check_rule = p_rule
        IMPORTING
          e_passed          = lv_passed
          e_credit_horizon  = lv_horizon
          et_denial_reasons = lt_denial ).

      "============== 5) Snapshot Credit Profile (for result grid) =============="
      DATA: lo_partner TYPE REF TO cl_ukm_business_partner,
            lo_acc     TYPE REF TO cl_ukm_account,
            ls_cms     TYPE ukm_s_bp_cms,
            ls_sgm     TYPE ukm_s_bp_cms_sgm.

      lo_partner = lo_factory->get_business_partner( i_partner = p_partn ).
      lo_partner->get_bp_cms( IMPORTING es_bp_cms = ls_cms ).

      lo_acc = lo_factory->get_credit_account(
                 i_partner      = p_partn
                 i_credit_sgmnt = p_seg ).
      lo_acc->get_bp_cms_sgm( IMPORTING es_bp_cms_sgm = ls_sgm ).

      CLEAR ls_result.
      ls_result-partner        = p_partn.
      ls_result-credit_sgmnt   = p_seg.
      ls_result-risk_class     = ls_cms-risk_class.
      ls_result-limit          = ls_sgm-credit_limit.
      ls_result-limit_crcy     = p_curr.
      ls_result-limit_valid_to = ls_sgm-limit_valid_date.
      ls_result-blocked        = ls_sgm-xblocked.
      ls_result-credit_horizon = lv_horizon.
      APPEND ls_result TO lt_result.

      "============== 6) Print Summary =============="
      WRITE: / '--- CREDIT CHECK RESULT ---',
             / |Result         : { COND string( WHEN lv_passed = abap_true THEN '✅ PASSED' ELSE '❌ FAILED' ) }|,
             / |Credit Horizon : { lv_horizon } days|,
             / '--------------------------------------------------'.

      "============== 7) Load BAL log of this run (object UKM_CHECK, extnumber = IGUID) =============="
      TYPES: balloghndl_t TYPE STANDARD TABLE OF balloghndl WITH DEFAULT KEY.
      DATA: lt_log_hdr TYPE balhdr_t,
            lt_lognum  TYPE balloghndl_t,
            lt_balmsg  TYPE balmi_t,
            ls_balmsg  TYPE balmi.
      DATA: lt_log_hdr_raw TYPE STANDARD TABLE OF balhdr WITH DEFAULT KEY,
            lt_log_hdr_sys TYPE balhdr_t.

      "--- Create filter for UKM_CHECK logs by extnumber (PGUID)
      DATA(ls_filter) = VALUE bal_s_lfil(
                    object    = VALUE bal_r_obj( ( sign = 'I' option = 'EQ' low = 'UKM_CHECK' ) )
                    extnumber = VALUE BAL_r_EXTN( ( sign = 'I' option = 'EQ' low = ls_item-pguid ) ) ).

      CALL FUNCTION 'BAL_DB_SEARCH'
        EXPORTING
          i_client       = sy-mandt
          i_s_log_filter = ls_filter
        IMPORTING
          e_t_log_header = lt_log_hdr_sys
        EXCEPTIONS
          log_not_found      = 1
          no_filter_criteria = 2
          OTHERS             = 3.
      lt_log_hdr_raw = lt_log_hdr_sys.

      IF sy-subrc = 0 AND lt_log_hdr_raw IS NOT INITIAL.
        LOOP AT lt_log_hdr_raw INTO DATA(ls_hdr).
          APPEND ls_hdr-log_handle TO lt_lognum.
        ENDLOOP.

        CALL FUNCTION 'BAL_DB_LOAD'
          EXPORTING
            i_t_log_handle = lt_lognum
          IMPORTING
            e_t_msg_handle = lt_balmsg
          EXCEPTIONS
            OTHERS = 1.

        LOOP AT lt_balmsg INTO ls_balmsg.
          CLEAR ls_msg.
          ls_msg-msgty = ls_balmsg-msgty.
          ls_msg-msgid = ls_balmsg-msgid.
          ls_msg-msgno = ls_balmsg-msgno.
          MESSAGE ID ls_balmsg-msgid TYPE 'S' NUMBER ls_balmsg-msgno
                  WITH ls_balmsg-msgv1 ls_balmsg-msgv2 ls_balmsg-msgv3 ls_balmsg-msgv4
                  INTO ls_msg-text.
          APPEND ls_msg TO lt_msgs.
        ENDLOOP.
      ENDIF.

      "============== 8) Show ALV: Check Result =============="
      PERFORM show_alv_result USING lt_result.

      "============== 9) Show ALV: Message Text (detail like UKM_SIMU) =============="
      PERFORM show_alv_messages USING lt_msgs.

    CATCH cx_root INTO DATA(lx).
      WRITE: / '❌ Error:', lx->get_text( ).
  ENDTRY.

"================== Forms =====================

FORM show_alv_result USING it_res TYPE STANDARD TABLE.
  DATA lo_alv TYPE REF TO cl_salv_table.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = lo_alv
                              CHANGING  t_table      = it_res ).
      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->get_columns( )->set_optimize( abap_true ).
      lo_alv->get_display_settings( )->set_list_header( 'CHECK RESULT' ).
      lo_alv->display( ).
    CATCH cx_salv_msg.
  ENDTRY.
ENDFORM.

FORM show_alv_messages USING it_msg TYPE STANDARD TABLE.
  DATA lo_alv2 TYPE REF TO cl_salv_table.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = lo_alv2
                              CHANGING  t_table      = it_msg ).
      lo_alv2->get_functions( )->set_all( abap_true ).
      lo_alv2->get_columns( )->set_optimize( abap_true ).
      lo_alv2->get_display_settings( )->set_list_header( 'MESSAGE TEXT (UKM_CHECK LOG)' ).
      lo_alv2->display( ).
    CATCH cx_salv_msg.
  ENDTRY.
ENDFORM.
