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
    MESSAGE 'User cancelled' TYPE 'I'.
    EXIT.
  ENDIF.

  CASE LV_TYPE.
    WHEN 'P'.
      PERFORM CLEAR_SCREEN_DATA.
      GD_SCREEN_MODE = GC_MODE_CREATE.
      GS_GEN-BP_TYPE = '1'.
      GS_GEN-CUSTOMER_ROLE = 'Person'.
      CALL SCREEN 300.
*      MESSAGE 'Create Person' TYPE 'I'.
    WHEN 'O'.
      PERFORM CLEAR_SCREEN_DATA.
      GD_SCREEN_MODE = GC_MODE_CREATE.
      GS_GEN-BP_TYPE = '2'.
      GS_GEN-CUSTOMER_ROLE = 'Organization'.
      CALL SCREEN 300.

    WHEN 'G'.
      PERFORM CLEAR_SCREEN_DATA.
      GD_SCREEN_MODE = GC_MODE_CREATE.
      GS_GEN-BP_TYPE = '3'.
      GS_GEN-CUSTOMER_ROLE = 'Group'.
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

  APPEND VALUE TY_OPT( CODE = 'P' TEXT = 'Person' )        TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = 'O' TEXT = 'Organization' )  TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = 'G' TEXT = 'Group' )         TO LT_OPT.

  LOOP AT LT_OPT INTO LS_OPT.
    CLEAR LS_SPOP.
    LS_SPOP-VAROPTION = LS_OPT-TEXT.
    APPEND LS_SPOP TO LT_SPOP.
  ENDLOOP.

  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      TEXTLINE1          = 'Business Partner Created As'
      TITEL              = 'Create Business Partner'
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
* Hiển thị popup cho user chọn hành động upload:
*   1 - Upload new file
*   2 - Resubmit data (từ file export lỗi)
*   3 - Your record (lấy dữ liệu đang dang dở)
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

*--------------------------------------------------------------------*
* 1️/ Tạo danh sách lựa chọn
*--------------------------------------------------------------------*
  APPEND VALUE TY_OPT( CODE = '1' TEXT = '📂 Upload new file' )     TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '2' TEXT = '🔁 Resubmit data (from error file)' ) TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '3' TEXT = '🧾 Your record (resume unfinished upload)' ) TO LT_OPT.

  LOOP AT LT_OPT INTO LS_OPT.
    CLEAR LS_SPOP.
    LS_SPOP-VAROPTION = LS_OPT-TEXT.
    APPEND LS_SPOP TO LT_SPOP.
  ENDLOOP.

*--------------------------------------------------------------------*
* 2️/ Hiển thị popup lựa chọn
*--------------------------------------------------------------------*
  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      TITEL              = 'Select Upload Mode'
      TEXTLINE1          = 'Choose how you want to process your data upload:'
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

*--------------------------------------------------------------------*
* 3️/ Xác định mode đã chọn
*--------------------------------------------------------------------*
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
    MESSAGE 'User cancelled Overview selection.' TYPE 'I'.
    EXIT.
  ENDIF.

  CASE LV_MODE.
    WHEN '1'.
      CALL SCREEN 0400.
    WHEN '2'.
      CALL SCREEN 0401.
    WHEN '3'.
      CALL SCREEN 0411.
    WHEN OTHERS.
      MESSAGE 'Invalid selection.' TYPE 'E'.
  ENDCASE.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form POPUP_SELECT_OVERVIEW_MODE
*&---------------------------------------------------------------------*
*& Hiển thị popup cho user chọn chức năng Overview:
*&   1 - Report view
*&   2 - Monitoring view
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

*--------------------------------------------------------------------*
* 1️⃣ Danh sách lựa chọn
*--------------------------------------------------------------------*
  APPEND VALUE TY_OPT( CODE = '1' TEXT = '📊 Report – View all uploaded requests & statuses' ) TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '2' TEXT = '🛰️ Monitoring – Track workflow & approval progress' ) TO LT_OPT.
  APPEND VALUE TY_OPT( CODE = '3' TEXT = '🧾 Change Log – View field-level modification history' ) TO LT_OPT.
  LOOP AT LT_OPT INTO LS_OPT.
    CLEAR LS_SPOP.
    LS_SPOP-VAROPTION = LS_OPT-TEXT.
    APPEND LS_SPOP TO LT_SPOP.
  ENDLOOP.

*--------------------------------------------------------------------*
* 2️⃣ Hiển thị popup chọn
*--------------------------------------------------------------------*
  CALL FUNCTION 'POPUP_TO_DECIDE_LIST'
    EXPORTING
      TITEL              = 'Select Overview Mode'
      TEXTLINE1          = 'Choose the function you want to open:'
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

*--------------------------------------------------------------------*
* 3️⃣ Gán giá trị kết quả
*--------------------------------------------------------------------*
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

  GO_SPLIT_MAIN->SET_ROW_HEIGHT( ID = 1 HEIGHT = 30 ). " summary height
  GO_SPLIT_MAIN->SET_ROW_HEIGHT( ID = 2 HEIGHT = 80 ).

  GO_CONT_ALV = GO_CONT_BODY.

  "=== 3️⃣ Tạo header summary ===
  PERFORM REFRESH_SUMMARY_HEADER.

  "=== 4️⃣ Khởi tạo handler dùng chung ===
  IF GO_ALV_EVENT IS INITIAL.
    CREATE OBJECT GO_ALV_EVENT TYPE ZCL_FA25SAP07_ALV_HANDLER.
  ENDIF.

  PERFORM SHOW_ALV_IN_BODY USING 'GEN'.
  GV_ACTIVE_VIEW = 'G'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form REFRESH_SUMMARY_HEADER
*&  - Render summary vào go_cont_header bằng CL_DD_DOCUMENT
*&---------------------------------------------------------------------*
FORM REFRESH_SUMMARY_HEADER .

  DATA LO_DOC TYPE REF TO CL_DD_DOCUMENT.
  IF GO_DOC_HDR_MAIN IS INITIAL.
    CREATE OBJECT GO_DOC_HDR_MAIN.
  ENDIF.
  LO_DOC = GO_DOC_HDR_MAIN.

  LO_DOC->INITIALIZE_DOCUMENT( ).

  "=== Header chính ===
  LO_DOC->ADD_PICTURE( PICTURE_ID = '@5C@' ). "icon info
  LO_DOC->ADD_TEXT_AS_HEADING(
    HEADING_LEVEL = 2
    TEXT          = 'Customer Upload Summary – Status Overview' ).

  LO_DOC->NEW_LINE( ).

  "=== Đếm dòng READY / ERROR của từng nhóm ===
  DATA(LV_R_GEN) = REDUCE I( INIT X = 0 FOR WA_GE IN GT_GEN WHERE ( STATUS = 'READY' ) NEXT X = X + 1 ).
  DATA(LV_E_GEN) = REDUCE I( INIT X = 0 FOR WA_GE IN GT_GEN WHERE ( STATUS = 'ERROR' ) NEXT X = X + 1 ).
  DATA(LV_R_FI)  = REDUCE I( INIT X = 0 FOR WA_FI IN GT_FI  WHERE ( STATUS = 'READY' ) NEXT X = X + 1 ).
  DATA(LV_E_FI)  = REDUCE I( INIT X = 0 FOR WA_FI IN GT_FI  WHERE ( STATUS = 'ERROR' ) NEXT X = X + 1 ).
  DATA(LV_R_SA)  = REDUCE I( INIT X = 0 FOR WA_SA IN GT_SA  WHERE ( STATUS = 'READY' ) NEXT X = X + 1 ).
  DATA(LV_E_SA)  = REDUCE I( INIT X = 0 FOR WA_SA IN GT_SA  WHERE ( STATUS = 'ERROR' ) NEXT X = X + 1 ).
  DATA(LV_R_CR)  = REDUCE I( INIT X = 0 FOR WA_CR IN GT_CR  WHERE ( STATUS = 'READY' ) NEXT X = X + 1 ).
  DATA(LV_E_CR)  = REDUCE I( INIT X = 0 FOR WA_CR IN GT_CR  WHERE ( STATUS = 'ERROR' ) NEXT X = X + 1 ).

  DATA(LV_READY) = LV_R_GEN + LV_R_FI + LV_R_SA.
  DATA(LV_ERROR) = LV_E_GEN + LV_E_FI + LV_E_SA.

  "=== Dòng thống kê tổng hợp đẹp hơn ===
  DATA(LV_LINE1_MS) = |GEN [✅ { LV_R_GEN } / ❌ { LV_E_GEN }]   FI [✅ { LV_R_FI } / ❌ { LV_E_FI }]   SA [✅ { LV_R_SA } / ❌ { LV_E_SA }]   CR [✅ { LV_R_CR } / ❌ { LV_E_CR }]|.
  DATA(LV_LINE2_MS) = |TOTAL – Ready: { LV_READY }   Error: { LV_ERROR }|.

  DATA: LV_LINE1 TYPE SDYDO_TEXT_ELEMENT,
        LV_LINE2 TYPE SDYDO_TEXT_ELEMENT.

  LV_LINE1 = LV_LINE1_MS.
  LV_LINE2 = LV_LINE2_MS.

  LO_DOC->ADD_TEXT( TEXT = LV_LINE1
                    SAP_STYLE = CL_DD_DOCUMENT=>STANDARD
                    SAP_COLOR = CL_DD_DOCUMENT=>LIST_NEGATIVE_INT ). "xanh/đỏ

  LO_DOC->NEW_LINE( ).

  LO_DOC->ADD_TEXT( TEXT = LV_LINE2
                    SAP_STYLE = CL_DD_DOCUMENT=>HEADING
                    SAP_COLOR = CL_DD_DOCUMENT=>LIST_POSITIVE_INT ).

  "=== Thông tin Active view (nếu có) ===
  DATA(LV_ACTIVE_TXT) = SWITCH #( GV_ACTIVE_VIEW
    WHEN 'G' THEN 'GEN – General Data'
    WHEN 'F' THEN 'FI – Company Code Data'
    WHEN 'S' THEN 'SA – Sales Area Data'
    WHEN 'C' THEN 'CR – Credit Management Data'
    ELSE 'None' ).

  LO_DOC->NEW_LINE( ).
  LO_DOC->ADD_TEXT(
    TEXT      = |Active View: { LV_ACTIVE_TXT }|
    SAP_STYLE = CL_DD_DOCUMENT=>STANDARD
    SAP_COLOR = CL_DD_DOCUMENT=>LIST_GROUP ). " màu xanh dương nhạt

  "=== Footer: Thời gian và user ===
  DATA(LV_NOW) = |{ SY-DATUM DATE = ISO } { SY-UZEIT TIME = ISO }|.
  LO_DOC->NEW_LINE( ).
  LO_DOC->ADD_TEXT(
    TEXT      = |Last update: { LV_NOW }  –  User: { SY-UNAME }|
    SAP_STYLE = CL_DD_DOCUMENT=>STANDARD
    SAP_COLOR = CL_DD_DOCUMENT=>LIST_GROUP ).

  "=== Hiển thị ===
  LO_DOC->DISPLAY_DOCUMENT(
    REUSE_CONTROL = ABAP_TRUE
    PARENT        = GO_CONT_HEADER ).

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
      dfies_tab = lt_dfies
    EXCEPTIONS
      OTHERS    = 1.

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
*&---------------------------------------------------------------------*
*& Form REFRESH_ALL_ALV
*&---------------------------------------------------------------------*
FORM REFRESH_ALL_ALV .
  DATA: LS_LAYOUT TYPE LVC_S_LAYO.
  LS_LAYOUT-EDIT = ABAP_TRUE.
  LS_LAYOUT-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYOUT-CTAB_FNAME = 'CELLTAB'.
  LS_LAYOUT-ZEBRA      = ABAP_TRUE.
  LS_LAYOUT-CWIDTH_OPT = ABAP_TRUE.

  WRITE: / 'GEN:', LINES( GT_GEN ),
         / 'FI :', LINES( GT_FI ),
         / 'SA :', LINES( GT_SA ),
         / 'CR :', LINES( GT_CR ).

  "=== GEN ===
  IF GO_ALV_GEN IS BOUND.
    CLEAR GT_GEN_ALV.
    LOOP AT GT_GEN ASSIGNING FIELD-SYMBOL(<GEN>).
      APPEND INITIAL LINE TO GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<GEN_ALV>).
      MOVE-CORRESPONDING <GEN> TO <GEN_ALV>.
    ENDLOOP.

    GO_ALV_GEN->SET_TABLE_FOR_FIRST_DISPLAY(
      EXPORTING
        I_STRUCTURE_NAME = 'TY_GEN_ALV'
        IS_LAYOUT       = LS_LAYOUT
      CHANGING
        IT_OUTTAB       = GT_GEN_ALV
        IT_FIELDCATALOG = GT_FCAT_GEN ).
  ENDIF.

  "=== FI ===
  IF GO_ALV_FI IS BOUND.
    CLEAR GT_FI_ALV.
    LOOP AT GT_FI ASSIGNING FIELD-SYMBOL(<FI>).
      APPEND INITIAL LINE TO GT_FI_ALV ASSIGNING FIELD-SYMBOL(<FI_ALV>).
      MOVE-CORRESPONDING <FI> TO <FI_ALV>.
    ENDLOOP.

    GO_ALV_FI->SET_TABLE_FOR_FIRST_DISPLAY(
      EXPORTING
        I_STRUCTURE_NAME = 'TY_FI_ALV'
        IS_LAYOUT       = LS_LAYOUT
      CHANGING
        IT_OUTTAB       = GT_FI_ALV
        IT_FIELDCATALOG = GT_FCAT_FI ).
  ENDIF.

  "=== SA ===
  IF GO_ALV_SA IS BOUND.
    CLEAR GT_SA_ALV.
    LOOP AT GT_SA ASSIGNING FIELD-SYMBOL(<SA>).
      APPEND INITIAL LINE TO GT_SA_ALV ASSIGNING FIELD-SYMBOL(<SA_ALV>).
      MOVE-CORRESPONDING <SA> TO <SA_ALV>.
    ENDLOOP.

    GO_ALV_SA->SET_TABLE_FOR_FIRST_DISPLAY(
      EXPORTING
        I_STRUCTURE_NAME = 'TY_SA_ALV'
        IS_LAYOUT       = LS_LAYOUT
      CHANGING
        IT_OUTTAB       = GT_SA_ALV
        IT_FIELDCATALOG = GT_FCAT_SA ).
  ENDIF.

  "=== CR (Credit Management) === 🆕
  IF GO_ALV_CR IS BOUND.
    CLEAR GT_CR_ALV.
    LOOP AT GT_CR ASSIGNING FIELD-SYMBOL(<CR>).
      APPEND INITIAL LINE TO GT_CR_ALV ASSIGNING FIELD-SYMBOL(<CR_ALV>).
      MOVE-CORRESPONDING <CR> TO <CR_ALV>.
    ENDLOOP.

    GO_ALV_CR->SET_TABLE_FOR_FIRST_DISPLAY(
      EXPORTING
        I_STRUCTURE_NAME = 'TY_CR_ALV'
        IS_LAYOUT        = LS_LAYOUT
      CHANGING
        IT_OUTTAB        = GT_CR_ALV
        IT_FIELDCATALOG  = GT_FCAT_CR ).
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form REFRESH_ALL_AFTER_FILL
*&---------------------------------------------------------------------*
*FORM REFRESH_ALL_AFTER_FILL .
*  IF go_alv_gen IS BOUND.
*    go_alv_gen->refresh_table_display(
*      is_stable = VALUE lvc_s_stbl( row = abap_true col = abap_true ) ).
*  ENDIF.
*
*  IF go_alv_fi IS BOUND.
*    go_alv_fi->refresh_table_display(
*      is_stable = VALUE lvc_s_stbl( row = abap_true col = abap_true ) ).
*  ENDIF.
*
*  IF go_alv_sa IS BOUND.
*    go_alv_sa->refresh_table_display(
*      is_stable = VALUE lvc_s_stbl( row = abap_true col = abap_true ) ).
*  ENDIF.
*ENDFORM.
*--------------------------------------------------------------------*
* FORM GET_OR_CREATE_REQID
*--------------------------------------------------------------------*
* Sinh mã REQ_ID duy nhất dạng REQ000000001, tăng dần liên bảng
* - Không phân biệt module (GEN/FI/SA)
* - Gọi lại trong cùng session vẫn tiếp tục tăng (dùng STATICS)
*--------------------------------------------------------------------*
FORM GET_OR_CREATE_REQID
  USING    IV_PREFIX TYPE C
           IV_CONTEXT TYPE TABNAME
  CHANGING CV_REQID  TYPE ZEFA25_REQ_ID.

  STATICS: GV_LAST_NUM TYPE I VALUE 0,
           GV_IS_INIT  TYPE ABAP_BOOL VALUE ABAP_FALSE.

  DATA: LV_LAST_ID  TYPE ZEFA25_REQ_ID,
        LV_NUM_PART TYPE I,
        LV_NEW_TEXT TYPE CHAR9.

  "=== 1️⃣ Chỉ SELECT MAX 1 lần đầu ===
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
      "Cắt bỏ prefix và convert phần số
      LV_NUM_PART = LV_LAST_ID+3(9).
      GV_LAST_NUM = LV_NUM_PART.
    ENDIF.

    GV_IS_INIT = ABAP_TRUE.
  ENDIF.

  "=== 2️⃣ Tăng tiến +1 ===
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
*& Form read_sheet_data
*&---------------------------------------------------------------------*
FORM READ_SHEET_DATA USING IT_DATA TYPE STANDARD TABLE
                           IV_REQID TYPE ZEFA25_REQ_ID
                           IV_TYPE  TYPE C.

  DATA: LV_LINE      TYPE I,
        LV_FIELDNAME TYPE STRING,
        LV_MSG       TYPE STRING.

  "=== 1️⃣ Danh sách field bắt buộc (giống template download) ===

  FIELD-SYMBOLS: <FS_LINE>      TYPE ANY,
                 <F_REQID>      TYPE ANY,
                 <F_LINENO>     TYPE ANY,
                 <F_STATUS>     TYPE ANY,
                 <F_CREATED_BY> TYPE ANY,
                 <F_CREATED_AT> TYPE ANY,
                 <F_CHANGED_BY> TYPE ANY,
                 <F_CHANGED_AT> TYPE ANY,
                 <F_FIELD>      TYPE ANY.

  LOOP AT IT_DATA ASSIGNING <FS_LINE>.
    LV_LINE += 1.

    "=== Gán các field hệ thống ===
    ASSIGN COMPONENT 'REQ_ID'  OF STRUCTURE <FS_LINE> TO <F_REQID>.
    ASSIGN COMPONENT 'STATUS'  OF STRUCTURE <FS_LINE> TO <F_STATUS>.
    ASSIGN COMPONENT 'CREATED_BY'  OF STRUCTURE <FS_LINE> TO <F_CREATED_BY>.
    ASSIGN COMPONENT 'CREATED_AT'  OF STRUCTURE <FS_LINE> TO <F_CREATED_AT>.
    ASSIGN COMPONENT 'CHANGED_BY'  OF STRUCTURE <FS_LINE> TO <F_CHANGED_BY>.
    ASSIGN COMPONENT 'CHANGED_AT'  OF STRUCTURE <FS_LINE> TO <F_CHANGED_AT>.

    IF <F_REQID> IS ASSIGNED AND <F_REQID> IS INITIAL.
      <F_REQID> = IV_REQID.
    ENDIF.
    IF <F_STATUS> IS ASSIGNED.    <F_STATUS> = 'NEW'.      ENDIF.

    IF <F_CREATED_BY> IS ASSIGNED. <F_CREATED_BY> = SY-UNAME. ENDIF.
    IF <F_CREATED_AT> IS ASSIGNED. <F_CREATED_AT> = SY-DATUM. ENDIF.
    IF <F_CHANGED_BY> IS ASSIGNED. CLEAR <F_CHANGED_BY>. ENDIF.
    IF <F_CHANGED_AT> IS ASSIGNED. CLEAR <F_CHANGED_AT>. ENDIF.

    "=== 2️⃣ Kiểm tra các field bắt buộc ===
    LOOP AT LT_REQUIRED INTO LV_FIELDNAME.
      ASSIGN COMPONENT LV_FIELDNAME OF STRUCTURE <FS_LINE> TO <F_FIELD>.
      IF <F_FIELD> IS ASSIGNED AND ( <F_FIELD> IS INITIAL OR <F_FIELD> = '' ).
        IF <F_STATUS> IS ASSIGNED.
          <F_STATUS> = 'ERROR'.
        ENDIF.
        LV_MSG = |Missing mandatory field "{ LV_FIELDNAME }" in line { LV_LINE }|.
        WRITE: / LV_MSG.
      ENDIF.
    ENDLOOP.

  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_download
*&---------------------------------------------------------------------*
FORM LOG_DOWNLOAD USING  IV_TYPE     TYPE CHAR10
                         IV_FILENAME TYPE STRING
                         IV_STATUS   TYPE CHAR10
                         IV_MESSAGE  TYPE STRING.

  ZCL_FA25SAP07_LOGGER=>LOG_ACTION(
  IV_REQID    = |TMP_{ SY-DATUM }_ { SY-UNAME }|
  IV_ACTION   = 'DOWN_TEMPLATE'
  IV_STATUS   = IV_STATUS
  IV_MSGTY    = COND #( WHEN IV_STATUS = 'SUCCESS' THEN 'S'
                        WHEN IV_STATUS = 'FAILED'  THEN 'E' ELSE 'I' )
  IV_MSG      = |{ IV_TYPE }: { IV_MESSAGE }|
  IV_FILENAME = CONV ZEFA25_FILENAME( IV_FILENAME )
  IV_COMMIT   = ABAP_TRUE ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_record
*&---------------------------------------------------------------------*
FORM LOG_RECORD USING IV_STATUS TYPE CHAR10.

  ZCL_FA25SAP07_LOGGER=>LOG_ACTION(
    IV_REQID  = |REC{ SY-UNAME(9) }|
    IV_ACTION = 'RECORD_HISTORY'
    IV_STATUS = IV_STATUS
    IV_MSGTY  = COND #( WHEN IV_STATUS = 'SUCCESS' THEN 'S'
                        WHEN IV_STATUS = 'FAILED'  THEN 'E' ELSE 'I' )
    IV_MSG    = |{ SY-UNAME } viewed request history|
    IV_COMMIT = ABAP_TRUE ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_upload
*&---------------------------------------------------------------------*
FORM LOG_UPLOAD USING IV_FILENAME TYPE STRING
                      IV_REQID    TYPE ZEFA25_REQ_ID
                      IV_STATUS   TYPE CHAR10     "SUCCESS/FAILED
                      IV_MESSAGE  TYPE STRING.

  ZCL_FA25SAP07_LOGGER=>LOG_ACTION(
    IV_REQID    = IV_REQID
    IV_ACTION   = 'UPLOAD_TEMPLATE'
    IV_STATUS   = IV_STATUS
    IV_MSGTY    = COND #( WHEN IV_STATUS = 'SUCCESS' THEN 'S'
                         WHEN IV_STATUS = 'FAILED'  THEN 'E' ELSE 'I' )
    IV_MSG      = CONV ZEFA25_MESS( IV_MESSAGE )
    IV_FILENAME = CONV ZEFA25_FILENAME( IV_FILENAME )
    IV_COMMIT  = ABAP_TRUE ).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_save
*&---------------------------------------------------------------------*
FORM LOG_SAVE USING  IV_REQID  TYPE ZEFA25_REQ_ID
                     IV_STATUS TYPE CHAR10.

  ZCL_FA25SAP07_LOGGER=>LOG_ACTION(
    IV_REQID  = IV_REQID
    IV_ACTION = 'SAVE_STAGING'
    IV_STATUS = IV_STATUS
    IV_MSGTY  = COND #( WHEN IV_STATUS = 'SUCCESS' THEN 'S'
                        WHEN IV_STATUS = 'FAILED'  THEN 'E' ELSE 'I' )
    IV_MSG    = COND ZEFA25_MESS( WHEN IV_STATUS = 'SUCCESS'
                             THEN 'Saved staging successfully'
                             ELSE 'Save staging failed' )
    IV_COMMIT = ABAP_TRUE ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_validate
*&---------------------------------------------------------------------*
FORM LOG_VALIDATE USING IV_UNAME   TYPE SYUNAME
                        IV_ERRCNT  TYPE I
                        IV_TOTAL   TYPE I.

  DATA: LV_STATUS TYPE CHAR10,
        LV_MSGTY  TYPE CHAR1,
        LV_MSG    TYPE ZEFA25_MESS,
        LV_REQID  TYPE ZEFA25_REQ_ID.

  "--- Derive REQ_ID (theo logic có sẵn trong derive_reqid_for_log)
  PERFORM DERIVE_REQID_FOR_LOG CHANGING LV_REQID.

  "--- Determine log status
  IF IV_ERRCNT > 0.
    LV_STATUS = 'FAILED'.
    LV_MSGTY  = 'E'.
    LV_MSG    = |Validation failed: { IV_ERRCNT } error(s) out of { IV_TOTAL } lines.| .
  ELSE.
    LV_STATUS = 'SUCCESS'.
    LV_MSGTY  = 'S'.
    LV_MSG    = |Validation successful for { IV_TOTAL } line(s).|.
  ENDIF.

  "--- Call logger
  ZCL_FA25SAP07_LOGGER=>LOG_ACTION(
    IV_REQID  = LV_REQID
    IV_ACTION = 'VALIDATE'
    IV_STATUS = LV_STATUS
    IV_MSGTY  = LV_MSGTY
    IV_MSG    = LV_MSG
    IV_COMMIT = ABAP_TRUE ).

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
*--------------------------------------------------------------------*
* FORM READ_EXCEL_WITH_OFFSET
*--------------------------------------------------------------------*
* Đọc file Excel theo header dòng 3 (theo tên cột, không theo vị trí)
* Dùng cho Upload mới / Resubmit
* 🆕 Đặc biệt:
*   - GEN tạo REQ_ID mới
*   - FI/SA dùng lại theo dòng GEN
*   - CR map tuần tự theo GT_REQMAP (không theo dòng)
*--------------------------------------------------------------------*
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

*--------------------------------------------------------------------*
* 1️⃣ Lấy metadata field list từ DDIC
*--------------------------------------------------------------------*
  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      TABNAME   = IV_TAB
      LANGU     = SY-LANGU
      ALL_TYPES = 'X'
    TABLES
      DFIES_TAB = LT_DFIES.

  DELETE LT_DFIES WHERE FIELDNAME = 'MANDT'.

*--------------------------------------------------------------------*
* 2️⃣ Đọc header dòng 3 → xác định mapping cột ↔ field
*--------------------------------------------------------------------*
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

    WRITE: / 'HEADER RAW   = ', LV_HDR.
    WRITE: / 'HEADER NORM  = ', LV_HDR_NORM.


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

    "== Nếu chưa match, thử alias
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

*--------------------------------------------------------------------*
* Tạo map FIELDNAME → DATATYPE để xử lý DATS
*--------------------------------------------------------------------*
  DATA: LT_FIELDTYPE TYPE HASHED TABLE OF STRING WITH UNIQUE KEY TABLE_LINE.

  LOOP AT LT_DFIES INTO DATA(LS_DFT).
    INSERT |{ LS_DFT-fieldname }#{ LS_DFT-datatype }| INTO TABLE LT_FIELDTYPE.
  ENDLOOP.

*--------------------------------------------------------------------*
* 3️⃣ Đọc dữ liệu từ dòng 4 trở đi
*--------------------------------------------------------------------*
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
*--------------------------------------------------------------------*
* 4️⃣ Gán hoặc lấy REQ_ID từ GT_REQMAP
*--------------------------------------------------------------------*
    ASSIGN COMPONENT 'REQ_ID' OF STRUCTURE <fs_line> TO <f_field>.
    IF <f_field> IS ASSIGNED.

      IF iv_mode = 'RESUBMIT'.
        "== File Resubmit có sẵn REQ_ID trong Excel
        READ TABLE lt_colmap INTO ls_colmap WITH KEY fieldname = 'REQ_ID'.
        IF sy-subrc = 0.
          io_ws->get_cell(
            EXPORTING ip_row = lv_row ip_column = ls_colmap-col
            IMPORTING ep_value = lv_val ).
          IF lv_val IS NOT INITIAL.
            <f_field> = lv_val.
          ENDIF.
        ENDIF.

      ELSEIF iv_mode = 'NEW'.
        DATA(ls_map) = VALUE ty_reqmap( ).

        "🆕 CR xử lý riêng (không theo dòng Excel)
        IF iv_tab = 'ZCUST_BP_STG_CR'.
          DATA(lv_index) = lines( gt_reqmap ) - lines( ct_data ) + 1.
          READ TABLE gt_reqmap INTO ls_map INDEX lv_index.
          IF sy-subrc = 0 AND ls_map-req_id IS NOT INITIAL.
            <f_field> = ls_map-req_id.
          ELSE.
            "❗Không sinh REQ_ID mới cho CR – ghi lỗi hoặc skip
            ASSIGN COMPONENT 'STATUS' OF STRUCTURE <fs_line> TO <f_field>.
            IF <f_field> IS ASSIGNED.
              <f_field> = 'ERROR'.
            ENDIF.
            " tuỳ chọn 1: ghi lỗi vào bộ nhớ validator
            zcl_fa25sap07_validator=>add_error(
              iv_field = 'REQ_ID'
              iv_msg   = 'CR row cannot be mapped to an existing REQ_ID (GEN/FI/SA).'
            ).
            " tuỳ chọn 2 (nếu muốn skip dòng CR không map được):
            " DELETE ct_data INDEX lines( ct_data ).
            CONTINUE.
          ENDIF.
        ELSEIF iv_tab = 'ZCUST_BP_STG_GEN'.
          "== GEN là nguồn tạo mới REQ_ID
          DATA lv_new_reqid TYPE zefa25_req_id.
          PERFORM get_or_create_reqid USING 'REQ' iv_tab CHANGING lv_new_reqid.
          ls_map-excel_row = lv_row.
          ls_map-req_id    = lv_new_reqid.
          APPEND ls_map TO gt_reqmap.
          <f_field> = lv_new_reqid.

        ELSE.
          "== FI/SA dùng lại REQ_ID theo dòng GEN
          READ TABLE gt_reqmap INTO ls_map WITH KEY excel_row = lv_row.
          IF sy-subrc = 0.
            <f_field> = ls_map-req_id.
          ELSE.
            " fallback lấy REQ_ID gần nhất
            READ TABLE gt_reqmap INTO ls_map INDEX sy-tabix.
            IF sy-subrc = 0.
              <f_field> = ls_map-req_id.
            ELSE.
              PERFORM get_or_create_reqid USING 'REQ' iv_tab CHANGING <f_field>.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
*--------------------------------------------------------------------*
* 5️⃣ Gán STATUS theo mode
*--------------------------------------------------------------------*
    ASSIGN COMPONENT 'STATUS' OF STRUCTURE <FS_LINE> TO <F_FIELD>.
    IF <F_FIELD> IS ASSIGNED.
      IF IV_MODE = 'RESUBMIT'.
        <F_FIELD> = 'ERROR'.
      ELSE.
        <F_FIELD> = 'NEW'.
      ENDIF.
    ENDIF.

*--------------------------------------------------------------------*
* 6️⃣ Gán các field khác (theo mapping)
*--------------------------------------------------------------------*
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

      "Nếu là DATS → normalize value trước khi gán
      IF sy-subrc = 0 AND LS_DF-datatype = 'DATS'.
        DATA(LV_NORM) = LV_VAL.
        PERFORM normalize_date_field USING LS_COLMAP-fieldname CHANGING LV_NORM.
        <F_FIELD> = LV_NORM.
      ELSE.
        <F_FIELD> = LV_VAL.
      ENDIF.

    ENDLOOP.
  ENDDO.

ENDFORM.
*--------------------------------------------------------------------*
* Helper: Chuẩn hóa chuỗi header an toàn (không thể loop)
*--------------------------------------------------------------------*
FORM NORM_HDR USING    IV_TEXT TYPE STRING
              CHANGING CV_NORM TYPE STRING.
  CV_NORM = IV_TEXT.
  IF CV_NORM IS INITIAL.
    RETURN.
  ENDIF.

*  "REMOVE LINE BREAKS
*  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN cv_norm WITH ''.
*  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN cv_norm WITH ''.
*
*  "REMOVE UNICODE SPACES (NBSP / NARROW SPACE)
*  REPLACE ALL OCCURRENCES OF REGEX '[\x{00A0}\x{202F}\x{2007}]' IN cv_norm WITH ''.

  "UPPERCASE
  TRANSLATE cv_norm TO UPPER CASE.

  "REMOVE ALL NON ALPHANUMERIC CHARACTERS
  REPLACE ALL OCCURRENCES OF REGEX '[^A-Z0-9]' IN cv_norm WITH ''.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form highlight_error_cells
*&---------------------------------------------------------------------*
FORM HIGHLIGHT_CELLS USING IT_ERRS TYPE ZCL_FA25SAP07_VALIDATOR=>TY_ERROR_TAB.
  DATA: LS_COLOR TYPE LVC_S_SCOL.

  "=== Clear old colors before highlighting again ===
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

  "=== Highlight error cells (red)
  LOOP AT IT_ERRS ASSIGNING FIELD-SYMBOL(<ERR>).

    "=== GEN ===
    READ TABLE GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<GEN>)
         WITH KEY REQ_ID = <ERR>-REQID .
    IF SY-SUBRC = 0.
      CLEAR LS_COLOR.
      LS_COLOR-FNAME        = <ERR>-FIELD.
      LS_COLOR-COLOR-COL    = 6.   " 6 = đỏ
      LS_COLOR-COLOR-INT    = 0.   " 0 = nhạt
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
*&---------------------------------------------------------------------*
*& Form SHOW_ALV_IN_BODY
*&   Hiển thị ALV GEN/FI/SA vào cột 2 (go_cont_alv)
*&---------------------------------------------------------------------*
FORM SHOW_ALV_IN_BODY USING IV_TYPE TYPE C.

  DATA: LO_GRID    TYPE REF TO CL_GUI_ALV_GRID,
        LT_FCAT    TYPE LVC_T_FCAT,
        LS_LAYO    TYPE LVC_S_LAYO,
        LV_TABNAME TYPE TABNAME.

  " 0) Xác định grid hiện hành theo loại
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

  " 2) Fieldcatalog theo DDIC
  CASE IV_TYPE.
    WHEN 'GEN'. LV_TABNAME = 'ZCUST_BP_STG_GEN'.
    WHEN 'FI'.  LV_TABNAME = 'ZCUST_BP_STG_FI'.
    WHEN 'SA'.  LV_TABNAME = 'ZCUST_BP_STG_SA'.
    WHEN 'CR'.  LV_TABNAME = 'ZCUST_BP_STG_CR'.
  ENDCASE.
  PERFORM BUILD_FCAT_FROM_DDIC USING LV_TABNAME CHANGING LT_FCAT.

  " 3) Layout cơ bản
  LS_LAYO-EDIT       = ABAP_TRUE.
  LS_LAYO-CTAB_FNAME = 'CELLTAB'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-ZEBRA      = ABAP_TRUE.
  LS_LAYO-CWIDTH_OPT = ABAP_TRUE.

  " 4) Build working table từ staging
  PERFORM BUILD_WORK_ALV_TABLES USING IV_TYPE.

  " 5) Free các ALV khác để tránh đè control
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


  " 6) Tạo mới hoặc refresh ngay TRONG cột 2 (go_cont_alv)
  IF LO_GRID IS INITIAL.
    CREATE OBJECT LO_GRID EXPORTING I_PARENT = GO_CONT_ALV.   " <== quan trọng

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

    " Gắn event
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

  " 8) Cập nhật header
  PERFORM REFRESH_SUMMARY_HEADER.

ENDFORM.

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
*& Form log_validation_errors
*&---------------------------------------------------------------------*
*& Ghi toàn bộ lỗi từ class validator vào bảng ZCUST_BP_STG_ERR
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
    MESSAGE: |Invalid search period| TYPE 'E'.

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

    IF SY-SUBRC = 0.
      WRITE: / 'User exists in system.'.
    ELSE.
      SET CURSOR FIELD 'GV_CREATE_BY'.
      MESSAGE 'User not found in system' TYPE 'E'.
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
        A~TALND,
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
      ID              = 'GS_BP-LANGU'
      VALUES          = LT_dynp_values
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC = 0.
    READ TABLE GT_LANGU INTO GS_LANGU WITH KEY LAISO = GS_BP-LANGU.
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
  " 1️⃣ Title
  "---------------------------------------------------------
  LO_WS->SET_MERGE( IP_ROW = LV_ROW IP_ROW_TO = LV_ROW IP_COLUMN_START = 1 IP_COLUMN_END = 5 ).
  LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = 1 IP_VALUE = 'Error Summary' IP_STYLE = LO_STYLE_TITLE ).
  LV_ROW = LV_ROW + 2.

  "---------------------------------------------------------
  " 2️⃣ Tổng quan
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
  " 3️⃣ Chi tiết lỗi từng dòng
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
  " 4️⃣ Auto fit + freeze
  "---------------------------------------------------------
  DO 5 TIMES.
    LO_WS->SET_COLUMN_WIDTH( IP_COLUMN = SY-INDEX IP_WIDTH_FIX = 30 ).
  ENDDO.
  LO_WS->FREEZE_PANES( IP_NUM_ROWS = 8 ).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form add_error_sheet (designed like template)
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

  "---------------------------------------------------------
  " 1️⃣ Xác định bảng tương ứng
  "---------------------------------------------------------
  CASE IV_TITLE.
    WHEN 'GEN Errors'. LV_TABNAME = 'ZCUST_BP_STG_GEN'.
    WHEN 'FI Errors'.  LV_TABNAME = 'ZCUST_BP_STG_FI'.
    WHEN 'SA Errors'.  LV_TABNAME = 'ZCUST_BP_STG_SA'.
    WHEN 'CR Errors'.  LV_TABNAME = 'ZCUST_BP_STG_CR'.
    WHEN OTHERS. RETURN.
  ENDCASE.

  "---------------------------------------------------------
  " 2️⃣ Style
  "---------------------------------------------------------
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

  "---------------------------------------------------------
  " 3️⃣ Tạo worksheet + đọc DDIC
  "---------------------------------------------------------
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


  "---------------------------------------------------------
  " 4️⃣ Title + Note
  "---------------------------------------------------------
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

  "---------------------------------------------------------
  " 5️⃣ Header dòng 3
  "---------------------------------------------------------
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

  "---------------------------------------------------------
  " 6️⃣ Ghi dữ liệu + highlight lỗi
  "---------------------------------------------------------
  LOOP AT IT_DATA ASSIGNING FIELD-SYMBOL(<ROW>).
    LV_COL = 1.

    LOOP AT LT_DDIC INTO LS_DF.
      FIELD-SYMBOLS <VAL> TYPE ANY.
      ASSIGN COMPONENT LS_DF-FIELDNAME OF STRUCTURE <ROW> TO <VAL>.
      IF SY-SUBRC = 0.
        LO_WS->SET_CELL( IP_ROW = LV_ROW IP_COLUMN = LV_COL IP_VALUE = <VAL> ).
      ENDIF.

      " --- Lấy REQ_ID để check lỗi ---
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

    " Zebra pattern cho dòng chẵn
    IF LV_ROW MOD 2 = 0.
      DO LINES( LT_DDIC ) TIMES.
        LO_WS->SET_CELL_STYLE( IP_ROW = LV_ROW IP_COLUMN = SY-INDEX IP_STYLE = LO_STYLE_ZEBRA ).
      ENDDO.
    ENDIF.

    LV_ROW = LV_ROW + 1.
  ENDLOOP.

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
    MESSAGE 'Not found data' TYPE 'I'.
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
      VALUE_TAB   = LT_LAND1
    EXCEPTIONS
      OTHERS      = 1.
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

  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GV_GEN-NAME1 MATCH COUNT LV_INVALID.

  IF LV_INVALID > 0.
    SET CURSOR FIELD 'GV_GEN-NAME1'.
    MESSAGE E005(ZCRP_MSG).
  ENDIF.

  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GV_GEN-NAME2 MATCH COUNT LV_INVALID.

  IF LV_INVALID > 0.
    SET CURSOR FIELD 'GV_GEN-NAME2'.
    MESSAGE E006(ZCRP_MSG).
  ENDIF.

  FIND REGEX '[^A-Za-zÀ-ỹ\s]' IN GS_GEN-CITY2 MATCH COUNT LV_INVALID.

  IF LV_INVALID > 0.
    SET CURSOR FIELD 'GS_GEN-CITY2'.
    MESSAGE E007(ZCRP_MSG).
  ENDIF.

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


*  FIND REGEX '[^0-9+\-\s()]*' IN GS_GEN-TEL_NUMBER MATCH COUNT LV_INVALID.
*  IF LV_INVALID > 0.
*    SET CURSOR FIELD 'GS_GEN-TEL_NUMBER'.
*    MESSAGE E010(ZCRP_MSG).
*  ENDIF.
*
*  FIND REGEX '[^0-9+\-\s()]*' IN GS_GEN-MOB_NUMBER MATCH COUNT LV_INVALID.
*  IF LV_INVALID > 0.
*    SET CURSOR FIELD 'GS_GEN-MOB_NUMBER'.
*    MESSAGE E011(ZCRP_MSG).
*  ENDIF.
*
*  FIND REGEX '[^0-9+\-\s()]*' IN GS_GEN-FAX_NUMBER MATCH COUNT LV_INVALID.
*  IF LV_INVALID > 0.
*    SET CURSOR FIELD 'GS_GEN-FAX_NUMBER'.
*    MESSAGE E012(ZCRP_MSG).
*  ENDIF.
* ------------------ Validate Email -----------------------------------
  LS_INPUT-TYPE = 'INT'.
  LS_INPUT-ADDRESS = GS_GEN-EMAIL.

  IF LS_INPUT-ADDRESS IS NOT INITIAL.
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
    .
    IF SY-SUBRC <> 0.
      SET CURSOR FIELD 'GS_GEN-EMAIL'.
      MESSAGE E009(ZCRP_MSG).
    ELSE.
      GS_GEN-EMAIL = LV_DOMAIN.
    ENDIF.
  ENDIF.

  IF GS_GEN-COUNTRY IS NOT INITIAL.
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
    LV_DISPLAY    TYPE BOOLE-BOOLE,
    LV_STATUS     TYPE BUS000FLDS-FLDSTAT.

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

  CALL FUNCTION 'BUS_FMOD_STATUS_GET'
    EXPORTING
      I_OBJAP  = BUPA_OBJAP
      I_FLDGR  = FIELD_GRP_RECONACC
    IMPORTING
      E_STATUS = LV_STATUS.

  IF LV_STATUS = FSTAT_DISPLAY.
    LV_DISPLAY = ABAP_TRUE.
  ENDIF.

  CLEAR LT_FIELD.
  LS_FIELD-FIELDNAME = 'GS_KNB1-AKONT'.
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
      I_XSHOW = LV_DISPLAY
    IMPORTING
      E_AKONT = GS_FI-AKONT.
*   E_AKONT0             =
*   EXCEPTIONS
*     INVALID_CALL         = 1
*     NOTHING_FOUND        = 2
*     INTERNAL_ERROR       = 3
*     OTHERS               = 4
  .
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form EVALUATE_CREDIT_SCORE
*&---------------------------------------------------------------------*
*&      --> <CR>_REQ_ID
*&      --> <CR>_SEGMENT
*&      --> <CR>_LIMIT_RULE
*&      --> <CR>_CHECK_RULE
*&      <-- <CR>_SCORE
*&      <-- <CR>_RISK_CLASS
*&      <-- <CR>_VALID_TO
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
      "------------------------------------------------------------"
      " 1️⃣  Create Facade & Simulate BP (No real BP required)
      "------------------------------------------------------------"
      LO_FACADE  = CL_UKM_FACADE=>CREATE( I_ACTIVITY = CL_UKM_CNST_EVENTING=>BP_MAINTENANCE ).
      LO_FACTORY = LO_FACADE->GET_BUPA_FACTORY( ).
      LO_PARTNER = LO_FACTORY->GET_BUSINESS_PARTNER( I_PARTNER = 'TEMP' ).  "simulate only

      "------------------------------------------------------------"
      " 2️⃣  Setup Credit Profile for Calculation
      "------------------------------------------------------------"
      LS_CMS-LIMIT_RULE   = IV_RULE.
      LS_CMS-CHECK_RULE   = IV_CHECK.
      LS_CMS-CREDIT_GROUP = IV_CRED_GROUP.
      LS_CMS-RISK_CLASS   = ''.
      LS_CMS-OWN_RATING   = ''.

      LO_PARTNER->SET_BP_CMS( EXPORTING IS_BP_CMS = LS_CMS ).

      "------------------------------------------------------------"
      " 3️⃣  Evaluate Credit Score (simulate)
      "------------------------------------------------------------"
      DATA(LO_CALC) = LO_FACADE->GET_CALCULATOR( ).
      LO_PARTNER->EVALUATE_OWN_RATING( EXPORTING IO_CALCULATOR = LO_CALC ).
      LO_PARTNER->GET_BP_CMS( IMPORTING ES_BP_CMS = LS_CMS ).

      LV_SCORE = LS_CMS-OWN_RATING_CALC.
      CV_SCORE = LV_SCORE.

      "------------------------------------------------------------"
      " 4️⃣  Determine Risk Class from UKM_RISK_CL
      "------------------------------------------------------------"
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

      "------------------------------------------------------------"
      " 5️⃣  Set VALID_TO = today + 365
      "------------------------------------------------------------"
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
* Chuẩn hoá các field ngày từ Excel về format SAP YYYYMMDD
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
      <f_date> = lv.        "correct format
      RETURN.
    ENDIF.

    "Case 2: DDMMYYYY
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

  "=== 6-digit DDMMYY
  IF strlen( lv ) = 6.
    <f_date> = '20' && lv+4(2) && lv+2(2) && lv(2).
    RETURN.
  ENDIF.

  "=== không nhận dạng được → clear
  CLEAR <f_date>.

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
*& Form build_fcat_0400
*&---------------------------------------------------------------------*
FORM build_fcat_0400 CHANGING ct_fcat TYPE lvc_t_fcat.

  DEFINE adds.
    APPEND VALUE lvc_s_fcat( fieldname = &1 coltext = &2 ) TO ct_fcat.
  END-OF-DEFINITION.

  CLEAR ct_fcat.

  adds 'REQ_ID'       'REQ ID'.
  adds 'STATUS'       'Status'.
  adds 'CREATED_BY'   'Created By'.
  adds 'CREATED_AT'   'Created At'.
  adds 'ENTITY'       'Section'.
  adds 'MESSAGE_TEXT' 'Message'.

  "=== Auto-scale width để ALV fill full width ===
  DATA lv_cols  TYPE i.
  DATA lv_total TYPE i VALUE 140.
  DATA lv_each  TYPE i.

  lv_cols = lines( ct_fcat ).

  IF lv_cols > 0.
    lv_each = lv_total / lv_cols.
  ENDIF.

  LOOP AT ct_fcat ASSIGNING FIELD-SYMBOL(<f>).
    <f>-outputlen = lv_each.
  ENDLOOP.

ENDFORM.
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
*&   - Không dùng handler nữa
*&   - Lần đầu: create ALV + set_table_for_first_display
*&   - Các lần sau: chỉ refresh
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

    gs_layout = VALUE #( zebra = abap_true
                         col_opt    = abap_true
                         cwidth_opt = abap_true ).

    go_alv_0400->set_table_for_first_display(
      EXPORTING
        is_layout = gs_layout
        i_save    = 'A'
      CHANGING
        it_fieldcatalog = lt_fcat
        it_outtab       = gt_report ).

  ELSE.

    go_alv_0400->refresh_table_display( ).
    go_alv_0400->set_frontend_layout( gs_layout ).
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form CREATE_CHART_AREA_0400 (FINAL STABLE VERSION)
*&---------------------------------------------------------------------*
FORM create_chart_area_0400.

  CASE gv_view_mode.
    WHEN 'A'.  "Admin mode
      PERFORM build_chart_admin_0400.

    WHEN 'U'.  "User mode
      PERFORM build_chart_user_0400.

    WHEN OTHERS.
      PERFORM build_chart_admin_0400.
  ENDCASE.

ENDFORM.

FORM build_chart_admin_0400.

  DATA: lv_ready     TYPE i,
        lv_error     TYPE i,
        lv_submitted TYPE i,
        lv_approved  TYPE i,
        lv_rejected  TYPE i,
        lv_rework    TYPE i,
        lt_obj       TYPE STANDARD TABLE OF gfwdcpres,
        ls_obj       TYPE gfwdcpres,
        lv_total     TYPE i,
        lo_dc        TYPE REF TO lcl_dc_pres,
        lo_gp        TYPE REF TO cl_gui_gp_pres,
        lo_manage    TYPE REF TO if_dc_management,
        lv_id        TYPE i,
        lv_retval    TYPE symsgno,
        lv_title     TYPE gfwcuvac.

  "===== Count =====
  lv_ready     = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'READY'     ) NEXT x = x + 1 ).
  lv_error     = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'ERROR'     ) NEXT x = x + 1 ).
  lv_submitted = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'SUBMITTED' ) NEXT x = x + 1 ).
  lv_approved  = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'APPROVED'  ) NEXT x = x + 1 ).
  lv_rejected  = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REJECTED'  ) NEXT x = x + 1 ).
  lv_rework    = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REWORK'    ) NEXT x = x + 1 ).

  lv_total = lv_ready + lv_error + lv_submitted + lv_approved + lv_rejected + lv_rework.

  "===== ALWAYS append 6 bars =====
  PERFORM append_bar USING 'READY'     lv_ready     CHANGING lt_obj.
  PERFORM append_bar USING 'ERROR'     lv_error     CHANGING lt_obj.
  PERFORM append_bar USING 'SUBMITTED' lv_submitted CHANGING lt_obj.
  PERFORM append_bar USING 'APPROVED'  lv_approved  CHANGING lt_obj.
  PERFORM append_bar USING 'REJECTED'  lv_rejected  CHANGING lt_obj.
  PERFORM append_bar USING 'REWORK'    lv_rework    CHANGING lt_obj.

  "===== Build chart (1 block duy nhất) =====
  PERFORM build_chart_core USING lt_obj
                                  'Status Overview (Admin)'
                                  lv_total.

ENDFORM.

FORM build_chart_user_0400.

  DATA: lv_approved  TYPE i,
        lv_rejected  TYPE i,
        lv_rework    TYPE i,
        lt_obj       TYPE STANDARD TABLE OF gfwdcpres,
        lv_total     TYPE i.

  lv_approved = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'APPROVED' ) NEXT x = x + 1 ).
  lv_rejected = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REJECTED' ) NEXT x = x + 1 ).
  lv_rework   = REDUCE i( INIT x = 0 FOR wa IN gt_report WHERE ( status = 'REWORK'   ) NEXT x = x + 1 ).

  lv_total = lv_approved + lv_rejected + lv_rework.

  PERFORM append_bar USING 'APPROVED' lv_approved CHANGING lt_obj.
  PERFORM append_bar USING 'REJECTED' lv_rejected CHANGING lt_obj.
  PERFORM append_bar USING 'REWORK'   lv_rework   CHANGING lt_obj.

  PERFORM build_chart_core USING lt_obj
                                  'Status Overview (User)'
                                  lv_total.

ENDFORM.

FORM build_chart_core USING
           it_obj   TYPE ty_obj_tab
           iv_title TYPE gfwcuvac
           iv_total TYPE i.

  DATA: lo_dc     TYPE REF TO lcl_dc_pres,
        lo_manage TYPE REF TO if_dc_management,
        lo_gp     TYPE REF TO cl_gui_gp_pres,
        lv_id     TYPE i,
        lv_retval TYPE symsgno,
        lt_groups TYPE gfw_grpid_list,
        lv_grp    TYPE string.

  DATA: go_dc_pres TYPE REF TO lcl_dc_pres,
      go_gp_pres TYPE REF TO cl_gui_gp_pres.

  "===========================================================
  " 0. FULL RESET – Phải reset cả 3 object, nếu không chart
  "    sẽ reuse cache và KHÔNG refresh khi đổi mode
  "===========================================================
  IF go_chart_engine IS BOUND.
    go_chart_engine->if_graphic_proxy~free( ).
    FREE go_chart_engine.
    CLEAR go_chart_engine.
  ENDIF.

  IF go_dc_pres IS BOUND.
    FREE go_dc_pres.
    CLEAR go_dc_pres.
  ENDIF.

  IF go_gp_pres IS BOUND.
    FREE go_gp_pres.
    CLEAR go_gp_pres.
  ENDIF.

  "===========================================================
  " 1. Tạo mới Data Container (DC PRES)
  "===========================================================
  CREATE OBJECT go_dc_pres.
  lo_manage = go_dc_pres.

  lo_manage->init(
     IMPORTING id     = lv_id
               retval = lv_retval ).

  "===========================================================
  " 2. Gán dữ liệu bars vào DC
  "===========================================================
  LOOP AT it_obj INTO DATA(ls_obj).
    go_dc_pres->set_obj_values(
       EXPORTING id  = lv_id
                 obj = ls_obj
       IMPORTING retval = lv_retval ).
  ENDLOOP.

  "===========================================================
  " 3. Tạo Graphic Proxy (GP PRES)
  "===========================================================
  CREATE OBJECT go_gp_pres.

  go_gp_pres->if_graphic_proxy~init(
      EXPORTING parent     = go_cont_chart_0400
                dc         = go_dc_pres
                prod_id    = cl_gui_gp_pres=>co_prod_chart
                force_prod = gfw_true
      IMPORTING retval     = lv_retval ).

  go_chart_engine = go_gp_pres.

  "===========================================================
  " 4. Set tên các field trong dataset
  "===========================================================
  go_gp_pres->set_dc_names(
      EXPORTING obj_id = 'OBJID'
                dim1   = 'X_VAL'
                dim2   = 'Y_VAL'
                grp_id = 'GRPID'
                objref_id = 'CU_REFOBJ'
      IMPORTING retval = lv_retval ).

  "===========================================================
  " 5. Build Group List – phải dùng READ TABLE, không dùng NOT IN
  "===========================================================
  LOOP AT it_obj INTO ls_obj.
    lv_grp = ls_obj-grpid.

    IF lv_grp IS INITIAL.
      CONTINUE.
    ENDIF.

    READ TABLE lt_groups WITH TABLE KEY table_line = lv_grp TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      APPEND lv_grp TO lt_groups.
    ENDIF.
  ENDLOOP.

  "===========================================================
  " 6. Title
  "===========================================================
  DATA lv_full_title TYPE gfwcuvac.
  lv_full_title = |{ iv_title } - Total { iv_total }|.

  go_gp_pres->create_customizing(
      EXPORTING instance_id = 'BAR'
                grpids      = lt_groups
                title       = lv_full_title
      IMPORTING retval      = lv_retval ).

  "===========================================================
  " 7. Activate chart
  "===========================================================
  go_gp_pres->if_graphic_proxy~activate( IMPORTING retval = lv_retval ).
  lo_manage->distribute_changes( IMPORTING retval = lv_retval ).
  cl_gui_cfw=>flush( ).

ENDFORM.


FORM append_bar USING iv_status TYPE string
                      iv_count  TYPE i
                CHANGING ct_obj TYPE STANDARD TABLE.

  DATA ls TYPE gfwdcpres.

  CLEAR ls.
  ls-objid = lines( ct_obj ) + 1.
  ls-x_val = iv_status.
  ls-y_val = iv_count.
  ls-grpid = iv_status.

  APPEND ls TO ct_obj.

ENDFORM.
*---------------------------------------------------------------------*
* FORM SHOW_MONITORING_ALV_0401
*   - Hiển thị ALV list các Request trên màn hình Monitoring
*---------------------------------------------------------------------*
FORM show_monitoring_alv_0401 .

  DATA: lt_fcat TYPE lvc_t_fcat,
        ls_fcat TYPE lvc_s_fcat,
        ls_layo TYPE lvc_s_layo.

  CLEAR lt_fcat.
  ls_layo-sel_mode   = 'A'.
  ls_layo-no_rowmark = abap_false.
  " ICON
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'ICON'.
  ls_fcat-coltext   = 'Sts'.
  ls_fcat-icon      = abap_true.
  ls_fcat-outputlen = 4.
  APPEND ls_fcat TO lt_fcat.

  " REQ_ID
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'REQ_ID'.
  ls_fcat-coltext   = 'Request ID'.
  ls_fcat-key       = abap_true.
  APPEND ls_fcat TO lt_fcat.

  " REQ_TYPE
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'REQ_TYPE'.
  ls_fcat-coltext   = 'Type'.
  APPEND ls_fcat TO lt_fcat.

  " STATUS
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'STATUS'.
  ls_fcat-coltext   = 'Status'.
  APPEND ls_fcat TO lt_fcat.

  " BP_NUMBER
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'BP_NUMBER'.
  ls_fcat-coltext   = 'BP'.
  APPEND ls_fcat TO lt_fcat.

  " CREATED_BY
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CREATED_BY'.
  ls_fcat-coltext   = 'Created By'.
  APPEND ls_fcat TO lt_fcat.

  " SUBMITTED_ON
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'SUBMITTED_ON'.
  ls_fcat-coltext   = 'Submitted On'.
  APPEND ls_fcat TO lt_fcat.

  " DECISION_COMMENTS
  CLEAR ls_fcat.
  ls_fcat-fieldname = 'DECISION_COMMENTS'.
  ls_fcat-coltext   = 'Decision / Note'.
  ls_fcat-outputlen = 60.   " đủ đọc comment
  APPEND ls_fcat TO lt_fcat.

  "=== Layout ===
  ls_layo-zebra      = abap_true.
  ls_layo-cwidth_opt = abap_true.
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
    MESSAGE 'No change log entries found.' TYPE 'I'.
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
  ENDIF.

  IF gt_log_all IS INITIAL.
    MESSAGE 'No log entries in selected date range.' TYPE 'I'.
  ELSE.
    MESSAGE |Showing logs from { p_date_from } to { p_date_to }.| TYPE 'S'.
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
    MESSAGE 'No change log entries found.' TYPE 'I'.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form display_log_0411
*&---------------------------------------------------------------------*
FORM display_log_0411.

  DATA: lt_fcat TYPE lvc_t_fcat,
        lt_sort TYPE lvc_t_sort,
        ls_layo TYPE lvc_s_layo,
        ls_sort TYPE lvc_s_sort.

  "=== Field Catalog ===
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
    ENDCASE.
  ENDLOOP.

  "=== Layout ===
  CLEAR ls_layo.
  ls_layo-cwidth_opt = abap_true.
  ls_layo-zebra      = abap_true.
  ls_layo-grid_title = 'All Changed Log Overview'.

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
      HANDLE_double_click
        FOR EVENT double_click OF CL_GUI_ALV_GRID
        IMPORTING E_ROW E_COLUMN.
ENDCLASS.
*&---------------------------------------------------------------------*
*&      CLASS lcl_event_handler IMPLEMENTATION
*&---------------------------------------------------------------------*
CLASS LCL_EVENT_HANDLER IMPLEMENTATION.
  METHOD  HANDLE_double_click.
    DATA: ls_row TYPE TY_REQ_INF.

    READ TABLE gt_REQ_HDR INTO ls_row INDEX e_row-index.
     IF sy-subrc = 0.
      GD_SCREEN_MODE = GC_MODE_DISPLAY.
      GS_REQ_HDR-REQ_ID = ls_row-req_id.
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
APPEND 'Customer Registration Program – Request Management' TO lt_text.
APPEND ''                                           TO lt_text. " Dòng trống
APPEND 'Features:'                                  TO lt_text.
APPEND ' - Display a list of all created Requests.' TO lt_text.
APPEND ' - View Request details.'                     TO lt_text.
APPEND ' - Resubmit Requests with "Rework" status.'    TO lt_text.
APPEND ' - Track the processing progress.'         TO lt_text.
APPEND ''                                           TO lt_text. " Dòng trống
APPEND 'Instructions:'                                  TO lt_text.
APPEND ' - Select a Request from the ALV below.'          TO lt_text.
APPEND ' - Press the "Resubmit" button if needed.'        TO lt_text.
APPEND ' - Double-click to open the detail form.'         TO lt_text.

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
      MESSAGE 'Logo not found in SE78 (Z_LOGO_SD_SAP07)' TYPE 'I'.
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
                     SEL_MODE   = 'D'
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
                           'REQ_TYPE'             'C' ABAP_ON 'Request Type'      ABAP_ON   ABAP_OFF,
                           'BUKRS'                'L' ABAP_ON 'Company Code'      ABAP_ON   ABAP_OFF,
                           'VKORG'                'L' ABAP_ON 'Sales Org.'        ABAP_ON   ABAP_OFF,
                           'CUSTOMER_ROLE'        'L' ABAP_ON 'Customer Role'     ABAP_ON   ABAP_OFF,
                           'CREATED_BY'           'C' ABAP_ON 'Created By'        ABAP_OFF  ABAP_OFF,
                           'CREATED_AT'           'L' ABAP_ON 'Created On'        ABAP_OFF  ABAP_OFF,
                           'DECIDED_BY'           'C' ABAP_ON 'Decided by'        ABAP_OFF  ABAP_OFF,
                           'DECIDED_ON'           'L' ABAP_ON 'Decided on'        ABAP_OFF  ABAP_OFF,
                           'STATUS'               'C' ABAP_ON 'Status'            ABAP_OFF  ABAP_OFF,
                           'DECISION_COMMENTS'    'L' ABAP_ON 'Decision comments' ABAP_OFF  ABAP_OFF,
                           'BP_NUMBER'            'L' ABAP_ON 'BP Number'         ABAP_OFF  ABAP_OFF.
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
  SELECT A~REQ_ID,
         A~REQ_TYPE,
         B~BUKRS,
         C~VKORG,
         D~CUSTOMER_ROLE,
         A~CREATED_BY,
         A~CREATED_AT,
         A~DECIDED_BY,
         A~DECIDED_ON,
         A~STATUS,
         A~DECISION_COMMENTS,
         A~BP_NUMBER
    FROM ZCUST_BP_REQ_HDR AS A
    LEFT JOIN ZCUST_BP_STG_FI AS B ON B~REQ_ID = A~REQ_ID
    LEFT JOIN ZCUST_BP_STG_SA AS C ON C~REQ_ID = A~REQ_ID
    LEFT JOIN ZCUST_BP_STG_GEN AS D ON D~REQ_ID = A~REQ_ID
    INTO CORRESPONDING FIELDS OF TABLE @GT_REQ_HDR.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form DISPLAY_REQ_INF
*&---------------------------------------------------------------------*
*& Get request detail
*&---------------------------------------------------------------------*
FORM DISPLAY_REQ_INF  USING    I_GS_REQ_HDR_REQ_ID.
  SELECT SINGLE *
  FROM ZCUST_BP_STG_GEN
  INTO  @GS_GEN
  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.
  IF SY-SUBRC = 0.
    CASE GS_GEN-BP_TYPE.
      WHEN '1'.
        GV_GEN-NAME1 = GS_GEN-FIRST_NAME.
        GV_GEN-NAME2 = GS_GEN-LAST_NAME.
      WHEN OTHERS.
        GV_GEN-NAME1 = GS_GEN-NAME1.
        GV_GEN-NAME2 = GS_GEN-NAME2.
    ENDCASE.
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

  CLEAR gt_tax.
*  SELECT ALAND AS TALND,
*         TATYP,
*         TAXKD
*  FROM ZCUST_BP_STG_TAX
*  INTO CORRESPONDING FIELDS OF TABLE @GT_OUTPUT_TAX
*  WHERE REQ_ID = @I_GS_REQ_HDR_REQ_ID.

  SELECT DISTINCT
         A~ALAND AS TALND,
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

    DATA ls_row TYPE ty_mon_0401.

    READ TABLE gt_mon_0401 INTO ls_row INDEX e_row-index.
    IF sy-subrc <> 0.
      MESSAGE 'Invalid row selected' TYPE 'I'.
      RETURN.
    ENDIF.

    IF ls_row-status <> 'REWORK'.
      MESSAGE 'Only REWORK items can be opened.' TYPE 'I'.
      RETURN.
    ENDIF.

    "=== QUAN TRỌNG: Set mode + req_id y như đồng nghiệp bạn ===
    GD_SCREEN_MODE = GC_MODE_DISPLAY.
    GS_REQ_HDR-REQ_ID = ls_row-req_id.

    MESSAGE |DEBUG CURRENT REQ = { GS_REQ_HDR-REQ_ID }| TYPE 'I'.

    CALL SCREEN 300.

  ENDMETHOD.
ENDCLASS.
