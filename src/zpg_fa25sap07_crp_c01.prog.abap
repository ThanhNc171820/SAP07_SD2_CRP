*&---------------------------------------------------------------------*
*& Include          ZPG_FA25SAP07_CRP_C01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form create_bp_form
*&---------------------------------------------------------------------*
FORM CREATE_BP_FORM .
  DATA: LV_TYPE   TYPE CHAR1,
        LV_CANCEL TYPE ABAP_BOOL.

  PERFORM POPUP_SELECT_BP_TYPE CHANGING LV_TYPE LV_cancel.

  IF LV_CANCEL = ABAP_TRUE.
    MESSAGE S031(ZCRP_MSG) DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  CASE LV_TYPE.
    WHEN 'P'.
      PERFORM CLEAR_SCREEN_DATA.
      GD_SCREEN_MODE = GC_MODE_CREATE.
      GS_GEN-BP_TYPE = '1'.
      GS_GEN-CUSTOMER_ROLE = TEXT-011.
      CALL SCREEN 300.
*      MESSAGE 'Create Person' TYPE 'I'.
    WHEN 'O'.
      PERFORM CLEAR_SCREEN_DATA.
      GD_SCREEN_MODE = GC_MODE_CREATE.
      GS_GEN-BP_TYPE = '2'.
      GS_GEN-CUSTOMER_ROLE = TEXT-012.
      CALL SCREEN 300.

    WHEN 'G'.
      PERFORM CLEAR_SCREEN_DATA.
      GD_SCREEN_MODE = GC_MODE_CREATE.
      GS_GEN-BP_TYPE = '3'.
      GS_GEN-CUSTOMER_ROLE = TEXT-013.
      CALL SCREEN 300.
  ENDCASE.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form popup_select_bp_type
*&---------------------------------------------------------------------*
*&      <-- LV_TYPE
*&      <-- LV_CANCEL
*&---------------------------------------------------------------------*
FORM POPUP_SELECT_BP_TYPE  CHANGING EV_BP_TYPE TYPE CHAR1
                                    EV_CANCEL  TYPE ABAP_BOOL.

  DATA: LT_LIST   TYPE TABLE OF DDSHRETVAL,
        LS_LIST   TYPE DDSHRETVAL,
        LV_ANSWER TYPE C LENGTH 1.

  TYPES: BEGIN OF TY_OPT,
           CODE TYPE CHAR1,
           TEXT TYPE CHAR40,
         END OF TY_OPT.

  DATA: LT_OPT  TYPE STANDARD TABLE OF TY_OPT,
        LS_OPT  TYPE TY_OPT,
        LT_SPOP TYPE STANDARD TABLE OF SPOPLI,
        LS_SPOP TYPE SPOPLI,
        LV_ANS  TYPE C LENGTH 2,
        LV_IDX  TYPE I.

  APPEND VALUE TY_OPT( CODE = 'P' TEXT = TEXT-011 )        TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = 'O' TEXT = TEXT-012 )  TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = 'G' TEXT = TEXT-013 )         TO LT_OPT.

  LOOP AT LT_OPT INTO LS_OPT.
    CLEAR LS_SPOP.
    LS_SPOP-VAROPTION = LS_OPT-TEXT.
    APPEND LS_SPOP TO LT_SPOP.
  ENDLOOP.

  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      TEXTLINE1          = TEXT-014
      TITEL              = TEXT-015
      CURSORLINE         = 2
      MARK_FLAG          = SPACE
      MARK_MAX           = 1
      DISPLAY_ONLY       = SPACE
    IMPORTING
      ANSWER             = LV_ANS
    TABLES
      T_SPOPLI           = LT_SPOP
    EXCEPTIONS
      NOT_ENOUGH_ANSWERS = 1
      OTHERS             = 2.

  IF SY-SUBRC <> 0 OR LV_ANS = 'A' OR LV_ANS IS INITIAL.
    EV_CANCEL = ABAP_TRUE.
    RETURN.
  ENDIF.

  LV_IDX = LV_ANS.
  READ TABLE LT_OPT INDEX LV_IDX INTO LS_OPT.
  IF SY-SUBRC = 0.
    EV_BP_TYPE = LS_OPT-CODE.
    EV_CANCEL  = ABAP_FALSE.
  ELSE.
    EV_CANCEL  = ABAP_TRUE.
  ENDIF.

ENDFORM.
*--------------------------------------------------------------------*
* Form POPUP_SELECT_UPLOAD_MODE
*--------------------------------------------------------------------*
FORM POPUP_SELECT_UPLOAD_MODE
  CHANGING EV_MODE   TYPE CHAR1   " '1','2','3'
           EV_CANCEL TYPE ABAP_BOOL.

  TYPES: BEGIN OF TY_OPT,
           CODE TYPE CHAR1,
           TEXT TYPE CHAR60,
         END OF TY_OPT.

  DATA: LT_OPT  TYPE STANDARD TABLE OF TY_OPT,
        LS_OPT  TYPE TY_OPT,
        LT_SPOP TYPE STANDARD TABLE OF SPOPLI,
        LS_SPOP TYPE SPOPLI,
        LV_ANS  TYPE C LENGTH 2,
        LV_IDX  TYPE I.

  APPEND VALUE TY_OPT( CODE = '1' TEXT = TEXT-016 )     TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '2' TEXT = TEXT-017 ) TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '3' TEXT = TEXT-018 ) TO LT_OPT.

  LOOP AT LT_OPT INTO LS_OPT.
    CLEAR LS_SPOP.
    LS_SPOP-VAROPTION = LS_OPT-TEXT.
    APPEND LS_SPOP TO LT_SPOP.
  ENDLOOP.

  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      TITEL              = TEXT-020
      TEXTLINE1          = TEXT-019
      CURSORLINE         = 1
      MARK_FLAG          = SPACE
      MARK_MAX           = 1
      DISPLAY_ONLY       = SPACE
    IMPORTING
      ANSWER             = LV_ANS
    TABLES
      T_SPOPLI           = LT_SPOP
    EXCEPTIONS
      NOT_ENOUGH_ANSWERS = 1
      OTHERS             = 2.

  IF SY-SUBRC <> 0 OR LV_ANS = 'A' OR LV_ANS IS INITIAL.
    EV_CANCEL = ABAP_TRUE.
    RETURN.
  ENDIF.

  LV_IDX = LV_ANS.
  READ TABLE LT_OPT INDEX LV_IDX INTO LS_OPT.
  IF SY-SUBRC = 0.
    EV_MODE   = LS_OPT-CODE.
    EV_CANCEL = ABAP_FALSE.
  ELSE.
    EV_CANCEL = ABAP_TRUE.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form POPUP_SELECT_OVERVIEW_MODE
*&---------------------------------------------------------------------*
FORM POPUP_SELECT_OVERVIEW_MODE
  CHANGING EV_MODE   TYPE CHAR1
           EV_CANCEL TYPE ABAP_BOOL.

  TYPES: BEGIN OF TY_OPT,
           CODE TYPE CHAR1,
           TEXT TYPE CHAR60,
         END OF TY_OPT.

  DATA: LT_OPT  TYPE STANDARD TABLE OF TY_OPT,
        LS_OPT  TYPE TY_OPT,
        LT_SPOP TYPE STANDARD TABLE OF SPOPLI,
        LS_SPOP TYPE SPOPLI,
        LV_ANS  TYPE C LENGTH 2,
        LV_IDX  TYPE I.

  APPEND VALUE TY_OPT( CODE = '1' TEXT = TEXT-021 ) TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '2' TEXT = TEXT-022 ) TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '3' TEXT = TEXT-023 ) TO LT_OPT.
  LOOP AT LT_OPT INTO LS_OPT.
    CLEAR LS_SPOP.
    LS_SPOP-VAROPTION = LS_OPT-TEXT.
    APPEND LS_SPOP TO LT_SPOP.
  ENDLOOP.

  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      TITEL              = TEXT-025
      TEXTLINE1          = TEXT-024
      CURSORLINE         = 1
      MARK_FLAG          = SPACE
      MARK_MAX           = 1
      DISPLAY_ONLY       = SPACE
    IMPORTING
      ANSWER             = LV_ANS
    TABLES
      T_SPOPLI           = LT_SPOP
    EXCEPTIONS
      NOT_ENOUGH_ANSWERS = 1
      OTHERS             = 2.

  IF SY-SUBRC <> 0 OR LV_ANS = 'A' OR LV_ANS IS INITIAL.
    EV_CANCEL = ABAP_TRUE.
    RETURN.
  ENDIF.

  LV_IDX = LV_ANS.
  READ TABLE LT_OPT INDEX LV_IDX INTO LS_OPT.
  IF SY-SUBRC = 0.
    EV_MODE   = LS_OPT-CODE.
    EV_CANCEL = ABAP_FALSE.
  ELSE.
    EV_CANCEL = ABAP_TRUE.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form overview_main
*&---------------------------------------------------------------------*
FORM OVERVIEW_MAIN .
  DATA: LV_MODE   TYPE CHAR1,
        LV_CANCEL TYPE ABAP_BOOL.

  PERFORM POPUP_SELECT_OVERVIEW_MODE CHANGING LV_MODE LV_CANCEL.

  IF LV_CANCEL = ABAP_TRUE.
    MESSAGE S032(ZCRP_MSG) DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  CASE LV_MODE.
    WHEN '1'.
      CALL SCREEN 0400.
    WHEN '2'.
      CALL SCREEN 0401.
    WHEN '3'.
      PERFORM load_all_log_0411.
      CALL SCREEN 0411.
    WHEN OTHERS.
      MESSAGE S033(ZCRP_MSG) DISPLAY LIKE 'E'.
  ENDCASE.
ENDFORM.
*---------------------------------------------------------------------*
* FORM DOWNLOAD_OPTION_FORM
*---------------------------------------------------------------------*
FORM download_option_form .

  DATA: lv_mode   TYPE char1,
        lv_cancel TYPE abap_bool.

  PERFORM popup_select_download_mode CHANGING lv_mode lv_cancel.

  IF lv_cancel = abap_true.
    MESSAGE s031(zcrp_msg) DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  CASE lv_mode.

    WHEN '1'.
      PERFORM download_template_form.

    WHEN '2'.
      PERFORM download_registration_form.

    WHEN OTHERS.
      MESSAGE s033(zcrp_msg) DISPLAY LIKE 'E'.
  ENDCASE.

ENDFORM.
*---------------------------------------------------------------------*
* FORM POPUP_SELECT_DOWNLOAD_MODE
*---------------------------------------------------------------------*
FORM popup_select_download_mode
  CHANGING ev_mode   TYPE char1
           ev_cancel TYPE abap_bool.

  TYPES: BEGIN OF ty_opt,
           code TYPE char1,
           text TYPE char60,
         END OF ty_opt.

  DATA: lt_opt  TYPE STANDARD TABLE OF ty_opt,
        ls_opt  TYPE ty_opt,
        lt_spop TYPE STANDARD TABLE OF spopli,
        ls_spop TYPE spopli,
        lv_ans  TYPE c LENGTH 2,
        lv_idx  TYPE i.

  "--------------------------------------------------------------
  " Build option list
  "--------------------------------------------------------------
  APPEND VALUE ty_opt( code = '1' text = TEXT-032 ) TO lt_opt.
  APPEND VALUE ty_opt( code = '2' text = TEXT-033 ) TO lt_opt.

  LOOP AT lt_opt INTO ls_opt.
    CLEAR ls_spop.
    ls_spop-varoption = ls_opt-text.
    APPEND ls_spop TO lt_spop.
  ENDLOOP.

  "--------------------------------------------------------------
  " Show popup
  "--------------------------------------------------------------
  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      titel        = TEXT-034        "Title
      textline1    = TEXT-035        "Header message
      cursorline   = 1
      mark_flag    = space
      mark_max     = 1
      display_only = space
    IMPORTING
      answer       = lv_ans
    TABLES
      t_spopli     = lt_spop
    EXCEPTIONS
      not_enough_answers = 1
      OTHERS             = 2.

  "--------------------------------------------------------------
  " User canceled or error
  "--------------------------------------------------------------
  IF sy-subrc <> 0 OR lv_ans = 'A' OR lv_ans IS INITIAL.
    ev_cancel = abap_true.
    RETURN.
  ENDIF.

  "--------------------------------------------------------------
  " Convert popup answer → option code
  "--------------------------------------------------------------
  lv_idx = lv_ans.
  READ TABLE lt_opt INDEX lv_idx INTO ls_opt.
  IF sy-subrc = 0.
    ev_mode   = ls_opt-code.
    ev_cancel = abap_false.
  ELSE.
    ev_cancel = abap_true.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form BUILD_SCREEN_0200  (Cockpit main screen)
*&---------------------------------------------------------------------*
FORM BUILD_SCREEN_0200 .

  "=== 1️⃣ Container chính ===
  CREATE OBJECT GO_CC_MAIN
    EXPORTING
      CONTAINER_NAME = 'CC_MAIN'.

  "=== 2️⃣ Split layout: Header (Summary) + Body (ALV zone) ===
  CREATE OBJECT GO_SPLIT_MAIN
    EXPORTING
      PARENT  = GO_CC_MAIN
      ROWS    = 2
      COLUMNS = 1.

  GO_CONT_HEADER = GO_SPLIT_MAIN->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  GO_CONT_BODY   = GO_SPLIT_MAIN->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

  GO_SPLIT_MAIN->SET_ROW_HEIGHT( ID = 1 HEIGHT = 40 ).
  GO_SPLIT_MAIN->SET_ROW_HEIGHT( ID = 2 HEIGHT = 70 ).

  GO_CONT_ALV = GO_CONT_BODY.
  IF GO_ALV_EVENT IS INITIAL.
    CREATE OBJECT GO_ALV_EVENT TYPE ZCL_FA25SAP07_ALV_HANDLER.
  ENDIF.
  GV_ACTIVE_VIEW = 'G'.
  PERFORM SHOW_ALV_IN_BODY USING 'GEN'.
  PERFORM REFRESH_SUMMARY_HEADER.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form BUILD_FCAT_FROM_DDIC
*&---------------------------------------------------------------------*
FORM build_fcat_from_ddic
  USING    iv_tab   TYPE tabname
  CHANGING ct_fcat  TYPE lvc_t_fcat.

  DATA: lt_dfies  TYPE STANDARD TABLE OF dfies,
        ls_dfies  TYPE dfies,
        ls_fcat   TYPE lvc_s_fcat,
        lv_dummy  TYPE fieldname.

  REFRESH ct_fcat.

*--------------------------------------------------------------------*
* 1) Lấy metadata DDIC
*--------------------------------------------------------------------*
  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      tabname   = iv_tab
      langu     = sy-langu
      all_types = 'X'
    TABLES
      dfies_tab = lt_dfies.
*    EXCEPTIONS
*      OTHERS    = 1.

  "Bỏ MANDT, CELLTAB nếu có
  DELETE lt_dfies WHERE fieldname = 'MANDT' OR fieldname = 'CELLTAB'.

*--------------------------------------------------------------------*
* 2) DỌN SẠCH THÔNG TIN CURRENCY / QUANTITY KHÔNG HỢP LỆ
*    (đây là chỗ fix dump GETWA_NOT_ASSIGNED)
*--------------------------------------------------------------------*
  LOOP AT lt_dfies INTO ls_dfies.

    IF ls_dfies-datatype = 'CURR' OR ls_dfies-datatype = 'QUAN'.

      "Chỉ giữ ref_field nếu:
      " - ref_table = chính table staging
      " - ref_field tồn tại trong table
      IF ls_dfies-reftable IS INITIAL
      OR  ls_dfies-reffield IS INITIAL
      OR  ls_dfies-reftable <> iv_tab.

        "=> Ref không hợp lệ, xoá luôn
        CLEAR: ls_dfies-reffield,
               ls_dfies-reftable.

      ELSE.
        "Ref_table = iv_tab, kiểm tra ref_field có thật không
        SELECT SINGLE fieldname
          FROM dd03l
          WHERE tabname  = @iv_tab
            AND fieldname = @ls_dfies-reffield
          INTO @lv_dummy.

        IF sy-subrc <> 0.
          CLEAR: ls_dfies-reffield,
                 ls_dfies-reftable.
        ENDIF.
      ENDIF.

      "Ghi lại vào LT_DFIES
      MODIFY lt_dfies FROM ls_dfies.
    ENDIF.

  ENDLOOP.

*--------------------------------------------------------------------*
* 3) Build field catalog từ DFIES đã được "sanitize"
*--------------------------------------------------------------------*
  LOOP AT lt_dfies INTO ls_dfies.

    CLEAR ls_fcat.

    ls_fcat-fieldname = ls_dfies-fieldname.
    ls_fcat-ref_table = iv_tab.
    ls_fcat-ref_field = ls_dfies-fieldname.

    ls_fcat-coltext   =
      COND #( WHEN ls_dfies-scrtext_l IS NOT INITIAL THEN ls_dfies-scrtext_l
              WHEN ls_dfies-scrtext_m IS NOT INITIAL THEN ls_dfies-scrtext_m
              WHEN ls_dfies-scrtext_s IS NOT INITIAL THEN ls_dfies-scrtext_s
              ELSE ls_dfies-fieldname ).

    "Đảm bảo không còn vết currency/quantity nào trong FCAT
    IF ls_dfies-datatype = 'CURR' OR ls_dfies-datatype = 'QUAN'.
      CLEAR: ls_fcat-cfieldname,
             ls_fcat-qfieldname,
             ls_fcat-currency,
             ls_fcat-quantity.
    ENDIF.

    APPEND ls_fcat TO ct_fcat.

  ENDLOOP.

ENDFORM.
*--------------------------------------------------------------------*
* FORM GET_OR_CREATE_REQID
*--------------------------------------------------------------------*
FORM GET_OR_CREATE_REQID
  USING    IV_PREFIX TYPE C
           IV_CONTEXT TYPE TABNAME
  CHANGING CV_REQID  TYPE ZEFA25_REQ_ID.

  DATA: LV_LAST_ID  TYPE ZEFA25_REQ_ID,
        LV_NUM_PART TYPE I,
        LV_NEW_TEXT TYPE CHAR9.

  IF GV_IS_INIT = ABAP_FALSE.
    SELECT MAX( REQ_ID ) INTO LV_LAST_ID FROM ZCUST_BP_STG_GEN.
    SELECT MAX( REQ_ID ) FROM ZCUST_BP_STG_FI INTO @DATA(LV_FI_ID).
    IF LV_FI_ID > LV_LAST_ID. LV_LAST_ID = LV_FI_ID. ENDIF.
    SELECT MAX( REQ_ID ) FROM ZCUST_BP_STG_SA INTO @DATA(LV_SA_ID).
    IF LV_SA_ID > LV_LAST_ID. LV_LAST_ID = LV_SA_ID. ENDIF.
    SELECT MAX( REQ_ID ) FROM ZCUST_BP_STG_CR INTO @DATA(LV_CR_ID).
    IF LV_CR_ID > LV_LAST_ID. LV_LAST_ID = LV_CR_ID. ENDIF.

    IF LV_LAST_ID IS INITIAL.
      GV_LAST_NUM = 0.
    ELSE.
      LV_NUM_PART = LV_LAST_ID+3(9).
      GV_LAST_NUM = LV_NUM_PART.
    ENDIF.

    GV_IS_INIT = ABAP_TRUE.
  ENDIF.

  GV_LAST_NUM += 1.

  LV_NEW_TEXT = GV_LAST_NUM.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = LV_NEW_TEXT
    IMPORTING
      OUTPUT = LV_NEW_TEXT.

  CONCATENATE IV_PREFIX LV_NEW_TEXT INTO CV_REQID.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form REFRESH_SUMMARY_HEADER
*&---------------------------------------------------------------------*
FORM REFRESH_SUMMARY_HEADER.

  TYPE-POOLS sdydo.

  DATA lo_doc TYPE REF TO cl_dd_document.
  IF go_doc_hdr_main IS INITIAL.
    CREATE OBJECT go_doc_hdr_main.
  ENDIF.
  lo_doc = go_doc_hdr_main.

  lo_doc->initialize_document( ).

  "=======================================================
  " 1. LOGIC TÍNH TOÁN (GIỮ NGUYÊN)
  "=======================================================
  DATA(lv_r_gen) = REDUCE i( INIT x = 0 FOR wa_ge IN gt_gen WHERE ( status = 'READY' ) NEXT x = x + 1 ).
  DATA(lv_e_gen) = REDUCE i( INIT x = 0 FOR wa_ge IN gt_gen WHERE ( status = 'ERROR' ) NEXT x = x + 1 ).
  DATA(lv_r_fi)  = REDUCE i( INIT x = 0 FOR wa_fi IN gt_fi  WHERE ( status = 'READY' ) NEXT x = x + 1 ).
  DATA(lv_e_fi)  = REDUCE i( INIT x = 0 FOR wa_fi IN gt_fi  WHERE ( status = 'ERROR' ) NEXT x = x + 1 ).
  DATA(lv_r_sa)  = REDUCE i( INIT x = 0 FOR wa_sa IN gt_sa  WHERE ( status = 'READY' ) NEXT x = x + 1 ).
  DATA(lv_e_sa)  = REDUCE i( INIT x = 0 FOR wa_sa IN gt_sa  WHERE ( status = 'ERROR' ) NEXT x = x + 1 ).
  DATA(lv_r_cr)  = REDUCE i( INIT x = 0 FOR wa_cr IN gt_cr  WHERE ( status = 'READY' ) NEXT x = x + 1 ).
  DATA(lv_e_cr)  = REDUCE i( INIT x = 0 FOR wa_cr IN gt_cr  WHERE ( status = 'ERROR' ) NEXT x = x + 1 ).

  DATA: lv_ready_tot TYPE i,
        lv_error_tot TYPE i.

  lv_ready_tot = lv_r_gen + lv_r_fi + lv_r_sa + lv_r_cr.
  lv_error_tot = lv_e_gen + lv_e_fi + lv_e_sa + lv_e_cr.

  DATA(lv_active_txt) = SWITCH string( gv_active_view
    WHEN 'G' THEN 'GEN'
    WHEN 'F' THEN 'FI'
    WHEN 'S' THEN 'SA'
    WHEN 'C' THEN 'CR'
    ELSE 'None' ).

  DATA: lv_date_str TYPE string.
  lv_date_str = |{ sy-datum DATE = User } { sy-uzeit TIME = User }|.

  "=======================================================
  " 2. HTML RENDERING (COMPACT VERSION)
  "=======================================================
  DATA: lt_table TYPE STANDARD TABLE OF w3html,
        ls_row   TYPE w3html.

  CLEAR lt_table.

  " --- CONTAINER: Giảm width cứng, dùng max-width để gọn hơn ---
  ls_row-line = '<div style="max-width:480px; width:100%; font-family:''Segoe UI'', Arial, sans-serif; ' &&
                'border-radius:8px; box-shadow:0 4px 12px rgba(0,0,0,0.1); overflow:hidden; background:#fff; border:1px solid #e5e7eb;">'.
  APPEND ls_row TO lt_table.

  " --- HEADER: Padding nhỏ hơn (10px), Font nhỏ hơn ---
  ls_row-line = '<div style="background:linear-gradient(135deg, #667eea 0%, #764ba2 100%); ' &&
                'color:#ffffff; padding:10px 15px; display:flex; justify-content:space-between; align-items:center;">'.
  APPEND ls_row TO lt_table.

  " Title & Subtitle gom lại
  ls_row-line = '<div><h3 style="margin:0; font-size:14px; font-weight:600;">Customer Upload Summary</h3>' &&
                '<span style="font-size:10px; opacity:0.8;">Status Overview</span></div>'.
  APPEND ls_row TO lt_table.

  " Đưa Active View lên Header luôn để tiết kiệm chỗ
  ls_row-line = '<div style="background:rgba(255,255,255,0.2); padding:2px 8px; border-radius:10px; font-size:10px;">' &&
                'View: <b>' && lv_active_txt && '</b></div>'.
  APPEND ls_row TO lt_table.

  ls_row-line = '</div>'.
  APPEND ls_row TO lt_table.

  " --- BODY ---
  ls_row-line = '<div style="padding:10px;">'. " Giảm padding body từ 20px -> 10px
  APPEND ls_row TO lt_table.

  ls_row-line = '<style> .stat-table td, .stat-table th { padding: 6px 4px !important; } </style>'. " CSS ép padding nhỏ
  APPEND ls_row TO lt_table.

  ls_row-line = '<table class="stat-table" style="width:100%; border-collapse:collapse; font-size:12px;" border="0">'.
  APPEND ls_row TO lt_table.

  " ROW 1: HEADER COLUMNS (Font 10px)
  ls_row-line = '<tr style="border-bottom:1px solid #f0f0f0;">'.
  APPEND ls_row TO lt_table.
  ls_row-line = '<th style="text-align:left; color:#6b7280; font-size:10px; text-transform:uppercase;">Metric</th>'.
  APPEND ls_row TO lt_table.
  ls_row-line = '<th style="color:#4f46e5;">GEN</th> <th style="color:#7c3aed;">FI</th>' &&
                '<th style="color:#db2777;">SA</th>  <th style="color:#dc2626;">CR</th>'.
  APPEND ls_row TO lt_table.
  ls_row-line = '</tr>'.
  APPEND ls_row TO lt_table.

  " --- STYLE CHO BADGE SỐ LIỆU (NHỎ GỌN) ---
  " Thay vì nút to, dùng box nhỏ: padding: 3px 10px, font-size: 13px
  DATA(lv_style_ready) = 'display:inline-block; background:#dcfce7; color:#166534; padding:3px 10px; border-radius:6px; font-weight:700; font-size:13px; min-width:25px;'.
  DATA(lv_style_error) = 'display:inline-block; background:#fee2e2; color:#991b1b; padding:3px 10px; border-radius:6px; font-weight:700; font-size:13px; min-width:25px;'.

  " ROW 2: READY
  ls_row-line = '<tr>'.
  APPEND ls_row TO lt_table.
  ls_row-line = '<td style="font-weight:600; color:#059669;">✓ Ready</td>'.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_ready }">{ lv_r_gen }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_ready }">{ lv_r_fi }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_ready }">{ lv_r_sa }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_ready }">{ lv_r_cr }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = '</tr>'.
  APPEND ls_row TO lt_table.

  " ROW 3: ERROR
  ls_row-line = '<tr>'.
  APPEND ls_row TO lt_table.
  ls_row-line = '<td style="font-weight:600; color:#dc2626;">✕ Error</td>'.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_error }">{ lv_e_gen }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_error }">{ lv_e_fi }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_error }">{ lv_e_sa }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = |<td style="text-align:center;"><span style="{ lv_style_error }">{ lv_e_cr }</span></td>|.
  APPEND ls_row TO lt_table.
  ls_row-line = '</tr>'.
  APPEND ls_row TO lt_table.

  ls_row-line = '</table>'.
  APPEND ls_row TO lt_table.

  " --- TOTAL ROW (SLIM VERSION) ---
  " Thay vì Box riêng, làm 1 thanh bar nhỏ ngay dưới bảng
  ls_row-line = '<div style="margin-top:10px; padding-top:8px; border-top:1px dashed #e5e7eb; ' &&
                'display:flex; align-items:center; justify-content:space-between; font-size:12px;">'.
  APPEND ls_row TO lt_table.

  ls_row-line = '<span style="font-weight:700; color:#4b5563;">TOTAL STATS</span>'.
  APPEND ls_row TO lt_table.

  ls_row-line =
    |<div><span style="color:#166534; margin-right:10px; font-weight:600;">Ready: { lv_ready_tot }</span> | &&
    |<span style="color:#991b1b; font-weight:600;">Error: { lv_error_tot }</span></div>|.
  APPEND ls_row TO lt_table.

  ls_row-line = '</div>'. " End Total Row
  APPEND ls_row TO lt_table.

  ls_row-line = '</div>'. " End Body
  APPEND ls_row TO lt_table.

  " --- FOOTER (SIÊU GỌN) ---
  ls_row-line = '<div style="background:#f9fafb; padding:6px 15px; border-top:1px solid #e5e7eb; ' &&
                'font-size:10px; color:#9ca3af; display:flex; justify-content:space-between;">'.
  APPEND ls_row TO lt_table.

  ls_row-line = '<span>' && lv_date_str && '</span>'.
  APPEND ls_row TO lt_table.
  ls_row-line = '<span>' && sy-uname && '</span>'.
  APPEND ls_row TO lt_table.

  ls_row-line = '</div></div>'. " End Footer & Container
  APPEND ls_row TO lt_table.

  " Render
  lo_doc->add_static_html( table_with_html = lt_table ).
  lo_doc->display_document( reuse_control = abap_true parent = go_cont_header ).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form derive_reqid_for_log
*&---------------------------------------------------------------------*
*&      <-- LV_REQID
*&---------------------------------------------------------------------*
FORM DERIVE_REQID_FOR_LOG CHANGING CV_REQID TYPE ZEFA25_REQ_ID.
  FIELD-SYMBOLS: <RID> TYPE ANY.
  DATA: LS_ANY TYPE TY_GEN.

  READ TABLE GT_GEN INTO LS_ANY INDEX 1.
  IF SY-SUBRC = 0.
    ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE LS_ANY TO <RID>.
    IF SY-SUBRC = 0 AND <RID> IS ASSIGNED AND <RID> IS NOT INITIAL.
      CV_REQID = <RID>.
      RETURN.
    ENDIF.
  ENDIF.

  DATA LS_FI TYPE TY_FI.
  READ TABLE GT_FI INTO LS_FI INDEX 1.
  IF SY-SUBRC = 0.
    ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE LS_FI TO <RID>.
    IF SY-SUBRC = 0 AND <RID> IS ASSIGNED AND <RID> IS NOT INITIAL.
      CV_REQID = <RID>.
      RETURN.
    ENDIF.
  ENDIF.

  DATA LS_SA TYPE TY_SA.
  READ TABLE GT_SA INTO LS_SA INDEX 1.
  IF SY-SUBRC = 0.
    ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE LS_SA TO <RID>.
    IF SY-SUBRC = 0 AND <RID> IS ASSIGNED AND <RID> IS NOT INITIAL.
      CV_REQID = <RID>.
      RETURN.
    ENDIF.
  ENDIF.

  DATA LS_CR TYPE TY_CR.
  READ TABLE GT_CR INTO LS_CR INDEX 1.
  IF SY-SUBRC = 0.
    ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE LS_CR TO <RID>.
    IF SY-SUBRC = 0 AND <RID> IS ASSIGNED AND <RID> IS NOT INITIAL.
      CV_REQID = <RID>.
      RETURN.
    ENDIF.
  ENDIF.

  CLEAR CV_REQID.
  CV_REQID = |REQTMP{ SY-UZEIT+0(6) }|.
ENDFORM.
*  --------------------------------------------------------------------*
*   FORM READ_EXCEL_WITH_OFFSET
*  --------------------------------------------------------------------*
  FORM READ_EXCEL_WITH_OFFSET
    USING
      IO_WS     TYPE REF TO ZCL_EXCEL_WORKSHEET
      IV_TAB    TYPE TABNAME
      IV_MODE   TYPE CHAR10
    CHANGING
      CT_DATA   TYPE STANDARD TABLE.

    TYPES: BEGIN OF TY_COLMAP,
             COL       TYPE I,
             FIELDNAME TYPE STRING,
           END OF TY_COLMAP.

    DATA: LT_DFIES   TYPE STANDARD TABLE OF DFIES,
          LT_COLMAP  TYPE STANDARD TABLE OF TY_COLMAP,
          LS_COLMAP  TYPE TY_COLMAP,
          LV_MAX_ROW TYPE I,
          LV_MAX_COL TYPE I,
          LV_ROW     TYPE I,
          LV_VAL     TYPE STRING,
          LV_HDR     TYPE STRING,
          LV_LINE    TYPE I,
          LV_RC      TYPE I,
          LV_GUID    TYPE ZEXCEL_CELL_STYLE,
          LV_FORMULA TYPE STRING.

    FIELD-SYMBOLS: <FS_LINE> TYPE ANY,
                   <F_FIELD> TYPE ANY.
    FIELD-SYMBOLS: <LS_LINE> TYPE ANY.

    CALL FUNCTION 'DDIF_FIELDINFO_GET'
      EXPORTING
        TABNAME   = IV_TAB
        LANGU     = SY-LANGU
        ALL_TYPES = 'X'
      TABLES
        DFIES_TAB = LT_DFIES.

    DELETE LT_DFIES WHERE FIELDNAME = 'MANDT'.

    LV_MAX_COL = IO_WS->GET_HIGHEST_COLUMN( ).

    DO LV_MAX_COL TIMES.
      DATA(LV_COL) = SY-INDEX.
      CLEAR: LV_HDR, LV_RC, LV_GUID, LV_FORMULA.

      IO_WS->GET_CELL(
        EXPORTING IP_ROW = 3 IP_COLUMN = LV_COL
        IMPORTING EP_VALUE = LV_HDR EP_RC = LV_RC EP_GUID = LV_GUID EP_FORMULA = LV_FORMULA ).

      IF LV_HDR IS INITIAL.
        CONTINUE.
      ENDIF.

      " Chuẩn hoá header đọc được
      DATA(LV_HDR_NORM) = CONV STRING( LV_HDR ).
      PERFORM NORM_HDR USING LV_HDR_NORM CHANGING LV_HDR_NORM.

      DATA(LV_FOUND) = ''.
      LOOP AT LT_DFIES INTO DATA(LS_DF).
        DATA(L_TRY1) = CONV STRING( LS_DF-FIELDNAME ).
        DATA(L_TRY2) = CONV STRING( LS_DF-SCRTEXT_L ).
        DATA(L_TRY3) = CONV STRING( LS_DF-SCRTEXT_M ).
        DATA(L_TRY4) = CONV STRING( LS_DF-SCRTEXT_S ).
        DATA(L_TRY5) = CONV STRING( LS_DF-REPTEXT ).

        PERFORM NORM_HDR USING L_TRY1 CHANGING L_TRY1.
        PERFORM NORM_HDR USING L_TRY2 CHANGING L_TRY2.
        PERFORM NORM_HDR USING L_TRY3 CHANGING L_TRY3.
        PERFORM NORM_HDR USING L_TRY4 CHANGING L_TRY4.
        PERFORM NORM_HDR USING L_TRY5 CHANGING L_TRY5.

        IF LV_HDR_NORM = L_TRY1 OR LV_HDR_NORM = L_TRY2 OR LV_HDR_NORM = L_TRY3
           OR LV_HDR_NORM = L_TRY4 OR LV_HDR_NORM = L_TRY5.
          LS_COLMAP-COL       = LV_COL.
          LS_COLMAP-FIELDNAME = LS_DF-FIELDNAME.
          APPEND LS_COLMAP TO LT_COLMAP.
          LV_FOUND = 'X'.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF LV_FOUND IS INITIAL.
        DATA(LV_ALIAS) = LV_HDR_NORM.

        IF LV_ALIAS = 'BPCATEGORY'.
          LS_COLMAP-FIELDNAME = 'BP_TYPE'.
        ELSEIF LV_ALIAS = 'CUSTOMERROLE'.
          LS_COLMAP-FIELDNAME = 'CUSTOMER_ROLE'.
        ELSEIF LV_ALIAS = 'FIRSTNAME'.
          LS_COLMAP-FIELDNAME = 'FIRST_NAME'.
        ELSEIF LV_ALIAS = 'LASTNAME'.
          LS_COLMAP-FIELDNAME = 'LAST_NAME'.
        ELSEIF LV_ALIAS = 'SEARCHTERM1'.
          LS_COLMAP-FIELDNAME = 'SORT1'.
        ELSEIF LV_ALIAS = 'SEARCHTERM2'.
          LS_COLMAP-FIELDNAME = 'SORT2'.
        ELSEIF LV_ALIAS = 'HOUSENUMBER'.
          LS_COLMAP-FIELDNAME = 'HOUSE_NUM'.
        ELSEIF LV_ALIAS = 'CITY'.
          LS_COLMAP-FIELDNAME = 'CITY1'.
        ELSEIF LV_ALIAS = 'DISTRICT'.
          LS_COLMAP-FIELDNAME = 'CITY2'.
        ELSEIF LV_ALIAS = 'LANGUAGE' OR LV_ALIAS = 'LANGU'.
          LS_COLMAP-FIELDNAME = 'LANGU'.
        ELSEIF LV_ALIAS = 'TIMEZONE'.
          LS_COLMAP-FIELDNAME = 'TIME_ZONE'.
        ELSEIF LV_ALIAS = 'TAXJURISDICTION'.
          LS_COLMAP-FIELDNAME = 'TAXJURCODE'.
        ELSEIF LV_ALIAS = 'TELEPHONE' OR LV_ALIAS = 'TELNUMBER'.
          LS_COLMAP-FIELDNAME = 'TEL_NUMBER'.
        ELSEIF LV_ALIAS = 'MOBILEPHONE'.
          LS_COLMAP-FIELDNAME = 'MOB_NUMBER'.
        ELSEIF LV_ALIAS = 'FAX'.
          LS_COLMAP-FIELDNAME = 'FAX_NUMBER'.
        ELSEIF LV_ALIAS = 'EMAILADDRESS'.
          LS_COLMAP-FIELDNAME = 'EMAIL'.
        ELSEIF LV_ALIAS = 'VALIDFROM'.
          LS_COLMAP-FIELDNAME = 'ADDR_VALID_FROM'.

          "=== Sales Area Data alias ===
        ELSEIF LV_ALIAS = 'SALESORGANIZATION' OR LV_ALIAS = 'VKORG'.
          LS_COLMAP-FIELDNAME = 'VKORG'.
        ELSEIF LV_ALIAS = 'DISTRIBUTIONCHANNEL' OR LV_ALIAS = 'VTWEG'.
          LS_COLMAP-FIELDNAME = 'VTWEG'.
        ELSEIF LV_ALIAS = 'DIVISION' OR LV_ALIAS = 'SPART'.
          LS_COLMAP-FIELDNAME = 'SPART'.
        ELSEIF LV_ALIAS = 'SALESDISTRICT' OR LV_ALIAS = 'BZIRK'.
          LS_COLMAP-FIELDNAME = 'BZIRK'.
        ELSEIF LV_ALIAS = 'CUSTOMERGROUP' OR LV_ALIAS = 'KDGRP'.
          LS_COLMAP-FIELDNAME = 'KDGRP'.
        ELSEIF LV_ALIAS = 'SALESOFFICE' OR LV_ALIAS = 'VKBUR'.
          LS_COLMAP-FIELDNAME = 'VKBUR'.
        ELSEIF LV_ALIAS = 'ORDERPROBABILITY' OR LV_ALIAS = 'AWAHR'.
          LS_COLMAP-FIELDNAME = 'AWAHR'.
        ELSEIF LV_ALIAS = 'CURRENCY' OR LV_ALIAS = 'WAERS'.
          LS_COLMAP-FIELDNAME = 'WAERS'.
        ELSEIF LV_ALIAS = 'CUSTPRICPROCEDURE' OR LV_ALIAS = 'KALKS'.
          LS_COLMAP-FIELDNAME = 'KALKS'.
        ELSEIF LV_ALIAS = 'DELIVERYPRIORITY' OR LV_ALIAS = 'LPRIO'.
          LS_COLMAP-FIELDNAME = 'LPRIO'.
        ELSEIF LV_ALIAS = 'DELIVERINGPLANT' OR LV_ALIAS = 'VWERK'.
          LS_COLMAP-FIELDNAME = 'VWERK'.
        ELSEIF LV_ALIAS = 'SHIPPINGCONDITIONS' OR LV_ALIAS = 'VSBED'.
          LS_COLMAP-FIELDNAME = 'VSBED'.
        ELSEIF LV_ALIAS = 'PARTDLVITEM' OR LV_ALIAS = 'KZTLF'.
          LS_COLMAP-FIELDNAME = 'KZTLF'.
        ELSEIF LV_ALIAS = 'INCOTERMS' OR LV_ALIAS = 'INCO1'.
          LS_COLMAP-FIELDNAME = 'INCO1'.
        ELSEIF LV_ALIAS = 'INCOTERMSLOCATION1' OR LV_ALIAS = 'INCO2_L'.
          LS_COLMAP-FIELDNAME = 'INCO2_L'.
        ELSEIF LV_ALIAS = 'ACCTASSMTGRPCUST' OR LV_ALIAS = 'KTGRD'.
          LS_COLMAP-FIELDNAME = 'KTGRD'.
        ELSEIF LV_ALIAS = 'TERMSOFPAYMENT'.
          LS_COLMAP-FIELDNAME = 'ZTERM'.

          "=== Credit Data alias ===
        ELSEIF lv_alias CS 'RULE' AND lv_alias CS 'LIMIT'.
          ls_colmap-fieldname = 'LIMIT_RULE'.
        ELSEIF LV_ALIAS = 'CREDITSEGMENT' OR LV_ALIAS = 'SEGMENT'.
          LS_COLMAP-FIELDNAME = 'SEGMENT'.
        ELSEIF LV_ALIAS = 'CREDITCHECKRULE' OR LV_ALIAS = 'CHECKRULE'.
          LS_COLMAP-FIELDNAME = 'CHECK_RULE'.
        ELSEIF LV_ALIAS = 'SCOREVALIDTO' OR LV_ALIAS = 'VALIDTO' OR LV_ALIAS = 'VALIDTOSCORE'.
          LS_COLMAP-FIELDNAME = 'VALID_TO'.
        ELSEIF LV_ALIAS = 'SCORECHANGEDON' OR LV_ALIAS = 'DATECREDITSTANDING'.
          LS_COLMAP-FIELDNAME = 'RATING_CHG_DATE'.
        ELSEIF LV_ALIAS = 'RISKCLASS'.
          LS_COLMAP-FIELDNAME = 'RISK_CLASS'.
        ELSEIF LV_ALIAS = 'FORMULA' OR LV_ALIAS = 'FORMULAFORCALCULATION'.
          LS_COLMAP-FIELDNAME = 'FORMULA'.
        ELSEIF LV_ALIAS = 'SCORE'.
          LS_COLMAP-FIELDNAME = 'SCORE'.
        ELSEIF LV_ALIAS = 'CUSTOMERCREDITGROUP' OR LV_ALIAS = 'CREDITGROUP'.
          LS_COLMAP-FIELDNAME = 'CREDIT_GROUP'.
        ELSEIF LV_ALIAS = 'LIMITNOTDEFINED'.
          LS_COLMAP-FIELDNAME = 'LIMIT_NOT_DEFINED'.
        ELSEIF LV_ALIAS = 'LIMITDEFINED' OR LV_ALIAS = 'LIMITDEFINEDFLAG'.
          LS_COLMAP-FIELDNAME = 'LIMIT_DEFINED'.
        ELSEIF LV_ALIAS = 'CREDITLIMIT' OR LV_ALIAS = 'LIMIT'.
          LS_COLMAP-FIELDNAME = 'LIMIT'.
        ELSEIF lv_alias CS 'VALID' AND lv_alias CS 'REQUEST'.
          ls_colmap-fieldname = 'LIM_VAL_DATE_REQ'.
        ELSEIF LV_ALIAS = 'SPECIALATTENTION'.
          LS_COLMAP-FIELDNAME = 'SPECIAL_ATTENTION'.
        ELSEIF LV_ALIAS = 'BLOCKEDINCREDITMANAGEMENT' OR LV_ALIAS = 'BLOCKED'.
          LS_COLMAP-FIELDNAME = 'BLOCKED_IN_CREDIT_MGMT'.
        ELSEIF LV_ALIAS = 'REASONFORBLOCKINCREDITMANAGEMENT' OR LV_ALIAS = 'BLOCKREASON'.
          LS_COLMAP-FIELDNAME = 'BLOCK_REASON'.
        ELSEIF LV_ALIAS = 'DATEINFORMATYYYYMMSSIN8CHARACTERS' OR LV_ALIAS = 'RESUBMISSIONON'.
          LS_COLMAP-FIELDNAME = 'RESUBMISSION_ON'.
        ELSE.
          CONTINUE.
        ENDIF.

        LS_COLMAP-COL = LV_COL.
        APPEND LS_COLMAP TO LT_COLMAP.
      ENDIF.
    ENDDO.

    DATA: LT_FIELDTYPE TYPE HASHED TABLE OF STRING WITH UNIQUE KEY TABLE_LINE.

    LOOP AT LT_DFIES INTO DATA(LS_DFT).
      INSERT |{ LS_DFT-fieldname }#{ LS_DFT-datatype }| INTO TABLE LT_FIELDTYPE.
    ENDLOOP.

    LV_MAX_ROW = IO_WS->GET_HIGHEST_ROW( ).

    DO ( LV_MAX_ROW - 3 ) TIMES.
      LV_ROW = SY-INDEX + 3.

      DATA(LV_ANY) = ''.
      LOOP AT LT_COLMAP INTO LS_COLMAP.
        CLEAR LV_VAL.
        IO_WS->GET_CELL(
          EXPORTING IP_ROW = LV_ROW IP_COLUMN = LS_COLMAP-COL
          IMPORTING EP_VALUE = LV_VAL ).
        IF LV_VAL IS NOT INITIAL.
          LV_ANY = 'X'.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF LV_ANY IS INITIAL.
        CONTINUE.
      ENDIF.

      APPEND INITIAL LINE TO CT_DATA ASSIGNING <FS_LINE>.

      ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE <fs_line> TO <f_field>.
      IF <f_field> IS ASSIGNED.

        IF iv_mode = 'RESUBMIT'.

          READ TABLE lt_colmap INTO ls_colmap WITH KEY fieldname = 'REQ_ID'.
          IF sy-subrc = 0.
            io_ws->get_cell(
              EXPORTING ip_row = lv_row ip_column = ls_colmap-col
              IMPORTING ep_value = lv_val ).
            IF lv_val IS NOT INITIAL.
              <f_field> = lv_val.
            ENDIF.
          ENDIF.
        ELSE.
          DATA(ls_map) = VALUE ty_reqmap( ).
          IF iv_tab = 'ZCUST_BP_STG_GEN'.

            DATA(lv_new_reqid) = VALUE zefa25_req_id( ).
            PERFORM get_or_create_reqid USING 'REQ' iv_tab CHANGING lv_new_reqid.

            ls_map-excel_row = lv_row.
            ls_map-req_id    = lv_new_reqid.
            APPEND ls_map TO gt_reqmap.

            <f_field> = lv_new_reqid.

          ELSEIF iv_tab = 'ZCUST_BP_STG_CR'.

            READ TABLE gt_reqmap INTO ls_map WITH KEY excel_row = lv_row.
            IF sy-subrc = 0 AND ls_map-req_id IS NOT INITIAL.

              <f_field> = ls_map-req_id.

            ELSE.
              ASSIGN COMPONENT 'STATUS' OF STRUCTURE <fs_line> TO <f_field>.
              IF <f_field> IS ASSIGNED.
                <f_field> = 'ERROR'.
              ENDIF.

              zcl_fa25sap07_validator=>add_error(
                iv_field = 'REQ_ID'
                iv_msg   = |CR row (Excel row { lv_row }) cannot be mapped to any GEN REQ_ID.|
              ).

              CONTINUE.
            ENDIF.

          ELSE.

            READ TABLE gt_reqmap INTO ls_map WITH KEY excel_row = lv_row.
            IF sy-subrc = 0.

              <f_field> = ls_map-req_id.

            ELSE.
              DATA(lv_new_reqid2) = VALUE zefa25_req_id( ).
              PERFORM get_or_create_reqid USING 'REQ' iv_tab CHANGING lv_new_reqid2.
              <f_field> = lv_new_reqid2.
            ENDIF.

          ENDIF.
        ENDIF.
      ENDIF.

      ASSIGN COMPONENT 'STATUS' OF STRUCTURE <FS_LINE> TO <F_FIELD>.
      IF <F_FIELD> IS ASSIGNED.
        IF IV_MODE = 'RESUBMIT'.
          <F_FIELD> = 'ERROR'.
        ELSE.
          <F_FIELD> = 'NEW'.
        ENDIF.
      ENDIF.

      LOOP AT LT_COLMAP INTO LS_COLMAP.

        IO_WS->GET_CELL(
          EXPORTING ip_row = LV_ROW ip_column = LS_COLMAP-col
          IMPORTING ep_value = LV_VAL ).

        ASSIGN COMPONENT LS_COLMAP-fieldname OF STRUCTURE <FS_LINE> TO <F_FIELD>.
        IF <F_FIELD> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.

        " Tìm datatype từ DFIES
        READ TABLE LT_DFIES INTO LS_DF
          WITH KEY fieldname = LS_COLMAP-fieldname BINARY SEARCH.

        IF sy-subrc = 0 AND LS_DF-datatype = 'DATS'.
          DATA(LV_NORM) = LV_VAL.
          PERFORM normalize_date_field USING LS_COLMAP-fieldname CHANGING LV_NORM.
          <F_FIELD> = LV_NORM.
        ELSE.
          <F_FIELD> = LV_VAL.
        ENDIF.

      ENDLOOP.

      IF iv_mode = 'NEW'.

        "==== CREATED_BY ====
        ASSIGN COMPONENT 'CREATED_BY' OF STRUCTURE <FS_LINE> TO <F_FIELD>.
        IF <F_FIELD> IS ASSIGNED.
          <F_FIELD> = sy-uname.
        ENDIF.

        "==== CREATED_AT ====
        ASSIGN COMPONENT 'CREATED_AT' OF STRUCTURE <FS_LINE> TO <F_FIELD>.
        IF <F_FIELD> IS ASSIGNED.
          <F_FIELD> = |{ sy-datum }{ sy-uzeit }|.
        ENDIF.

      ELSEIF iv_mode = 'RESUBMIT'.

        "=== CHANGED_BY – force luôn system user ===
        ASSIGN COMPONENT 'CHANGED_BY' OF STRUCTURE <FS_LINE> TO <F_FIELD>.
        IF <F_FIELD> IS ASSIGNED.
          <F_FIELD> = sy-uname.
        ENDIF.

        "=== CHANGED_AT – force luôn system date ===
        ASSIGN COMPONENT 'CHANGED_AT' OF STRUCTURE <FS_LINE> TO <F_FIELD>.
        IF <F_FIELD> IS ASSIGNED.
          <F_FIELD> = sy-datum.  "CHỈ date, không dùng timestamp
        ENDIF.
      ENDIF.
    ENDDO.

ENDFORM.
*--------------------------------------------------------------------*
* Helper
*--------------------------------------------------------------------*
FORM NORM_HDR USING    IV_TEXT TYPE STRING
              CHANGING CV_NORM TYPE STRING.
  CV_NORM = IV_TEXT.
  IF CV_NORM IS INITIAL.
    RETURN.
  ENDIF.

  "UPPERCASE
  TRANSLATE cv_norm TO UPPER CASE.

  "REMOVE ALL NON ALPHANUMERIC CHARACTERS
  REPLACE ALL OCCURRENCES OF REGEX '[^A-Z0-9]' IN cv_norm WITH ''.

ENDFORM.
*---------------------------------------------------------------------*
* FORM MAP_GEN_TITLE_TEXT_TO_CODE
*---------------------------------------------------------------------*
FORM map_gen_title_text_to_code
  CHANGING cv_title TYPE zcust_bp_stg_gen-title.

  CASE cv_title.
    WHEN 'Ms.'.
      cv_title = '0001'.
    WHEN 'Mr.'.
      cv_title = '0002'.
    WHEN 'Company'.
      cv_title = '0003'.
    WHEN 'Mr. and Mrs.'.
      cv_title = '0004'.
    WHEN OTHERS.
  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form highlight_error_cells
*&---------------------------------------------------------------------*
FORM HIGHLIGHT_CELLS USING IT_ERRS TYPE ZCL_FA25SAP07_VALIDATOR=>TY_ERROR_TAB.
  DATA: LS_COLOR TYPE LVC_S_SCOL.

  LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<GEN_CLEAR>).
    CLEAR <GEN_CLEAR>-CELLTAB.
  ENDLOOP.
  LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<FI_CLEAR>).
    CLEAR <FI_CLEAR>-CELLTAB.
  ENDLOOP.
  LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<SA_CLEAR>).
    CLEAR <SA_CLEAR>-CELLTAB.
  ENDLOOP.
  LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<CR_CLEAR>).
    CLEAR <CR_CLEAR>-CELLTAB.
  ENDLOOP.

  LOOP AT IT_ERRS ASSIGNING FIELD-SYMBOL(<ERR>).

    "=== GEN ===
    READ TABLE GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<GEN>)
         WITH KEY REQ_ID = <ERR>-REQID .
    IF SY-SUBRC = 0.
      CLEAR LS_COLOR.
      LS_COLOR-FNAME        = <ERR>-FIELD.
      LS_COLOR-COLOR-COL    = 6.
      LS_COLOR-COLOR-INT    = 0.
      LS_COLOR-COLOR-INV    = 0.
      APPEND LS_COLOR TO <GEN>-CELLTAB.
    ENDIF.

    "=== FI ===
    READ TABLE GT_FI_ALV ASSIGNING FIELD-SYMBOL(<FI>)
         WITH KEY REQ_ID = <ERR>-REQID .
    IF SY-SUBRC = 0.
      CLEAR LS_COLOR.
      LS_COLOR-FNAME        = <ERR>-FIELD.
      LS_COLOR-COLOR-COL    = 6.
      LS_COLOR-COLOR-INT    = 0.
      LS_COLOR-COLOR-INV    = 0.
      APPEND LS_COLOR TO <FI>-CELLTAB.
    ENDIF.

    "=== SA ===
    READ TABLE GT_SA_ALV ASSIGNING FIELD-SYMBOL(<SA>)
         WITH KEY REQ_ID = <ERR>-REQID .
    IF SY-SUBRC = 0.
      CLEAR LS_COLOR.
      LS_COLOR-FNAME        = <ERR>-FIELD.
      LS_COLOR-COLOR-COL    = 6.
      LS_COLOR-COLOR-INT    = 0.
      LS_COLOR-COLOR-INV    = 0.
      APPEND LS_COLOR TO <SA>-CELLTAB.
    ENDIF.

    "=== CR ===
    READ TABLE GT_CR_ALV ASSIGNING FIELD-SYMBOL(<CR>)
         WITH KEY REQ_ID = <ERR>-REQID .
    IF SY-SUBRC = 0.
      CLEAR LS_COLOR.
      LS_COLOR-FNAME        = <ERR>-FIELD.
      LS_COLOR-COLOR-COL    = 6.
      LS_COLOR-COLOR-INT    = 0.
      LS_COLOR-COLOR-INV    = 0.
      APPEND LS_COLOR TO <CR>-CELLTAB.
    ENDIF.

  ENDLOOP.

  "=== Highlight ready rows (green full row) ===
  LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<G_READY>).
    CLEAR <G_READY>-ROWCOLOR.
    IF <G_READY>-STATUS = 'READY'.
      <G_READY>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<F_READY>).
    CLEAR <F_READY>-ROWCOLOR.
    IF <F_READY>-STATUS = 'READY'.
      <F_READY>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<S_READY>).
    CLEAR <S_READY>-ROWCOLOR.
    IF <S_READY>-STATUS = 'READY'.
      <S_READY>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<C_READY>).
    CLEAR <C_READY>-ROWCOLOR.
    IF <C_READY>-STATUS = 'READY'.
      <C_READY>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  " Refresh ALV sau khi tô màu
  IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_FI  IS BOUND. GO_ALV_FI->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_SA  IS BOUND. GO_ALV_SA->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_CR  IS BOUND. GO_ALV_CR->REFRESH_TABLE_DISPLAY( ). ENDIF.
ENDFORM.
*---------------------------------------------------------------------*
*  FORM FLUSH_CURRENT_VIEW
*---------------------------------------------------------------------*
FORM flush_current_view .

  CASE gv_active_view.

    WHEN 'G'.
      IF go_alv_gen IS BOUND.
        go_alv_gen->check_changed_data( ).
        PERFORM save_work USING 'GEN'.
      ENDIF.

    WHEN 'F'.
      IF go_alv_fi IS BOUND.
        go_alv_fi->check_changed_data( ).
        PERFORM save_work USING 'FI'.
      ENDIF.

    WHEN 'S'.
      IF go_alv_sa IS BOUND.
        go_alv_sa->check_changed_data( ).
        PERFORM save_work USING 'SA'.
      ENDIF.

    WHEN 'C'.
      IF go_alv_cr IS BOUND.
        go_alv_cr->check_changed_data( ).
        PERFORM save_work USING 'CR'.
      ENDIF.

    WHEN OTHERS.
  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SHOW_ALV_IN_BODY
*&---------------------------------------------------------------------*
FORM SHOW_ALV_IN_BODY USING IV_TYPE TYPE C.

  DATA: LO_GRID    TYPE REF TO CL_GUI_ALV_GRID,
        LT_FCAT    TYPE LVC_T_FCAT,
        LS_LAYO    TYPE LVC_S_LAYO,
        LV_TABNAME TYPE TABNAME.

  LO_GRID = SWITCH #( IV_TYPE
    WHEN 'GEN' THEN GO_ALV_GEN
    WHEN 'FI'  THEN GO_ALV_FI
    WHEN 'SA'  THEN GO_ALV_SA
    WHEN 'CR'  THEN GO_ALV_CR
    ELSE             GO_ALV_GEN ).

  " 1) Event handler chung (nếu chưa có)
  IF GO_ALV_EVENT IS INITIAL.
    CREATE OBJECT GO_ALV_EVENT TYPE ZCL_FA25SAP07_ALV_HANDLER.
  ENDIF.

  CASE IV_TYPE.
    WHEN 'GEN'. LV_TABNAME = 'ZCUST_BP_STG_GEN'.
    WHEN 'FI'.  LV_TABNAME = 'ZCUST_BP_STG_FI'.
    WHEN 'SA'.  LV_TABNAME = 'ZCUST_BP_STG_SA'.
    WHEN 'CR'.  LV_TABNAME = 'ZCUST_BP_STG_CR'.
  ENDCASE.
  PERFORM BUILD_FCAT_FROM_DDIC USING LV_TABNAME CHANGING LT_FCAT.

  LS_LAYO-EDIT       = ABAP_TRUE.
  LS_LAYO-CTAB_FNAME = 'CELLTAB'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-ZEBRA      = ABAP_TRUE.
  LS_LAYO-CWIDTH_OPT = ABAP_TRUE.

  PERFORM BUILD_WORK_ALV_TABLES USING IV_TYPE.

  IF GO_ALV_GEN IS BOUND AND IV_TYPE <> 'GEN'.
    GO_ALV_GEN->FREE( ). CLEAR GO_ALV_GEN.
  ENDIF.
  IF GO_ALV_FI IS BOUND AND IV_TYPE <> 'FI'.
    GO_ALV_FI->FREE( ). CLEAR GO_ALV_FI.
  ENDIF.
  IF GO_ALV_SA IS BOUND AND IV_TYPE <> 'SA'.
    GO_ALV_SA->FREE( ). CLEAR GO_ALV_SA.
  ENDIF.
  IF GO_ALV_CR  IS BOUND AND IV_TYPE <> 'CR'.
    GO_ALV_CR->FREE( ).  CLEAR GO_ALV_CR.
  ENDIF.

  IF LO_GRID IS INITIAL.
    CREATE OBJECT LO_GRID EXPORTING I_PARENT = GO_CONT_ALV.

    CASE IV_TYPE.
      WHEN 'GEN'.
        LO_GRID->SET_TABLE_FOR_FIRST_DISPLAY(
          EXPORTING IS_LAYOUT       = LS_LAYO
          CHANGING  IT_OUTTAB       = GT_GEN_ALV
                    IT_FIELDCATALOG = LT_FCAT ).

      WHEN 'FI'.
        LO_GRID->SET_TABLE_FOR_FIRST_DISPLAY(
          EXPORTING IS_LAYOUT       = LS_LAYO
          CHANGING  IT_OUTTAB       = GT_FI_ALV
                    IT_FIELDCATALOG = LT_FCAT ).

      WHEN 'SA'.
        LO_GRID->SET_TABLE_FOR_FIRST_DISPLAY(
          EXPORTING IS_LAYOUT       = LS_LAYO
          CHANGING  IT_OUTTAB       = GT_SA_ALV
                    IT_FIELDCATALOG = LT_FCAT ).
      WHEN 'CR'.
        LO_GRID->SET_TABLE_FOR_FIRST_DISPLAY(
          EXPORTING IS_LAYOUT = LS_LAYO
          CHANGING  IT_OUTTAB = GT_CR_ALV IT_FIELDCATALOG = LT_FCAT ).
    ENDCASE.

*    SET HANDLER GO_ALV_EVENT->HANDLE_TOOLBAR      FOR LO_GRID.
    SET HANDLER GO_ALV_EVENT->HANDLE_USER_COMMAND FOR LO_GRID.
    SET HANDLER GO_ALV_EVENT->HANDLE_DATA_CHANGED FOR LO_GRID.

  ELSE.
    TRY.
        LO_GRID->REFRESH_TABLE_DISPLAY(
          IS_STABLE = VALUE LVC_S_STBL( ROW = 'X' COL = 'X' ) ).
      CATCH CX_ROOT.
    ENDTRY.
  ENDIF.

  " 7) Lưu reference lại
  CASE IV_TYPE.
    WHEN 'GEN'. GO_ALV_GEN = LO_GRID.
    WHEN 'FI'.  GO_ALV_FI  = LO_GRID.
    WHEN 'SA'.  GO_ALV_SA  = LO_GRID.
    WHEN 'CR'.  GO_ALV_CR  = LO_GRID.
  ENDCASE.

  PERFORM REFRESH_SUMMARY_HEADER.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form BUILD_WORK_ALV_TABLES
*&---------------------------------------------------------------------*
FORM BUILD_WORK_ALV_TABLES USING IV_TYPE TYPE C.
  CASE IV_TYPE.
    WHEN 'GEN'.
      CLEAR GT_GEN_ALV.
      LOOP AT GT_GEN ASSIGNING FIELD-SYMBOL(<S>).
        APPEND INITIAL LINE TO GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<A>).
        MOVE-CORRESPONDING <S> TO <A>.
      ENDLOOP.
    WHEN 'FI'.
      CLEAR GT_FI_ALV.
      LOOP AT GT_FI ASSIGNING FIELD-SYMBOL(<SFI>).
        APPEND INITIAL LINE TO GT_FI_ALV ASSIGNING FIELD-SYMBOL(<AFI>).
        MOVE-CORRESPONDING <SFI> TO <AFI>.
      ENDLOOP.
    WHEN 'SA'.
      CLEAR GT_SA_ALV.
      LOOP AT GT_SA ASSIGNING FIELD-SYMBOL(<SSA>).
        APPEND INITIAL LINE TO GT_SA_ALV ASSIGNING FIELD-SYMBOL(<ASA>).
        MOVE-CORRESPONDING <SSA> TO <ASA>.
      ENDLOOP.
    WHEN 'CR'.
      CLEAR GT_CR_ALV.
      LOOP AT GT_CR ASSIGNING FIELD-SYMBOL(<SCR>).
        APPEND INITIAL LINE TO GT_CR_ALV ASSIGNING FIELD-SYMBOL(<ACR>).
        MOVE-CORRESPONDING <SCR> TO <ACR>.
      ENDLOOP.
  ENDCASE.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form add_summary_sheet
*&---------------------------------------------------------------------*
FORM ADD_SUMMARY_SHEET USING IO_EXCEL TYPE REF TO ZCL_EXCEL
                             IT_ERRS  TYPE TY_T_STG_ERR.

  DATA: LO_WS          TYPE REF TO ZCL_EXCEL_WORKSHEET,
        LO_STYLE_TITLE TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_HDR   TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_ZEBRA TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_TEXT  TYPE REF TO ZCL_EXCEL_STYLE,
        LV_ROW         TYPE I VALUE 1,
        LV_COL         TYPE I VALUE 1,
        LV_CNT_GEN     TYPE I,
        LV_CNT_FI      TYPE I,
        LV_CNT_SA      TYPE I,
        LV_CNT_CR      TYPE I.

  LO_WS = IO_EXCEL->ADD_NEW_WORKSHEET( IP_TITLE = 'SUMMARY' ).

  "---------------------------------------------------------
  " Style definitions
  "---------------------------------------------------------
  LO_STYLE_TITLE = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_TITLE->FONT->BOLD = ABAP_TRUE.
  LO_STYLE_TITLE->FONT->SIZE = 14.
  LO_STYLE_TITLE->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
  LO_STYLE_TITLE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_TITLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
        IP_RED = '00' IP_GREEN = '50' IP_BLU = '90' ).
  LO_STYLE_TITLE->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.

  LO_STYLE_HDR = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_HDR->FONT->BOLD = ABAP_TRUE.
  LO_STYLE_HDR->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_HDR->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
        IP_RED = '00' IP_GREEN = '70' IP_BLU = 'C0' ).
  LO_STYLE_HDR->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.

  LO_STYLE_ZEBRA = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_ZEBRA->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_ZEBRA->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
        IP_RED = 'F9' IP_GREEN = 'F9' IP_BLU = 'F9' ).

  LO_STYLE_TEXT = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_TEXT->ALIGNMENT->VERTICAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_VERTICAL_TOP.
  LO_STYLE_TEXT->ALIGNMENT->WRAPTEXT = ABAP_TRUE.

  "---------------------------------------------------------
  " 1️. Title
  "---------------------------------------------------------
  LO_WS->SET_MERGE( IP_ROW = LV_ROW IP_ROW_TO = LV_ROW IP_COLUMN_START = 1 IP_COLUMN_END = 5 ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'Error Summary' IP_STYLE = LO_STYLE_TITLE ).
  LV_ROW = LV_ROW + 2.

  "---------------------------------------------------------
  " 2️. Tổng quan
  "---------------------------------------------------------
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'Section'     IP_STYLE = LO_STYLE_HDR ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = 'Error Count' IP_STYLE = LO_STYLE_HDR ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = 'Status'      IP_STYLE = LO_STYLE_HDR ).
  LV_ROW += 1.

  LOOP AT IT_ERRS INTO DATA(LS_ERR).
    CASE LS_ERR-TABLE_NAME.
      WHEN 'GEN'. LV_CNT_GEN += 1.
      WHEN 'FI'.  LV_CNT_FI  += 1.
      WHEN 'SA'.  LV_CNT_SA  += 1.
      WHEN 'CR'.  LV_CNT_CR  += 1.
    ENDCASE.
  ENDLOOP.

  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'General Data' IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = LV_CNT_GEN     IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = 'Unfixed'      IP_STYLE = LO_STYLE_TEXT ).
  LV_ROW += 1.

  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'FI Data'      IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = LV_CNT_FI      IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = 'Unfixed'      IP_STYLE = LO_STYLE_TEXT ).
  LV_ROW += 1.

  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'Sales Area Data' IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = LV_CNT_SA         IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = 'Unfixed'         IP_STYLE = LO_STYLE_TEXT ).
  LV_ROW += 3.

  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'Credit Data' IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = LV_CNT_CR     IP_STYLE = LO_STYLE_TEXT ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = 'Unfixed'     IP_STYLE = LO_STYLE_TEXT ).
  LV_ROW += 3.


  "---------------------------------------------------------
  " 3️. Chi tiết lỗi từng dòng
  "---------------------------------------------------------
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'Request ID'  IP_STYLE = LO_STYLE_HDR ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = 'Table'       IP_STYLE = LO_STYLE_HDR ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = 'Field'       IP_STYLE = LO_STYLE_HDR ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 4 IP_VALUE = 'Message'     IP_STYLE = LO_STYLE_HDR ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 5 IP_VALUE = 'Status'      IP_STYLE = LO_STYLE_HDR ).
  LV_ROW += 1.

  LOOP AT IT_ERRS INTO LS_ERR.
    LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = LS_ERR-REQ_ID     IP_STYLE = LO_STYLE_TEXT ).
    LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 2 IP_VALUE = LS_ERR-TABLE_NAME IP_STYLE = LO_STYLE_TEXT ).
    LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 3 IP_VALUE = LS_ERR-FIELD_NAME IP_STYLE = LO_STYLE_TEXT ).
    LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 4 IP_VALUE = LS_ERR-ERROR_MSG  IP_STYLE = LO_STYLE_TEXT ).
    LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 5 IP_VALUE = LS_ERR-STATUS     IP_STYLE = LO_STYLE_TEXT ).

    " zebra lines
    IF LV_ROW MOD 2 = 0.
      DO 5 TIMES.
        LO_WS->SET_CELL_STYLE( IP_ROW = LV_ROW IP_COLUMN = SY-INDEX IP_STYLE = LO_STYLE_ZEBRA ).
      ENDDO.
    ENDIF.

    LV_ROW += 1.
  ENDLOOP.

  "---------------------------------------------------------
  " 4️. Auto fit + freeze
  "---------------------------------------------------------
  DO 5 TIMES.
    LO_WS->SET_COLUMN_WIDTH( IP_COLUMN = SY-INDEX IP_WIDTH_FIX = 30 ).
  ENDDO.
  LO_WS->FREEZE_PANES( IP_NUM_ROWS = 8 ).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form add_error_sheet
*&---------------------------------------------------------------------*
FORM ADD_ERROR_SHEET USING IO_EXCEL TYPE REF TO ZCL_EXCEL
                           IV_TITLE TYPE ZEXCEL_SHEET_TITLE
                           IT_DATA  TYPE STANDARD TABLE
                           IT_ERRS  TYPE TY_T_STG_ERR.

  DATA: LO_WS          TYPE REF TO ZCL_EXCEL_WORKSHEET,
        LO_STYLE_HDR   TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_ERR   TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_TITLE TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_NOTE  TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_ZEBRA TYPE REF TO ZCL_EXCEL_STYLE,
        LO_COMMENT     TYPE REF TO ZCL_EXCEL_COMMENT,
        LT_DDIC        TYPE STANDARD TABLE OF DFIES,
        LS_DF          TYPE DFIES,
        LS_ERR         TYPE ZCUST_BP_STG_ERR,
        LV_COL         TYPE I VALUE 1,
        LV_ROW         TYPE I VALUE 4,
        LV_TABNAME     TYPE TABNAME.

  CASE IV_TITLE.
    WHEN 'GEN Errors'. LV_TABNAME = 'ZCUST_BP_STG_GEN'.
    WHEN 'FI Errors'.  LV_TABNAME = 'ZCUST_BP_STG_FI'.
    WHEN 'SA Errors'.  LV_TABNAME = 'ZCUST_BP_STG_SA'.
    WHEN 'CR Errors'.  LV_TABNAME = 'ZCUST_BP_STG_CR'.
    WHEN OTHERS. RETURN.
  ENDCASE.

  CREATE OBJECT LO_STYLE_HDR.
  LO_STYLE_HDR->FONT->BOLD = ABAP_TRUE.
  LO_STYLE_HDR->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_HDR->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
       IP_RED = '00' IP_GREEN = '70' IP_BLU = 'C0' ).
  LO_STYLE_HDR->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
  LO_STYLE_HDR->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.

  LO_STYLE_ERR = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_ERR->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_ERR->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
       IP_RED = 'FF' IP_GREEN = 'E4' IP_BLU = '7E' ).

  LO_STYLE_TITLE = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_TITLE->FONT->BOLD = ABAP_TRUE.
  LO_STYLE_TITLE->FONT->SIZE = 14.
  LO_STYLE_TITLE->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
  LO_STYLE_TITLE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_TITLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
       IP_RED = '00' IP_GREEN = '50' IP_BLU = '90' ).
  LO_STYLE_TITLE->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.
  LO_STYLE_TITLE->ALIGNMENT->VERTICAL   = ZCL_EXCEL_STYLE_ALIGNMENT=>C_VERTICAL_CENTER.

  LO_STYLE_NOTE = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_NOTE->FONT->ITALIC = ABAP_TRUE.
  LO_STYLE_NOTE->FONT->SIZE   = 10.
  LO_STYLE_NOTE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_NOTE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
       IP_RED = 'E6' IP_GREEN = 'E6' IP_BLU = 'E6' ).
  LO_STYLE_NOTE->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.

  LO_STYLE_ZEBRA = IO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_ZEBRA->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_ZEBRA->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
       IP_RED = 'F9' IP_GREEN = 'F9' IP_BLU = 'F9' ).

  LO_WS = IO_EXCEL->ADD_NEW_WORKSHEET( IP_TITLE = IV_TITLE ).

  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      TABNAME   = LV_TABNAME
      ALL_TYPES = 'X'
    TABLES
      DFIES_TAB = LT_DDIC.

  LOOP AT LT_DDIC INTO LS_DF.
    IF LS_DF-FIELDNAME = 'MANDT'
    OR LS_DF-FIELDNAME = 'STATUS'
    OR LS_DF-FIELDNAME = 'CREATED_BY'
    OR LS_DF-FIELDNAME = 'CREATED_AT'
    OR LS_DF-FIELDNAME = 'CHANGED_BY'
    OR LS_DF-FIELDNAME = 'CHANGED_AT'.
      DELETE LT_DDIC INDEX SY-TABIX.
    ENDIF.
  ENDLOOP.

  LO_WS->SET_MERGE( IP_ROW = 1 IP_ROW_TO = 1 IP_COLUMN_START = 1 IP_COLUMN_END = LINES( LT_DDIC ) ).
  LO_WS->SET_CELL(
    IP_ROW = 1 IP_COLUMN = 1
    IP_VALUE = COND STRING( WHEN IV_TITLE = 'GEN Errors' THEN 'General Data Errors'
                            WHEN IV_TITLE = 'FI Errors'  THEN 'FI Data Errors'
                            WHEN IV_TITLE = 'SA Errors'  THEN 'Sales Area Errors'
                            WHEN IV_TITLE = 'CR Errors'  THEN 'Credit Data Errors'
                            ELSE IV_TITLE )
    IP_STYLE = LO_STYLE_TITLE ).

  LO_WS->SET_MERGE( IP_ROW = 2 IP_ROW_TO = 2 IP_COLUMN_START = 1 IP_COLUMN_END = LINES( LT_DDIC ) ).
  LO_WS->SET_CELL(
    IP_ROW = 2 IP_COLUMN = 1
    IP_VALUE = '💡 Red cells indicate invalid values. Hover for details.'
    IP_STYLE = LO_STYLE_NOTE ).

  LO_WS->SET_ROW_HEIGHT( IP_ROW = 1 IP_HEIGHT_FIX = 25 ).
  LO_WS->SET_ROW_HEIGHT( IP_ROW = 2 IP_HEIGHT_FIX = 20 ).

  LV_COL = 1.
  LOOP AT LT_DDIC INTO LS_DF.
    LO_WS->SET_CELL(
      IP_ROW     = 3
      IP_COLUMN  = LV_COL
      IP_VALUE   = LS_DF-FIELDNAME
      IP_STYLE   = LO_STYLE_HDR ).
    LO_WS->SET_COLUMN_WIDTH( IP_COLUMN = LV_COL IP_WIDTH_FIX = 22 ).
    LV_COL = LV_COL + 1.
  ENDLOOP.

  LO_WS->SET_ROW_HEIGHT( IP_ROW = 3 IP_HEIGHT_FIX = 22 ).
  LO_WS->FREEZE_PANES( IP_NUM_ROWS = 4 ).

  LOOP AT IT_DATA ASSIGNING FIELD-SYMBOL(<ROW>).
    LV_COL = 1.

    LOOP AT LT_DDIC INTO LS_DF.
      FIELD-SYMBOLS <VAL> TYPE ANY.
      ASSIGN COMPONENT LS_DF-FIELDNAME OF STRUCTURE <ROW> TO <VAL>.
      IF SY-SUBRC = 0.
        LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = LV_COL IP_VALUE = <VAL> ).
      ENDIF.

      DATA(LV_REQID) = ''.
      FIELD-SYMBOLS <REQID> TYPE ANY.
      ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE <ROW> TO <REQID>.
      IF SY-SUBRC = 0 AND <REQID> IS ASSIGNED.
        LV_REQID = <REQID>.
      ENDIF.

      READ TABLE IT_ERRS INTO LS_ERR
           WITH KEY REQ_ID = LV_REQID
                    FIELD_NAME = LS_DF-FIELDNAME.

      IF SY-SUBRC = 0.
        LO_WS->SET_CELL_STYLE(
          IP_ROW    = LV_ROW
          IP_COLUMN = LV_COL
          IP_STYLE  = LO_STYLE_ERR ).

        CREATE OBJECT LO_COMMENT.
        LO_COMMENT->SET_TEXT(
          IP_TEXT  = CONV STRING( LS_ERR-ERROR_MSG )
          IP_REF   = ''
          IP_LEFT_COLUMN = LV_COL
          IP_TOP_ROW     = LV_ROW ).
        LO_WS->ADD_COMMENT( IP_COMMENT = LO_COMMENT ).
      ENDIF.

      LV_COL = LV_COL + 1.
    ENDLOOP.

    IF LV_ROW MOD 2 = 0.
      DO LINES( LT_DDIC ) TIMES.
        LO_WS->SET_CELL_STYLE( IP_ROW = LV_ROW IP_COLUMN = SY-INDEX IP_STYLE = LO_STYLE_ZEBRA ).
      ENDDO.
    ENDIF.

    LV_ROW = LV_ROW + 1.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form EVALUATE_CREDIT_SCORE
*&---------------------------------------------------------------------*
FORM EVALUATE_CREDIT_SCORE USING    IV_REQID     TYPE ZEFA25_REQ_ID
                                    IV_SEGMENT   TYPE UKM_CREDIT_SGMNT
                                    IV_RULE      TYPE UKM_LIMIT_RULE
                                    IV_CHECK     TYPE UKM_CHECK_RULE
                                    IV_CRED_GROUP  TYPE UKM_CRED_GROUP
                           CHANGING CV_SCORE     TYPE UKM_OWN_RATING
                                    CV_RISK_CL   TYPE UKM_RISK_CLASS
                                    CV_VALID_TO  TYPE DATUM.

  DATA: LO_FACADE    TYPE REF TO CL_UKM_FACADE,
        LO_FACTORY   TYPE REF TO CL_UKM_BUPA_FACTORY,
        LO_PARTNER   TYPE REF TO CL_UKM_BUSINESS_PARTNER,
        LS_CMS       TYPE UKM_S_BP_CMS,
        LT_RISK      TYPE TABLE OF UKM_RISK_CL,
        LV_SCORE     TYPE UKM_OWN_RATING,
        LV_FROM      TYPE DECFLOAT16,
        LV_TO        TYPE DECFLOAT16,
        LV_SCORE_NUM TYPE DECFLOAT16.

  TRY.

      LO_FACADE  = CL_UKM_FACADE=>CREATE( I_ACTIVITY = CL_UKM_CNST_EVENTING=>BP_MAINTENANCE ).
      LO_FACTORY = LO_FACADE->GET_BUPA_FACTORY( ).
      LO_PARTNER = LO_FACTORY->GET_BUSINESS_PARTNER( I_PARTNER = 'TEMP' ).

      LS_CMS-LIMIT_RULE   = IV_RULE.
      LS_CMS-CHECK_RULE   = IV_CHECK.
      LS_CMS-CREDIT_GROUP = IV_CRED_GROUP.
      LS_CMS-RISK_CLASS   = ''.
      LS_CMS-OWN_RATING   = ''.

      LO_PARTNER->SET_BP_CMS( EXPORTING IS_BP_CMS = LS_CMS ).

      DATA(LO_CALC) = LO_FACADE->GET_CALCULATOR( ).
      LO_PARTNER->EVALUATE_OWN_RATING( EXPORTING IO_CALCULATOR = LO_CALC ).
      LO_PARTNER->GET_BP_CMS( IMPORTING ES_BP_CMS = LS_CMS ).

      LV_SCORE = LS_CMS-OWN_RATING_CALC.
      CV_SCORE = LV_SCORE.

      LV_SCORE_NUM = LV_SCORE.
      SELECT * FROM UKM_RISK_CL INTO TABLE @LT_RISK.

      LOOP AT LT_RISK INTO DATA(LS_RISK).
        LV_FROM = LS_RISK-SCORING_FROM.
        LV_TO   = LS_RISK-SCORING_TO.
        IF LV_SCORE_NUM BETWEEN LV_FROM AND LV_TO.
          CV_RISK_CL = LS_RISK-RISK_CLASS.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF CV_RISK_CL IS INITIAL.
        ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
          IV_REQID = IV_REQID IV_FIELD = 'RISK_CLASS'
          IV_MSG   = |No Risk Class found for score { LV_SCORE }.| ).
      ENDIF.

      CV_VALID_TO = SY-DATUM + 365.

    CATCH CX_ROOT INTO DATA(LX).
      ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
        IV_REQID = IV_REQID IV_FIELD = 'LIMIT_RULE'
        IV_MSG   = |Credit scoring failed: { LX->GET_TEXT( ) }| ).
  ENDTRY.
ENDFORM.
*--------------------------------------------------------------------*
* FORM NORMALIZE_DATE_FIELD
*--------------------------------------------------------------------*
FORM normalize_date_field USING iv_field TYPE string
                          CHANGING cs_line TYPE any.

  FIELD-SYMBOLS <f_date> TYPE any.
  DATA lv TYPE string.

  ASSIGN COMPONENT iv_field OF STRUCTURE cs_line TO <f_date>.
  IF sy-subrc <> 0 OR <f_date> IS INITIAL.
    RETURN.
  ENDIF.

  lv = |{ <f_date> }|.
  CONDENSE lv NO-GAPS.

  "=== remove separators
  REPLACE ALL OCCURRENCES OF '-' IN lv WITH ''.
  REPLACE ALL OCCURRENCES OF '/' IN lv WITH ''.
  REPLACE ALL OCCURRENCES OF '.' IN lv WITH ''.

  "=== Excel serial number (<= 6 digits)
  IF lv CO '0123456789' AND strlen( lv ) <= 6.
    TRY.
        DATA days TYPE i.
        DATA base TYPE d VALUE '18991230'.
        <f_date> = base + days.
        RETURN.
    CATCH cx_sy_conversion_no_date.
    ENDTRY.
  ENDIF.

  "=== 8 digits: auto detect
  IF strlen( lv ) = 8 AND lv CO '0123456789'.

    DATA(year)  = lv(4).
    DATA(month) = lv+4(2).
    DATA(day)   = lv+6(2).

    "Case 1: YYYYMMDD
    IF year BETWEEN '1900' AND '2099'
       AND month BETWEEN '01' AND '12'
       AND day BETWEEN '01' AND '31'.
      <f_date> = lv.
      RETURN.
    ENDIF.

    DATA(d) = lv(2).
    DATA(m) = lv+2(2).
    DATA(y) = lv+4(4).

    IF d BETWEEN '01' AND '31'
       AND m BETWEEN '01' AND '12'
       AND y BETWEEN '1900' AND '2099'.
      <f_date> = y && m && d.
      RETURN.
    ENDIF.

  ENDIF.

  IF strlen( lv ) = 6.
    <f_date> = '20' && lv+4(2) && lv+2(2) && lv(2).
    RETURN.
  ENDIF.

  CLEAR <f_date>.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_validation_errors
*&---------------------------------------------------------------------*
FORM LOG_VALIDATION_ERRORS USING IV_TABLE TYPE CHAR10.

  DATA: LT_ERRS TYPE ZCL_FA25SAP07_VALIDATOR=>TY_ERROR_TAB,
        LS_ERR  TYPE ZCL_FA25SAP07_VALIDATOR=>TY_ERROR,
        LS_DB   TYPE ZCUST_BP_STG_ERR.

  LT_ERRS = ZCL_FA25SAP07_VALIDATOR=>GET_ERRORS( ).

  IF LT_ERRS IS INITIAL.
    RETURN.
  ENDIF.

  DELETE FROM ZCUST_BP_STG_ERR WHERE CREATED_BY = SY-UNAME AND TABLE_NAME = IV_TABLE.

  LOOP AT LT_ERRS INTO LS_ERR.
    CLEAR LS_DB.
    LS_DB-REQ_ID     = LS_ERR-REQID.
    LS_DB-TABLE_NAME = IV_TABLE.
    LS_DB-FIELD_NAME = LS_ERR-FIELD.
    LS_DB-ERROR_MSG  = LS_ERR-MESSAGE.
    LS_DB-STATUS     = 'UNFIXED'.
    LS_DB-CREATED_AT = SY-DATUM.
    LS_DB-CREATED_BY = SY-UNAME.

    INSERT ZCUST_BP_STG_ERR FROM LS_DB.
  ENDLOOP.

  COMMIT WORK AND WAIT.

ENDFORM.
*---------------------------------------------------------------------*
* FORM CHECK_SINGLE_ROW
*---------------------------------------------------------------------*
* Trả về TRUE nếu user chọn đúng 1 dòng.
* Tự popup lỗi / popup ok cho row này.
*---------------------------------------------------------------------*
FORM check_single_row USING iv_type TYPE c
                      CHANGING cv_has_selection TYPE abap_bool.

  cv_has_selection = abap_false.

  DATA lt_index TYPE lvc_t_row.
  DATA ls_index TYPE lvc_s_row.
  DATA lv_lines TYPE i.

  "--------------------------------------
  " 1) Get selected rows from right ALV
  "--------------------------------------
  CASE iv_type.
    WHEN 'GEN'.
      IF go_alv_gen IS BOUND.
        go_alv_gen->get_selected_rows( IMPORTING et_index_rows = lt_index ).
      ENDIF.

    WHEN 'FI'.
      IF go_alv_fi IS BOUND.
        go_alv_fi->get_selected_rows( IMPORTING et_index_rows = lt_index ).
      ENDIF.

    WHEN 'SA'.
      IF go_alv_sa IS BOUND.
        go_alv_sa->get_selected_rows( IMPORTING et_index_rows = lt_index ).
      ENDIF.

    WHEN 'CR'.
      IF go_alv_cr IS BOUND.
        go_alv_cr->get_selected_rows( IMPORTING et_index_rows = lt_index ).
      ENDIF.
  ENDCASE.

  DESCRIBE TABLE lt_index LINES lv_lines.

  "--------------------------------------
  " Không chọn dòng → validate all
  "--------------------------------------
  IF lv_lines = 0.
    RETURN.   "cv_has_selection = false
  ENDIF.

  "--------------------------------------
  " Chọn nhiều dòng → báo lỗi + STOP
  "--------------------------------------
  IF lv_lines > 1.
    PERFORM popup_info USING 'Validate Row'
                              'Please select only one row.'.
    cv_has_selection = abap_true. " Đã xử lý, không chạy validate all nữa
    RETURN.
  ENDIF.

  "--------------------------------------
  " 2) Selected row index
  "--------------------------------------
  READ TABLE lt_index INTO ls_index INDEX 1.
  DATA(lv_idx) = ls_index-index.

  "--------------------------------------
  " 3) Read correct ALV row → get REQ_ID
  "--------------------------------------
  DATA lv_reqid TYPE zefa25_req_id.

  CASE iv_type.
    WHEN 'GEN'.
      READ TABLE gt_gen_alv INTO DATA(ls_gen) INDEX lv_idx.
      IF sy-subrc = 0. lv_reqid = ls_gen-req_id. ENDIF.

    WHEN 'FI'.
      READ TABLE gt_fi_alv INTO DATA(ls_fi) INDEX lv_idx.
      IF sy-subrc = 0. lv_reqid = ls_fi-req_id. ENDIF.

    WHEN 'SA'.
      READ TABLE gt_sa_alv INTO DATA(ls_sa) INDEX lv_idx.
      IF sy-subrc = 0. lv_reqid = ls_sa-req_id. ENDIF.

    WHEN 'CR'.
      READ TABLE gt_cr_alv INTO DATA(ls_cr) INDEX lv_idx.
      IF sy-subrc = 0. lv_reqid = ls_cr-req_id. ENDIF.
  ENDCASE.

  IF lv_reqid IS INITIAL.
    PERFORM popup_info USING 'Validate Row'
                              'Unable to read selected row.'.
    cv_has_selection = abap_true.
    RETURN.
  ENDIF.

  gv_row_mode = abap_true.
  PERFORM validate_field USING iv_type.
  PERFORM save_work USING iv_type.
  gv_row_mode = abap_false.
  "--------------------------------------
  " 4) Get ALL errors, filter by reqid
  "--------------------------------------
  DATA lt_err TYPE zcl_fa25sap07_validator=>ty_error_tab.
  lt_err = zcl_fa25sap07_validator=>get_errors( ).

  DELETE lt_err WHERE reqid <> lv_reqid.

  "--------------------------------------
  " 5) Show popup result (OK or error list)
  "--------------------------------------
  IF lt_err IS INITIAL.
    PERFORM popup_info USING 'Validate Row'
                              'This REQ_ID is READY to submit.'.
  ELSE.
    PERFORM popup_validation_errors USING iv_type lt_err.
  ENDIF.

  " ĐÁNH DẤU ĐÃ VALIDATE 1 ROW → KHÔNG VALIDATE ALL
  cv_has_selection = abap_true.

ENDFORM.
*-----------------------------------------------------------------------SINGLE REQUEST-----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Form CHECK_COMPANY_CODE
*&---------------------------------------------------------------------*
*& check company code
*&---------------------------------------------------------------------*
FORM CHECK_COMPANY_CODE .
  IF GV_COMPANY_CODE IS NOT INITIAL.
    SELECT SINGLE BUTXT
     INTO GV_CODE_NAME
     FROM T001
     WHERE BUKRS = GV_COMPANY_CODE.
    IF SY-SUBRC = 0.

    ELSE.
      MESSAGE E001(ZCRP_MSG) WITH GV_COMPANY_CODE.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form CHECK_VALID_DATE
*&---------------------------------------------------------------------*
*& Check validation date
*&---------------------------------------------------------------------*

FORM CHECK_VALID_DATE .

  IF GV_DATE_LOW > GV_DATE_HIGH.
    SET CURSOR FIELD 'GV_DATE_HIGH'.
    MESSAGE E035(ZCRP_MSG).

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form CHECK_SALES_ORG
*&---------------------------------------------------------------------*
*& Check Sale Organization
*&---------------------------------------------------------------------*
FORM CHECK_SALES_ORG .
  IF GV_SALES_ORG IS NOT INITIAL.
    SELECT SINGLE VKORG
    FROM TVKO
    INTO GV_SALES_ORG
    WHERE VKORG = GV_SALES_ORG
      AND BUKRS = GV_COMPANY_CODE.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GV_SALES_ORG'.
      MESSAGE E002(ZCRP_MSG) WITH GV_SALES_ORG GV_COMPANY_CODE.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form CHECK_USER
*&---------------------------------------------------------------------*
*& Check Exist User in system.
*&---------------------------------------------------------------------*
FORM CHECK_USER .
  IF GV_CREATE_BY IS NOT INITIAL.
    SELECT SINGLE BNAME
      FROM USR02
      INTO GV_CREATE_BY
      WHERE BNAME = GV_CREATE_BY.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GV_CREATE_BY'.
      MESSAGE E036(ZCRP_MSG).
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_GROUP_DROPDOWN
*&---------------------------------------------------------------------*
*& Set dropdown for customer group.
*&---------------------------------------------------------------------*
FORM SET_GROUP_DROPDOWN .
  DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM LOAD_GROUPING.

  REFRESH LT_dynp_values.

  LOOP AT GT_GROUPING INTO GS_GROUPING.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_GROUPING-BU_GROUP.
    LT_dynp_value-TEXT = GS_GROUPING-TXT40.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_GEN-GROUPING'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form load_grouping
*&---------------------------------------------------------------------*
*& Get data for group dropdown list
*&---------------------------------------------------------------------*
FORM LOAD_GROUPING .
  SELECT BU_GROUP, TXT40
    INTO TABLE @GT_GROUPING
    FROM TB002.

  SORT GT_GROUPING BY BU_GROUP.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_TITLE_DROPDOWN
*&---------------------------------------------------------------------*
*& Set dropdown list for title
*&---------------------------------------------------------------------*
FORM SET_TITLE_DROPDOWN .

  DATA: LT_VALUES    TYPE VRM_VALUES.

  LT_VALUES = VALUE VRM_VALUES( ( KEY = 'Mr.' )
                                ( KEY = 'Mrs.' )
                                ( KEY = 'Company' )
                                ( KEY = 'Mr. and Mrs.' ) ).

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_GEN-TITLE'
      VALUES          = LT_VALUES
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form VALID_COMPANY_CODE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
FORM VALID_COMPANY_CODE .
  SELECT SINGLE BUTXT
   INTO GV_COMP_NAME
   FROM T001
   WHERE BUKRS = GS_FI-BUKRS.
  IF SY-SUBRC <> 0.
    SET CURSOR FIELD 'GS_FI-BUKRS'.
    MESSAGE E017(ZCRP_MSG) WITH GS_FI-BUKRS.
  ENDIF.

  IF GS_FI-AKONT IS NOT INITIAL.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        INPUT         = GS_FI-AKONT
      IMPORTING
        OUTPUT        = GS_FI-AKONT.
    SELECT SINGLE SAKNR
    FROM SKB1
    INTO @DATA(LV_AKONT)
    WHERE SAKNR = @GS_FI-AKONT
      AND BUKRS = @GS_FI-BUKRS
      AND MITKZ = 'D'.
    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_FI-AKONT'.
      MESSAGE E018(ZCRP_MSG) WITH GS_FI-AKONT GS_FI-BUKRS.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_tpakd
*&---------------------------------------------------------------------*
*& Get partner function from group
*&---------------------------------------------------------------------*
FORM GET_TPAKD .

  REFRESH GT_PARTNER_FUNC.

  DATA(LV_SPRAS) = SY-LANGU.

  SELECT A~PARVW, B~VTEXT
    FROM TPAKD AS A
    JOIN TPART AS B ON A~PARVW = B~PARVW
    INTO CORRESPONDING FIELDS OF TABLE @GT_PARTNER_FUNC
    WHERE A~KTOKD = @GS_GEN-GROUPING
      AND B~SPRAS = @LV_SPRAS.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_COUNTRY
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
FORM GET_COUNTRY .
  REFRESH GT_OUTPUT_TAX.

  DATA: LV_LAND1 TYPE LAND1,
        LV_WERKS TYPE WERKS.

  DATA(LV_SPRAS) = SY-LANGU.

  SELECT SINGLE WERKS
    FROM TVKWZ
    INTO @LV_WERKS
    WHERE VKORG = @GS_SA-VKORG
      AND VTWEG = @GS_SA-VTWEG.

  IF SY-SUBRC <> 0 OR LV_WERKS IS INITIAL.
    RETURN .
  ENDIF.

  SELECT SINGLE LAND1
    FROM T001W
    INTO @LV_LAND1
    WHERE WERKS = @LV_WERKS.

  IF SY-SUBRC <> 0 OR LV_LAND1 IS INITIAL.
    RETURN .
  ENDIF.



*  DATA: LV_LAND1 TYPE LAND1,
*        LV_BUKRS TYPE BUKRS.
*
*  DATA(LV_SPRAS) = SY-LANGU.
*
*  SELECT SINGLE BUKRS
*    FROM TVKO
*    INTO @LV_BUKRS
*    WHERE VKORG = @GV_SAL_ORG.
*
*  IF SY-SUBRC <> 0 OR LV_BUKRS IS INITIAL..
*    RETURN .
*  ENDIF.
*
*  SELECT SINGLE LAND1
*    FROM T001
*    INTO @LV_LAND1
*    WHERE BUKRS = @LV_BUKRS.
*
*  IF SY-SUBRC <> 0 OR LV_LAND1 IS INITIAL.
*    RETURN .
*  ENDIF.
*
  SELECT  DISTINCT
        A~TALND AS ALAND,
        B~LANDX,
        A~TATYP,
        C~VTEXT
        FROM TSTL AS A
        LEFT JOIN T005T AS B ON B~LAND1 = A~TALND
                            AND B~SPRAS = @LV_SPRAS
        LEFT JOIN T685T AS C ON C~KSCHL = A~TATYP
                            AND C~SPRAS = @LV_SPRAS
                            AND C~KAPPL = 'V'
      INTO CORRESPONDING FIELDS OF TABLE @GT_OUTPUT_TAX
        WHERE A~TALND = @LV_LAND1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_LANGU_DROPDOWN
*&---------------------------------------------------------------------*
*& Set Language Dropdown
*&---------------------------------------------------------------------*
FORM SET_LANGU_DROPDOWN .
  DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM GET_LANGU_DATA.

  REFRESH LT_dynp_values.

  LOOP AT GT_LANGU INTO GS_LANGU.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_LANGU-LAISO.
    LT_dynp_value-TEXT = GS_LANGU-SPTXT.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_LANGUA'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC = 0.
    READ TABLE GT_LANGU INTO GS_LANGU WITH KEY LAISO = GS_LANGUA.
    IF SY-SUBRC = 0.
      GS_GEN-LANGU = GS_LANGU-SPRAS.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_LANGU_DATA
*&---------------------------------------------------------------------*
*& Get language data
*&---------------------------------------------------------------------*
FORM GET_LANGU_DATA .
  SELECT A~SPRAS, A~LAISO, B~SPTXT
    FROM T002 AS A
    INNER JOIN T002T AS B
      ON B~SPRSL = A~SPRAS    " Join theo mã ngôn ngữ mô tả
     AND B~SPRAS = @SY-LANGU        " Lấy mô tả bằng tiếng Anh
    INTO TABLE @GT_LANGU.

  SORT GT_LANGU BY SPTXT.
ENDFORM.
*--------------------------------------------------------------------*
* FORM get_aland_from_vwerk
*--------------------------------------------------------------------*
FORM GET_ALAND_FROM_VWERK
  USING    IV_VWERK TYPE WERKS_D
  CHANGING CV_ALAND TYPE LAND1.

  CLEAR CV_ALAND.

  IF IV_VWERK IS INITIAL.
    RETURN.
  ENDIF.

  SELECT SINGLE LAND1
    FROM T001W
    INTO @CV_ALAND
    WHERE WERKS = @IV_VWERK.

ENDFORM.
*--------------------------------------------------------------------*
* FORM get_tatypes_for_aland
*--------------------------------------------------------------------*
FORM GET_TATYPES_FOR_ALAND
  USING    IV_ALAND TYPE LAND1.

  REFRESH GT_TSTL.

  IF IV_ALAND IS INITIAL.
    RETURN.
  ENDIF.

  SELECT DISTINCT TALND,
                  TATYP
    FROM TSTL
    INTO CORRESPONDING FIELDS OF TABLE @GT_TSTL
    WHERE TALND = @IV_ALAND.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_COUNTRY
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_COUNTRY .
  TYPES: BEGIN OF TY_F4_COUNTRY,
           LAND1 TYPE LAND1,
           LANDX TYPE LANDX,
         END OF TY_F4_COUNTRY.

  DATA: LT_LAND1 TYPE STANDARD TABLE OF TY_F4_COUNTRY,
        LS_LAND1 TYPE TY_F4_COUNTRY.

  SELECT LAND1, LANDX
    FROM T005T
    INTO CORRESPONDING FIELDS OF TABLE @LT_LAND1
    WHERE SPRAS = @SY-LANGU.

  SORT LT_LAND1 BY LANDX.

  IF SY-SUBRC <> 0.
    MESSAGE S037(ZCRP_MSG) DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD    = 'LAND1'
      DYNPPROG    = SY-REPID
      DYNPNR      = SY-DYNNR
      DYNPROFIELD = 'GS_GEN-COUNTRY'
      VALUE_ORG   = 'S'
    TABLES
      VALUE_TAB   = LT_LAND1.
*    EXCEPTIONS
*      OTHERS      = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_REGION
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F4_REGION .
  TYPES: BEGIN OF TY_F4_REGION,
           BLAND TYPE T005U-BLAND,
           BEZEI TYPE T005U-BEZEI,
         END OF TY_F4_REGION.

  DATA: LT_REGION TYPE STANDARD TABLE OF TY_F4_REGION,
        LS_REGION TYPE TY_F4_REGION.

  DATA: LT_DYNPFIELDS TYPE TABLE OF DYNPREAD,
        LS_DYNPFIELD  TYPE DYNPREAD,
        LV_COUNTRY    TYPE LAND1.

  " Đọc giá trị country trực tiếp từ screen
  LS_DYNPFIELD-FIELDNAME = 'GS_GEN-COUNTRY'.
  APPEND LS_DYNPFIELD TO LT_DYNPFIELDS.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      DYNAME               = SY-CPROG
      DYNUMB               = SY-DYNNR
    TABLES
      DYNPFIELDS           = LT_DYNPFIELDS
    EXCEPTIONS
      INVALID_ABAPWORKAREA = 1
      INVALID_DYNPROFIELD  = 2
      INVALID_DYNPRONAME   = 3
      INVALID_DYNPRONUMMER = 4
      INVALID_REQUEST      = 5
      NO_FIELDDESCRIPTION  = 6
      INVALID_PARAMETER    = 7
      UNDEFIND_ERROR       = 8
      DOUBLE_CONVERSION    = 9
      STEPL_NOT_FOUND      = 10
      OTHERS               = 11.

  READ TABLE LT_DYNPFIELDS INTO LS_DYNPFIELD INDEX 1.
  LV_COUNTRY = LS_DYNPFIELD-FIELDVALUE.

  SELECT BLAND, BEZEI
    FROM T005U
    INTO CORRESPONDING FIELDS OF TABLE @LT_REGION
    WHERE SPRAS = @SY-LANGU
      AND LAND1 = @LV_COUNTRY.

  SORT LT_REGION BY BEZEI.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD    = 'BLAND'
      DYNPPROG    = SY-REPID
      DYNPNR      = SY-DYNNR
      DYNPROFIELD = 'GS_GEN-REGION'
      VALUE_ORG   = 'S'
    TABLES
      VALUE_TAB   = LT_REGION
    EXCEPTIONS
      OTHERS      = 1.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form VALIDATE_SCREEN_301
*&---------------------------------------------------------------------*
*& Validate
*&---------------------------------------------------------------------*
FORM VALIDATE_SCREEN_301 .
  DATA(LV_INVALID) = 0.
  DATA: LS_INPUT TYPE SX_ADDRESS.
  DATA: LV_DOMAIN TYPE SX_ADDR.

  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GV_NAME1 MATCH COUNT LV_INVALID.

  IF LV_INVALID > 0.
    SET CURSOR FIELD 'GV_NAME1'.
    MESSAGE E005(ZCRP_MSG).
  ENDIF.

  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GV_NAME2 MATCH COUNT LV_INVALID.

  IF LV_INVALID > 0.
    SET CURSOR FIELD 'GV_NAME2'.
    MESSAGE E006(ZCRP_MSG).
  ENDIF.

*  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GS_GEN-CITY2 MATCH COUNT LV_INVALID.
*
*  IF LV_INVALID > 0.
*    SET CURSOR FIELD 'GS_GEN-CITY2'.
*    MESSAGE E007(ZCRP_MSG).
*  ENDIF.

  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GS_GEN-CITY1 MATCH COUNT LV_INVALID.

  IF LV_INVALID > 0.
    SET CURSOR FIELD 'GS_GEN-CITY1'.
    MESSAGE E007(ZCRP_MSG).
  ENDIF.

  IF GS_GEN-POST_CODE IS NOT INITIAL.
    SELECT SINGLE POST_CODE1
      FROM ADRC
      INTO @DATA(LV_POSTAL)
      WHERE POST_CODE1 = @GS_GEN-POST_CODE.
    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_GEN-POST_CODE'.
      MESSAGE E014(ZCRP_MSG) WITH GS_GEN-POST_CODE.
    ENDIF.
  ENDIF.

  IF GS_GEN-TEL_NUMBER IS NOT INITIAL.
    FIND REGEX '[^0-9+\-\s()]' IN GS_GEN-TEL_NUMBER MATCH COUNT LV_INVALID.
   IF LV_INVALID > 0.
    SET CURSOR FIELD 'GS_GEN-TEL_NUMBER'.
    MESSAGE E010(ZCRP_MSG).
   ENDIF.
  ENDIF.

  IF GS_GEN-MOB_NUMBER IS NOT INITIAL.
    FIND REGEX '[^0-9+\-\s()]' IN GS_GEN-MOB_NUMBER MATCH COUNT LV_INVALID.
    IF LV_INVALID > 0.
      SET CURSOR FIELD 'GS_GEN-MOB_NUMBER'.
      MESSAGE E011(ZCRP_MSG).
    ENDIF.
  ENDIF.

  IF GS_GEN-FAX_NUMBER IS NOT INITIAL.
    FIND REGEX '[^0-9+\-\s()]' IN GS_GEN-FAX_NUMBER MATCH COUNT LV_INVALID.
    IF LV_INVALID > 0.
      SET CURSOR FIELD 'GS_GEN-FAX_NUMBER'.
      MESSAGE E012(ZCRP_MSG).
    ENDIF.
  ENDIF.

* ------------------ Validate Email -----------------------------------
IF GS_GEN-EMAIL IS NOT INITIAL.
  CLEAR LS_INPUT.
  LS_INPUT-TYPE = 'INT'.
  LS_INPUT-ADDRESS = GS_GEN-EMAIL.

    CALL FUNCTION 'SX_INTERNET_ADDRESS_TO_NORMAL'
      EXPORTING
        ADDRESS_UNSTRUCT    = LS_INPUT
        COMPLETE_ADDRESS    = 'X'
      IMPORTING
        DOMAIN              = LV_DOMAIN
      EXCEPTIONS
        ERROR_ADDRESS_TYPE  = 1
        ERROR_ADDRESS       = 2
        ERROR_GROUP_ADDRESS = 3
        OTHERS              = 4.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_GEN-EMAIL'.
      MESSAGE E009(ZCRP_MSG).
    ENDIF.
ENDIF.


  IF GS_GEN-COUNTRY IS NOT INITIAL.
    SELECT SINGLE TIME_ZONE
      FROM ADRC
      INTO GS_GEN-TIME_ZONE
      WHERE COUNTRY = GS_GEN-COUNTRY.
    SELECT SINGLE LANDX
      FROM T005T
      INTO @GV_CTRY_NAME
      WHERE LAND1 = @GS_GEN-COUNTRY
      AND SPRAS = @SY-LANGU.
    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_GEN-COUNTRY'.
      MESSAGE E013(ZCRP_MSG) WITH GS_GEN-COUNTRY.
    ENDIF.
  ENDIF.

  IF GS_GEN-REGION IS NOT INITIAL.
    SELECT SINGLE BEZEI
      FROM T005U
      INTO @GV_REGION_NAME
      WHERE BLAND = @GS_GEN-REGION
         AND LAND1 = @GS_GEN-COUNTRY
         AND SPRAS = @SY-LANGU.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_GEN-REGION'.
      MESSAGE E015(ZCRP_MSG) WITH GS_GEN-REGION GV_CTRY_NAME.
    ENDIF.
  ENDIF.

  IF GS_GEN-TIME_ZONE IS NOT INITIAL.
    SELECT SINGLE TIME_ZONE
      FROM ADRC
      INTO @DATA(LV_TZONE)
      WHERE TIME_ZONE = @GS_GEN-TIME_ZONE
        AND COUNTRY   = @GS_GEN-COUNTRY
        AND REGION    = @GS_GEN-REGION.
    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_GEN-TIME_ZONE'.
      MESSAGE E016(ZCRP_MSG) WITH GS_GEN-TIME_ZONE GS_GEN-REGION.
    ENDIF.
  ENDIF.

  SELECT SINGLE CHECK_RULE_TXT
    FROM UKM_CHCK_RULE0T
    INTO @GV_CHECK_RULE
    WHERE CHECK_RULE = @GS_CR-CHECK_RULE
      AND LANGU = @SY-LANGU.

  IF GS_CR-SCORE IS NOT INITIAL.
    IF GS_CR-SCORE > 100 OR GS_CR-SCORE < 0.
      SET CURSOR FIELD 'GS_CR-SCORE'.
      MESSAGE E074(ZCRP_MSG).
    ENDIF.
  ENDIF.

  IF GS_CR-VALID_TO IS NOT INITIAL.
    IF GS_CR-VALID_TO <= SY-DATUM.
      SET CURSOR FIELD 'GS_CR-VALID_TO'.
      MESSAGE E075(ZCRP_MSG).
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_TIMEZONE
*&---------------------------------------------------------------------*
*& F4 Timezone
*&---------------------------------------------------------------------*
FORM F4_TIMEZONE .
  TYPES: BEGIN OF TY_TIMEZONE,
           TIME_ZONE TYPE TTZZT-TZONE,
           DESCRIPT  TYPE TTZZT-DESCRIPT,
         END OF TY_TIMEZONE.
  DATA: LT_TIMEZONE TYPE STANDARD TABLE OF TY_TIMEZONE,
        LS_TIMEZONE TYPE TY_TIMEZONE.

  DATA: LT_DYNPFIELDS TYPE TABLE OF DYNPREAD,
        LS_DYNPFIELD  TYPE DYNPREAD,
        LV_COUNTRY    TYPE LAND1.

  " Đọc giá trị country trực tiếp từ screen
  LS_DYNPFIELD-FIELDNAME = 'GS_GEN-COUNTRY'.
  APPEND LS_DYNPFIELD TO LT_DYNPFIELDS.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      DYNAME               = SY-CPROG
      DYNUMB               = SY-DYNNR
    TABLES
      DYNPFIELDS           = LT_DYNPFIELDS
    EXCEPTIONS
      INVALID_ABAPWORKAREA = 1
      INVALID_DYNPROFIELD  = 2
      INVALID_DYNPRONAME   = 3
      INVALID_DYNPRONUMMER = 4
      INVALID_REQUEST      = 5
      NO_FIELDDESCRIPTION  = 6
      INVALID_PARAMETER    = 7
      UNDEFIND_ERROR       = 8
      DOUBLE_CONVERSION    = 9
      STEPL_NOT_FOUND      = 10
      OTHERS               = 11.

  READ TABLE LT_DYNPFIELDS INTO LS_DYNPFIELD INDEX 1.
  LV_COUNTRY = LS_DYNPFIELD-FIELDVALUE.

  SELECT DISTINCT
         A~TIME_ZONE,
         B~DESCRIPT
    FROM ADRC AS A
    LEFT JOIN TTZZT AS B ON B~TZONE = A~TIME_ZONE
                        AND B~LANGU = @SY-LANGU
    INTO CORRESPONDING FIELDS OF TABLE @LT_TIMEZONE
    WHERE A~COUNTRY = @LV_COUNTRY
      AND A~REGION = @GS_GEN-REGION.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD    = 'TIME_ZONE'
      DYNPPROG    = SY-REPID
      DYNPNR      = SY-DYNNR
      DYNPROFIELD = 'GS_GEN-TIME_ZONE'
      VALUE_ORG   = 'S'
    TABLES
      VALUE_TAB   = LT_TIMEZONE
    EXCEPTIONS
      OTHERS      = 1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_RECON_ACC
*&---------------------------------------------------------------------*
*& F4 reconciliate account
*&---------------------------------------------------------------------*
FORM F4_RECON_ACC .

  DATA:
    LT_FIELD      TYPE TABLE OF DYNPREAD,
    LS_FIELD      TYPE DYNPREAD,
    LV_RECACCOUNT TYPE KNB1-AKONT,
    LV_CC         TYPE BUKRS,
    LS_T001       TYPE T001.

  CLEAR LT_FIELD.
  LS_FIELD-FIELDNAME = 'GS_FI-BUKRS'.
  APPEND LS_FIELD TO LT_FIELD.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      DYNAME             = SY-CPROG
      DYNUMB             = SY-DYNNR
      TRANSLATE_TO_UPPER = ABAP_TRUE
    TABLES
      DYNPFIELDS         = LT_FIELD
    EXCEPTIONS
      OTHERS             = 1.

  IF SY-SUBRC = 0.
    READ TABLE LT_FIELD INDEX 1 INTO LS_FIELD.
    LV_CC = LS_FIELD-FIELDVALUE.
  ENDIF.

  CHECK LV_CC IS NOT INITIAL.

  SELECT SINGLE * INTO ls_t001
    FROM t001
    WHERE bukrs = lv_cc.

  IF sy-subrc <> 0.
    SET CURSOR FIELD 'GS_FI-BUKRS'.
    MESSAGE S017(ZCRP_MSG) DISPLAY LIKE 'E' WITH lv_cc.
    EXIT.                             "Không gọi FI_F4_AKONT nữa
  ENDIF.

  CLEAR LT_FIELD.
  LS_FIELD-FIELDNAME = 'GS_FI-AKONT'.
  APPEND LS_FIELD TO LT_FIELD.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      DYNAME             = SY-CPROG
      DYNUMB             = SY-DYNNR
      TRANSLATE_TO_UPPER = ABAP_TRUE
    TABLES
      DYNPFIELDS         = LT_FIELD
    EXCEPTIONS
      OTHERS             = 1.

  IF SY-SUBRC = 0.
    READ TABLE LT_FIELD INDEX 1 INTO LS_FIELD.
    LV_RECACCOUNT = LS_FIELD-FIELDVALUE.
  ENDIF.


  CALL FUNCTION 'FI_F4_AKONT'
    EXPORTING
      I_BUKRS = LV_CC
      I_MITKZ = 'D'
      I_AKONT = LV_RECACCOUNT
    IMPORTING
      E_AKONT = GS_FI-AKONT.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form f4_sales_organization
*&---------------------------------------------------------------------*
*& F4_SALES_ORGANIZATION
*&---------------------------------------------------------------------*
FORM F4_SALES_ORGANIZATION_HEADER .
constants:
    field_vkorg type dynfnam value 'GS_SA-VKORG',
    field_vtweg type dynfnam value 'GS_SA-VTWEG',
    field_spart type dynfnam value 'GS_SA-SPART'.

  perform f4_sales_organization using field_vkorg field_vtweg field_spart.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f4_distribution_header
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_DISTRIBUTION_HEADER .
  constants:
    field_vkorg type dynfnam value 'GS_SA-VKORG',
    field_vtweg type dynfnam value 'GS_SA-VTWEG',
    field_spart type dynfnam value 'GS_SA-SPART'.

  perform f4_distribution using field_vkorg field_vtweg field_spart.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f4_division_header
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F4_DIVISION_HEADER .
  constants:
    field_vkorg type dynfnam value 'GS_SA-VKORG',
    field_vtweg type dynfnam value 'GS_SA-VTWEG',
    field_spart type dynfnam value 'GS_SA-SPART'.

  perform f4_division using field_vkorg field_vtweg field_spart.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form BUILD_FCAT_0400
*&---------------------------------------------------------------------*
FORM build_fcat_0400 CHANGING ct_fcat TYPE lvc_t_fcat.

  CLEAR ct_fcat.

  " REQ_ID
  APPEND VALUE lvc_s_fcat(
           fieldname = 'REQ_ID'
           coltext   = 'REQ ID'
           outputlen = 18
           key       = abap_true )
         TO ct_fcat.

  " STATUS
  APPEND VALUE lvc_s_fcat(
           fieldname = 'STATUS'
           coltext   = 'Status'
           outputlen = 12 )
         TO ct_fcat.

  " CREATED_BY
  APPEND VALUE lvc_s_fcat(
           fieldname = 'CREATED_BY'
           coltext   = 'Created By'
           outputlen = 15 )
         TO ct_fcat.

  " CREATED_AT
  APPEND VALUE lvc_s_fcat(
           fieldname = 'CREATED_AT'
           coltext   = 'Created At'
           outputlen = 15 )
         TO ct_fcat.

  " ENTITY (Section)
  APPEND VALUE lvc_s_fcat(
           fieldname = 'ENTITY'
           coltext   = 'Section'
           outputlen = 8 )
         TO ct_fcat.

  APPEND VALUE lvc_s_fcat(
           fieldname = 'MESSAGE_TEXT'
           coltext   = 'Message'
           outputlen = 120 )
         TO ct_fcat.

ENDFORM.
*-----------------------------------------------------------------------OVERVIEW-----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Form build_dropdown_status_0400
*&---------------------------------------------------------------------*
FORM build_dropdown_status_0400.

  DATA: lt_values TYPE vrm_values,
        ls_value  TYPE vrm_value.

  CLEAR lt_values.

  " Status list
  ls_value-key  = ''.            ls_value-text = 'All'.        APPEND ls_value TO lt_values.
  ls_value-key  = 'READY'.       ls_value-text = 'Ready'.      APPEND ls_value TO lt_values.
  ls_value-key  = 'ERROR'.       ls_value-text = 'Error'.      APPEND ls_value TO lt_values.
  ls_value-key  = 'SUBMITTED'.   ls_value-text = 'Submitted'.  APPEND ls_value TO lt_values.
  ls_value-key  = 'APPROVED'.    ls_value-text = 'Approved'.   APPEND ls_value TO lt_values.
  ls_value-key  = 'REJECTED'.    ls_value-text = 'Rejected'.   APPEND ls_value TO lt_values.
  ls_value-key  = 'REWORK'.      ls_value-text = 'Rework'.     APPEND ls_value TO lt_values.
  ls_value-key  = 'FAILED'.      ls_value-text = 'Failed'.     APPEND ls_value TO lt_values.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'GV_FILT_STATUS'   " <-- tên field trong screen
      values = lt_values.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form build_dropdown_entity_0400
*&---------------------------------------------------------------------*
FORM build_dropdown_entity_0400.

  DATA: lt_values TYPE vrm_values,
        ls_value  TYPE vrm_value.

  CLEAR lt_values.

  ls_value-key  = ''.    ls_value-text = 'All'.      APPEND ls_value TO lt_values.
  ls_value-key  = 'GE'.  ls_value-text = 'General'.  APPEND ls_value TO lt_values.
  ls_value-key  = 'FI'.  ls_value-text = 'FI'.       APPEND ls_value TO lt_values.
  ls_value-key  = 'SA'.  ls_value-text = 'Sales'.    APPEND ls_value TO lt_values.
  ls_value-key  = 'CR'.  ls_value-text = 'Credit'.   APPEND ls_value TO lt_values.
  ls_value-key  = 'HD'.  ls_value-text = 'Header'.   APPEND ls_value TO lt_values.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'GV_FILT_ENTITY'    " <-- phải đúng tên field screen
      values = lt_values.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SHOW_ALV_REPORT_0400
*&---------------------------------------------------------------------*
FORM show_alv_report_0400.

  IF go_alv_0400 IS INITIAL.

    "=== Create ALV instance (no handler, no appl_events)
    CREATE OBJECT go_alv_0400
      EXPORTING
        i_parent = go_cont_alv_0400.

    "=== Build field catalog & layout
    DATA lt_fcat TYPE lvc_t_fcat.
    PERFORM build_fcat_0400 CHANGING lt_fcat.

    gs_layout = VALUE #( zebra = abap_true ).

    go_alv_0400->set_table_for_first_display(
      EXPORTING
        is_layout = gs_layout
        i_save    = 'A'
      CHANGING
        it_fieldcatalog = lt_fcat
        it_outtab       = gt_report ).

  ELSE.

    go_alv_0400->refresh_table_display( ).
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Class LCL_HTML_HANDLER
*&---------------------------------------------------------------------*
CLASS lcl_html_handler DEFINITION.
  PUBLIC SECTION.
    METHODS on_sapevent
      FOR EVENT sapevent OF cl_gui_html_viewer
      IMPORTING action frame getdata postdata query_table.
ENDCLASS.
*&---------------------------------------------------------------------*
*& Class LCL_HTML_HANDLER IMPLEMENTATION
*&---------------------------------------------------------------------*
CLASS lcl_html_handler IMPLEMENTATION.
  METHOD on_sapevent.

    DATA lv_evt    TYPE string.
    DATA lv_status TYPE string.

    lv_evt = action.

    REPLACE ALL OCCURRENCES OF 'SAPEVENT:' IN lv_evt WITH ''.

    IF lv_evt CS 'FILTER:'.
      SPLIT lv_evt AT ':' INTO DATA(dummy) lv_status.
      TRANSLATE lv_status TO UPPER CASE.

      GV_FLT_STATUS = lv_status.

    PERFORM refresh_alv_data_0400.
    PERFORM show_alv_report_0400.
    PERFORM create_chart_area_0400.

    ENDIF.

  ENDMETHOD.
ENDCLASS.
*&---------------------------------------------------------------------*
*& Form CREATE_CHART_AREA_0400
*&---------------------------------------------------------------------*
FORM create_chart_area_0400.

  " Khởi tạo đối tượng Document vẽ Chart
  IF go_doc_chart IS INITIAL.
    CREATE OBJECT go_doc_chart.
  ENDIF.

  " Xóa nội dung cũ (nếu có) để vẽ lại
  go_doc_chart->initialize_document( ).

  CASE gv_view_mode.
    WHEN 'A'.  " Admin mode
      PERFORM build_chart_admin_0400.

    WHEN 'U'.  " User mode
      PERFORM build_chart_user_0400.

    WHEN OTHERS.
      PERFORM build_chart_admin_0400.
  ENDCASE.

  " Hiển thị Chart vào Container bên phải (GO_CONT_CHART_0400)
  " Container này đã được lấy ID trong MODULE BUILD_SCREEN_0400 của bạn
  go_doc_chart->display_document(
    reuse_control = abap_true
    parent        = go_cont_chart_0400 ).

  IF go_html_handler IS INITIAL.
    CREATE OBJECT go_html_handler.

    SET HANDLER go_html_handler->on_sapevent
        FOR go_doc_chart->html_control.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form BUILD_CHART_ADMIN_0400
*&---------------------------------------------------------------------*
FORM build_chart_admin_0400.

  " 1. Định nghĩa Type nội bộ (Thay thế GFW_BUFF bị lỗi)
  TYPES: BEGIN OF ty_chart_data,
           label TYPE string,
           val   TYPE i,
           color TYPE string,
         END OF ty_chart_data.

  DATA: lt_chart_data TYPE STANDARD TABLE OF ty_chart_data,
        ls_data       TYPE ty_chart_data.

  DATA: lv_ready      TYPE i,
        lv_error      TYPE i,
        lv_submitted  TYPE i,
        lv_approved   TYPE i,
        lv_rejected   TYPE i,
        lv_rework     TYPE i,
        lv_total      TYPE i.

  " 2. Logic tính toán (GIỮ NGUYÊN CODE CỦA BẠN)
  lv_ready      = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'READY'     ) NEXT x = x + 1 ).
  lv_error      = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'ERROR'     ) NEXT x = x + 1 ).
  lv_submitted  = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'SUBMITTED' ) NEXT x = x + 1 ).
  lv_approved   = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'APPROVED'  ) NEXT x = x + 1 ).
  lv_rejected   = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REJECTED'  ) NEXT x = x + 1 ).
  lv_rework     = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REWORK'    ) NEXT x = x + 1 ).

  lv_total = lv_ready + lv_error + lv_submitted + lv_approved + lv_rejected + lv_rework.

  " 3. Đổ dữ liệu vào bảng tạm để vẽ
  DEFINE _add_row_admin.
    ls_data-label = &1.
    ls_data-val   = &2.
    ls_data-color = &3.
    APPEND ls_data TO lt_chart_data.
  END-OF-DEFINITION.

  _add_row_admin 'READY'      lv_ready      '#95a5a6'. " Grey
  _add_row_admin 'ERROR'      lv_error      '#e74c3c'. " Red
  _add_row_admin 'SUBMITTED'  lv_submitted  '#f39c12'. " Orange
  _add_row_admin 'APPROVED'   lv_approved   '#27ae60'. " Green
  _add_row_admin 'REJECTED'   lv_rejected   '#c0392b'. " Dark Red
  _add_row_admin 'REWORK'     lv_rework     '#8e44ad'. " Purple

  " 4. Gọi Form vẽ HTML
  PERFORM render_html_chart USING lt_chart_data
                                  'Status Overview (Admin)'
                                  lv_total.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form BUILD_CHART_USER_0400
*&---------------------------------------------------------------------*
FORM build_chart_user_0400.

  " Định nghĩa Type nội bộ
  TYPES: BEGIN OF ty_chart_data,
           label TYPE string,
           val   TYPE i,
           color TYPE string,
         END OF ty_chart_data.

  DATA: lt_chart_data TYPE STANDARD TABLE OF ty_chart_data,
        ls_data       TYPE ty_chart_data.

  DATA: lv_approved  TYPE i,
        lv_rejected  TYPE i,
        lv_rework    TYPE i,
        lv_total     TYPE i.

  " Logic tính toán (GIỮ NGUYÊN)
  lv_approved = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'APPROVED' ) NEXT x = x + 1 ).
  lv_rejected = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REJECTED' ) NEXT x = x + 1 ).
  lv_rework   = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REWORK'   ) NEXT x = x + 1 ).

  lv_total = lv_approved + lv_rejected + lv_rework.

  DEFINE _add_row_user.
    ls_data-label = &1.
    ls_data-val   = &2.
    ls_data-color = &3.
    APPEND ls_data TO lt_chart_data.
  END-OF-DEFINITION.

  _add_row_user 'APPROVED'   lv_approved   '#27ae60'.
  _add_row_user 'REJECTED'   lv_rejected   '#c0392b'.
  _add_row_user 'REWORK'     lv_rework     '#8e44ad'.

  PERFORM render_html_chart USING lt_chart_data
                                  'Status Overview (User)'
                                  lv_total.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form RENDER_HTML_CHART_COMPACT
*&---------------------------------------------------------------------*
FORM render_html_chart USING it_data  TYPE ANY TABLE
                             iv_title TYPE string
                             iv_total TYPE i.

  TYPE-POOLS: sdydo.
  DATA: lt_html TYPE STANDARD TABLE OF w3html,
        ls_html TYPE w3html.

  DATA: lv_pct_curr TYPE p DECIMALS 1,
        lv_width    TYPE string,
        lv_val_str  TYPE string,
        lv_color    TYPE string,
        lv_label    TYPE string,
        lv_line     TYPE string.

  FIELD-SYMBOLS: <fs_row>   TYPE any,
                 <fs_val>   TYPE i,
                 <fs_label> TYPE string,
                 <fs_color> TYPE string.

  CLEAR lt_html.

*----------------------------------------------------------------------
* MAIN CONTAINER & HEADER
*----------------------------------------------------------------------
  CLEAR ls_html.
  ls_html-line = '<div style="font-family:Arial, sans-serif; background:#fff; border:1px solid #ccc;">'.
  APPEND ls_html TO lt_html.

  CLEAR ls_html.
  ls_html-line = '<div style="background-color:#4A5568; padding:8px 10px; color:white;">'.
  APPEND ls_html TO lt_html.

  lv_val_str = iv_total. CONDENSE lv_val_str.

  lv_line = '<table width="100%"><tr>' &&
            '<td style="color:white; font-weight:bold;">📊 ' && iv_title && '</td>' &&
            '<td align="right" style="color:#eee; font-size:11px;">Total: ' && lv_val_str && '</td>' &&
            '</tr></table>'.

  CLEAR ls_html. ls_html-line = lv_line. APPEND ls_html TO lt_html.
  CLEAR ls_html. ls_html-line = '</div>'. APPEND ls_html TO lt_html.

*----------------------------------------------------------------------
* BODY CHART
*----------------------------------------------------------------------
  CLEAR ls_html. ls_html-line = '<div style="padding:10px;">'. APPEND ls_html TO lt_html.

  CLEAR ls_html.
  ls_html-line = '<table width="100%" cellspacing="0" cellpadding="0" style="font-size:12px;">'.
  APPEND ls_html TO lt_html.

  LOOP AT it_data ASSIGNING <fs_row>.
    ASSIGN COMPONENT 'LABEL' OF STRUCTURE <fs_row> TO <fs_label>.
    ASSIGN COMPONENT 'VAL'   OF STRUCTURE <fs_row> TO <fs_val>.
    ASSIGN COMPONENT 'COLOR' OF STRUCTURE <fs_row> TO <fs_color>.

    IF <fs_val> IS ASSIGNED.
      lv_val_str = <fs_val>. CONDENSE lv_val_str.
      IF iv_total > 0.
        lv_pct_curr = ( <fs_val> * 100 ) / iv_total.
      ELSE.
        lv_pct_curr = 0.
      ENDIF.
      lv_width = lv_pct_curr. CONDENSE lv_width.
    ENDIF.

    IF <fs_label> IS ASSIGNED. lv_label = <fs_label>. ELSE. lv_label = ''. ENDIF.
    IF <fs_color> IS ASSIGNED. lv_color = <fs_color>. ELSE. CLEAR lv_color. ENDIF.

    DATA(lv_icon) = ''.
    CASE lv_label.
      WHEN 'READY'.     lv_icon = '○'.
      WHEN 'ERROR'.     lv_icon = '●'.
      WHEN 'SUBMITTED'. lv_icon = '◎'.
      WHEN 'APPROVED'.  lv_icon = '✔'.
      WHEN 'REJECTED'.  lv_icon = '✖'.
      WHEN 'REWORK'.    lv_icon = '↺'.
      WHEN OTHERS.      lv_icon = '•'.
    ENDCASE.

    CLEAR ls_html.
    ls_html-line = '<tr style="height:30px; border-bottom:1px solid #f9f9f9;">'.
    APPEND ls_html TO lt_html.

    " --- COL 1: LABEL (FIX CỨNG 160px) ---
    lv_line =
      '<td width="160" style="padding:5px; white-space:nowrap; vertical-align:middle;">' &&
        '<a href="SAPEVENT:FILTER:' && lv_label && '" style="text-decoration:none; color:#333; cursor:pointer;">' &&
           '<b>' && lv_icon && '</b>&nbsp;&nbsp;' &&
           '<b>' && lv_label && '</b>' &&
        '</a>' &&
      '</td>'.
    CLEAR ls_html. ls_html-line = lv_line. APPEND ls_html TO lt_html.

    " --- COL 2: BAR (AUTO WIDTH) ---
    lv_line =
      '<td style="padding:5px 10px; vertical-align:middle;">' &&
        '<div style="width:100%; height:8px; background-color:#edf2f7; border-radius:4px;">' &&
           '<div style="width:' && lv_width && '%; height:100%; background-color:' && lv_color && '; border-radius:4px;"></div>' &&
        '</div>' &&
      '</td>'.
    CLEAR ls_html. ls_html-line = lv_line. APPEND ls_html TO lt_html.

    " --- COL 3: VALUE (FIX CỨNG 100px) ---
    DATA lv_pct_str TYPE string.
    lv_pct_str = |{ lv_pct_curr }|. CONDENSE lv_pct_str.

    lv_line =
      '<td width="100" align="right" style="padding:5px; white-space:nowrap; vertical-align:middle;">' &&
        '<b>' && lv_val_str && '</b>' &&
        '<span style="color:#888; font-size:10px; margin-left:3px;">(' && lv_pct_str && '%)</span>' &&
      '</td>'.
    CLEAR ls_html. ls_html-line = lv_line. APPEND ls_html TO lt_html.

    CLEAR ls_html. ls_html-line = '</tr>'. APPEND ls_html TO lt_html.
  ENDLOOP.

  CLEAR ls_html. ls_html-line = '</table>'. APPEND ls_html TO lt_html.
  CLEAR ls_html. ls_html-line = '</div>'. APPEND ls_html TO lt_html.

*----------------------------------------------------------------------
* FOOTER
*----------------------------------------------------------------------
  DATA: lv_date_str TYPE string.
  lv_date_str = |{ sy-datum DATE = USER }|.

  CLEAR ls_html.
  ls_html-line = '<div style="background:#f9f9f9; padding:5px; color:#aaa; font-size:10px; border-top:1px solid #ddd;">Updated: ' && lv_date_str && '</div>'.
  APPEND ls_html TO lt_html.

  CLEAR ls_html. ls_html-line = '</div>'. APPEND ls_html TO lt_html.

  go_doc_chart->add_static_html(
    string_with_html = ''
    table_with_html  = lt_html ).

ENDFORM.
*---------------------------------------------------------------------*
* FORM SHOW_MONITORING_ALV_0401 (UPDATED ORDER)
*---------------------------------------------------------------------*
FORM show_monitoring_alv_0401 .

  DATA: lt_fcat TYPE lvc_t_fcat,
        ls_fcat TYPE lvc_s_fcat,
        ls_layo TYPE lvc_s_layo.

  CLEAR lt_fcat.

  "===============================================================
  " 1 — ICON
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'ICON'.
  ls_fcat-coltext   = 'Sts'.
  ls_fcat-icon      = abap_true.
  ls_fcat-outputlen = 4.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 2 — REQ_ID
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'REQ_ID'.
  ls_fcat-coltext   = 'Request ID'.
*  ls_fcat-key       = abap_true.
  ls_fcat-emphasize = 'C110'.
  ls_fcat-outputlen = 20.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 3 — STATUS (mới được move lên đây)
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'STATUS'.
  ls_fcat-coltext   = 'Status'.
  ls_fcat-outputlen = 12.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 4 — REQ_TYPE
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'REQ_TYPE'.
  ls_fcat-coltext   = 'Type'.
  ls_fcat-outputlen = 10.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 5 — BP_NUMBER
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'BP_NUMBER'.
  ls_fcat-coltext   = 'BP'.
  ls_fcat-outputlen = 15.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 6 — CREATED_BY
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CREATED_BY'.
  ls_fcat-coltext   = 'Created By'.
  ls_fcat-outputlen = 12.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 7 — SUBMITTED_ON
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'SUBMITTED_ON'.
  ls_fcat-coltext   = 'Submitted On'.
  ls_fcat-outputlen = 14.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " 8 — DECISION_COMMENTS (always last, wider)
  "===============================================================
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'DECISION_COMMENTS'.
  ls_fcat-coltext   = 'Decision / Note'.
  ls_fcat-outputlen = 120.
  APPEND ls_fcat TO lt_fcat.

  "===============================================================
  " Layout
  "===============================================================
  ls_layo-zebra      = abap_true.
*  ls_layo-cwidth_opt = abap_true.
  ls_layo-sel_mode   = 'A'.
  ls_layo-grid_title = 'Customer Upload – Monitoring Dashboard'.

  CALL METHOD go_alv_0401->set_table_for_first_display
    EXPORTING
      is_layout       = ls_layo
      i_save          = 'A'
    CHANGING
      it_fieldcatalog = lt_fcat
      it_outtab       = gt_mon_0401.

ENDFORM.
*---------------------------------------------------------------------*
* FORM SHOW_ALL_CHANGED_LOG
*---------------------------------------------------------------------*
FORM show_all_changed_log .

  DATA: lt_fcat  TYPE lvc_t_fcat,
        ls_layo  TYPE lvc_s_layo,
        lt_sort  TYPE lvc_t_sort,
        ls_sort  TYPE lvc_s_sort.

  "=== Load global table ===
  CLEAR gt_log_all.
  SELECT *
    FROM zcust_bp_cha_log
    ORDER BY change_date DESCENDING, change_time DESCENDING
    INTO TABLE @gt_log_all.

  IF gt_log_all IS INITIAL.
    MESSAGE S038(ZCRP_MSG) DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  "=== Field catalog ===
  CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name = 'ZCUST_BP_CHA_LOG'
    CHANGING
      ct_fieldcat      = lt_fcat.

  LOOP AT lt_fcat ASSIGNING FIELD-SYMBOL(<fcat>).
    CASE <fcat>-fieldname.
      WHEN 'MANDT'.
        <fcat>-no_out = abap_true.
      WHEN 'MESSAGE'.
        <fcat>-outputlen = 80.
        <fcat>-coltext = 'Message / Description'.
      WHEN 'CHANGE_DATE'.
        <fcat>-col_pos = 1.
      WHEN 'CHANGED_BY'.
        <fcat>-col_pos = 2.
      WHEN 'CHANGE_TIME'.
        <fcat>-col_pos = 3.
      WHEN 'ACTION'.
        <fcat>-col_pos = 4.
      WHEN 'TABNAME'.
        <fcat>-col_pos = 5.
      WHEN 'FIELDNAME'.
        <fcat>-col_pos = 6.
      WHEN 'OLD_VALUE'.
        <fcat>-col_pos = 7.
      WHEN 'NEW_VALUE'.
        <fcat>-col_pos = 8.
    ENDCASE.
  ENDLOOP.

  "=== Layout ===
  CLEAR ls_layo.
  ls_layo-cwidth_opt = abap_true.
  ls_layo-zebra      = abap_true.
  ls_layo-grid_title = 'All Changed Log Overview'.
  ls_layo-no_merging = abap_false.
  ls_layo-sel_mode   = 'A'.

  "=== Sort ===
  CLEAR ls_sort.
  ls_sort-fieldname = 'CHANGE_DATE'.
  ls_sort-up        = 'X'.
  ls_sort-group     = 'X'.
  APPEND ls_sort TO lt_sort.

  CLEAR ls_sort.
  ls_sort-fieldname = 'CHANGED_BY'.
  ls_sort-up        = 'X'.
  ls_sort-group     = 'X'.
  APPEND ls_sort TO lt_sort.

  "=== Display using global table ===
  CALL METHOD go_alv_log->set_table_for_first_display
    EXPORTING
      is_layout       = ls_layo
    CHANGING
      it_fieldcatalog = lt_fcat
      it_outtab       = gt_log_all
      it_sort         = lt_sort.

  "Store global for refresh
  gt_log_fcat[]  = lt_fcat.
  gs_log_layo    = ls_layo.
  gt_log_sort[]  = lt_sort.

ENDFORM.
*---------------------------------------------------------------------*
* FORM apply_filter_0411
*---------------------------------------------------------------------*
FORM apply_filter_0411.

  "===== Build WHERE condition =====
  CLEAR gt_log_all.

  IF p_date_from IS NOT INITIAL AND p_date_to IS NOT INITIAL.

    SELECT *
      FROM zcust_bp_cha_log
      WHERE change_date BETWEEN @p_date_from AND @p_date_to
      ORDER BY change_date DESCENDING, change_time DESCENDING
      INTO TABLE @gt_log_all.

  ELSEIF p_date_from IS NOT INITIAL.

    SELECT *
      FROM zcust_bp_cha_log
      WHERE change_date >= @p_date_from
      ORDER BY change_date DESCENDING, change_time DESCENDING
      INTO TABLE @gt_log_all.

  ELSEIF p_date_to IS NOT INITIAL.

    SELECT *
      FROM zcust_bp_cha_log
      WHERE change_date <= @p_date_to
      ORDER BY change_date DESCENDING, change_time DESCENDING
      INTO TABLE @gt_log_all.

   ELSEIF p_date_from IS INITIAL AND p_date_to IS INITIAL.
      PERFORM load_all_log_0411.
      go_alv_log->refresh_table_display( ).
  ENDIF.

  IF gt_log_all IS INITIAL.
    MESSAGE S039(ZCRP_MSG) DISPLAY LIKE 'E'.
  ELSE.
    MESSAGE S040(ZCRP_MSG) WITH p_date_from p_date_to.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form load_all_log_0411
*&---------------------------------------------------------------------*
FORM load_all_log_0411.

  CLEAR gt_log_all.

  SELECT *
    FROM zcust_bp_cha_log
    ORDER BY change_date DESCENDING, change_time DESCENDING
    INTO TABLE @gt_log_all.

  IF gt_log_all IS INITIAL.
    MESSAGE S038(ZCRP_MSG) DISPLAY LIKE 'E'.
  ENDIF.

ENDFORM.
*---------------------------------------------------------------------*
* FORM display_log_0411
*---------------------------------------------------------------------*
FORM display_log_0411.

  DATA: lt_fcat TYPE lvc_t_fcat,
        lt_sort TYPE lvc_t_sort,
        ls_layo TYPE lvc_s_layo,
        ls_sort TYPE lvc_s_sort.

  CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name = 'ZCUST_BP_CHA_LOG'
    CHANGING
      ct_fieldcat      = lt_fcat.

  LOOP AT lt_fcat ASSIGNING FIELD-SYMBOL(<fcat>).

    CASE <fcat>-fieldname.

      WHEN 'MANDT'.
        <fcat>-no_out = abap_true.

      WHEN 'CHANGE_DATE'.
        <fcat>-coltext = 'Date'.
        <fcat>-col_pos = 1.

      WHEN 'REQ_ID'.
        <fcat>-coltext = 'Request ID'.
        <fcat>-col_pos = 2.

      WHEN 'SEQNO'.
        <fcat>-coltext = 'Seq'.
        <fcat>-col_pos = 3.

      WHEN 'CHANGE_TIME'.
        <fcat>-coltext = 'Time'.
        <fcat>-col_pos = 4.

      WHEN 'CHANGED_BY'.
        <fcat>-coltext = 'By'.
        <fcat>-col_pos = 5.

      WHEN 'ACTION'.
        <fcat>-coltext = 'Action'.
        <fcat>-col_pos = 6.

      WHEN 'TABNAME'.
        <fcat>-col_pos = 7.

      WHEN 'FIELDNAME'.
        <fcat>-col_pos = 8.

      WHEN 'OLD_VALUE'.
        <fcat>-coltext = 'Old Value'.
        <fcat>-col_pos = 9.

      WHEN 'NEW_VALUE'.
        <fcat>-coltext = 'New Value'.
        <fcat>-col_pos = 10.

      WHEN 'MESSAGE'.
        <fcat>-outputlen = 120.
        <fcat>-coltext = 'Message / Description'.
        <fcat>-col_pos = 11.

      WHEN 'PROGNAME'.
        <fcat>-coltext = 'Function Class'.
        <fcat>-col_pos = 12.
        <fcat>-no_out = abap_true.

    ENDCASE.
  ENDLOOP.

  CLEAR ls_layo.
  ls_layo-zebra      = abap_true.
  ls_layo-cwidth_opt = abap_true.
  ls_layo-no_merging = abap_false.
  ls_layo-grid_title = 'All Changed Log Overview'.

  CLEAR ls_sort.
  ls_sort-fieldname = 'CHANGE_DATE'.
  ls_sort-up        = abap_true.
  ls_sort-group     = 'X'.
  ls_sort-subtot    = 'X'.
  APPEND ls_sort TO lt_sort.

  CLEAR ls_sort.
  ls_sort-fieldname = 'REQ_ID'.
  ls_sort-up        = abap_true.
  ls_sort-group     = 'X'.
  ls_sort-subtot    = 'X'.
  APPEND ls_sort TO lt_sort.

  CLEAR ls_sort.
  ls_sort-fieldname = 'SEQNO'.
  ls_sort-up        = abap_true.
  APPEND ls_sort TO lt_sort.

  CALL METHOD go_alv_log->set_table_for_first_display
    EXPORTING
      is_layout       = ls_layo
    CHANGING
      it_fieldcatalog = lt_fcat
      it_outtab       = gt_log_all
      it_sort         = lt_sort.

  gt_log_fcat = lt_fcat.
  gs_log_layo = ls_layo.
  gt_log_sort = lt_sort.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form build_reqtype_dropdown
*&---------------------------------------------------------------------*
FORM build_reqtype_dropdown.

  DATA: lt_values TYPE vrm_values,
        ls_value  TYPE vrm_value.

  CLEAR lt_values.

  ls_value-key  = 'MASS_UPLD'.
  ls_value-text = 'Mass Upload'.
  APPEND ls_value TO lt_values.

  ls_value-key  = 'SINGLE'.
  ls_value-text = 'Single'.
  APPEND ls_value TO lt_values.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING id     = 'GV_FLT_REQTYPE'
              values = lt_values.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form build_status_dropdown
*&---------------------------------------------------------------------*
FORM build_status_dropdown.

  DATA: lt_values TYPE vrm_values,
        ls_value  TYPE vrm_value.

  CLEAR lt_values.

  DEFINE add_stat.
    ls_value-key  = &1.
    ls_value-text = &2.
    APPEND ls_value TO lt_values.
  END-OF-DEFINITION.

  add_stat 'SUBMITTED'   'Submitted'.
  add_stat 'APPROVED' 'Approved'.
  add_stat 'REJECTED' 'Rejected'.
  add_stat 'REWORK'   'Rework'.
  add_stat ''         'All'.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING id     = 'GV_FLT_STATUS'
              values = lt_values.

ENDFORM.
*&---------------------------------------------------------------------*
*&      CLASS zcl_fa25sap07_mon_handler DEFINITION
*&---------------------------------------------------------------------*
CLASS zcl_fa25sap07_mon_handler DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS:
      handle_double_click
        FOR EVENT double_click OF cl_gui_alv_grid
        IMPORTING e_row e_column.
ENDCLASS.
*&---------------------------------------------------------------------*
*&      CLASS zcl_fa25sap07_mon_handler IMPLEMENTATION
*&---------------------------------------------------------------------*
CLASS zcl_fa25sap07_mon_handler IMPLEMENTATION.
  METHOD handle_double_click.

    DATA ls_row   TYPE ty_mon_0401.
    DATA ls_hdr   TYPE zcust_bp_req_hdr.

    "=== Lấy dòng được double-click ===
    READ TABLE gt_mon_0401 INTO ls_row INDEX e_row-index.
    IF sy-subrc <> 0.
      MESSAGE S041(ZCRP_MSG) DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    "=== Lấy header để check BP đã tạo hay chưa ===
    SELECT SINGLE *
      FROM zcust_bp_req_hdr
      INTO @ls_hdr
      WHERE req_id = @ls_row-req_id.

    IF ls_hdr-bp_number IS NOT INITIAL.

      DATA(request) = NEW cl_bupa_navigation_request( ).
      DATA(options) = NEW cl_bupa_dialog_joel_options( ).

      request->set_partner_number( ls_hdr-bp_number ).
      request->set_bupa_activity( iv_value = cl_bupa_navigation_request=>gc_activity_display ).

      options->set_locator_visible( abap_false ).
      options->set_navigation_disabled( abap_false ).

      cl_bupa_dialog_joel=>start_with_navigation(
           iv_request = request
           iv_options = options ).

      RETURN.
    ENDIF.

    IF ls_row-status = 'REWORK'.

      GD_SCREEN_MODE         = GC_MODE_DISPLAY.
      GS_REQ_HDR-REQ_ID      = ls_row-req_id.
      GS_REQ_HDR-STATUS      = ls_row-status.

      MESSAGE S043(ZCRP_MSG) DISPLAY LIKE 'S' WITH GS_REQ_HDR-REQ_ID.

      CALL SCREEN 300.
      RETURN.

    ENDIF.

    GD_SCREEN_MODE    = GC_MODE_DISPLAY.
    GS_REQ_HDR-REQ_ID = ls_row-req_id.

    CALL SCREEN 300.

  ENDMETHOD.
ENDCLASS.
*&---------------------------------------------------------------------*
*& Form SET_RULES_DROPDOWN
*&---------------------------------------------------------------------*
*& set dropdown for limit rules
*&---------------------------------------------------------------------*
FORM SET_RULES_DROPDOWN .
  DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM GET_RULES_DATA.

  REFRESH LT_dynp_values.

  LOOP AT GT_RULES INTO GS_RULES.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_RULES-LIMIT_RULE.
    LT_dynp_value-TEXT = GS_RULES-TEXT50.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_CR-LIMIT_RULE'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_RULES_DATA
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM GET_RULES_DATA .
  SELECT LIMIT_RULE,
         TEXT50
    FROM UKM_LIMIT_RULE0T
    INTO CORRESPONDING FIELDS OF TABLE @GT_RULES
    WHERE langu = @sy-langu.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_RISK_DROPDOWN
*&---------------------------------------------------------------------*
*& Set dropdown for risk class
*&---------------------------------------------------------------------*
FORM SET_RISK_DROPDOWN .
  DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM GET_RISK_DATA.

  REFRESH LT_dynp_values.

  LOOP AT GT_RISK_CLASS INTO GS_RISK_CLASS.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_RISK_CLASS-RISK_CLASS.
    LT_dynp_value-TEXT = GS_RISK_CLASS-RISK_CLASS_TXT.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_CR-RISK_CLASS'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_RISK_DATA
*&---------------------------------------------------------------------*
*& Get risk class data
*&---------------------------------------------------------------------*
FORM GET_RISK_DATA .
  SELECT RISK_CLASS, RISK_CLASS_TXT
    FROM UKM_RISK_CL0T
    INTO CORRESPONDING FIELDS OF TABLE @GT_RISK_CLASS
    WHERE langu = @sy-langu.
ENDFORM.
*&---------------------------------------------------------------------*
*&      CLASS lcl_event_handler DEFINITION
*&---------------------------------------------------------------------*
CLASS LCL_EVENT_HANDLER DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS:
*      HANDLE_USER_COMMAND
*        FOR EVENT USER_COMMAND OF CL_GUI_ALV_GRID
*        IMPORTING E_UCOMM,

      HANDLE_double_click
        FOR EVENT double_click OF CL_GUI_ALV_GRID
        IMPORTING E_ROW E_COLUMN.
ENDCLASS.
*&---------------------------------------------------------------------*
*&      CLASS lcl_event_handler IMPLEMENTATION
*&---------------------------------------------------------------------*
CLASS LCL_EVENT_HANDLER IMPLEMENTATION.
*  METHOD HANDLE_USER_COMMAND.
*    CASE e_ucomm.
*      WHEN 'LOG_SHOW'.     "Button bạn tự đặt trong ALV toolbar
*        PERFORM handle_button_click.
*    ENDCASE.
*  ENDMETHOD.

  METHOD  HANDLE_double_click.
    DATA: ls_row TYPE TY_REQ_INF.

    READ TABLE gt_REQ_HDR INTO ls_row INDEX e_row-index.
     IF sy-subrc = 0.
      GD_SCREEN_MODE = GC_MODE_DISPLAY.
      GS_REQ_HDR-REQ_ID = ls_row-req_id.
      GS_REQ_HDR-STATUS = ls_row-status.
      GS_REQ_HDR-BP_NUMBER = LS_ROW-BP_NUMBER.
      IF GS_REQ_HDR-BP_NUMBER IS NOT INITIAL.

        DATA(request) = NEW cl_bupa_navigation_request( ).
        DATA(options) = NEW cl_bupa_dialog_joel_options( ).

        request->set_partner_number( GS_REQ_HDR-BP_NUMBER ).
        request->set_bupa_activity( iv_value = cl_bupa_navigation_request=>gc_activity_display ).

        options->set_locator_visible( abap_false ).
        options->set_navigation_disabled( abap_false ).

        cl_bupa_dialog_joel=>start_with_navigation(
             iv_request = request
             iv_options = options ).

        RETURN.
      ENDIF.
      CLEAR: GV_OKCODE.
      CALL SCREEN 300.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
*&---------------------------------------------------------------------*
*& Form ALV_CREATE_100_CONT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM ALV_CREATE_100_CONT .
  DATA(LO_CUSTOM_CONT) = NEW CL_GUI_CUSTOM_CONTAINER(
    REPID          = SY-REPID
    DYNNR          = SY-DYNNR
    CONTAINER_NAME = 'GO_CUSTOM_CONT_500'
    ).

  DATA(LO_SPLITTER1) = NEW CL_GUI_SPLITTER_CONTAINER( PARENT = LO_CUSTOM_CONT
                                                     ROWS   = 2
                                                     COLUMNS = 1 ).

  "-- CONTAINER 1
  DATA(LO_CONT_TOP1)     =  LO_SPLITTER1->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  DATA(LO_CONT_BOTTOM1)  =  LO_SPLITTER1->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

  DATA(LO_SPLITTER2) = NEW CL_GUI_SPLITTER_CONTAINER( PARENT = LO_CONT_TOP1
                                                      ROWS   = 1
                                                      COLUMNS = 2 ).

  "-- CONTAINER 2
  DATA(LO_CONT_LEFT2)     =  LO_SPLITTER2->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  DATA(LO_CONT_RIGHT2)    =  LO_SPLITTER2->GET_CONTAINER( ROW = 1 COLUMN = 2 ).

  "-- SET WIDTH OR HEIGH
  LO_SPLITTER1->SET_ROW_HEIGHT(   ID = 1 HEIGHT = 30 ).
  LO_SPLITTER2->SET_COLUMN_WIDTH( ID = 1 WIDTH = 70 ).

  GO_LOGO     = NEW #( PARENT = LO_CONT_LEFT2 ).
  GO_DESCRIBE = NEW #( PARENT = lo_cont_right2 ).
  GO_DESCRIBE->set_readonly_mode( 1 ).
  GO_DESCRIBE->set_toolbar_mode( 0 ).
  GO_DESCRIBE->SET_STATUSBAR_MODE( 0 ).


  TYPES: ty_text_line TYPE c LENGTH 255.
  DATA: lt_text TYPE STANDARD TABLE OF ty_text_line.

" Nạp văn bản vào bảng, mỗi dòng là một APPEND
APPEND TEXT-001 TO lt_text.
APPEND ''       TO lt_text. " Dòng trống
APPEND TEXT-002 TO lt_text.
APPEND TEXT-003 TO lt_text.
APPEND TEXT-004 TO lt_text.
APPEND TEXT-005 TO lt_text.
APPEND TEXT-006 TO lt_text.
APPEND ''       TO lt_text. " Dòng trống
APPEND TEXT-007 TO lt_text.
APPEND TEXT-008 TO lt_text.
APPEND TEXT-009 TO lt_text.
APPEND TEXT-010 TO lt_text.

  go_describe->set_text_as_r3table( lt_text ).
  GO_GRID_01  = NEW #( I_PARENT = LO_CONT_BOTTOM1 ).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form DISPLAY_LOGO
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM DISPLAY_LOGO .
  DATA lv_url TYPE cndp_url.

  CALL FUNCTION 'DP_PUBLISH_WWW_URL'
      EXPORTING
        objid    = 'Z_LOGO_SD_SAP07'   " 👈 Tên logo trong SE78
        lifetime = 'T'
      IMPORTING
        url      = lv_url
      EXCEPTIONS
        OTHERS   = 1.

    IF sy-subrc = 0 AND lv_url IS NOT INITIAL.
      go_logo->load_picture_from_url( url = lv_url ).
      go_logo->set_display_mode( display_mode = cl_gui_picture=>display_mode_fit_center ).
    ELSE.
      MESSAGE S044(ZCRP_MSG) DISPLAY LIKE 'E'.
    ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_GRID_DISPLAY
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM ALV_GRID_DISPLAY  USING  PV_GRID_NM  TYPE FIELDNAME.
  PERFORM: ALV_LAYOUT         USING PV_GRID_NM,
*           ALV_VARIANT        USING PV_GRID_NM,
*           ALV_TOOLBAR        USING PV_GRID_NM,
           ALV_FIELDCATALOG   USING PV_GRID_NM,
           ALV_EVENT          USING PV_GRID_NM,
           ALV_OUTTAB_DISPLAY USING PV_GRID_NM.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_LAYOUT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM ALV_LAYOUT  USING    PV_GRID_NM TYPE FIELDNAME.
  CLEAR: GV_GRID_TITLE, GS_LAYOUT.
  CASE PV_GRID_NM.
    WHEN 'GO_GRID_01'.
      GS_LAYOUT-NO_ROWMARK = ABAP_FALSE.
  ENDCASE.

  GS_LAYOUT = VALUE #( NO_ROWINS  = ABAP_ON
*                     SEL_MODE   = 'D'
                     STYLEFNAME = 'STYLE'
                     ZEBRA      = ABAP_ON
                     SMALLTITLE = ABAP_ON
                     CWIDTH_OPT = ABAP_ON ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_VARIANT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM ALV_VARIANT  USING PV_GRID_NM TYPE FIELDNAME.
  CLEAR: GS_VARIANT.
  CASE PV_GRID_NM.
    WHEN 'GO_GRID_01'.
      GS_VARIANT = VALUE #( REPORT   = SY-REPID
                            USERNAME = SY-UNAME
                            HANDLE   = '01' ).

  ENDCASE.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_FIELDCATALOG
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> PV_GRID_NM
*&---------------------------------------------------------------------*
FORM ALV_FIELDCATALOG  USING  PV_GRID_NM TYPE FIELDNAME.
   CLEAR GT_FIELDCAT.
  CASE PV_GRID_NM.
    WHEN 'GO_GRID_01'.
*      PERFORM ALV_FIELDCATALOG_01 CHANGING GT_FIELDCAT.
      PERFORM ITAB_TO_FIELDCATALOG USING GT_REQ_HDR  CHANGING GT_FIELDCAT.
    WHEN OTHERS.
  ENDCASE.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ITAB_TO_FIELDCATALOG
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> GT_REQ_HDR
*&      <-- GT_FIELDCAT
*&---------------------------------------------------------------------*
FORM ITAB_TO_FIELDCATALOG  USING    PT_REQ_HDR TYPE ANY TABLE
                           CHANGING PT_FIELDCAT TYPE LVC_T_FCAT.

  DATA: LS_DFIES TYPE DFIES,
        LS_FIELDCAT TYPE LVC_S_FCAT,
        LT_DFIES TYPE DDFIELDS,
        LO_TABDESCR TYPE REF TO CL_ABAP_STRUCTDESCR,
        LO_DATA TYPE REF TO DATA.
  CLEAR: PT_FIELDCAT.
  CREATE DATA LO_DATA LIKE LINE OF PT_REQ_HDR.
  LO_TABDESCR ?= CL_ABAP_STRUCTDESCR=>DESCRIBE_BY_DATA_REF( LO_DATA ).
  LT_DFIES     = CL_SALV_DATA_DESCR=>READ_STRUCTDESCR( LO_TABDESCR ).

  LOOP AT LT_DFIES INTO LS_DFIES.
    MOVE-CORRESPONDING LS_DFIES TO LS_FIELDCAT.
    APPEND LS_FIELDCAT TO PT_FIELDCAT.
    CLEAR LS_FIELDCAT.
  ENDLOOP.

  DEFINE _MAPPING_FIELDCAT.
    WHEN &1.
      <LFS_FIELDCAT>-JUST       = &2.
      <LFS_FIELDCAT>-COL_OPT    = &3.
      <LFS_FIELDCAT>-COLTEXT    = &4.
      <LFS_FIELDCAT>-SELTEXT    = &4.
      <LFS_FIELDCAT>-TOOLTIP    = &4.
      <LFS_FIELDCAT>-SCRTEXT_L  = &4.
      <LFS_FIELDCAT>-SCRTEXT_M  = &4.
      <LFS_FIELDCAT>-SCRTEXT_S  = &4.
      <LFS_FIELDCAT>-FIX_COLUMN = &5.
      <LFS_FIELDCAT>-KEY        = &6.

  END-OF-DEFINITION.

   LOOP AT PT_FIELDCAT ASSIGNING FIELD-SYMBOL(<LFS_FIELDCAT>).
    CASE <LFS_FIELDCAT>-FIELDNAME.
        _MAPPING_FIELDCAT: 'REQ_ID'               'C' ABAP_ON 'Request ID'        ABAP_ON   ABAP_ON,
                           'BP_NUMBER'            'L' ABAP_ON 'BP Number'         ABAP_OFF  ABAP_OFF,
                           'REQ_TYPE'             'C' ABAP_ON 'Request Type'      ABAP_ON   ABAP_OFF,
                           'BUKRS'                'L' ABAP_ON 'Company Code'      ABAP_ON   ABAP_OFF,
                           'VKORG'                'L' ABAP_ON 'Sales Org.'        ABAP_ON   ABAP_OFF,
                           'CUSTOMER_ROLE'        'L' ABAP_ON 'Customer Role'     ABAP_ON   ABAP_OFF,
                           'CREATED_BY'           'C' ABAP_ON 'Created By'        ABAP_OFF  ABAP_OFF,
                           'CREATED_AT'           'L' ABAP_ON 'Created On'        ABAP_OFF  ABAP_OFF,
                           'DECIDED_BY'           'C' ABAP_ON 'Decided by'        ABAP_OFF  ABAP_OFF,
                           'DECIDED_ON'           'L' ABAP_ON 'Decided on'        ABAP_OFF  ABAP_OFF,
                           'STATUS'               'C' ABAP_ON 'Status'            ABAP_OFF  ABAP_OFF,
                           'DECISION_COMMENTS'    'L' ABAP_ON 'Decision comments' ABAP_OFF  ABAP_OFF.

      WHEN OTHERS.
        <LFS_FIELDCAT>-TECH = ABAP_ON.
    ENDCASE.
  ENDLOOP.
 ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_EVENT
*&---------------------------------------------------------------------*
*& SET EVENT ALV
*&---------------------------------------------------------------------*
FORM ALV_EVENT  USING    PV_GRID_NM TYPE FIELDNAME.

  CHECK GO_GRID_01 IS BOUND.
  GO_EVENT_HANDLER = NEW LCL_EVENT_HANDLER( ).

  CASE PV_GRID_NM.
    WHEN 'GO_GRID_01'.
      SET HANDLER:  GO_EVENT_HANDLER->HANDLE_DOUBLE_CLICK  FOR GO_GRID_01.
  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_OUTTAB_DISPLAY
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> PV_GRID_NM
*&---------------------------------------------------------------------*
FORM ALV_OUTTAB_DISPLAY  USING  PV_GRID_NM TYPE FIELDNAME.
   CHECK GO_GRID_01 IS BOUND.

  GO_GRID_01->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 0 ).
  GO_GRID_01->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING
      I_BUFFER_ACTIVE      = ABAP_TRUE
      I_BYPASSING_BUFFER   = ABAP_TRUE
      I_SAVE               = 'A'
      I_DEFAULT            = ABAP_TRUE
      IS_LAYOUT            = GS_LAYOUT
      IS_VARIANT           = GS_VARIANT
      IT_TOOLBAR_EXCLUDING = GT_EXCLUDE
    CHANGING
      IT_OUTTAB            = GT_REQ_HDR
      IT_FIELDCATALOG      = GT_FIELDCAT ).


  CL_GUI_CONTROL=>SET_FOCUS( CONTROL = GO_GRID_01 ).
  CL_GUI_CFW=>FLUSH( ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_REQ_DATA
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM GET_REQ_DATA .
  DATA: lr_bukrs    TYPE RANGE OF zcust_bp_stg_fi-bukrs,
        lr_vkorg    TYPE RANGE OF zcust_bp_stg_sa-vkorg,
        lr_req_type TYPE RANGE OF zcust_bp_req_hdr-req_type,
        lr_cust_type TYPE RANGE OF zcust_bp_stg_gen-bp_type,
        lr_status   TYPE RANGE OF zcust_bp_req_hdr-status,
        lr_create_by   TYPE RANGE OF sy-uname,
        lr_date     TYPE RANGE OF dats. "Lưu ý kiểu dữ liệu Date/Timestamp

  IF gv_company_code IS NOT INITIAL.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = gv_company_code ) TO lr_bukrs.
  ENDIF.

  IF gv_sales_org IS NOT INITIAL.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = gv_sales_org ) TO lr_vkorg.
  ENDIF.

  IF GV_REQ_TYPE IS NOT INITIAL.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = GV_REQ_TYPE ) TO lr_req_type.
  ENDIF.

  IF gv_customer_type IS NOT INITIAL.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = gv_customer_type ) TO lr_cust_type.
  ENDIF.

  IF gv_status IS NOT INITIAL.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = gv_status ) TO lr_status.
  ENDIF.

  IF gv_create_by IS NOT INITIAL.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = gv_create_by ) TO lr_create_by.
  ENDIF.

  " 7. Date Range (GV_DATE_LOW / HIGH -> A~CREATED_AT)
  " Xử lý logic từ ngày... đến ngày...
  IF gv_date_low IS NOT INITIAL OR gv_date_high IS NOT INITIAL.
    APPEND VALUE #(
    sign   = 'I'
    option = COND #( WHEN gv_date_low IS NOT INITIAL AND gv_date_high IS NOT INITIAL THEN 'BT'
                     WHEN gv_date_low IS NOT INITIAL THEN 'GE'
                     ELSE 'LE' )
    low    = gv_date_low
    high   = gv_date_high ) TO lr_date.
  ENDIF.

  SELECT A~REQ_ID,
         A~BP_NUMBER,
         A~REQ_TYPE,
         B~BUKRS,
         C~VKORG,
         D~CUSTOMER_ROLE,
         A~CREATED_BY,
         A~CREATED_AT,
         A~DECIDED_BY,
         A~DECIDED_ON,
         A~STATUS,
         A~DECISION_COMMENTS
    FROM ZCUST_BP_REQ_HDR AS A
    LEFT JOIN ZCUST_BP_STG_FI AS B ON B~REQ_ID = A~REQ_ID
    LEFT JOIN ZCUST_BP_STG_SA AS C ON C~REQ_ID = A~REQ_ID
    LEFT JOIN ZCUST_BP_STG_GEN AS D ON D~REQ_ID = A~REQ_ID
    WHERE A~REQ_TYPE      IN @lr_req_type
      AND B~BUKRS         IN @lr_bukrs
      AND C~VKORG         IN @lr_vkorg
      AND D~BP_TYPE       IN @lr_cust_type
      AND A~STATUS        IN @lr_status
      AND A~CREATED_BY    IN @lr_create_by
      AND A~CREATED_AT    IN @lr_date
    INTO CORRESPONDING FIELDS OF TABLE @GT_REQ_HDR.

  SORT gt_req_hdr BY req_id DESCENDING.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form DISPLAY_REQ_INF
*&---------------------------------------------------------------------*
*& Get request detail
*&---------------------------------------------------------------------*
FORM DISPLAY_REQ_INF  USING    I_GS_REQ_HDR_REQ_ID.
  SELECT SINGLE *
  FROM ZCUST_BP_REQ_HDR
  INTO @GS_REQ_HDR
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.

  SELECT SINGLE *
  FROM ZCUST_BP_STG_GEN
  INTO  @GS_GEN
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.
  IF SY-SUBRC = 0.
    CASE GS_GEN-BP_TYPE.
      WHEN '1'.
        GV_NAME1 = GS_GEN-FIRST_NAME.
        GV_NAME2 = GS_GEN-LAST_NAME.
      WHEN OTHERS.
        GV_NAME1 = GS_GEN-NAME1.
        GV_NAME2 = GS_GEN-NAME2.
    ENDCASE.
  ENDIF.

  SELECT A~LANGU AS SPRAS,
         B~LAISO
   FROM ZCUST_BP_STG_GEN AS A
    LEFT JOIN T002 AS B ON B~SPRAS = A~LANGU
    INTO CORRESPONDING FIELDS OF TABLE @GT_LANGU
    WHERE A~REQ_ID = @I_GS_REQ_HDR_REQ_ID.
  IF SY-SUBRC = 0.
    READ TABLE GT_LANGU INTO GS_LANGU WITH KEY SPRAS = GS_GEN-LANGU.
    IF SY-SUBRC = 0.
      GS_LANGUA = GS_LANGU-LAISO.
    ENDIF.
  ENDIF.



  SELECT SINGLE *
  FROM ZCUST_BP_STG_FI
  INTO  @GS_FI
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.

  SELECT SINGLE *
  FROM ZCUST_BP_STG_SA
  INTO  @GS_SA
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.

  SELECT SINGLE *
  FROM ZCUST_BP_STG_CR
  INTO  @GS_CR
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.

  IF GS_REQ_HDR-BP_NUMBER IS NOT INITIAL.
    CALL FUNCTION 'UKM_GET_COMMTS_RULEBASED'
  EXPORTING
    i_partner = GS_REQ_HDR-BP_NUMBER
    i_segment = GS_CR-SEGMENT
  IMPORTING
    e_commitments_amount = GV_CR-CRE_EXPO
    e_exposure_percent   = GV_CR-UTILI
  EXCEPTIONS
    partner_not_found = 1
    segment_not_found = 2.
  ENDIF.

  GV_CR-CRE_EXPO = GV_CR-CRE_EXPO * 100.

  CLEAR gt_tax.
  SELECT *
  FROM ZCUST_BP_STG_TAX
  INTO TABLE @GT_TAX
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.

  SELECT DISTINCT
         A~REQ_ID,
         A~ALAND,
         B~LANDX,
         A~TATYP,
         C~VTEXT,
         A~TAXKD,
         D~VTEXT AS TTEXT
  FROM ZCUST_BP_STG_TAX AS A
    LEFT JOIN T005T AS B ON B~LAND1 = A~ALAND
                        AND B~SPRAS = @SY-LANGU
    LEFT JOIN T685T AS C ON C~KSCHL = A~TATYP
                         AND C~SPRAS = @SY-LANGU
                         AND C~KAPPL = 'V'
    LEFT JOIN TSKDT AS D ON D~TATYP = A~TATYP
                        AND D~TAXKD = A~TAXKD
                        AND D~SPRAS = @SY-LANGU
  INTO CORRESPONDING FIELDS OF TABLE @GT_OUTPUT_TAX
  WHERE A~REQ_ID = @I_GS_REQ_HDR_REQ_ID.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_SEGMENT_DROPDOWN
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM SET_SEGMENT_DROPDOWN .
  DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM LOAD_SEGMENT.

  REFRESH LT_dynp_values.

  LOOP AT GT_CRM_SGM INTO GS_CRM_SGM.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_CRM_SGM-CREDIT_SGMNT.
    LT_dynp_value-TEXT = GS_CRM_SGM-CREDIT_SGMNT_TXT.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_CR-SEGMENT'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form LOAD_SEGMENT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM LOAD_SEGMENT .
  SELECT CREDIT_SGMNT, CREDIT_SGMNT_TXT
    FROM UKMCRED_SGM0T
    INTO TABLE @GT_CRM_SGM
    WHERE LANGU = @SY-LANGU.

  SORT GT_CRM_SGM BY CREDIT_SGMNT_TXT.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form VALIDATE_OUTPUT_TAX
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM VALIDATE_OUTPUT_TAX .
  DATA(lv_error_line) = sy-tabix.
  SELECT SINGLE VTEXT
  FROM TSKDT
  INTO @GS_OUTPUT_TAX-TTEXT
  WHERE TAXKD = @GS_OUTPUT_TAX-TAXKD
    AND TATYP = @GS_OUTPUT_TAX-TATYP
    AND SPRAS = @SY-LANGU.

  IF SY-SUBRC <> 0.
    SET CURSOR FIELD 'GS_OUTPUT_TAX-TAXKD' LINE lv_error_line.
    MESSAGE E019(ZCRP_MSG) WITH GS_OUTPUT_TAX-TAXKD GS_OUTPUT_TAX-TATYP.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form handle_button_click
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM HANDLE_BUTTON_CLICK .
  DATA: lt_rows TYPE lvc_t_roid,
        ls_row  TYPE lvc_s_roid.

  CALL METHOD go_grid_01->get_selected_rows
    IMPORTING
      et_row_no = lt_rows.

  IF lt_rows IS INITIAL.
    MESSAGE E045(ZCRP_MSG).
    EXIT.
  ENDIF.

  READ TABLE lt_rows INTO ls_row INDEX 1.

  READ TABLE gt_REQ_HDR INTO DATA(ls_data) INDEX ls_row-row_id.
  IF sy-subrc = 0.
    GS_REQ_HDR-REQ_ID = ls_data-REQ_ID.
    PERFORM GET_LOG_BY_REQID.
    IF SY-SUBRC = 0.
      PERFORM REFRESH_ALV_LOG.
      CALL SCREEN 411.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_LOG_BY_REQID
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM GET_LOG_BY_REQID .
  clear: gt_log_all[].

  SELECT *
    FROM zcust_bp_cha_log
    WHERE REQ_ID = @GS_REQ_HDR-REQ_ID
*    ORDER BY change_date DESCENDING, change_time DESCENDING
    INTO TABLE @gt_log_all.

  IF gt_log_all IS INITIAL.
    MESSAGE S046(ZCRP_MSG) DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form popup_info
*&---------------------------------------------------------------------*
FORM POPUP_INFO USING IV_TITLE TYPE CHAR80
                      IV_TEXT  TYPE STRING.

  DATA: LT_TEXT TYPE TABLE OF CHAR255,
        LV_LINE TYPE CHAR255.

  "Tách chuỗi dài thành các dòng (dựa trên xuống dòng hoặc tự cắt mỗi 80 ký tự)
  SPLIT IV_TEXT AT CL_ABAP_CHAR_UTILITIES=>NEWLINE INTO TABLE LT_TEXT.
  IF LT_TEXT IS INITIAL.
    WHILE STRLEN( IV_TEXT ) > 0.
      LV_LINE = IV_TEXT(80).
      APPEND LV_LINE TO LT_TEXT.
      SHIFT IV_TEXT BY 80 PLACES LEFT.
    ENDWHILE.
  ENDIF.

  CALL FUNCTION 'POPUP_WITH_TABLE_DISPLAY'
    EXPORTING
      ENDPOS_COL   = 120
      ENDPOS_ROW   = 10
      STARTPOS_COL = 10
      STARTPOS_ROW = 5
      TITLETEXT    = IV_TITLE
    TABLES
      VALUETAB     = LT_TEXT
    EXCEPTIONS
      OTHERS       = 1.

ENDFORM.
*---------------------------------------------------------------------*
*  Popup hiển thị lỗi bằng ALV LIST DISPLAY
*---------------------------------------------------------------------*
FORM popup_validation_errors
  USING iv_type TYPE c
        it_err  TYPE zcl_fa25sap07_validator=>ty_error_tab.

  TYPES: BEGIN OF ty_err,
           field   TYPE char40,
           message TYPE char255,
         END OF ty_err.

  DATA: lt_display TYPE STANDARD TABLE OF ty_err,
        ls_display TYPE ty_err.

  LOOP AT it_err INTO DATA(ls_err).
    ls_display-field   = ls_err-field.
    ls_display-message = ls_err-message.
    APPEND ls_display TO lt_display.
  ENDLOOP.

  IF lt_display IS INITIAL.
    ls_display-field   = 'INFO'.
    ls_display-message = |No errors for { iv_type }.|.
    APPEND ls_display TO lt_display.
  ENDIF.

  DATA: lt_fcat TYPE slis_t_fieldcat_alv,
        ls_fcat TYPE slis_fieldcat_alv.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'FIELD'.
  ls_fcat-seltext_m = 'Field'.
  ls_fcat-outputlen = 20.
  APPEND ls_fcat TO lt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'MESSAGE'.
  ls_fcat-seltext_m = 'Error Message'.
  ls_fcat-outputlen = 200.
  APPEND ls_fcat TO lt_fcat.

  CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
    EXPORTING
      i_callback_program     = sy-repid
      i_screen_start_column  = 10
      i_screen_start_line    = 4
      i_screen_end_column    = 180
      i_screen_end_line      = 20
      it_fieldcat            = lt_fcat
      i_save                 = ' '
    TABLES
      t_outtab               = lt_display
    EXCEPTIONS
      program_error          = 1
      OTHERS                 = 2.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form refresh_alv
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM REFRESH_ALV .
   IF go_grid_01 IS BOUND.
    go_grid_01->refresh_table_display( ).
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form REFRESH_ALV_LOG
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM REFRESH_ALV_LOG .
  IF GO_ALV_LOG IS BOUND.
    GO_ALV_LOG->refresh_table_display( ).
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_CHECK_RULE_DROPDOWN
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM SET_CHECK_RULE_DROPDOWN .
  DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM GET_CHECK_RULE_DATA.

  REFRESH LT_dynp_values.

  LOOP AT GT_CHECK_RULE INTO GS_CHECK_RULE.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_CHECK_RULE-CHECK_RULE.
    LT_dynp_value-TEXT = GS_CHECK_RULE-CHECK_RULE_TXT.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_CR-CHECK_RULE'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_CHECK_RULE_DATA
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM GET_CHECK_RULE_DATA .
  SELECT CHECK_RULE, CHECK_RULE_TXT
  FROM UKM_CHCK_RULE0T
  INTO CORRESPONDING FIELDS OF TABLE @GT_CHECK_RULE
  WHERE LANGU = @SY-LANGU.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SET_CRE_GRP_DROPDOWN
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM SET_CRE_GRP_DROPDOWN .
   DATA: LT_dynp_values TYPE VRM_VALUES,
        LT_dynp_value  TYPE VRM_VALUE.

  PERFORM GET_CRE_GRP_DATA.

  REFRESH LT_dynp_values.

  LOOP AT GT_CREDIT_GROUP INTO GS_CREDIT_GROUP.
    CLEAR LT_dynp_value.
    LT_dynp_value-KEY  = GS_CREDIT_GROUP-CRED_GROUP.
    LT_dynp_value-TEXT = GS_CREDIT_GROUP-CRED_GROUP_TXT.
    APPEND LT_dynp_value TO LT_dynp_values.
  ENDLOOP.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GS_CR-CREDIT_GROUP'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_CRE_GRP_DATA
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM GET_CRE_GRP_DATA .
  SELECT CRED_GROUP, CRED_GROUP_TXT
  FROM UKM_CUST_GRP0T
  INTO CORRESPONDING FIELDS OF TABLE @GT_CREDIT_GROUP
  WHERE LANGU = @SY-LANGU.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form VALIDATE_302
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM VALIDATE_302 .
  DATA: ls_dd07v type dd07v,
        lv_kztlf like dd07l-domvalue_l.

  IF GS_SA-VKORG IS NOT INITIAL.
    SELECT SINGLE * FROM ZCRP_WF_APPR
    INTO @DATA(LS_VKORG)
    WHERE VKORG = @GS_SA-VKORG.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-VKORG' .
      MESSAGE E028(ZCRP_MSG) WITH GS_SA-VKORG.
    ENDIF.
  ENDIF.

  IF GS_SA-VTWEG IS NOT INITIAL.
    SELECT SINGLE * FROM ZCRP_WF_APPR
    INTO @DATA(LS_VTWEG)
    WHERE VTWEG = @GS_SA-VTWEG.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-VTWEG' .
      MESSAGE E029(ZCRP_MSG) WITH GS_SA-VTWEG GS_SA-VKORG.
    ENDIF.
  ENDIF.

  IF GS_SA-SPART IS NOT INITIAL.
    SELECT SINGLE * FROM ZCRP_WF_APPR
    INTO @DATA(LS_SPART)
    WHERE SPART = @GS_SA-SPART.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-SPART' .
      MESSAGE E030(ZCRP_MSG) WITH GS_SA-SPART GS_SA-VKORG.
    ENDIF.
  ENDIF.

  IF GS_SA-BZIRK IS NOT INITIAL.
    select single bztxt
      from t171t
      into @GV_BZIRK
    where spras = @sy-langu
      and bzirk = @GS_SA-BZIRK.

   IF SY-SUBRC <> 0.
     SET CURSOR FIELD 'GS_SA-BZIRK'.
     MESSAGE E053(ZCRP_MSG) WITH GS_SA-BZIRK.
   ENDIF.
  ENDIF.

  IF GS_SA-KDGRP IS NOT INITIAL.
    select single ktext
      from t151t
      into @GV_KDGRP
    where spras = @sy-langu
      and kdgrp = @GS_SA-KDGRP.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-KDGRP'.
      MESSAGE E054(ZCRP_MSG) WITH GS_SA-KDGRP.
    ENDIF.
  ENDIF.

  IF GS_SA-VKBUR IS NOT INITIAL.
    select single BEZEI
      from TVKBT
      into @GV_SALES_OFFICE
    where spras = @sy-langu
      and VKBUR = @GS_SA-VKBUR.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-VKBUR'.
      MESSAGE E055(ZCRP_MSG) WITH GS_SA-VKBUR.
    ENDIF.
  ENDIF.

  IF GS_SA-WAERS IS NOT INITIAL.
    SELECT SINGLE LTEXT
      FROM TCURT
      INTO @GV_CURRENCY
      WHERE SPRAS = @SY-LANGU
        AND WAERS = @GS_SA-WAERS.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-WAERS'.
      MESSAGE E056(ZCRP_MSG) WITH GS_SA-WAERS.
    ENDIF.
  ENDIF.

  IF GS_SA-KALKS IS NOT INITIAL.
    SELECT SINGLE VTEXT
      FROM TVKDT
      INTO @GV_CUST_PRICE
      WHERE SPRAS = @SY-LANGU
        AND KALKS = @GS_SA-KALKS.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-KALKS'.
      MESSAGE E057(ZCRP_MSG) WITH GS_SA-KALKS.
    ENDIF.
  ENDIF.

  IF GS_SA-LPRIO IS NOT INITIAL.
    SELECT SINGLE BEZEI
      FROM TPRIT
      INTO @GV_DELI_PRIO
      WHERE SPRAS = @SY-LANGU
        AND LPRIO = @GS_SA-LPRIO.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-LPRIO'.
      MESSAGE E058(ZCRP_MSG) WITH GS_SA-LPRIO.
    ENDIF.
  ENDIF.

  IF GS_SA-VWERK IS NOT INITIAL.
    SELECT SINGLE NAME1
      FROM T001W
      INTO @GV_PLANT
      WHERE WERKS = @GS_SA-VWERK.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-VWERK'.
      MESSAGE E059(ZCRP_MSG) WITH GS_SA-VWERK.
    ENDIF.
  ENDIF.

  IF GS_SA-VSBED IS NOT INITIAL.
    SELECT SINGLE VTEXT
      FROM TVSBT
      INTO @GV_SHPNG_CON
      WHERE VSBED = @GS_SA-VSBED
        AND SPRAS = @SY-LANGU.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-VSBED'.
      MESSAGE E060(ZCRP_MSG) WITH GS_SA-VSBED.
    ENDIF.
  ENDIF.

  IF GS_SA-KZTLF IS NOT INITIAL.
    lv_kztlf = GS_SA-KZTLF.
    CALL FUNCTION 'DD_DOMVALUE_TEXT_GET'
      EXPORTING
        DOMNAME             = 'KZTLF'
        VALUE               = lv_kztlf
       LANGU                = SY-LANGU
     IMPORTING
       DD07V_WA            = ls_dd07v.
    GV_PART_DLI = ls_dd07v-ddtext.
  ELSEIF GS_SA-KZTLF IS INITIAL.
    GV_PART_DLI = TEXT-027.
  ENDIF.

  IF GV_PART_DLI IS INITIAL.
      SET CURSOR FIELD 'GS_SA-KZTLF'.
      MESSAGE E061(ZCRP_MSG) WITH lv_kztlf.
  ENDIF.

  IF GS_SA-INCO1 IS NOT INITIAL.
    select single bezei
      from tinct
      into gv_incoterm
      where spras = sy-langu
        and inco1 = GS_SA-inco1.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-INCO1'.
      MESSAGE E062(ZCRP_MSG) WITH GS_SA-INCO1.
    ENDIF.
  ENDIF.

  IF GS_SA-ZTERM IS NOT INITIAL.
    SELECT SINGLE VTEXT
      FROM TVZBT
      INTO GV_ZTERM
      WHERE SPRAS = SY-LANGU
        AND ZTERM = GS_SA-ZTERM.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-ZTERM'.
      MESSAGE E063(ZCRP_MSG) WITH GS_SA-ZTERM.
    ENDIF.
  ENDIF.

  IF GS_SA-KTGRD IS NOT INITIAL.
    SELECT SINGLE VTEXT
      FROM TVKTT
      INTO GV_ACC_ASSM
      WHERE SPRAS = SY-LANGU
        AND KTGRD = GS_SA-KTGRD.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_SA-KTGRD'.
      MESSAGE E064(ZCRP_MSG) WITH GS_SA-KTGRD.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_KDGRP
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_KDGRP .
  TYPES: BEGIN OF LTY_CUSTOMER_GRP,
            KDGRP TYPE t151t-kdgrp,
            KTEXT TYPE t151t-ktext,
         END OF LTY_CUSTOMER_GRP.
    DATA: LT_KDGRP TYPE STANDARD TABLE OF LTY_CUSTOMER_GRP.
*          LS_KDGRP TYPE t151t.

    SELECT KDGRP, KTEXT
      FROM T151T
      INTO CORRESPONDING FIELDS OF TABLE @LT_KDGRP
      WHERE SPRAS = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'KDGRP'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-KDGRP'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_KDGRP
     EXCEPTIONS
       PARAMETER_ERROR        = 1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_KALKS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_KALKS .
  TYPES: BEGIN OF LTY_KALKS,
          KALKS TYPE TVKDT-KALKS,
          VTEXT TYPE TVKDT-VTEXT,
         END OF LTY_KALKS.

  DATA: LT_KALKS TYPE STANDARD TABLE OF LTY_KALKS.

  SELECT KALKS, VTEXT
    FROM TVKDT
    INTO CORRESPONDING FIELDS OF TABLE @LT_KALKS
    WHERE SPRAS = @SY-LANGU.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'KALKS'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-KALKS'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_KALKS
     EXCEPTIONS
       PARAMETER_ERROR        = 1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_DELIVERING_PLANT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_DELIVERING_PLANT .
  TYPES: BEGIN OF LTY_DELIVERING_PLANT,
          VKORG TYPE VKORG,
          VTWEG TYPE VTWEG,
          WERKS TYPE T001W-WERKS,
          NAME1 TYPE T001W-NAME1,
         END OF LTY_DELIVERING_PLANT.

  DATA: lt_delivering_plant TYPE TABLE OF LTY_DELIVERING_PLANT,
        lt_plant_name TYPE TABLE OF LTY_DELIVERING_PLANT.

  field-symbols:
    <fs_delivering_plant> type LTY_DELIVERING_PLANT,
    <fs_plant_name>       type LTY_DELIVERING_PLANT.


  if GS_SA-VKORG is not initial and GS_SA-VTWEG is not initial.
    select * from tvkwz
      into corresponding fields of table @lt_delivering_plant
      where vkorg = @GS_SA-VKORG
        and vtweg = @GS_SA-VTWEG.
  else.
    select * from tvkwz
      into corresponding fields of table lt_delivering_plant.
  endif.

  if sy-subrc = 0.
    select werks name1
      from t001w into corresponding fields of table lt_plant_name
      for all entries in lt_delivering_plant where werks = lt_delivering_plant-werks.
    if sy-subrc = 0.
      loop at lt_delivering_plant assigning <fs_delivering_plant>.
        read table lt_plant_name with key werks = <fs_delivering_plant>-werks assigning <fs_plant_name>.
        if sy-subrc = 0.
          <fs_delivering_plant>-name1 = <fs_plant_name>-name1.
        endif.
      endloop.
    endif.
  endif.

  check lt_delivering_plant is not initial.

  sort lt_delivering_plant ascending.
  delete adjacent duplicates from lt_delivering_plant.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'WERKS'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-VWERK'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = lt_delivering_plant
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_SALES_DISTRICT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_SALES_DISTRICT .
  TYPES: BEGIN OF LTY_SALES_DISTRICT,
            BZIRK TYPE t171t-BZIRK,
            BZTXT TYPE t171t-BZTXT,
         END OF LTY_SALES_DISTRICT.
    DATA: LT_BZIRK TYPE STANDARD TABLE OF LTY_SALES_DISTRICT.
*          LS_KDGRP TYPE t151t.

    SELECT BZIRK, BZTXT
      FROM T171T
      INTO CORRESPONDING FIELDS OF TABLE @LT_BZIRK
      WHERE SPRAS = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'BZIRK'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-BZIRK'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_BZIRK
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_SALES_OFFICE
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_SALES_OFFICE .
  TYPES: BEGIN OF LTY_SALES_OFFICE,
            VKBUR TYPE TVKBT-VKBUR,
            BEZEI TYPE TVKBT-BEZEI,
         END OF LTY_SALES_OFFICE.
    DATA: LT_SALES_OFFICE TYPE STANDARD TABLE OF LTY_SALES_OFFICE.
*          LS_KDGRP TYPE t151t.

    SELECT VKBUR, BEZEI
      FROM TVKBT
      INTO CORRESPONDING FIELDS OF TABLE @LT_SALES_OFFICE
      WHERE SPRAS = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'VKBUR'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-VKBUR'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_SALES_OFFICE
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_SHPNG_CON
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_SHPNG_CON .
  TYPES: BEGIN OF LTY_SHPNG_CON,
            VSBED TYPE TVSBT-VSBED,
            VTEXT TYPE TVSBT-VTEXT,
         END OF LTY_SHPNG_CON.
    DATA: LT_SHPNG_CON TYPE STANDARD TABLE OF LTY_SHPNG_CON.
*          LS_KDGRP TYPE t151t.

    SELECT VSBED, VTEXT
      FROM TVSBT
      INTO CORRESPONDING FIELDS OF TABLE @LT_SHPNG_CON
      WHERE SPRAS = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'VSBED'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-VSBED'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_SHPNG_CON
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_INCOTERM
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_INCOTERM .
  TYPES: BEGIN OF LTY_INCO,
            INCO1 TYPE TINCT-INCO1,
            BEZEI TYPE TINCT-BEZEI,
         END OF LTY_INCO.
    DATA: LT_INCO TYPE STANDARD TABLE OF LTY_INCO.
*          LS_KDGRP TYPE t151t.

    SELECT INCO1, BEZEI
      FROM TINCT
      INTO CORRESPONDING FIELDS OF TABLE @LT_INCO
      WHERE SPRAS = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'INCO1'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-INCO1'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_INCO
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_ACC_ASSM
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_ACC_ASSM .
  TYPES: BEGIN OF LTY_ACC_ASSM,
            KTGRD TYPE TVKTT-KTGRD,
            VTEXT TYPE TVKTT-VTEXT,
         END OF LTY_ACC_ASSM.
    DATA: LT_ACC_ASSM TYPE STANDARD TABLE OF LTY_ACC_ASSM.
*          LS_KDGRP TYPE t151t.

    SELECT KTGRD, VTEXT
      FROM TVKTT
      INTO CORRESPONDING FIELDS OF TABLE @LT_ACC_ASSM
      WHERE SPRAS = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'KTGRD'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_SA-KTGRD'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_ACC_ASSM
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_TAX_CLASS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_TAX_CLASS .
  TYPES:
  BEGIN OF lty_tskd_hlp,
    taxkd TYPE tskd-taxkd,
    vtext TYPE tskdt-vtext,
  END OF lty_tskd_hlp.

  DATA:
        lt_field      TYPE TABLE OF dynpread,
        lt_tskd_hlp   TYPE TABLE OF lty_tskd_hlp,
        lt_tskd       TYPE TABLE OF tskd,
        lt_tskdt      TYPE TABLE OF tskdt,
        lt_return_tab TYPE TABLE OF ddshretval,
        ls_field      TYPE dynpread,
        ls_tskd_hlp   LIKE LINE OF lt_tskd_hlp,
        lv_line       TYPE I.

  FIELD-symbols:
  <field>    TYPE dynpread,
  <tskd_hlp> TYPE lty_tskd_hlp,
  <tskd>     TYPE tskd,
  <tskdt>    TYPE tskdt.

  GET CURSOR LINE lv_line.
  ls_field-stepl     = lv_line.
  ls_field-fieldname = 'GS_OUTPUT_TAX-TATYP'.
  APPEND ls_field TO lt_field.

  CALL FUNCTION 'DYNP_VALUES_READ'
  EXPORTING
    dyname     = SY-CPROG
    dynumb     = SY-DYNNR
  TABLES
    dynpfields = lt_field
  EXCEPTIONS
    OTHERS     = 0.

  READ TABLE lt_field ASSIGNING <field> INDEX 1.
  CHECK <field>-fieldvalue IS NOT INITIAL.
  SELECT * FROM tskd INTO TABLE lt_tskd
  WHERE tatyp = <field>-fieldvalue.

  LOOP AT lt_tskd ASSIGNING <tskd>.
    MOVE-corresponding <tskd> TO ls_tskd_hlp.
    APPEND ls_tskd_hlp TO lt_tskd_hlp.
  ENDLOOP.

  IF lt_tskd_hlp IS NOT INITIAL.
* get text fields
    SELECT * FROM tskdt INTO TABLE lt_tskdt
    FOR ALL entries IN lt_tskd_hlp
    WHERE taxkd = lt_tskd_hlp-taxkd
    AND tatyp = <field>-fieldvalue
    AND spras = sy-langu.

    IF sy-subrc = 0.
* text has been (partially) maintained in logon language
      LOOP AT lt_tskd_hlp ASSIGNING  <tskd_hlp>.
        READ TABLE lt_tskdt WITH KEY taxkd = <tskd_hlp>-taxkd
        ASSIGNING <tskdt>.
        IF sy-subrc = 0.
          <tskd_hlp>-vtext = <tskdt>-vtext.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
  EXPORTING
    retfield    = 'TAXKD'
    dynpprog    = SY-REPID
    dynpnr      = SY-DYNNR
    dynprofield = 'GS_OUTPUT_TAX-TAXKD'
    value_org   = 'S'
  TABLES
    value_tab   = lt_tskd_hlp
    return_tab  = lt_return_tab
  EXCEPTIONS
    OTHERS      = 0.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form VALIDATE_304
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM VALIDATE_304 .
  IF GS_CR-BLOCK_REASON IS NOT INITIAL.
    SELECT SINGLE BLOCK_REASON_TXT
      FROM UKM_BL_REASON0T
      INTO GV_BLOCK_REA
      WHERE BLOCK_REASON = GS_CR-BLOCK_REASON
        AND LANGU        = SY-LANGU.

    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_CR-BLOCK_REASON'.
      MESSAGE E065(ZCRP_MSG) WITH GS_CR-BLOCK_REASON.
    ENDIF.
  ENDIF.

  IF GS_CR-LIM_VAL_DATE_REQ IS NOT INITIAL.
    IF GS_CR-LIM_VAL_DATE_REQ <= SY-DATUM.
      SET CURSOR FIELD 'GS_CR-LIM_VAL_DATE_REQ'.
      MESSAGE E068(ZCRP_MSG).
    ENDIF.
  ENDIF.

  IF GS_CR-RESUBMISSION_ON IS NOT INITIAL.
    IF GS_CR-RESUBMISSION_ON <= SY-DATUM.
      SET CURSOR FIELD 'GS_CR-RESUBMISSION_ON'.
      MESSAGE E069(ZCRP_MSG).
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F4_BLOCK_REASON
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_BLOCK_REASON .
  TYPES: BEGIN OF LTY_BLOCK_REA,
            BLOCK_REASON TYPE UKM_BL_REASON0T-BLOCK_REASON,
            BLOCK_REASON_TXT TYPE UKM_BL_REASON0T-BLOCK_REASON_TXT,
         END OF LTY_BLOCK_REA.
    DATA: LT_BLOCK_REA TYPE STANDARD TABLE OF LTY_BLOCK_REA.
*          LS_KDGRP TYPE t151t.

    SELECT BLOCK_REASON, BLOCK_REASON_TXT
      FROM UKM_BL_REASON0T
      INTO CORRESPONDING FIELDS OF TABLE @LT_BLOCK_REA
      WHERE LANGU = @SY-LANGU.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD               = 'BLOCK_REASON'
        DYNPPROG               = SY-REPID
        DYNPNR                 = SY-DYNNR
        DYNPROFIELD            = 'GS_CR-BLOCK_REASON'
        VALUE_ORG              = 'S'
      TABLES
        VALUE_TAB              = LT_BLOCK_REA
     EXCEPTIONS
       PARAMETER_ERROR        = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form HANDLE_REVISE_CLICK
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM HANDLE_REVISE_CLICK .
  DATA: lt_rows TYPE lvc_t_roid,
        ls_row  TYPE lvc_s_roid.

  CALL METHOD go_grid_01->get_selected_rows
    IMPORTING
      et_row_no = lt_rows.

  IF lt_rows IS INITIAL.
    MESSAGE E045(ZCRP_MSG).
    EXIT.
  ENDIF.

  READ TABLE lt_rows INTO ls_row INDEX 1.

  READ TABLE gt_REQ_HDR INTO DATA(ls_data) INDEX ls_row-row_id.
  IF sy-subrc = 0.
    GS_REQ_HDR-REQ_ID = ls_data-REQ_ID.
    GS_REQ_HDR-STATUS = ls_data-status.
    IF GS_REQ_HDR-STATUS = 'REWORK'.
      GD_SCREEN_MODE = GC_MODE_DISPLAY.
      CLEAR: GV_OKCODE.
      CALL SCREEN 300.
    ELSE.
      MESSAGE E066(ZCRP_MSG).
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form HANDLE_CHECK_CRE_CLICK
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM HANDLE_CHECK_CRE_CLICK .
  DATA: lt_rows TYPE lvc_t_roid,
        ls_row  TYPE lvc_s_roid.

  CALL METHOD go_grid_01->get_selected_rows
    IMPORTING
      et_row_no = lt_rows.

  IF lt_rows IS INITIAL.
    MESSAGE E045(ZCRP_MSG).
    EXIT.
  ENDIF.

  READ TABLE lt_rows INTO ls_row INDEX 1.

  READ TABLE gt_REQ_HDR INTO DATA(ls_data) INDEX ls_row-row_id.
  IF SY-SUBRC = 0.
    GS_REQ_HDR-REQ_ID = ls_data-REQ_ID.
    GS_REQ_HDR-BP_NUMBER = LS_DATA-BP_NUMBER.
    IF GS_REQ_HDR-BP_NUMBER IS NOT INITIAL.
      SELECT SINGLE SEGMENT
      INTO GS_CR-SEGMENT
      FROM ZCUST_BP_STG_CR
      WHERE REQ_ID = GS_REQ_HDR-REQ_ID.

      SELECT SINGLE CHECK_RULE
      INTO GS_CR-CHECK_RULE
      FROM ZCUST_BP_STG_CR
      WHERE REQ_ID = GS_REQ_HDR-REQ_ID.

      PERFORM CREDIT_CHECK_SIMU.
    ELSE.
      MESSAGE E067(ZCRP_MSG).
    ENDIF.

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form clear_screen_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM CLEAR_SCREEN_DATA .
  CLEAR: GV_TABSTRIP-ACTIVETAB,
         G_GV_TABSTRIP-PRESSED_TAB,
         GS_GEN,
         GV_NAME1,
         GV_NAME2,
         GS_FI,
         GS_SA,
         GS_REQ_HDR,
         GS_CR,
         GS_LANGUA,
         GT_PARTNER_FUNC[],
         GT_OUTPUT_TAX[].

  CLEAR: GV_REGION_NAME, GV_CTRY_NAME, GV_COMP_NAME,
         GV_BZIRK,       GV_KDGRP, GV_CURRENCY,
         GV_CUST_PRICE, GV_DELI_PRIO, GV_PLANT,
         GV_SHPNG_CON, GV_PART_DLI, GV_INCOTERM,
         GV_ZTERM, GV_ACC_ASSM, GV_SALES_OFFICE.

  REFRESH: GT_PARTNER_FUNC,  GT_OUTPUT_TAX.
  gv_data_loaded = abap_false.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form PRINT_BP
*&---------------------------------------------------------------------*
FORM print_bp .

  DATA: lt_rows TYPE lvc_t_roid,
        ls_row  TYPE lvc_s_roid,
        lv_fm    TYPE rs38l_fnam.

  CALL METHOD go_grid_01->get_selected_rows
    IMPORTING
      et_row_no = lt_rows.

  IF lt_rows IS INITIAL.
    MESSAGE e045(zcrp_msg).
    EXIT.
  ENDIF.

  READ TABLE lt_rows INTO ls_row INDEX 1.

  READ TABLE gt_req_hdr INTO DATA(ls_data) INDEX ls_row-row_id.
  GS_REQ_HDR-REQ_ID = ls_data-REQ_ID.

  IF GS_REQ_HDR-REQ_ID IS INITIAL.
    MESSAGE e070(zcrp_msg).
    EXIT.
  ENDIF.

  SELECT SINGLE bp_number
    INTO @DATA(lv_bp)
    FROM zcust_bp_req_hdr
    WHERE req_id = @GS_REQ_HDR-REQ_ID.

  IF sy-subrc <> 0 OR lv_bp IS INITIAL.
    MESSAGE e071(zcrp_msg).
    EXIT.
  ENDIF.

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      formname = 'ZCUSTOMER_INFORMATION_FORM'
    IMPORTING
      fm_name  = lv_fm
    EXCEPTIONS
      no_form            = 1
      no_function_module = 2
      OTHERS             = 3.

  IF sy-subrc <> 0 OR lv_fm IS INITIAL.
    MESSAGE e072(zcrp_msg).
    EXIT.
  ENDIF.

  CALL FUNCTION lv_fm
    EXPORTING
      iv_bp = lv_bp
    EXCEPTIONS
      OTHERS = 1.

  IF sy-subrc <> 0.
    MESSAGE e073(zcrp_msg).
  ENDIF.

ENDFORM.
*---------------------------------------------------------------------*
* FORM DOWNLOAD_REGISTRATION_FORM
*---------------------------------------------------------------------*
FORM download_registration_form .

  DATA: lv_fm TYPE rs38l_fnam.

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      formname = 'ZCUSTOMER_REGISTRATION_FORM'
    IMPORTING
      fm_name  = lv_fm
    EXCEPTIONS
      no_form            = 1
      no_function_module = 2
      OTHERS             = 3.

  IF sy-subrc <> 0 OR lv_fm IS INITIAL.
    MESSAGE 'Customer Registration SmartForm not found or inactive.' TYPE 'E'.
    EXIT.
  ENDIF.

  CALL FUNCTION lv_fm
    EXCEPTIONS
      formatting_error = 1
      internal_error   = 2
      send_error       = 3
      user_canceled    = 4
      OTHERS           = 5.

  IF sy-subrc <> 0.
    MESSAGE |SmartForm execution failed. SY-SUBRC = { sy-subrc }| TYPE 'E'.
  ENDIF.

ENDFORM.
