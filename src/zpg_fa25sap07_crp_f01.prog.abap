*&---------------------------------------------------------------------*
*& Include          ZPG_FA25SAP07_CRP_F01
*&---------------------------------------------------------------------*
*-----------------------------------------------------------------------MASS UPLOAD-----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Form download_template_form
*&---------------------------------------------------------------------*
FORM DOWNLOAD_TEMPLATE_FORM .
  DATA: LO_EXCEL    TYPE REF TO ZCL_EXCEL,
        LO_WRITER   TYPE REF TO ZCL_EXCEL_WRITER_2007,
        LO_WS       TYPE REF TO ZCL_EXCEL_WORKSHEET,
        LO_STYLE_HD TYPE REF TO ZCL_EXCEL_STYLE,
        LV_XSTR     TYPE XSTRING,
        LT_BIN      TYPE SOLIX_TAB,
        LV_SIZE     TYPE I,
        LV_FULL     TYPE STRING,
        LV_DIR      TYPE STRING,
        LV_PATH     TYPE STRING,
        LX_ERR      TYPE REF TO CX_ROOT,
        LV_USER_ACT TYPE I.

  DATA: LT_GEN TYPE STANDARD TABLE OF DFIES,
        LT_FI  TYPE STANDARD TABLE OF DFIES,
        LT_SA  TYPE STANDARD TABLE OF DFIES,
        LT_CR  TYPE STANDARD TABLE OF DFIES,
        LS_DF  TYPE DFIES,
        LV_COL TYPE I VALUE 1.

*--------------------------------------------------------------------*
* 1️/ Đọc cấu trúc từ DDIC
*--------------------------------------------------------------------*
  "=== Lấy field list từ 3 bảng staging
  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      TABNAME   = 'ZCUST_BP_STG_GEN'
      LANGU     = SY-LANGU
      ALL_TYPES = 'X'
    TABLES
      DFIES_TAB = LT_GEN.
  DELETE LT_GEN WHERE FIELDNAME = 'REQ_ID'
             OR FIELDNAME = 'MANDT'
             OR FIELDNAME = 'STATUS'
             OR FIELDNAME = 'CREATED_BY'
             OR FIELDNAME = 'CREATED_AT'
             OR FIELDNAME = 'CHANGED_BY'
             OR FIELDNAME = 'CHANGED_AT'
             OR FIELDNAME = 'BP_NUMBER'.

  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      TABNAME   = 'ZCUST_BP_STG_FI'
      LANGU     = SY-LANGU
      ALL_TYPES = 'X'
    TABLES
      DFIES_TAB = LT_FI.
  DELETE LT_FI WHERE FIELDNAME = 'REQ_ID'
             OR FIELDNAME = 'MANDT'
             OR FIELDNAME = 'STATUS'
             OR FIELDNAME = 'CREATED_BY'
             OR FIELDNAME = 'CREATED_AT'
             OR FIELDNAME = 'CHANGED_BY'
             OR FIELDNAME = 'CHANGED_AT'.

  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      TABNAME   = 'ZCUST_BP_STG_SA'
      LANGU     = SY-LANGU
      ALL_TYPES = 'X'
    TABLES
      DFIES_TAB = LT_SA.
  DELETE LT_SA WHERE FIELDNAME = 'REQ_ID'
             OR FIELDNAME = 'MANDT'
             OR FIELDNAME = 'KZTLF'
             OR FIELDNAME = 'KTGRD'
             OR FIELDNAME = 'STATUS'
             OR FIELDNAME = 'CREATED_BY'
             OR FIELDNAME = 'CREATED_AT'
             OR FIELDNAME = 'CHANGED_BY'
             OR FIELDNAME = 'CHANGED_AT'.

  CALL FUNCTION 'DDIF_FIELDINFO_GET'
    EXPORTING
      TABNAME   = 'ZCUST_BP_STG_CR'
      LANGU     = SY-LANGU
      ALL_TYPES = 'X'
    TABLES
      DFIES_TAB = LT_CR.
  DELETE LT_CR WHERE FIELDNAME = 'MANDT'
             OR FIELDNAME = 'REQ_ID'
             OR FIELDNAME = 'STATUS'
             OR FIELDNAME = 'PARTNER'
             OR FIELDNAME = 'SCORING_RULE'
             OR FIELDNAME = 'CREATED_BY'
             OR FIELDNAME = 'CREATED_AT'
             OR FIELDNAME = 'CHANGED_BY'
             OR FIELDNAME = 'CHANGED_AT'
             OR FIELDNAME = 'X_LIMIT_ZERO'
             OR FIELDNAME = 'CHANGED_ON'
             OR FIELDNAME = 'RESUBMISSION_ON'
             OR FIELDNAME = 'RATING'.

*--------------------------------------------------------------------*
* 2️/ Tạo workbook Excel
*--------------------------------------------------------------------*
  "=== Workbook ===
  CREATE OBJECT LO_EXCEL.

*--------------------------------------------------------------------*
* 3️/ Style cho header
*--------------------------------------------------------------------*
  DATA(LV_GUID) = VALUE ZEXCEL_CELL_STYLE( ).
  CL_SYSTEM_UUID=>CREATE_UUID_X16_STATIC( RECEIVING UUID = LV_GUID ).
  LO_STYLE_HD = LO_EXCEL->ADD_NEW_STYLE( IP_GUID = LV_GUID ).

  LO_STYLE_HD->FONT->BOLD   = ABAP_TRUE.
  LO_STYLE_HD->FONT->SIZE   = 11.
  LO_STYLE_HD->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
  LO_STYLE_HD->FILL->FILLTYPE    = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_HD->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
                                      IP_RED = '00' IP_GREEN = '70' IP_BLU = 'C0' ).
  LO_STYLE_HD->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.
  LO_STYLE_HD->ALIGNMENT->VERTICAL   = ZCL_EXCEL_STYLE_ALIGNMENT=>C_VERTICAL_CENTER.
  LO_STYLE_HD->ALIGNMENT->WRAPTEXT   = ABAP_TRUE.
*--------------------------------------------------------------------*
* 4️⃣ Tạo sheet hướng dẫn (Instruction)
*--------------------------------------------------------------------*
  "=== Create instruction sheet ===
  DATA: LO_WS_INSTR          TYPE REF TO ZCL_EXCEL_WORKSHEET,
        LO_STYLE_INSTR_TITLE TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_TEXT        TYPE REF TO ZCL_EXCEL_STYLE.

  LO_WS_INSTR = LO_EXCEL->ADD_NEW_WORKSHEET( IP_TITLE = 'INSTRUCTION' ).

  "--- Title style (blue header)
  LO_STYLE_INSTR_TITLE = LO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_INSTR_TITLE->FONT->BOLD = ABAP_TRUE.
  LO_STYLE_INSTR_TITLE->FONT->SIZE = 16.
  LO_STYLE_INSTR_TITLE->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
  LO_STYLE_INSTR_TITLE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
  LO_STYLE_INSTR_TITLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
      IP_RED = '00' IP_GREEN = '50' IP_BLU = '90' ).
  LO_STYLE_INSTR_TITLE->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.
  LO_STYLE_INSTR_TITLE->ALIGNMENT->VERTICAL   = ZCL_EXCEL_STYLE_ALIGNMENT=>C_VERTICAL_CENTER.

  " Merge first row using set_merge
  LO_WS_INSTR->SET_MERGE(
    IP_ROW          = 1
    IP_ROW_TO       = 1
    IP_COLUMN_START = 1
    IP_COLUMN_END   = 5
  ).
  LO_WS_INSTR->SET_CELL(
    IP_ROW = 1 IP_COLUMN = 1
    IP_VALUE = 'INSTRUCTION'
    IP_STYLE = LO_STYLE_INSTR_TITLE
  ).
  LO_WS_INSTR->SET_ROW_HEIGHT( IP_ROW = 1 IP_HEIGHT_FIX = 28 ).

  "--- Normal text style
  LO_STYLE_TEXT = LO_EXCEL->ADD_NEW_STYLE( ).
  LO_STYLE_TEXT->FONT->SIZE = 11.
  LO_STYLE_TEXT->ALIGNMENT->WRAPTEXT = ABAP_TRUE.
  LO_STYLE_TEXT->ALIGNMENT->VERTICAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_VERTICAL_TOP.

  "--- Instruction text block
  DATA(LV_NL) = CL_ABAP_CHAR_UTILITIES=>CR_LF.

  DATA(LV_INSTR_TEXT) =

  |📘 PURPOSE{ LV_NL }| &&
  |This template is used for Mass Upload of Business Partners (BP) into SAP.{ LV_NL }| &&
  |Users must fill in 4 sheets: GEN, FI, SA, and CR.{ LV_NL }{ LV_NL }| &&

  |⚙️ HOW TO USE{ LV_NL }| &&
  |1. Fill in white cells only – grey cells are system-controlled.{ LV_NL }| &&
  |2. Do not change column names, order, or sheet names.{ LV_NL }| &&
  |3. Fields marked with * are mandatory.{ LV_NL }| &&
  |4. One REQ_ID represents one complete BP request.{ LV_NL }| &&
  |5. After finishing the file, upload it via ZCRP – Mass Upload in SAP.{ LV_NL }| &&
  |6. If errors occur, correct and re-upload using Resubmit Mode.{ LV_NL }{ LV_NL }| &&

  |🧾 ALLOWED VALUES{ LV_NL }| &&
  |Country: VN, SG, TH, US{ LV_NL }| &&
  |Region: 01=HCM, 02=HN, 03=DN{ LV_NL }| &&
  |Language: EN, VI, DE, FR{ LV_NL }| &&
  |Credit Segment: ZFU1 (default){ LV_NL }| &&
  |BP Type: 1=Person, 2=Organization, 3=Group{ LV_NL }{ LV_NL }| &&

  |📄 SHEET-BY-SHEET INSTRUCTIONS{ LV_NL }{ LV_NL }| &&


  |1️⃣ GEN – General Data{ LV_NL }| &&
  |Used to maintain central BP identity information.{ LV_NL }| &&
  |Mandatory: BP_TYPE*, GROUPING*, CUSTOMER_ROLE*, TITLE*, STREET*, HOUSE_NUM*, POST_CODE*, CITY1*, COUNTRY*, REGION*, LANGU*, TEL_NUMBER*.{ LV_NL }| &&
  |BP Type rules:{ LV_NL }| &&
  |- Type 1 = Person → Title: Mr./Ms.; FIRST/LAST NAME required; NAME1-4 must be empty.{ LV_NL }| &&
  |- Type 2 = Organization → Title: Company; NAME1 required; FIRST/LAST NAME must be empty.{ LV_NL }| &&
  |- Type 3 = Group → Similar to Person but for group entities.{ LV_NL }| &&
  |Postal Code, Country, Region, Language must exist in SAP master tables.{ LV_NL }| &&
  |Email must follow valid email format; phone fields must contain only numbers and + - ( ) space.{ LV_NL }| &&
  |Time Zone must be valid for the selected Country/Region.{ LV_NL }| &&
  |Length limits apply to NAME, ADDRESS, PHONE, SORT fields, etc.{ LV_NL }| &&
  |System-controlled fields (REQ_ID, CREATED_BY/AT, CHANGED_BY/AT) must not be modified.{ LV_NL }{ LV_NL }| &&


  |2️⃣ FI – Company Code Data{ LV_NL }| &&
  |Used to maintain Financial Customer data (FLCU00/KNB1).{ LV_NL }| &&
  |Mandatory: BUKRS*, AKONT*.{ LV_NL }| &&
  |BUKRS must exist in T001; AKONT must exist in allowed GL accounts.{ LV_NL }| &&
  |Payment Terms (ZTERM) must exist in T052 if provided.{ LV_NL }| &&
  |System-controlled fields must not be changed.{ LV_NL }{ LV_NL }| &&


  |3️⃣ SA – Sales Area Data{ LV_NL }| &&
  |Used to maintain Sales & Distribution customer data (FLCU01/KNVV).{ LV_NL }| &&
  |Mandatory: VKORG*, VTWEG*, SPART*, VKBUR*, WAERS*, KALKS*, LPRIO*, VWERK*, VSBED*, INCO1*, INCO2_L*.{ LV_NL }| &&
  |Sales Org, Dist.Channel, Division must exist in TVKO/TVTW/TSPA.{ LV_NL }| &&
  |Sales Area combination must exist in ZCRP_WF_APPR.{ LV_NL }| &&
  |Delivering Plant (VWERK) must exist in TVSWZ and have valid Country in T001W.{ LV_NL }| &&
  |Delivery Priority (LPRIO) must be a 2-digit value and exist in TPRIO.{ LV_NL }| &&
  |Incoterms must exist in TINCT.{ LV_NL }| &&
  |Special/length rules apply for BZIRK, KDGRP, AWAHR, etc.{ LV_NL }| &&
  |System-controlled fields must not be changed.{ LV_NL }{ LV_NL }| &&


  |4️⃣ CR – Credit Management Data{ LV_NL }| &&
  |Used to maintain FSCM Credit Master (UKM000 role).{ LV_NL }| &&
  |Mandatory: SEGMENT*, LIMIT_RULE*, CHECK_RULE*, CREDIT_GROUP*.{ LV_NL }| &&
  |All values must exist in UKM tables (CRLT_RULE, CHCK_RULE, LIMIT_RULES, CUST_GRP).{ LV_NL }| &&
  |Limit Logic:{ LV_NL }| &&
  |- LIMIT_DEFINED = X → LIMIT auto default 0 allowed; Valid-To auto-set +365 days.{ LV_NL }| &&
  |- LIMIT_NOT_DEFINED = X → LIMIT and VALID-TO must be empty.{ LV_NL }| &&
  |- Only one of the two may be selected.{ LV_NL }| &&
  |Scoring Logic:{ LV_NL }| &&
  |- STANDARD rule → SCORE & RISK_CLASS auto-calculated if SCORE is provided.{ LV_NL }| &&
  |- Non-STANDARD → SCORE and RISK_CLASS must be blank (system-calculated).{ LV_NL }| &&
  |Block Logic:{ LV_NL }| &&
  |- If XBLOCKED = X → BLOCK_REASON required (max 2 chars).{ LV_NL }| &&
  |- If not blocked → BLOCK_REASON must be empty.{ LV_NL }| &&
  |Date Logic: VALID_TO cannot be in the past; RESUBMISSION_ON auto defaults +30 days.{ LV_NL }| &&
  |System-controlled fields (REQ_ID, PARTNER, SCORING_RULE, CREATED/CHANGED) must not be modified.{ LV_NL }{ LV_NL }| &&


  |💡 Tips{ LV_NL }| &&
  |• Enter one row per sheet for each REQ_ID.{ LV_NL }| &&
  |• GEN → FI → SA → CR must share the same REQ_ID.{ LV_NL }| &&
  |• System validates formats, required fields, domain values, and cross-field logic.{ LV_NL }| &&
  |• Incorrect data will appear in ERROR state during validation.{ LV_NL }| &&
  |• Export Errors file to quickly fix only failed records.{ LV_NL }{ LV_NL }| &&

  |✔️ This template is mandatory for BP Mass Upload.|.

  LO_WS_INSTR->SET_MERGE(
    IP_ROW          = 3
    IP_ROW_TO       = 100
    IP_COLUMN_START = 1
    IP_COLUMN_END   = 5
  ).
  LO_WS_INSTR->SET_CELL(
    IP_ROW   = 3
    IP_COLUMN = 1
    IP_VALUE = LV_INSTR_TEXT
    IP_STYLE = LO_STYLE_TEXT
  ).

  "--- Adjust column width
  DO 5 TIMES.
    LO_WS_INSTR->SET_COLUMN_WIDTH( IP_COLUMN = SY-INDEX IP_WIDTH_FIX = 35 ).
  ENDDO.
*--------------------------------------------------------------------*
* 5️/ Macro tạo sheet dữ liệu
*--------------------------------------------------------------------*
  APPEND 'BP_TYPE'       TO LT_REQUIRED.
  APPEND 'GROUPING'      TO LT_REQUIRED.
  APPEND 'CUSTOMER_ROLE' TO LT_REQUIRED.
  APPEND 'TITLE'         TO LT_REQUIRED.
  APPEND 'FIRST_NAME'    TO LT_REQUIRED.
  APPEND 'LAST_NAME'     TO LT_REQUIRED.
  APPEND 'NAME1'         TO LT_REQUIRED.
*  APPEND 'NAME2'         TO LT_REQUIRED.
  APPEND 'SORT1'         TO LT_REQUIRED.
  APPEND 'STREET'        TO LT_REQUIRED.
  APPEND 'HOUSE_NUM'     TO LT_REQUIRED.
  APPEND 'POST_CODE'     TO LT_REQUIRED.
  APPEND 'CITY1'         TO LT_REQUIRED.
  APPEND 'COUNTRY'       TO LT_REQUIRED.
  APPEND 'REGION'        TO LT_REQUIRED.
  APPEND 'LANGU'         TO LT_REQUIRED.
  APPEND 'TEL_NUMBER'    TO LT_REQUIRED.

  " --- Sales Area ---
  APPEND 'VKORG'         TO LT_REQUIRED.
  APPEND 'VTWEG'         TO LT_REQUIRED.
  APPEND 'SPART'         TO LT_REQUIRED.
  APPEND 'VKBUR'         TO LT_REQUIRED.
  APPEND 'WAERS'         TO LT_REQUIRED.
  APPEND 'KALKS'         TO LT_REQUIRED.
  APPEND 'LPRIO'         TO LT_REQUIRED.
  APPEND 'VWERK'         TO LT_REQUIRED.
  APPEND 'VSBED'         TO LT_REQUIRED.
  APPEND 'ZTERM'         TO LT_REQUIRED.
  APPEND 'INCO1'         TO LT_REQUIRED.
  APPEND 'INCO2_L'       TO LT_REQUIRED.

  " --- FI ---
  APPEND 'BUKRS'         TO LT_REQUIRED.
  APPEND 'AKONT'         TO LT_REQUIRED.

  " --- Credit ---
  APPEND 'LIMIT_RULE'         TO LT_REQUIRED.
  APPEND 'CHECK_RULE'         TO LT_REQUIRED.
  APPEND 'VALID_TO'           TO LT_REQUIRED.
  APPEND 'SEGMENT'            TO LT_REQUIRED.
  APPEND 'LIMIT'              TO LT_REQUIRED.
  APPEND 'VALID_TO_LIM'       TO LT_REQUIRED.
  APPEND 'LIM_VAL_DATE_REQ'   TO LT_REQUIRED.

  DATA GET_LABEL TYPE STRING.
  DEFINE _LABEL.
    GET_LABEL = COND STRING(
      WHEN &1-SCRTEXT_L IS NOT INITIAL THEN &1-SCRTEXT_L
      WHEN &1-SCRTEXT_M IS NOT INITIAL THEN &1-SCRTEXT_M
      WHEN &1-SCRTEXT_S IS NOT INITIAL THEN &1-SCRTEXT_S
      WHEN &1-REPTEXT    IS NOT INITIAL THEN &1-REPTEXT
      ELSE &1-FIELDNAME ).

    "--- Thêm dấu * nếu field nằm trong danh sách bắt buộc
    READ TABLE LT_REQUIRED WITH KEY TABLE_LINE = &1-FIELDNAME TRANSPORTING NO FIELDS.
    IF SY-SUBRC = 0.
      GET_LABEL = GET_LABEL && ' *'.
    ENDIF.
  END-OF-DEFINITION.
  "--- Macro tạo header sheet
  DATA: LV_TITLE       TYPE STRING,
        LV_COLS        TYPE I,
        LV_ROW         TYPE I,
        LV_MERGE_RANGE TYPE STRING,
        LO_STYLE_TITLE TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_NOTE  TYPE REF TO ZCL_EXCEL_STYLE,
        LO_STYLE_ZEBRA TYPE REF TO ZCL_EXCEL_STYLE.

  DEFINE _CREATE_SHEET.
    LO_WS = LO_EXCEL->ADD_NEW_WORKSHEET( IP_TITLE = &1 ).

    "--- Title dòng 1
    LV_TITLE = COND #( WHEN &1 = 'GEN' THEN 'General Data'
                       WHEN &1 = 'FI'  THEN 'FI Data'
                       WHEN &1 = 'SA'  THEN 'Sales Area Data'
                       WHEN &1 = 'CR'  THEN 'Credit Data'
                       ELSE &1 ).
    LV_COLS = LINES( &2 ).

    LO_STYLE_TITLE = LO_EXCEL->ADD_NEW_STYLE( ).
    LO_STYLE_TITLE->FONT->BOLD = ABAP_TRUE.
    LO_STYLE_TITLE->FONT->SIZE = 14.
    LO_STYLE_TITLE->FONT->COLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>C_WHITE.
    LO_STYLE_TITLE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
    LO_STYLE_TITLE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
        IP_RED = '00' IP_GREEN = '50' IP_BLU = '90' ).
    LO_STYLE_TITLE->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.
    LO_STYLE_TITLE->ALIGNMENT->VERTICAL   = ZCL_EXCEL_STYLE_ALIGNMENT=>C_VERTICAL_CENTER.

    "== Merge title cell (use public set_merge)
    LO_WS->SET_MERGE(
      IP_ROW          = 1
      IP_ROW_TO       = 1
      IP_COLUMN_START = 1
      IP_COLUMN_END   = LV_COLS
    ).

    LO_WS->SET_CELL( IP_ROW = 1 IP_COLUMN = 1 IP_VALUE = LV_TITLE IP_STYLE = LO_STYLE_TITLE ).
    LO_WS->SET_ROW_HEIGHT( IP_ROW = 1 IP_HEIGHT_FIX = 26 ).

    "--- Instruction dòng 2
    LO_STYLE_NOTE = LO_EXCEL->ADD_NEW_STYLE( ).
    LO_STYLE_NOTE->FONT->ITALIC = ABAP_TRUE.
    LO_STYLE_NOTE->FONT->SIZE = 10.
    LO_STYLE_NOTE->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
    LO_STYLE_NOTE->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
        IP_RED = 'E6' IP_GREEN = 'E6' IP_BLU = 'E6' ).
    LO_STYLE_NOTE->ALIGNMENT->HORIZONTAL = ZCL_EXCEL_STYLE_ALIGNMENT=>C_HORIZONTAL_CENTER.
    LO_STYLE_NOTE->ALIGNMENT->WRAPTEXT = ABAP_TRUE.

    LO_WS->SET_MERGE(
      IP_ROW          = 2
      IP_ROW_TO       = 2
      IP_COLUMN_START = 1
      IP_COLUMN_END   = LV_COLS
    ).
    LO_WS->SET_CELL(
      IP_ROW = 2 IP_COLUMN = 1
      IP_VALUE = '💡 Enter data only in white cells. Fields marked with * are mandatory.'
      IP_STYLE = LO_STYLE_NOTE ).
    LO_WS->SET_ROW_HEIGHT( IP_ROW = 2 IP_HEIGHT_FIX = 22 ).

    "--- Header dòng 3
    LV_COL = 1.
    LOOP AT &2 INTO LS_DF.
      _LABEL LS_DF.
      LO_WS->SET_CELL( IP_ROW = 3 IP_COLUMN = LV_COL IP_VALUE = GET_LABEL IP_STYLE = LO_STYLE_HD ).
      LO_WS->SET_COLUMN_WIDTH( IP_COLUMN = LV_COL IP_WIDTH_FIX = 24 ).
      LV_COL += 1.
    ENDLOOP.
    LO_WS->SET_ROW_HEIGHT( IP_ROW = 3 IP_HEIGHT_FIX = 22 ).

    "--- Freeze header
    LO_WS->FREEZE_PANES( IP_NUM_ROWS = 4 ).

    "--- Zebra pattern
    LO_STYLE_ZEBRA = LO_EXCEL->ADD_NEW_STYLE( ).
    LO_STYLE_ZEBRA->FILL->FILLTYPE = ZCL_EXCEL_STYLE_FILL=>C_FILL_SOLID.
    LO_STYLE_ZEBRA->FILL->FGCOLOR-RGB = ZCL_EXCEL_STYLE_COLOR=>CREATE_NEW_ARGB(
        IP_RED = 'F9' IP_GREEN = 'F9' IP_BLU = 'F9' ).

    DO 10 TIMES.
      LV_ROW = SY-INDEX + 3.
      IF LV_ROW MOD 2 = 0.
        DO LV_COLS TIMES.
          LO_WS->SET_CELL_STYLE( IP_ROW = LV_ROW IP_COLUMN = SY-INDEX IP_STYLE = LO_STYLE_ZEBRA ).
        ENDDO.
      ENDIF.
    ENDDO.

  END-OF-DEFINITION.
*--------------------------------------------------------------------*
* 6️/ Tạo các sheet dữ liệu
*--------------------------------------------------------------------*
  _CREATE_SHEET 'General Data' LT_GEN.
  _CREATE_SHEET 'FI Data'  LT_FI.
  _CREATE_SHEET 'Sales Area Data'  LT_SA.
  _CREATE_SHEET 'Credit Data' LT_CR.

  DATA(LO_WS_FIRST) = LO_EXCEL->GET_WORKSHEET_BY_INDEX( 1 ).

  IF LO_WS_FIRST IS BOUND.
    TRY.
        LO_EXCEL->DELETE_WORKSHEET( LO_WS_FIRST ).
      CATCH CX_ROOT INTO DATA(LX_DEL).
        " Ignore if only one sheet left or not deletable
    ENDTRY.
  ENDIF.
*--------------------------------------------------------------------*
* 7️/  Ghi file Excel
*--------------------------------------------------------------------*
  CREATE OBJECT LO_WRITER.
  LV_XSTR = LO_WRITER->ZIF_EXCEL_WRITER~WRITE_FILE( LO_EXCEL ).

  CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
    EXPORTING
      BUFFER        = LV_XSTR
    IMPORTING
      OUTPUT_LENGTH = LV_SIZE
    TABLES
      BINARY_TAB    = LT_BIN.

  CL_GUI_FRONTEND_SERVICES=>FILE_SAVE_DIALOG(
    EXPORTING DEFAULT_EXTENSION = 'xlsx'
              DEFAULT_FILE_NAME = 'BP_MassUpload_Template.xlsx'
    CHANGING  FILENAME = LV_PATH PATH = LV_DIR FULLPATH = LV_FULL USER_ACTION = LV_USER_ACT ).

  IF LV_USER_ACT = CL_GUI_FRONTEND_SERVICES=>ACTION_CANCEL.
    MESSAGE S031(ZCRP_MSG) DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD(
    EXPORTING FILENAME = LV_FULL FILETYPE = 'BIN' BIN_FILESIZE = LV_SIZE
    CHANGING  DATA_TAB = LT_BIN ).

  MESSAGE S048(ZCRP_MSG) WITH LV_FULL.
*  PERFORM log_download USING 'MULTISHEET' lv_full 'SUCCESS' 'Formatted Excel template created'.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form do_upload_csv_1sheet
*&---------------------------------------------------------------------*
FORM DO_UPLOAD_XLSX .
  DATA: LV_FILE    TYPE STRING,
        LT_FILETAB TYPE FILETABLE,
        LV_RC      TYPE I,
        LO_EXCEL   TYPE REF TO ZCL_EXCEL,
        LO_READER  TYPE REF TO ZCL_EXCEL_READER_2007,
        LO_WS      TYPE REF TO ZCL_EXCEL_WORKSHEET.

  " clear old data
  CLEAR: GT_GEN, GT_FI, GT_SA, GT_REQMAP.

*--------------------------------------------------------------------*
* Step 1 - Open file dialog
*--------------------------------------------------------------------*
  CL_GUI_FRONTEND_SERVICES=>FILE_OPEN_DIALOG(
    EXPORTING DEFAULT_EXTENSION = 'xlsx'
    CHANGING  FILE_TABLE = LT_FILETAB RC = LV_RC ).

  IF LV_RC = 0.
    MESSAGE S049(ZCRP_MSG) DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  READ TABLE LT_FILETAB INTO DATA(LS_FILE) INDEX 1.
  LV_FILE = LS_FILE-FILENAME.

*--------------------------------------------------------------------*
* Step 2 - Load workbook
*--------------------------------------------------------------------*
  CREATE OBJECT LO_READER.
  LO_EXCEL = LO_READER->ZIF_EXCEL_READER~LOAD_FILE( LV_FILE ).

*--------------------------------------------------------------------*
* Step 3 - Load sheet by mode
*--------------------------------------------------------------------*
  CASE GV_UPLOAD_MODE.
    WHEN '1'.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'General Data' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_GEN' 'NEW' CHANGING GT_GEN.
      ENDIF.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'FI Data' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_FI' 'NEW' CHANGING GT_FI.
      ENDIF.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'Sales Area Data' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_SA' 'NEW' CHANGING GT_SA.
      ENDIF.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'Credit Data' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_CR' 'NEW' CHANGING GT_CR.
      ENDIF.

    WHEN '2'.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'GEN Errors' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_GEN' 'RESUBMIT' CHANGING GT_GEN.
      ENDIF.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'FI Errors' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_FI' 'RESUBMIT' CHANGING GT_FI.
      ENDIF.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'SA Errors' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_SA' 'RESUBMIT' CHANGING GT_SA.
      ENDIF.
      LO_WS = LO_EXCEL->GET_WORKSHEET_BY_NAME( 'CR Errors' ).
      IF LO_WS IS BOUND.
        PERFORM READ_EXCEL_WITH_OFFSET USING LO_WS 'ZCUST_BP_STG_CR' 'RESUBMIT' CHANGING GT_CR.
      ENDIF.
  ENDCASE.

*--------------------------------------------------------------------*
* Step 4 - Display ALV
*--------------------------------------------------------------------*
  CALL SCREEN 0200.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form clear_csv_data
*&---------------------------------------------------------------------*
FORM CLEAR_CSV_DATA .
  "=== Clear toàn bộ staging + ALV data ===
  CLEAR: GT_GEN, GT_FI, GT_SA, GT_CR.
  CLEAR: GT_GEN_ALV, GT_FI_ALV, GT_SA_ALV, GT_CR_ALV.
  CLEAR: GT_CSV_LINES, GV_CSV_FULLPATH.
  CLEAR: GV_LAST_NUM , GV_IS_INIT  .

  "=== Refresh ALV nếu đã khởi tạo ===
  IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_FI  IS BOUND. GO_ALV_FI->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_SA  IS BOUND. GO_ALV_SA->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_CR  IS BOUND. GO_ALV_CR->REFRESH_TABLE_DISPLAY( ). ENDIF.

*  LOG-POINT ID zbp_upl SUBKEY 'CLEAR_DATA' FIELDS sy-uname.
*  PERFORM popup_info USING 'Done' 'Đã xóa toàn bộ dữ liệu trên ALV.'.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SAVE_DATA
*&---------------------------------------------------------------------*
FORM SAVE_DATA USING IV_TYPE TYPE C.
  DATA: LV_INS_GEN TYPE I,
        LV_UPD_GEN TYPE I,
        LV_INS_FI  TYPE I,
        LV_UPD_FI  TYPE I,
        LV_INS_SA  TYPE I,
        LV_UPD_SA  TYPE I,
        LV_INS_CR  TYPE I,
        LV_UPD_CR  TYPE I,
        LV_TOTAL   TYPE I,
        LV_FAILED  TYPE ABAP_BOOL,
        LV_REQID   TYPE ZEFA25_REQ_ID,
        LV_SKIP    TYPE I.

  "--- Forbidden save counter & message
  DATA: LV_SKIP_FORBID TYPE I,
        LV_MSG_FORBID  TYPE STRING.

  DATA: LT_GEN TYPE STANDARD TABLE OF TY_GEN,
        LT_FI  TYPE STANDARD TABLE OF TY_FI,
        LT_SA  TYPE STANDARD TABLE OF TY_SA,
        LT_CR  TYPE STANDARD TABLE OF TY_CR.

  "=== Error table snapshot cho các field bị cấm ===
  DATA: LT_ERR_GEN TYPE STANDARD TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_FI  TYPE STANDARD TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_SA  TYPE STANDARD TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_CR  TYPE STANDARD TABLE OF ZCUST_BP_STG_ERR.

*--------------------------------------------------------------------*
* 0️⃣  Load error records (forbidden fields) từ ZCUST_BP_STG_ERR
*--------------------------------------------------------------------*
  " GEN: REQ_ID, CREATED_BY/AT, CHANGED_BY/AT
  SELECT REQ_ID, FIELD_NAME
    FROM ZCUST_BP_STG_ERR
    INTO CORRESPONDING FIELDS OF TABLE @LT_ERR_GEN
    WHERE CREATED_BY = @SY-UNAME
      AND TABLE_NAME = 'GEN'
      AND FIELD_NAME IN ( 'REQ_ID',
                          'CREATED_BY',
                          'CREATED_AT',
                          'CHANGED_BY',
                          'CHANGED_AT' ).

  " FI
  SELECT REQ_ID, FIELD_NAME
    FROM ZCUST_BP_STG_ERR
    INTO CORRESPONDING FIELDS OF TABLE @LT_ERR_FI
    WHERE CREATED_BY = @SY-UNAME
      AND TABLE_NAME = 'FI'
      AND FIELD_NAME IN ( 'REQ_ID',
                          'CREATED_BY',
                          'CREATED_AT',
                          'CHANGED_BY',
                          'CHANGED_AT' ).

  " SA
  SELECT REQ_ID, FIELD_NAME
    FROM ZCUST_BP_STG_ERR
    INTO CORRESPONDING FIELDS OF TABLE @LT_ERR_SA
    WHERE CREATED_BY = @SY-UNAME
      AND TABLE_NAME = 'SA'
      AND FIELD_NAME IN ( 'REQ_ID',
                          'CREATED_BY',
                          'CREATED_AT',
                          'CHANGED_BY',
                          'CHANGED_AT' ).

  " CR: level 1 + level 2 (RATING_CHG_DATE, PARTNER)
  SELECT REQ_ID, FIELD_NAME
    FROM ZCUST_BP_STG_ERR
    INTO CORRESPONDING FIELDS OF TABLE @LT_ERR_CR
    WHERE CREATED_BY = @SY-UNAME
      AND TABLE_NAME = 'CR'
      AND FIELD_NAME IN ( 'REQ_ID',
                          'CREATED_BY',
                          'CREATED_AT',
                          'CHANGED_BY',
                          'CHANGED_AT',
                          'PARTNER',
                          'RATING_CHG_DATE' ).

*--------------------------------------------------------------------*
* 1️⃣  Đồng bộ từ ALV về staging nội bộ theo scope
*--------------------------------------------------------------------*
  IF IV_TYPE = 'GEN' OR IV_TYPE = 'ALL'.
    LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<G_ALV>).
      APPEND INITIAL LINE TO LT_GEN ASSIGNING FIELD-SYMBOL(<G_STG>).
      MOVE-CORRESPONDING <G_ALV> TO <G_STG>.
    ENDLOOP.
    CLEAR GT_GEN.
    GT_GEN = LT_GEN.
  ENDIF.

  IF IV_TYPE = 'FI' OR IV_TYPE = 'ALL'.
    LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<F_ALV>).
      APPEND INITIAL LINE TO LT_FI ASSIGNING FIELD-SYMBOL(<F_STG>).
      MOVE-CORRESPONDING <F_ALV> TO <F_STG>.
    ENDLOOP.
    CLEAR GT_FI.
    GT_FI = LT_FI.
  ENDIF.

  IF IV_TYPE = 'SA' OR IV_TYPE = 'ALL'.
    LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<S_ALV>).
      APPEND INITIAL LINE TO LT_SA ASSIGNING FIELD-SYMBOL(<S_STG>).
      MOVE-CORRESPONDING <S_ALV> TO <S_STG>.
    ENDLOOP.
    CLEAR GT_SA.
    GT_SA = LT_SA.
  ENDIF.

  IF IV_TYPE = 'CR' OR IV_TYPE = 'ALL'.
    LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<C_ALV>).
      APPEND INITIAL LINE TO LT_CR ASSIGNING FIELD-SYMBOL(<C_STG>).
      MOVE-CORRESPONDING <C_ALV> TO <C_STG>.
    ENDLOOP.
    CLEAR GT_CR.
    GT_CR = LT_CR.
  ENDIF.

*--------------------------------------------------------------------*
* 2️⃣  Ghi staging (UPSERT/UPDATE tuỳ mode) + Changed Log khi Resubmit
*--------------------------------------------------------------------*
  PERFORM DERIVE_REQID_FOR_LOG CHANGING LV_REQID.

*--------------------------------------------------------------------*
* --- GEN UPSERT / UPDATE ---
*--------------------------------------------------------------------*
  IF LT_GEN IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_GEN
      FOR ALL ENTRIES IN @LT_GEN
      WHERE REQ_ID = @LT_GEN-REQ_ID
      INTO TABLE @DATA(LT_GEN_DB).   " type table of TY_GEN

    LOOP AT LT_GEN ASSIGNING FIELD-SYMBOL(<GEN>).

      "❗ Check forbidden save theo error table
      READ TABLE LT_ERR_GEN WITH KEY REQ_ID = <GEN>-REQ_ID TRANSPORTING NO FIELDS.
      IF SY-SUBRC = 0.
        LV_SKIP_FORBID += 1.
        LV_FAILED = ABAP_TRUE.
        LV_MSG_FORBID = LV_MSG_FORBID &&
          |GEN - REQ_ID { <GEN>-REQ_ID } skipped: system fields modified.| &&
          CL_ABAP_CHAR_UTILITIES=>NEWLINE.
        CONTINUE.
      ENDIF.

      READ TABLE LT_GEN_DB WITH KEY REQ_ID = <GEN>-REQ_ID INTO DATA(LS_DB_GEN).

      PERFORM map_gen_title_text_to_code CHANGING <GEN>-TITLE.

      CASE GV_UPLOAD_MODE.
        WHEN '1'.  " Upload mới
          IF LS_DB_GEN IS INITIAL.
            INSERT ZCUST_BP_STG_GEN FROM <GEN>.
            IF SY-SUBRC = 0.
              LV_INS_GEN += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ELSE.
            UPDATE ZCUST_BP_STG_GEN FROM <GEN>.
            IF SY-SUBRC = 0.
              LV_UPD_GEN += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ENDIF.

        WHEN '2' OR '3'.  " Resubmit / User Record
          IF LS_DB_GEN IS INITIAL.
            LV_SKIP += 1. CONTINUE.
          ENDIF.
          IF LS_DB_GEN-CREATED_BY <> SY-UNAME.
            LV_SKIP += 1. CONTINUE.
          ENDIF.

          <GEN>-CHANGED_BY = SY-UNAME.
          <GEN>-CHANGED_AT = SY-DATUM.

          ZCL_FA25SAP07_LOGGER=>CHA_LOG_FIELD_CHANGE(
            IV_REQID   = <GEN>-REQ_ID
            IV_ACTION  = 'RESUBMIT'
            IV_TABNAME = 'ZCUST_BP_STG_GEN'
            IS_OLD     = LS_DB_GEN
            IS_NEW     = <GEN> ).

          UPDATE ZCUST_BP_STG_GEN FROM <GEN>.
          IF SY-SUBRC = 0.
            LV_UPD_GEN += 1.
          ELSE.
            LV_FAILED = ABAP_TRUE.
          ENDIF.
      ENDCASE.
    ENDLOOP.
  ENDIF.

*--------------------------------------------------------------------*
* --- FI UPSERT / UPDATE ---
*--------------------------------------------------------------------*
  IF LT_FI IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_FI
      FOR ALL ENTRIES IN @LT_FI
      WHERE REQ_ID = @LT_FI-REQ_ID
      INTO TABLE @DATA(LT_FI_DB).    " type table of TY_FI

    LOOP AT LT_FI ASSIGNING FIELD-SYMBOL(<FI>).

      "❗ Forbidden save
      READ TABLE LT_ERR_FI WITH KEY REQ_ID = <FI>-REQ_ID TRANSPORTING NO FIELDS.
      IF SY-SUBRC = 0.
        LV_SKIP_FORBID += 1.
        LV_FAILED = ABAP_TRUE.
        LV_MSG_FORBID = LV_MSG_FORBID &&
          |FI  - REQ_ID { <FI>-REQ_ID } skipped: system fields modified.| &&
          CL_ABAP_CHAR_UTILITIES=>NEWLINE.
        CONTINUE.
      ENDIF.

      READ TABLE LT_FI_DB WITH KEY REQ_ID = <FI>-REQ_ID INTO DATA(LS_DB_FI).

      CASE GV_UPLOAD_MODE.
        WHEN '1'.
          IF LS_DB_FI IS INITIAL.
            INSERT ZCUST_BP_STG_FI FROM <FI>.
            IF SY-SUBRC = 0.
              LV_INS_FI += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ELSE.
            UPDATE ZCUST_BP_STG_FI FROM <FI>.
            IF SY-SUBRC = 0.
              LV_UPD_FI += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ENDIF.

        WHEN '2' OR '3'.
          IF LS_DB_FI IS INITIAL.
            LV_SKIP += 1. CONTINUE.
          ENDIF.
          IF LS_DB_FI-CREATED_BY <> SY-UNAME.
            LV_SKIP += 1. CONTINUE.
          ENDIF.

          <FI>-CHANGED_BY = SY-UNAME.
          <FI>-CHANGED_AT = SY-DATUM.

          ZCL_FA25SAP07_LOGGER=>CHA_LOG_FIELD_CHANGE(
            IV_REQID   = <FI>-REQ_ID
            IV_ACTION  = 'RESUBMIT'
            IV_TABNAME = 'ZCUST_BP_STG_FI'
            IS_OLD     = LS_DB_FI
            IS_NEW     = <FI> ).

          UPDATE ZCUST_BP_STG_FI FROM <FI>.
          IF SY-SUBRC = 0.
            LV_UPD_FI += 1.
          ELSE.
            LV_FAILED = ABAP_TRUE.
          ENDIF.
      ENDCASE.
    ENDLOOP.
  ENDIF.

*--------------------------------------------------------------------*
* --- SA UPSERT / UPDATE ---
*--------------------------------------------------------------------*
  IF LT_SA IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_SA
      FOR ALL ENTRIES IN @LT_SA
      WHERE REQ_ID = @LT_SA-REQ_ID
      INTO TABLE @DATA(LT_SA_DB).    " type table of TY_SA

    LOOP AT LT_SA ASSIGNING FIELD-SYMBOL(<SA>).

      "❗ Forbidden save
      READ TABLE LT_ERR_SA WITH KEY REQ_ID = <SA>-REQ_ID TRANSPORTING NO FIELDS.
      IF SY-SUBRC = 0.
        LV_SKIP_FORBID += 1.
        LV_FAILED = ABAP_TRUE.
        LV_MSG_FORBID = LV_MSG_FORBID &&
          |SA  - REQ_ID { <SA>-REQ_ID } skipped: system fields modified.| &&
          CL_ABAP_CHAR_UTILITIES=>NEWLINE.
        CONTINUE.
      ENDIF.

      READ TABLE LT_SA_DB WITH KEY REQ_ID = <SA>-REQ_ID INTO DATA(LS_DB_SA).

      CASE GV_UPLOAD_MODE.
        WHEN '1'.
          IF LS_DB_SA IS INITIAL.
            INSERT ZCUST_BP_STG_SA FROM <SA>.
            IF SY-SUBRC = 0.
              LV_INS_SA += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ELSE.
            UPDATE ZCUST_BP_STG_SA FROM <SA>.
            IF SY-SUBRC = 0.
              LV_UPD_SA += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ENDIF.

        WHEN '2' OR '3'.
          IF LS_DB_SA IS INITIAL.
            LV_SKIP += 1. CONTINUE.
          ENDIF.
          IF LS_DB_SA-CREATED_BY <> SY-UNAME.
            LV_SKIP += 1. CONTINUE.
          ENDIF.

          <SA>-CHANGED_BY = SY-UNAME.
          <SA>-CHANGED_AT = SY-DATUM.

          ZCL_FA25SAP07_LOGGER=>CHA_LOG_FIELD_CHANGE(
            IV_REQID   = <SA>-REQ_ID
            IV_ACTION  = 'RESUBMIT'
            IV_TABNAME = 'ZCUST_BP_STG_SA'
            IS_OLD     = LS_DB_SA
            IS_NEW     = <SA> ).

          UPDATE ZCUST_BP_STG_SA FROM <SA>.
          IF SY-SUBRC = 0.
            LV_UPD_SA += 1.
          ELSE.
            LV_FAILED = ABAP_TRUE.
          ENDIF.
      ENDCASE.
    ENDLOOP.
  ENDIF.

*--------------------------------------------------------------------*
* --- 🆕 CR (Credit Management) UPSERT / UPDATE ---
*--------------------------------------------------------------------*
  IF LT_CR IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_CR
      FOR ALL ENTRIES IN @LT_CR
      WHERE REQ_ID = @LT_CR-REQ_ID
      INTO TABLE @DATA(LT_CR_DB).

    LOOP AT LT_CR ASSIGNING FIELD-SYMBOL(<CR>).

      "❗ Forbidden save (REQ_ID, CREATED/CHANGED, PARTNER, RATING_CHG_DATE)
      READ TABLE LT_ERR_CR WITH KEY REQ_ID = <CR>-REQ_ID TRANSPORTING NO FIELDS.
      IF SY-SUBRC = 0.
        LV_SKIP_FORBID += 1.
        LV_FAILED = ABAP_TRUE.
        LV_MSG_FORBID = LV_MSG_FORBID &&
          |CR  - REQ_ID { <CR>-REQ_ID } skipped: system fields modified.| &&
          CL_ABAP_CHAR_UTILITIES=>NEWLINE.
        CONTINUE.
      ENDIF.

      READ TABLE LT_CR_DB WITH KEY REQ_ID = <CR>-REQ_ID INTO DATA(LS_DB_CR).

      CASE GV_UPLOAD_MODE.
        WHEN '1'.  " Upload mới
          IF LS_DB_CR IS INITIAL.
            INSERT ZCUST_BP_STG_CR FROM <CR>.
            IF SY-SUBRC = 0.
              LV_INS_CR += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ELSE.
            UPDATE ZCUST_BP_STG_CR FROM <CR>.
            IF SY-SUBRC = 0.
              LV_UPD_CR += 1.
            ELSE.
              LV_FAILED = ABAP_TRUE.
            ENDIF.
          ENDIF.

        WHEN '2' OR '3'.  " Resubmit / User Record
          IF LS_DB_CR IS INITIAL.
            LV_SKIP += 1. CONTINUE.
          ENDIF.
          IF LS_DB_CR-CREATED_BY <> SY-UNAME.
            LV_SKIP += 1. CONTINUE.
          ENDIF.

          <CR>-CHANGED_BY = SY-UNAME.
          <CR>-CHANGED_AT = SY-DATUM.

          ZCL_FA25SAP07_LOGGER=>CHA_LOG_FIELD_CHANGE(
            IV_REQID   = <CR>-REQ_ID
            IV_ACTION  = 'RESUBMIT'
            IV_TABNAME = 'ZCUST_BP_STG_CR'
            IS_OLD     = LS_DB_CR
            IS_NEW     = <CR> ).

          UPDATE ZCUST_BP_STG_CR FROM <CR>.
          IF SY-SUBRC = 0.
            LV_UPD_CR += 1.
          ELSE.
            LV_FAILED = ABAP_TRUE.
          ENDIF.
      ENDCASE.
    ENDLOOP.
  ENDIF.

*--------------------------------------------------------------------*
* 3️⃣  Auto-generate TAX staging từ SA (chỉ khi có SA dữ liệu)
*--------------------------------------------------------------------*
  DATA: LT_TAX_NEW TYPE STANDARD TABLE OF ZCUST_BP_STG_TAX,
        LS_TAX_NEW TYPE ZCUST_BP_STG_TAX,
        LS_TSTL    TYPE TSTL,
        LV_ALAND   TYPE LAND1,
        LV_GEN_TAX TYPE I.

  DATA: LT_REQ_FOR_TAX TYPE SORTED TABLE OF ZEFA25_REQ_ID
                        WITH UNIQUE KEY TABLE_LINE.

  LOOP AT LT_SA ASSIGNING FIELD-SYMBOL(<SA_ROW1>).
    IF <SA_ROW1>-REQ_ID IS NOT INITIAL.
      INSERT <SA_ROW1>-REQ_ID INTO TABLE LT_REQ_FOR_TAX.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_REQ_FOR_TAX INTO LV_REQID.
    DELETE FROM ZCUST_BP_STG_TAX WHERE REQ_ID = @LV_REQID.
  ENDLOOP.

  DATA(LT_SA_COPY) = LT_SA.

  LOOP AT LT_SA_COPY ASSIGNING FIELD-SYMBOL(<SA_ROW>).
    IF <SA_ROW>-REQ_ID IS INITIAL OR <SA_ROW>-VWERK IS INITIAL.
      CONTINUE.
    ENDIF.

    CLEAR LV_ALAND.
    PERFORM GET_ALAND_FROM_VWERK USING    <SA_ROW>-VWERK
                                 CHANGING LV_ALAND.
    IF LV_ALAND IS INITIAL.
      CONTINUE.
    ENDIF.

    PERFORM GET_TATYPES_FOR_ALAND USING LV_ALAND.
    IF GT_TSTL IS INITIAL.
      CONTINUE.
    ENDIF.

    LOOP AT GT_TSTL INTO LS_TSTL.
      CLEAR LS_TAX_NEW.
      LS_TAX_NEW-MANDT      = SY-MANDT.
      LS_TAX_NEW-REQ_ID     = <SA_ROW>-REQ_ID.
      LS_TAX_NEW-ALAND      = LV_ALAND.
      LS_TAX_NEW-TATYP      = LS_TSTL-TATYP.
      LS_TAX_NEW-TAXKD      = '0'.
      LS_TAX_NEW-CREATED_BY = SY-UNAME.
      LS_TAX_NEW-CREATED_AT = SY-DATUM.
      LS_TAX_NEW-CHANGED_BY = SY-UNAME.
      LS_TAX_NEW-CHANGED_AT = SY-DATUM.
      APPEND LS_TAX_NEW TO LT_TAX_NEW.
    ENDLOOP.
  ENDLOOP.

  IF LT_TAX_NEW IS NOT INITIAL.
    INSERT ZCUST_BP_STG_TAX FROM TABLE @LT_TAX_NEW.
    LV_GEN_TAX = LINES( LT_TAX_NEW ).
  ENDIF.

  COMMIT WORK AND WAIT.
*--------------------------------------------------------------------*
* 4️⃣  Thông báo kết quả
*--------------------------------------------------------------------*
  IF IV_TYPE = 'ALL'.
    LV_TOTAL = LV_INS_GEN + LV_UPD_GEN +
               LV_INS_FI  + LV_UPD_FI  +
               LV_INS_SA  + LV_UPD_SA  +
               LV_INS_CR  + LV_UPD_CR.

    DATA(LV_MSG) =
      |GEN: { LV_INS_GEN } inserted, { LV_UPD_GEN } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |FI : { LV_INS_FI } inserted, { LV_UPD_FI } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |SA : { LV_INS_SA } inserted, { LV_UPD_SA } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |CR : { LV_INS_CR } inserted, { LV_UPD_CR } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |TAX: { LV_GEN_TAX } generated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |Total processed: { LV_TOTAL } lines.|.

    IF LV_SKIP > 0.
      LV_MSG = LV_MSG && |{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }{ LV_SKIP } record(s) skipped due to permission check (owner).|.
    ENDIF.

    IF LV_SKIP_FORBID > 0.
      LV_MSG = LV_MSG && |{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }{ LV_SKIP_FORBID } record(s) skipped due to forbidden system fields being modified.|.

      IF LV_MSG_FORBID IS NOT INITIAL.
        LV_MSG = LV_MSG && CL_ABAP_CHAR_UTILITIES=>NEWLINE &&
                 |Details:| && CL_ABAP_CHAR_UTILITIES=>NEWLINE &&
                 LV_MSG_FORBID.
      ENDIF.
    ENDIF.

    IF LV_FAILED = ABAP_TRUE.
      PERFORM POPUP_INFO USING 'Save (Partial Failure)' LV_MSG.
    ELSE.
      PERFORM POPUP_INFO USING 'Save Successful' LV_MSG.
    ENDIF.
  ENDIF.

  GV_ACTIVE_SAVE = '1'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SAVE_WORK
*&---------------------------------------------------------------------*
FORM SAVE_WORK USING IV_TYPE.

  "================ GEN ====================
  IF IV_TYPE = 'GEN' OR IV_TYPE = 'ALL'.

    CLEAR GT_GEN.

    DATA LS_GEN_ALV TYPE TY_GEN_ALV.
    DATA LS_GEN     TYPE TY_GEN.

    LOOP AT GT_GEN_ALV INTO LS_GEN_ALV.
      MOVE-CORRESPONDING LS_GEN_ALV TO LS_GEN.
      APPEND LS_GEN TO GT_GEN.
    ENDLOOP.

  ENDIF.

  "================ FI ====================
  IF IV_TYPE = 'FI' OR IV_TYPE = 'ALL'.

    CLEAR GT_FI.

    DATA LS_FI_ALV TYPE TY_FI_ALV.
    DATA LS_FI     TYPE TY_FI.

    LOOP AT GT_FI_ALV INTO LS_FI_ALV.
      MOVE-CORRESPONDING LS_FI_ALV TO LS_FI.
      APPEND LS_FI TO GT_FI.
    ENDLOOP.

  ENDIF.

  "================ SA ====================
  IF IV_TYPE = 'SA' OR IV_TYPE = 'ALL'.

    CLEAR GT_SA.

    DATA LS_SA_ALV TYPE TY_SA_ALV.
    DATA LS_SA     TYPE TY_SA.

    LOOP AT GT_SA_ALV INTO LS_SA_ALV.
      MOVE-CORRESPONDING LS_SA_ALV TO LS_SA.
      APPEND LS_SA TO GT_SA.
    ENDLOOP.

  ENDIF.

  "================ CR ====================
  IF IV_TYPE = 'CR' OR IV_TYPE = 'ALL'.

    CLEAR GT_CR.

    DATA LS_CR_ALV TYPE TY_CR_ALV.
    DATA LS_CR     TYPE TY_CR.

    LOOP AT GT_CR_ALV INTO LS_CR_ALV.
      MOVE-CORRESPONDING LS_CR_ALV TO LS_CR.
      APPEND LS_CR TO GT_CR.
    ENDLOOP.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form validate_field for mass upload
*&---------------------------------------------------------------------*
FORM VALIDATE_FIELD USING IV_TYPE TYPE C.

  DATA: LT_ERRS    TYPE ZCL_FA25SAP07_VALIDATOR=>TY_ERROR_TAB,
        LV_REQID   TYPE ZEFA25_REQ_ID,
        LV_LINE    TYPE I,
        LV_ERRCNT  TYPE I,
        LV_CHECKED TYPE I.

  CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.

  CASE IV_TYPE.

      "==================================================================
      " GEN
      "==================================================================
    WHEN 'GEN'.

      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
*      CLEAR gt_gen.
*
*      " Đồng bộ từ ALV về staging GEN
*      LOOP AT gt_gen_alv ASSIGNING FIELD-SYMBOL(<alv_gen>).
*        APPEND INITIAL LINE TO gt_gen ASSIGNING FIELD-SYMBOL(<gen>).
*        MOVE-CORRESPONDING <alv_gen> TO <gen>.
*      ENDLOOP.

      " Validate GENERAL DATA
      LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<GEN>).
        LV_CHECKED += 1.
        LV_LINE  = SY-TABIX.
        LV_REQID = <GEN>-REQ_ID.

        IF gv_upload_mode = '2'.
          <gen>-changed_by = sy-uname.
          <gen>-changed_at = sy-datum.

          DATA(ls_db_gen) = VALUE zcust_bp_stg_gen( ).

            SELECT SINGLE *
              FROM zcust_bp_stg_gen
              INTO @ls_db_gen
              WHERE req_id = @<gen>-req_id.

            IF sy-subrc = 0.

              IF ls_db_gen-created_by IS NOT INITIAL.
                <gen>-created_by = ls_db_gen-created_by.
              ENDIF.

              IF ls_db_gen-created_at IS NOT INITIAL.
                <gen>-created_at = ls_db_gen-created_at.
              ENDIF.

          IF <gen>-created_by IS NOT INITIAL
             AND <gen>-created_by <> <gen>-changed_by.

            zcl_fa25sap07_validator=>add_error(
              iv_reqid = lv_reqid
              iv_field = 'CHANGED_BY'
              iv_msg   = |Only owner { <gen>-created_by } can resubmit this request.|
            ).

          ENDIF.
            ENDIF.
        ENDIF.

        "--- Required fields ---
        IF <GEN>-BP_TYPE IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'BP_TYPE'
            iv_value = CONV string( <GEN>-BP_TYPE )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'BP_TYPE'   IV_VALUE = CONV STRING( <GEN>-BP_TYPE )   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <GEN>-GROUPING IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'GROUPING'
            iv_value = CONV string( <GEN>-GROUPING )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'GROUPING'  IV_VALUE = CONV STRING( <GEN>-GROUPING )  IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <GEN>-CUSTOMER_ROLE IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'CUSTOMER_ROLE'
            iv_value = CONV string( <GEN>-CUSTOMER_ROLE )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <GEN>-TITLE IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'TITLE'
            iv_value = CONV string( <GEN>-TITLE )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <GEN>-STREET IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'STREET'
            iv_value = CONV string( <GEN>-STREET )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <GEN>-HOUSE_NUM IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'HOUSE_NUM'
            iv_value = CONV string( <GEN>-HOUSE_NUM )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <GEN>-POST_CODE IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'POST_CODE'
            iv_value = CONV string( <GEN>-POST_CODE )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'POST_CODE' IV_VALUE = CONV STRING( <GEN>-POST_CODE ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <GEN>-CITY1 IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'CITY1'
            iv_value = CONV string( <GEN>-CITY1 )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <GEN>-COUNTRY IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'COUNTRY'
            iv_value = CONV string( <GEN>-COUNTRY )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'COUNTRY'   IV_VALUE = CONV STRING( <GEN>-COUNTRY )   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <GEN>-REGION IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'REGION'
            iv_value = CONV string( <GEN>-REGION )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'REGION'    IV_VALUE = CONV STRING( <GEN>-REGION )    IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <GEN>-LANGU IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'LANGU'
            iv_value = CONV string( <GEN>-LANGU )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'LANGU'     IV_VALUE = CONV STRING( <GEN>-LANGU )     IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <GEN>-TEL_NUMBER IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'TEL_NUMBER'
            iv_value = CONV string( <GEN>-TEL_NUMBER )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.
        "--- Customer Role ---
        CASE <GEN>-BP_TYPE.
          WHEN '1'.
            IF <GEN>-CUSTOMER_ROLE <> 'Person' AND <GEN>-CUSTOMER_ROLE IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'CUSTOMER_ROLE'
                IV_MSG   = |Customer role need to be Person if BP category is 1| ).
            ENDIF.
          WHEN '2'.
            IF <GEN>-CUSTOMER_ROLE <> 'Organization' AND <GEN>-CUSTOMER_ROLE IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'CUSTOMER_ROLE'
                IV_MSG   = |Customer role need to be Organization if BP category is 2| ).
            ENDIF.
          WHEN '3'.
            IF <GEN>-CUSTOMER_ROLE <> 'Group' AND <GEN>-CUSTOMER_ROLE IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'CUSTOMER_ROLE'
                IV_MSG   = |Customer role need to be Group if BP category is 3| ).
            ENDIF.
        ENDCASE.
        "--- Title logic ---
        CASE <GEN>-BP_TYPE.
          WHEN '1'. "Person
            IF <GEN>-TITLE IS NOT INITIAL AND ( <GEN>-TITLE <> 'Mr.' AND <GEN>-TITLE <> 'Ms.' ).
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'TITLE'
                IV_MSG   = |For BP Type { <GEN>-BP_TYPE }, Title must be 'Mr.' or 'Ms.'.| ).
            ENDIF.
          WHEN '2'. "Organization
            IF <GEN>-TITLE <> 'Company' AND <GEN>-TITLE IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'TITLE'
                IV_MSG   = |For Organization (Type 2), Title must be 'Company' only.| ).
            ENDIF.
          WHEN '3'. "Group
            IF <GEN>-TITLE <> 'Mr. and Mrs.' AND <GEN>-TITLE IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'TITLE'
                IV_MSG   = |For Group (Type 3), Title must be 'Mr. and Mrs.' only.| ).
            ENDIF.
        ENDCASE.

        "--- Name logic ---
        CASE <GEN>-BP_TYPE.
          WHEN '1'.
            IF <GEN>-FIRST_NAME IS INITIAL OR <GEN>-LAST_NAME IS INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'FIRST_NAME'
                IV_MSG   = |For Person, First and Last Name are mandatory.| ).
            ENDIF.
            IF <GEN>-NAME1 IS NOT INITIAL OR <GEN>-NAME2 IS NOT INITIAL OR <GEN>-NAME3 IS NOT INITIAL OR <GEN>-NAME4 IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'NAME1'
                IV_MSG   = |For Person, Name1/Name2/Name3/Name4 must be blank.| ).
            ENDIF.
          WHEN '2'.
            IF <GEN>-NAME1 IS INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'NAME1'
                IV_MSG   = |For Organization, Name1 is required.| ).
            ENDIF.
            IF <GEN>-FIRST_NAME IS NOT INITIAL OR <GEN>-LAST_NAME IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'FIRST_NAME'
                IV_MSG   = |For Organization, First/Last Name must be blank.| ).
            ENDIF.
          WHEN '3'.
            IF <GEN>-NAME1 IS INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'NAME1'
                IV_MSG   = |For Group, Name1 is required.| ).
            ENDIF.
            IF <GEN>-FIRST_NAME IS NOT INITIAL OR <GEN>-LAST_NAME IS NOT INITIAL OR <GEN>-NAME3 IS NOT INITIAL OR <GEN>-NAME4 IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                IV_REQID = LV_REQID IV_FIELD = 'FIRST_NAME'
                IV_MSG   = |For Group, First/Last Name/Name3/Name4 must be blank.| ).
            ENDIF.
        ENDCASE.

        "--- Length & special ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'NAME1'      IV_VALUE = CONV STRING( <GEN>-NAME1 )      IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'NAME1'      IV_VALUE = CONV STRING( <GEN>-NAME1 )                   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'NAME2'      IV_VALUE = CONV STRING( <GEN>-NAME2 )      IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'NAME2'      IV_VALUE = CONV STRING( <GEN>-NAME2 )                   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'NAME3'      IV_VALUE = CONV STRING( <GEN>-NAME3 )      IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'NAME3'      IV_VALUE = CONV STRING( <GEN>-NAME3 )                   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'NAME4'      IV_VALUE = CONV STRING( <GEN>-NAME4 )      IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'NAME4'      IV_VALUE = CONV STRING( <GEN>-NAME4 )                   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'FIRST_NAME' IV_VALUE = CONV STRING( <GEN>-FIRST_NAME ) IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'FIRST_NAME' IV_VALUE = CONV STRING( <GEN>-FIRST_NAME )              IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'LAST_NAME'  IV_VALUE = CONV STRING( <GEN>-LAST_NAME )  IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'LAST_NAME'  IV_VALUE = CONV STRING( <GEN>-LAST_NAME )               IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'STREET'     IV_VALUE = CONV STRING( <GEN>-STREET )     IV_MAXLEN = 60 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'EMAIL'      IV_VALUE = CONV STRING( <GEN>-EMAIL )      IV_MAXLEN = 241 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'TEL_NUMBER' IV_VALUE = CONV STRING( <GEN>-TEL_NUMBER )             IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'COMPLIMENTS' IV_VALUE = CONV string( <gen>-compliments ) IV_MAXLEN = 50 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'COMPLIMENTS' IV_VALUE = CONV string( <gen>-compliments )                IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'SORT1' IV_VALUE = CONV string( <gen>-sort1 ) IV_MAXLEN = 20 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'SORT1' IV_VALUE = CONV string( <gen>-sort1 )             IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'SORT2' IV_VALUE = CONV string( <gen>-sort2 ) IV_MAXLEN = 20 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'SORT2' IV_VALUE = CONV string( <gen>-sort2 )             IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'CITY1' IV_VALUE = CONV string( <gen>-city1 ) IV_MAXLEN = 40 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'CITY1' IV_VALUE = CONV string( <gen>-city1 )             IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'CITY2' IV_VALUE = CONV string( <gen>-city2 ) IV_MAXLEN = 40 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'CITY2' IV_VALUE = CONV string( <gen>-city2 )             IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'TIME_ZONE' IV_VALUE = CONV string( <gen>-time_zone ) IV_MAXLEN = 6 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'TAXJURCODE' IV_VALUE = CONV string( <gen>-taxjurcode ) IV_MAXLEN = 15 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'TAXJURCODE' IV_VALUE = CONV string( <gen>-taxjurcode )           IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'MOB_NUMBER' IV_VALUE = CONV string( <gen>-mob_number ) IV_MAXLEN = 30 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'MOB_NUMBER' IV_VALUE = CONV string( <gen>-mob_number )           IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'FAX_NUMBER' IV_VALUE = CONV string( <gen>-fax_number ) IV_MAXLEN = 30 IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'FAX_NUMBER' IV_VALUE = CONV string( <gen>-fax_number )           IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'EMAIL' IV_VALUE = CONV string( <gen>-email )           IV_REQID = lv_reqid IV_LINE = lv_line ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'ADDR_VALID_FROM' IV_VALUE = CONV string( <gen>-addr_valid_from ) IV_MAXLEN = 10 IV_REQID = lv_reqid IV_LINE = lv_line ).
        "=== Forbidden-field check GEN (NEW + RESUBMIT) ===
        DATA(ls_gen_base) = VALUE zcust_bp_stg_gen( ).

        "Load base
        SELECT SINGLE *
          FROM zcust_bp_stg_gen
          INTO @ls_gen_base
          WHERE req_id = @<gen>-req_id.

        IF sy-subrc <> 0.
          READ TABLE gt_gen WITH KEY req_id = <gen>-req_id INTO ls_gen_base.
        ENDIF.

        DATA lt_forbid_gen TYPE zcl_fa25sap07_validator=>ty_field.
        lt_forbid_gen = VALUE #(
          ( 'REQ_ID' )
          ( 'CREATED_BY' )
          ( 'CREATED_AT' )
          ( 'CHANGED_BY' )
          ( 'CHANGED_AT' )
        ).

        LOOP AT lt_forbid_gen INTO data(lv_field).

          ASSIGN COMPONENT lv_field OF STRUCTURE <gen>       TO FIELD-SYMBOL(<new>).
          ASSIGN COMPONENT lv_field OF STRUCTURE ls_gen_base TO FIELD-SYMBOL(<old>).

          IF <new> IS NOT ASSIGNED OR <old> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.

          IF gv_upload_mode = '1' OR gv_upload_mode = '3'.

            "Level-2: allow auto-fill only when old is initial
            IF ( lv_field = 'CHANGED_BY' OR lv_field = 'CHANGED_AT' )
               AND <old> IS INITIAL.
              CONTINUE.
            ENDIF.

            IF <new> <> <old>.
              zcl_fa25sap07_validator=>add_error(
                 iv_reqid = lv_reqid
                 iv_field = lv_field
                 iv_msg   = |Field { lv_field } is system-controlled. Do not modify.|
              ).
            ENDIF.
          ENDIF.

        ENDLOOP.

        "Logic time zone
        IF <gen>-time_zone is NOT INITIAL.

        SELECT SINGLE time_zone
          FROM adrc
          WHERE country = @<gen>-country
            AND region  = @<gen>-region
            AND time_zone = @<gen>-time_zone
          INTO @DATA(lv_tzone).

          IF sy-subrc <> 0.
            SELECT SINGLE time_zone
              FROM adrc
              WHERE country = @<gen>-country
                AND time_zone = @<gen>-time_zone
              INTO @lv_tzone.
            IF sy-subrc <> 0.
              zcl_fa25sap07_validator=>add_error(
                 iv_reqid = lv_reqid
                 iv_field = 'TIME_ZONE'
                 iv_msg   = |Time Zone "{ <gen>-time_zone }" is not valid for Country "{ <gen>-country }" and Region "{ <gen>-region }".| ).
            ENDIF.
          ENDIF.
        ENDIF.
      ENDLOOP.
      PERFORM LOG_VALIDATION_ERRORS USING 'GEN'.
      "==================================================================
      " FI
      "==================================================================
    WHEN 'FI'.

      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
*      CLEAR gt_fi.
*
*      LOOP AT gt_fi_alv ASSIGNING FIELD-SYMBOL(<alv_fi>).
*        APPEND INITIAL LINE TO gt_fi ASSIGNING FIELD-SYMBOL(<fi>).
*        MOVE-CORRESPONDING <alv_fi> TO <fi>.
*      ENDLOOP.

      LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<FI>).
        LV_CHECKED += 1.
        LV_LINE  = SY-TABIX.
        LV_REQID = <FI>-REQ_ID.

       IF gv_upload_mode = '2'.
          <fi>-changed_by = sy-uname.
          <fi>-changed_at = sy-datum.

          DATA(ls_db_fi) = VALUE zcust_bp_stg_fi( ).

            SELECT SINGLE *
              FROM zcust_bp_stg_fi
              INTO @ls_db_fi
              WHERE req_id = @<fi>-req_id.

            IF sy-subrc = 0.

              IF ls_db_fi-created_by IS NOT INITIAL.
                <fi>-created_by = ls_db_fi-created_by.
              ENDIF.

              IF ls_db_fi-created_at IS NOT INITIAL.
                <fi>-created_at = ls_db_fi-created_at.
              ENDIF.

          IF <fi>-created_by IS NOT INITIAL
             AND <fi>-created_by <> <fi>-changed_by.

            zcl_fa25sap07_validator=>add_error(
              iv_reqid = lv_reqid
              iv_field = 'CHANGED_BY'
              iv_msg   = |Only owner { <fi>-created_by } can resubmit this request.|
            ).

          ENDIF.
             ENDIF.
        ENDIF.

        IF <FI>-BUKRS IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'BUKRS'
            iv_value = CONV string( <FI>-BUKRS )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_FI' IV_FIELD = 'BUKRS' IV_VALUE = CONV STRING( <FI>-BUKRS ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <FI>-AKONT IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'AKONT'
            iv_value = CONV string( <FI>-AKONT )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_FI' IV_FIELD = 'AKONT' IV_VALUE = CONV STRING( <FI>-AKONT ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'KUNNR' IV_VALUE = CONV STRING( <FI>-KUNNR ) IV_MAXLEN = 10 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'KUNNR' IV_VALUE = CONV STRING( <FI>-KUNNR )             IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        "=== Forbidden-field check FI (NEW + RESUBMIT) ===
        DATA(ls_fi_base) = VALUE zcust_bp_stg_fi( ).

        SELECT SINGLE *
          FROM zcust_bp_stg_fi
          INTO @ls_fi_base
          WHERE req_id = @<fi>-req_id.

        IF sy-subrc <> 0.
          READ TABLE gt_fi WITH KEY req_id = <fi>-req_id INTO ls_fi_base.
        ENDIF.

        DATA lt_forbid_fi TYPE zcl_fa25sap07_validator=>ty_field.
        lt_forbid_fi = VALUE #(
          ( 'REQ_ID' )
          ( 'CREATED_BY' )
          ( 'CREATED_AT' )
          ( 'CHANGED_BY' )
          ( 'CHANGED_AT' )
        ).

        LOOP AT lt_forbid_fi INTO lv_field.

          ASSIGN COMPONENT lv_field OF STRUCTURE <fi>       TO <new>.
          ASSIGN COMPONENT lv_field OF STRUCTURE ls_fi_base TO <old>.

          IF <new> IS NOT ASSIGNED OR <old> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.

          IF gv_upload_mode = '1' OR gv_upload_mode = '3'.

            IF ( lv_field = 'CHANGED_BY' OR lv_field = 'CHANGED_AT' )
               AND <old> IS INITIAL.
              CONTINUE.
            ENDIF.

            IF <new> <> <old>.
              zcl_fa25sap07_validator=>add_error(
                iv_reqid = lv_reqid
                iv_field = lv_field
                iv_msg   = |Field { lv_field } is system-controlled. Do not modify.|
              ).
            ENDIF.
          ENDIF.

        ENDLOOP.
      ENDLOOP.
      PERFORM LOG_VALIDATION_ERRORS USING 'FI'.

      "==================================================================
      " SA
      "==================================================================
    WHEN 'SA'.

      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
*      CLEAR gt_sa.
*
*      LOOP AT gt_sa_alv ASSIGNING FIELD-SYMBOL(<alv_sa>).
*        APPEND INITIAL LINE TO gt_sa ASSIGNING FIELD-SYMBOL(<sa>).
*        MOVE-CORRESPONDING <alv_sa> TO <sa>.
*      ENDLOOP.

      LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<SA>).
        LV_CHECKED += 1.
        LV_LINE  = SY-TABIX.
        LV_REQID = <SA>-REQ_ID.

        IF gv_upload_mode = '2'.
          <sa>-changed_by = sy-uname.
          <sa>-changed_at = sy-datum.

          DATA(ls_db_sa) = VALUE zcust_bp_stg_sa( ).

            SELECT SINGLE *
              FROM zcust_bp_stg_sa
              INTO @ls_db_sa
              WHERE req_id = @<sa>-req_id.

            IF sy-subrc = 0.

              IF ls_db_sa-created_by IS NOT INITIAL.
                <sa>-created_by = ls_db_sa-created_by.
              ENDIF.

              IF ls_db_sa-created_at IS NOT INITIAL.
                <sa>-created_at = ls_db_sa-created_at.
              ENDIF.

          IF <sa>-created_by IS NOT INITIAL
             AND <sa>-created_by <> <sa>-changed_by.

            zcl_fa25sap07_validator=>add_error(
              iv_reqid = lv_reqid
              iv_field = 'CHANGED_BY'
              iv_msg   = |Only owner { <sa>-created_by } can resubmit this request.|
            ).

          ENDIF.
            ENDIF.
        ENDIF.

        "--- Required ---
        IF <SA>-VKORG IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'VKORG'
            iv_value = CONV string( <SA>-VKORG )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'VKORG' IV_VALUE = CONV STRING( <SA>-VKORG ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-VTWEG IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'VTWEG'
            iv_value = CONV string( <SA>-VTWEG )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'VTWEG' IV_VALUE = CONV STRING( <SA>-VTWEG ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-SPART IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'SPART'
            iv_value = CONV string( <SA>-SPART )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'SPART' IV_VALUE = CONV STRING( <SA>-SPART ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-VKBUR IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'VKBUR'
            iv_value = CONV string( <SA>-VKBUR )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <SA>-WAERS IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'WAERS'
            iv_value = CONV string( <SA>-WAERS )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <SA>-KALKS IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'KALKS'
            iv_value = CONV string( <SA>-KALKS )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <SA>-LPRIO IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'LPRIO'
            iv_value = CONV string( <SA>-LPRIO )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'LPRIO' IV_VALUE = CONV STRING( <SA>-LPRIO ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-VWERK IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'VWERK'
            iv_value = CONV string( <SA>-VWERK )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'VWERK' IV_VALUE = CONV STRING( <SA>-VWERK ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-VSBED IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'VSBED'
            iv_value = CONV string( <SA>-VSBED )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <SA>-INCO1 IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'INCO1'
            iv_value = CONV string( <SA>-INCO1 )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <SA>-INCO2_L IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'INCO2_L'
            iv_value = CONV string( <SA>-INCO2_L )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ENDIF.

        IF <SA>-ZTERM IS NOT INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'ZTERM' IV_VALUE = CONV STRING( <SA>-ZTERM ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-KZTLF IS NOT INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'KZTLF' IV_VALUE = CONV STRING( <SA>-KZTLF ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <SA>-VKORG IS NOT INITIAL AND <SA>-VTWEG IS NOT INITIAL AND <SA>-SPART IS NOT INITIAL.
          SELECT SINGLE VKORG FROM ZCRP_WF_APPR
            WHERE VKORG = @<SA>-VKORG AND VTWEG = @<SA>-VTWEG AND SPART = @<SA>-SPART
            INTO @DATA(LV_TVTA).
          IF SY-SUBRC <> 0.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR_MULTI(
              IV_REQID  = LV_REQID
              IT_FIELDS = VALUE #( ( 'VKORG' ) ( 'VTWEG' ) ( 'SPART' ) )
              IV_MSG    = |Invalid Sales Area combination ({ <SA>-VKORG }, { <SA>-VTWEG }, { <SA>-SPART }) not found in our areas.| ).
          ENDIF.
        ENDIF.

        "--- Length + special ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'BZIRK' IV_VALUE = CONV STRING( <SA>-BZIRK ) IV_MAXLEN = 6 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'BZIRK' IV_VALUE = CONV STRING( <SA>-BZIRK )             IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'KDGRP' IV_VALUE = CONV STRING( <SA>-KDGRP ) IV_MAXLEN = 2 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'KDGRP' IV_VALUE = CONV STRING( <SA>-KDGRP )             IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'AWAHR' IV_VALUE = CONV STRING( <SA>-AWAHR ) IV_MAXLEN = 3 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'AWAHR' IV_VALUE = CONV STRING( <SA>-AWAHR )             IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        "=== Forbidden-field check SA (NEW + RESUBMIT) ===
        DATA(ls_sa_base) = VALUE zcust_bp_stg_sa( ).

        SELECT SINGLE *
          FROM zcust_bp_stg_sa
          INTO @ls_sa_base
          WHERE req_id = @<sa>-req_id.

        IF sy-subrc <> 0.
          READ TABLE gt_sa WITH KEY req_id = <sa>-req_id INTO ls_sa_base.
        ENDIF.

        DATA lt_forbid_sa TYPE zcl_fa25sap07_validator=>ty_field.
        lt_forbid_sa = VALUE #(
          ( 'REQ_ID' )
          ( 'CREATED_BY' )
          ( 'CREATED_AT' )
          ( 'CHANGED_BY' )
          ( 'CHANGED_AT' )
        ).

        LOOP AT lt_forbid_sa INTO lv_field.

          ASSIGN COMPONENT lv_field OF STRUCTURE <sa>       TO <new>.
          ASSIGN COMPONENT lv_field OF STRUCTURE ls_sa_base TO <old>.

          IF <new> IS NOT ASSIGNED OR <old> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.

          "NEW/CORRECT
          IF gv_upload_mode = '1' OR gv_upload_mode = '3'.

            IF ( lv_field = 'CHANGED_BY' OR lv_field = 'CHANGED_AT' )
               AND <old> IS INITIAL.
              CONTINUE.
            ENDIF.

            IF <new> <> <old>.
              zcl_fa25sap07_validator=>add_error(
                iv_reqid = lv_reqid
                iv_field = lv_field
                iv_msg   = |Field { lv_field } is system-controlled. Do not modify.|
              ).
            ENDIF.
          ENDIF.

        ENDLOOP.
      ENDLOOP.
      PERFORM LOG_VALIDATION_ERRORS USING 'SA'.

      "==================================================================
      " CR
      "==================================================================
    WHEN 'CR'.

      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.

      LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<CR>).

        LV_CHECKED += 1.
        LV_LINE  = SY-TABIX.
        LV_REQID = <CR>-REQ_ID.

        IF gv_upload_mode = '2'.
          <cr>-changed_by = sy-uname.
          <cr>-changed_at = sy-datum.

          DATA(ls_db_cr) = VALUE zcust_bp_stg_cr( ).

            SELECT SINGLE *
              FROM zcust_bp_stg_cr
              INTO @ls_db_cr
              WHERE req_id = @<cr>-req_id.

            IF sy-subrc = 0.

              IF ls_db_cr-created_by IS NOT INITIAL.
                <cr>-created_by = ls_db_cr-created_by.
              ENDIF.

              IF ls_db_cr-created_at IS NOT INITIAL.
                <cr>-created_at = ls_db_cr-created_at.
              ENDIF.

          IF <cr>-created_by IS NOT INITIAL
             AND <cr>-created_by <> <cr>-changed_by.

            zcl_fa25sap07_validator=>add_error(
              iv_reqid = lv_reqid
              iv_field = 'CHANGED_BY'
              iv_msg   = |Only owner { <cr>-created_by } can resubmit this request.|
            ).

          ENDIF.
             ENDIF.
        ENDIF.

        "--------------------------------------------------------------
        " 1) Required fields
        "--------------------------------------------------------------
        IF <CR>-SEGMENT IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'SEGMENT'
            iv_value = CONV string( <CR>-SEGMENT )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'SEGMENT' IV_VALUE   = CONV STRING( <CR>-SEGMENT ) IV_REQID   = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <CR>-LIMIT_RULE IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'LIMIT_RULE'
            iv_value = CONV string( <CR>-LIMIT_RULE )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'LIMIT_RULE' IV_VALUE   = CONV STRING( <CR>-LIMIT_RULE ) IV_REQID   = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <CR>-CHECK_RULE IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'CHECK_RULE'
            iv_value = CONV string( <CR>-CHECK_RULE )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'CHECK_RULE' IV_VALUE   = CONV STRING( <CR>-CHECK_RULE ) IV_REQID   = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        IF <CR>-CREDIT_GROUP IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED(
            iv_field = 'CREDIT_GROUP'
            iv_value = CONV string( <CR>-CREDIT_GROUP )
            iv_reqid = lv_reqid
            iv_line  = lv_line ).
        ELSE.
          ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'CREDIT_GROUP' IV_VALUE   = CONV STRING( <CR>-CREDIT_GROUP ) IV_REQID   = LV_REQID IV_LINE = LV_LINE ).
        ENDIF.

        "=== Forbidden-field check CR (NEW + RESUBMIT) ===
        DATA(ls_cr_base) = VALUE zcust_bp_stg_cr( ).

        SELECT SINGLE *
          FROM zcust_bp_stg_cr
          INTO @ls_cr_base
          WHERE req_id = @<cr>-req_id.

        IF sy-subrc <> 0.
          READ TABLE gt_cr WITH KEY req_id = <cr>-req_id INTO ls_cr_base.
        ENDIF.

        DATA lt_forbid_cr TYPE zcl_fa25sap07_validator=>ty_field.
        lt_forbid_cr = VALUE #(
          ( 'REQ_ID' )
          ( 'PARTNER' )
          ( 'SCORING_RULE' )
          ( 'X_LIMIT_ZERO' )
          ( 'CREATED_BY' )
          ( 'CREATED_AT' )
          ( 'CHANGED_BY' )
          ( 'CHANGED_AT' )
          ( 'RATING_CHG_DATE' )
        ).

        LOOP AT lt_forbid_cr INTO lv_field.

          ASSIGN COMPONENT lv_field OF STRUCTURE <cr>       TO <new>.
          ASSIGN COMPONENT lv_field OF STRUCTURE ls_cr_base TO <old>.

          IF <new> IS NOT ASSIGNED OR <old> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.

          "NEW/CORRECT
          IF gv_upload_mode = '1' OR gv_upload_mode = '3'.

            IF ( lv_field = 'CHANGED_BY' OR lv_field = 'CHANGED_AT' OR lv_field = 'RATING_CHG_DATE' )
               AND <old> IS INITIAL.
              CONTINUE.
            ENDIF.

            IF <new> <> <old>.
              zcl_fa25sap07_validator=>add_error(
                iv_reqid = lv_reqid
                iv_field = lv_field
                iv_msg   = |Field { lv_field } is system-controlled. Do not modify.|
              ).
            ENDIF.
          ENDIF.

        ENDLOOP.
        "--------------------------------------------------------------
        " 4) Text / format
        "--------------------------------------------------------------
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD  = 'BLOCK_REASON' IV_VALUE  = CONV STRING( <CR>-BLOCK_REASON ) IV_MAXLEN = 2 IV_REQID  = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'BLOCK_REASON' IV_VALUE = CONV STRING( <CR>-BLOCK_REASON ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        "--------------------------------------------------------------
        " 5) Scoring & Risk Class logic & Formula
        "--------------------------------------------------------------
        IF <CR>-LIMIT_RULE IS NOT INITIAL.

          IF <CR>-LIMIT_RULE = 'STANDARD'.

            IF <CR>-SCORE IS NOT INITIAL
               AND <CR>-RISK_CLASS IS INITIAL.

              PERFORM EVALUATE_CREDIT_SCORE USING
                         <CR>-REQ_ID
                         <CR>-SEGMENT
                         <CR>-LIMIT_RULE
                         <CR>-CHECK_RULE
                         <CR>-CREDIT_GROUP
                     CHANGING
                         <CR>-SCORE
                         <CR>-RISK_CLASS
                         <CR>-VALID_TO.
            ENDIF.

          ELSE. " Non-STANDARD

            IF <CR>-SCORE IS NOT INITIAL OR <CR>-RISK_CLASS IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                 IV_REQID = LV_REQID IV_FIELD = 'SCORE'
                 IV_MSG   = 'For non-STANDARD rules, Score and Risk Class must be system-calculated.' ).
            ENDIF.

            IF <CR>-CREDIT_GROUP IS NOT INITIAL AND
               <CR>-CHECK_RULE   IS NOT INITIAL AND
               <CR>-SEGMENT      IS NOT INITIAL.

              PERFORM EVALUATE_CREDIT_SCORE USING
                         <CR>-REQ_ID
                         <CR>-SEGMENT
                         <CR>-LIMIT_RULE
                         <CR>-CHECK_RULE
                         <CR>-CREDIT_GROUP
                     CHANGING
                         <CR>-SCORE
                         <CR>-RISK_CLASS
                         <CR>-VALID_TO.
            ENDIF.
          ENDIF.
        ENDIF.

        DATA: LV_FORM TYPE UKM_CRLT_RULE-CRLT_RULE.

        SELECT SINGLE CRLT_RULE
          INTO @LV_FORM
          FROM UKM_CRLT_RULE
          WHERE LIMIT_RULE = @<CR>-LIMIT_RULE
            AND CREDIT_SGMNT = @<CR>-SEGMENT.

        IF SY-SUBRC = 0.
          <CR>-SCORING_RULE = LV_FORM.
        ELSE.
          <CR>-SCORING_RULE = ''.
        ENDIF.

        "--------------------------------------------------------------
        " 6) Limit flags consistency
        "--------------------------------------------------------------
        IF <CR>-LIMIT_DEFINED IS INITIAL AND <CR>-LIMIT_NOT_DEFINED IS INITIAL.
          ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
            IV_REQID = LV_REQID IV_FIELD = 'LIMIT_DEFINED'
            IV_MSG   = 'You need to input "X" at least one field.' ).
        ENDIF.

        IF <CR>-LIMIT_DEFINED = 'X' AND <CR>-LIMIT_NOT_DEFINED = 'X'.
          ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
            IV_REQID = LV_REQID IV_FIELD = 'LIMIT_DEFINED'
            IV_MSG   = 'Only one of Limit Defined or Limit Not Defined can be selected.' ).
        ENDIF.

        IF <CR>-LIMIT_NOT_DEFINED = 'X'.
          IF <CR>-LIMIT IS NOT INITIAL OR <CR>-LIM_VAL_DATE_REQ IS NOT INITIAL.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
              IV_REQID = LV_REQID IV_FIELD = 'LIMIT'
              IV_MSG   = 'When Limit Not Defined is selected, Credit Limit and Valid-To (Limit) must be empty.' ).
          ENDIF.
        ENDIF.

        IF <CR>-LIMIT_DEFINED = 'X'.
          IF <CR>-LIMIT IS INITIAL.
            <CR>-LIMIT = 0.
            <CR>-X_LIMIT_ZERO = 'X'.
          ENDIF.
          IF <CR>-LIM_VAL_DATE_REQ IS INITIAL.
            <CR>-LIM_VAL_DATE_REQ = SY-DATUM + 365.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
              IV_REQID = LV_REQID IV_FIELD = 'LIM_VAL_DATE_REQ'
              IV_MSG   = 'Limit Valid-To auto-set to +365 days (default).' ).
          ENDIF.
        ENDIF.

        "--------------------------------------------------------------
        " 7) Block reason relationship
        "--------------------------------------------------------------
        IF <CR>-XBLOCKED = 'X'.
          IF <CR>-BLOCK_REASON IS INITIAL.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
              IV_REQID = LV_REQID IV_FIELD = 'BLOCK_REASON'
              IV_MSG   = 'Block Reason must be entered when Blocked = X.' ).
          ENDIF.
        ELSE.
          IF <CR>-BLOCK_REASON IS NOT INITIAL.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
              IV_REQID = LV_REQID IV_FIELD = 'BLOCK_REASON'
              IV_MSG   = 'Block Reason must be empty when not blocked.' ).
          ENDIF.
        ENDIF.

        "--------------------------------------------------------------
        " 8) Numeric / date consistency
        "--------------------------------------------------------------
        IF <CR>-LIMIT < 0.
          ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
            IV_REQID = LV_REQID IV_FIELD = 'LIMIT'
            IV_MSG   = 'Credit Limit must be greater or equal to 0.' ).
        ENDIF.

        IF <CR>-VALID_TO IS NOT INITIAL AND <CR>-VALID_TO < SY-DATUM.
          ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
            IV_REQID = LV_REQID IV_FIELD = 'VALID_TO'
            IV_MSG   = 'Valid-To date must not be in the past.' ).
        ENDIF.

        IF <CR>-RESUBMISSION_ON IS INITIAL.
          <CR>-RESUBMISSION_ON = SY-DATUM + 30.
        ENDIF.

      ENDLOOP.  " gt_cr_alv

      PERFORM LOG_VALIDATION_ERRORS USING 'CR'.

  ENDCASE.

  "------------------------------------------------------------
  " Tổng hợp lỗi cho dataset đang validate
  "------------------------------------------------------------
  LT_ERRS    = ZCL_FA25SAP07_VALIDATOR=>GET_ERRORS( ).
  LV_ERRCNT  = LINES( LT_ERRS ).

  CASE IV_TYPE.
    WHEN 'GEN'.
      LOOP AT GT_GEN ASSIGNING FIELD-SYMBOL(<G>).
        READ TABLE LT_ERRS WITH KEY REQID = <G>-REQ_ID TRANSPORTING NO FIELDS.
        <G>-STATUS = COND #( WHEN SY-SUBRC = 0 THEN 'ERROR' ELSE 'READY' ).
      ENDLOOP.

      LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<G_ALV>).
        READ TABLE GT_GEN WITH KEY REQ_ID = <G_ALV>-REQ_ID INTO DATA(LS_GEN).
        IF SY-SUBRC = 0. <G_ALV>-STATUS = LS_GEN-STATUS. ENDIF.
      ENDLOOP.

    WHEN 'FI'.
      LOOP AT GT_FI ASSIGNING FIELD-SYMBOL(<F>).
        READ TABLE LT_ERRS WITH KEY REQID = <F>-REQ_ID TRANSPORTING NO FIELDS.
        <F>-STATUS = COND #( WHEN SY-SUBRC = 0 THEN 'ERROR' ELSE 'READY' ).
      ENDLOOP.

      LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<F_ALV>).
        READ TABLE GT_FI WITH KEY REQ_ID = <F_ALV>-REQ_ID INTO DATA(LS_FI).
        IF SY-SUBRC = 0. <F_ALV>-STATUS = LS_FI-STATUS. ENDIF.
      ENDLOOP.

    WHEN 'SA'.
      LOOP AT GT_SA ASSIGNING FIELD-SYMBOL(<S>).
        READ TABLE LT_ERRS WITH KEY REQID = <S>-REQ_ID TRANSPORTING NO FIELDS.
        <S>-STATUS = COND #( WHEN SY-SUBRC = 0 THEN 'ERROR' ELSE 'READY' ).
      ENDLOOP.

      LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<S_ALV>).
        READ TABLE GT_SA WITH KEY REQ_ID = <S_ALV>-REQ_ID INTO DATA(LS_SA).
        IF SY-SUBRC = 0. <S_ALV>-STATUS = LS_SA-STATUS. ENDIF.
      ENDLOOP.

    WHEN 'CR'.
      LOOP AT GT_CR ASSIGNING FIELD-SYMBOL(<C>).
        READ TABLE LT_ERRS WITH KEY REQID = <C>-REQ_ID TRANSPORTING NO FIELDS.
        <C>-STATUS = COND #( WHEN SY-SUBRC = 0 THEN 'ERROR' ELSE 'READY' ).
      ENDLOOP.

      LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<C_ALV>).
        READ TABLE GT_CR WITH KEY REQ_ID = <C_ALV>-REQ_ID INTO DATA(LS_CR).
        IF SY-SUBRC = 0. <C_ALV>-STATUS = LS_CR-STATUS. ENDIF.
      ENDLOOP.
  ENDCASE.

  "------------------------------------------------------------
  " Nếu số lỗi < 100: hiển thị highlight trên ALV
  "------------------------------------------------------------
  IF GV_ROW_MODE IS INITIAL.
    IF LV_ERRCNT > 0 AND LV_ERRCNT < 100.
      DATA(LV_MSG_WARN) = |{ LV_ERRCNT } errors detected. Please check the highlighted rows.|.

      MESSAGE LV_MSG_WARN TYPE 'S' DISPLAY LIKE 'W'.
      PERFORM HIGHLIGHT_CELLS USING LT_ERRS.
    ELSEIF LV_ERRCNT >= 100.
      DATA(LV_MSG_OVER) =
      |There are { LV_ERRCNT } errors detected. Please export errors and resubmit file's errors|.

      MESSAGE LV_MSG_OVER TYPE 'S' DISPLAY LIKE 'W'.
      PERFORM HIGHLIGHT_CELLS USING LT_ERRS.
    ELSE.
      DATA(LV_MSG_OK) = |All { IV_TYPE } data is valid.|.

      MESSAGE LV_MSG_OK TYPE 'S'.
      PERFORM HIGHLIGHT_CELLS USING LT_ERRS.

    ENDIF.
  ELSE.
    PERFORM HIGHLIGHT_CELLS USING LT_ERRS.
  ENDIF.

  "------------------------------------------------------------
  " Refresh ALV và cập nhật summary
  "------------------------------------------------------------
  DATA(LS_STBL) = VALUE LVC_S_STBL( ROW = 'X' COL = 'X' ).

  CASE IV_TYPE.
    WHEN 'GEN'. IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->REFRESH_TABLE_DISPLAY( EXPORTING IS_STABLE = LS_STBL ). ENDIF.
    WHEN 'FI'.  IF GO_ALV_FI  IS BOUND. GO_ALV_FI->REFRESH_TABLE_DISPLAY( EXPORTING IS_STABLE = LS_STBL ). ENDIF.
    WHEN 'SA'.  IF GO_ALV_SA  IS BOUND. GO_ALV_SA->REFRESH_TABLE_DISPLAY( EXPORTING IS_STABLE = LS_STBL ). ENDIF.
    WHEN 'CR'.  IF GO_ALV_CR  IS BOUND. GO_ALV_CR->REFRESH_TABLE_DISPLAY( EXPORTING IS_STABLE = LS_STBL ). ENDIF.
  ENDCASE.

  PERFORM REFRESH_SUMMARY_HEADER.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form POST_READY_LINES
*&---------------------------------------------------------------------*
FORM POST_READY_LINES .
  TYPES: BEGIN OF TY_REQ_AGG,
           REQ_ID  TYPE ZEFA25_REQ_ID,
           TOT_GEN TYPE I, RDY_GEN TYPE I,
           TOT_FI  TYPE I, RDY_FI  TYPE I,
           TOT_SA  TYPE I, RDY_SA TYPE I,
           TOT_CR  TYPE I, RDY_CR TYPE I,
         END OF TY_REQ_AGG.

  DATA: LT_REQ_AGG  TYPE HASHED TABLE OF TY_REQ_AGG WITH UNIQUE KEY REQ_ID,
        LS_REQ_AGG  TYPE TY_REQ_AGG,
        LT_POST_REQ TYPE SORTED TABLE OF ZEFA25_REQ_ID WITH UNIQUE KEY TABLE_LINE,
        LV_REQID    TYPE ZEFA25_REQ_ID.

  DATA: LV_APPROVER TYPE SYUNAME VALUE 'USDEV-027',
        LS_RETURN   TYPE BAPIRET2,
        LV_MSG      TYPE STRING,
        LV_COUNT    TYPE I,
        LV_FAILED   TYPE I.

  DATA: LV_CHECK_CR TYPE CHAR1,
        LV_EXIST_CR TYPE ZEFA25_REQ_ID.

  IF GV_ACTIVE_SAVE IS INITIAL.
    MESSAGE S050(ZCRP_MSG) DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  IF GV_UPLOAD_MODE = '2'.
    PERFORM LOAD_RESUBMIT.
  ENDIF.

  "=============================================================
  " 1️⃣ Gom thống kê theo REQ_ID
  "=============================================================
  CLEAR LT_REQ_AGG.

  LOOP AT GT_GEN INTO DATA(LS_GEN).
    READ TABLE LT_REQ_AGG INTO LS_REQ_AGG WITH KEY REQ_ID = LS_GEN-REQ_ID.
    IF SY-SUBRC <> 0.
      CLEAR LS_REQ_AGG.
      LS_REQ_AGG-REQ_ID = LS_GEN-REQ_ID.
    ENDIF.
    LS_REQ_AGG-TOT_GEN += 1.
    IF LS_GEN-STATUS = 'READY'.
      LS_REQ_AGG-RDY_GEN += 1.
    ENDIF.
    DELETE TABLE LT_REQ_AGG WITH TABLE KEY REQ_ID = LS_REQ_AGG-REQ_ID.
    INSERT LS_REQ_AGG INTO TABLE LT_REQ_AGG.
  ENDLOOP.

  LOOP AT GT_FI INTO DATA(LS_FI).
    READ TABLE LT_REQ_AGG INTO LS_REQ_AGG WITH KEY REQ_ID = LS_FI-REQ_ID.
    IF SY-SUBRC <> 0.
      CLEAR LS_REQ_AGG.
      LS_REQ_AGG-REQ_ID = LS_FI-REQ_ID.
    ENDIF.
    LS_REQ_AGG-TOT_FI += 1.
    IF LS_FI-STATUS = 'READY'.
      LS_REQ_AGG-RDY_FI += 1.
    ENDIF.
    DELETE TABLE LT_REQ_AGG WITH TABLE KEY REQ_ID = LS_REQ_AGG-REQ_ID.
    INSERT LS_REQ_AGG INTO TABLE LT_REQ_AGG.
  ENDLOOP.

  LOOP AT GT_SA INTO DATA(LS_SA).
    READ TABLE LT_REQ_AGG INTO LS_REQ_AGG WITH KEY REQ_ID = LS_SA-REQ_ID.
    IF SY-SUBRC <> 0.
      CLEAR LS_REQ_AGG.
      LS_REQ_AGG-REQ_ID = LS_SA-REQ_ID.
    ENDIF.
    LS_REQ_AGG-TOT_SA += 1.
    IF LS_SA-STATUS = 'READY'.
      LS_REQ_AGG-RDY_SA += 1.
    ENDIF.
    DELETE TABLE LT_REQ_AGG WITH TABLE KEY REQ_ID = LS_REQ_AGG-REQ_ID.
    INSERT LS_REQ_AGG INTO TABLE LT_REQ_AGG.
  ENDLOOP.

  LOOP AT GT_CR INTO DATA(LS_CR).
    READ TABLE LT_REQ_AGG INTO LS_REQ_AGG WITH KEY REQ_ID = LS_CR-REQ_ID.
    IF SY-SUBRC <> 0.
      CLEAR LS_REQ_AGG.
      LS_REQ_AGG-REQ_ID = LS_CR-REQ_ID.
    ENDIF.
    LS_REQ_AGG-TOT_CR += 1.
    IF LS_CR-STATUS = 'READY'.
      LS_REQ_AGG-RDY_CR += 1.
    ENDIF.
    DELETE TABLE LT_REQ_AGG WITH TABLE KEY REQ_ID = LS_REQ_AGG-REQ_ID.
    INSERT LS_REQ_AGG INTO TABLE LT_REQ_AGG.
  ENDLOOP.

  "=============================================================
  " 2️⃣ Lọc REQ_ID đủ điều kiện SUBMIT
  "=============================================================
  CLEAR LT_POST_REQ.
  LOOP AT LT_REQ_AGG INTO LS_REQ_AGG.
    IF     LS_REQ_AGG-TOT_GEN > 0 AND LS_REQ_AGG-TOT_FI > 0 AND LS_REQ_AGG-TOT_SA > 0
       AND LS_REQ_AGG-RDY_GEN = LS_REQ_AGG-TOT_GEN
       AND LS_REQ_AGG-RDY_FI  = LS_REQ_AGG-TOT_FI
       AND LS_REQ_AGG-RDY_SA  = LS_REQ_AGG-TOT_SA
       AND ( LS_REQ_AGG-TOT_CR = 0 OR LS_REQ_AGG-RDY_CR = LS_REQ_AGG-TOT_CR ).
      INSERT LS_REQ_AGG-REQ_ID INTO TABLE LT_POST_REQ.
    ENDIF.
  ENDLOOP.

  IF LT_POST_REQ IS INITIAL.
    PERFORM POPUP_INFO USING 'Info'
      'No REQ_ID meets the condition: all GEN/FI/SA are in READY status.'.
    RETURN.
  ENDIF.

  "=============================================================
  " 3️⃣ Duyệt từng REQ_ID đủ điều kiện: WF + update + log
  "=============================================================
  LOOP AT LT_POST_REQ INTO LV_REQID.
    CLEAR LS_RETURN.

    READ TABLE LT_REQ_AGG INTO LS_REQ_AGG WITH KEY REQ_ID = LV_REQID.
    IF SY-SUBRC = 0 AND LS_REQ_AGG-TOT_CR > 0.
      LV_CHECK_CR = 'X'.
    ELSE.
      LV_CHECK_CR = SPACE.
    ENDIF.

    TRY.
        SELECT SINGLE REQ_ID FROM ZCUST_BP_REQ_HDR
          WHERE REQ_ID = @LV_REQID
          INTO @DATA(LV_EXIST_HDR).

        IF SY-SUBRC = 0.
          UPDATE ZCUST_BP_REQ_HDR
            SET STATUS     = 'SUBMITTED',
                DECIDED_BY = @SY-UNAME
            WHERE REQ_ID   = @LV_REQID.
        ELSE.
          DATA(LS_HDR) = VALUE ZCUST_BP_REQ_HDR(
            REQ_ID        = LV_REQID
            REQ_TYPE      = 'MASS_UPLD'
            REQUESTER     = SY-UNAME
            SUBMITTED_ON  = SY-DATUM
            STATUS        = 'SUBMITTED'
            CREATED_BY    = SY-UNAME
            CREATED_AT    = SY-DATUM
          ).
          INSERT ZCUST_BP_REQ_HDR FROM @LS_HDR.
        ENDIF.

      CATCH CX_SY_OPEN_SQL_DB INTO DATA(LX_SQL).
        MESSAGE LX_SQL->GET_TEXT( ) TYPE 'I'.
        LV_FAILED += 1.
        CONTINUE.
    ENDTRY.

    "---------------------------------------------------------
    " 🔹 Log status change cho header
    "---------------------------------------------------------
    ZCL_FA25SAP07_LOGGER=>CHA_ADD_LOG(
      IV_REQID     = LV_REQID
      IV_ACTION    = 'SUBMIT'
      IV_TABNAME   = 'ZCUST_BP_REQ_HDR'
      IV_FIELDNAME = 'STATUS'
      IV_OLD_VALUE = 'READY'
      IV_NEW_VALUE = 'SUBMITTED'
      IV_MESSAGE   = |Header status changed to SUBMITTED by { SY-UNAME }|
      IV_COMMIT    = ABAP_FALSE ).

    "---------------------------------------------------------
    " 🔹 Trigger workflow event
    "---------------------------------------------------------
    ZCL_CRP_WF_LEAD_OBJ=>RAISE_EVENT_CREATED(
      EXPORTING
        IV_REQUEST_ID = LV_REQID
*        IV_APPROVER   = LV_APPROVER
*        iv_has_credit = lv_check_cr
      IMPORTING
        ES_RETURN     = LS_RETURN ).

    IF LS_RETURN-TYPE = 'E'.
      LV_FAILED += 1.
      CONTINUE.
    ENDIF.

    "---------------------------------------------------------
    " 🔹 Update 3 staging (READY -> SUBMITTED)
    "---------------------------------------------------------
    UPDATE ZCUST_BP_STG_GEN SET STATUS = 'SUBMITTED'
      WHERE REQ_ID = @LV_REQID AND STATUS = 'READY'.
    UPDATE ZCUST_BP_STG_FI  SET STATUS = 'SUBMITTED'
      WHERE REQ_ID = @LV_REQID AND STATUS = 'READY'.
    UPDATE ZCUST_BP_STG_SA  SET STATUS = 'SUBMITTED'
      WHERE REQ_ID = @LV_REQID AND STATUS = 'READY'.

    "---------------------------------------------------------
    " 🔹 Log status change cho từng staging
    "---------------------------------------------------------
    ZCL_FA25SAP07_LOGGER=>CHA_ADD_LOG(
      IV_REQID     = LV_REQID
      IV_ACTION    = 'SUBMIT'
      IV_TABNAME   = 'ZCUST_BP_STG_GEN'
      IV_FIELDNAME = 'STATUS'
      IV_OLD_VALUE = 'READY'
      IV_NEW_VALUE = 'SUBMITTED'
      IV_MESSAGE   = |General data SUBMITTED by { SY-UNAME }|
      IV_COMMIT    = ABAP_FALSE ).

    ZCL_FA25SAP07_LOGGER=>CHA_ADD_LOG(
      IV_REQID     = LV_REQID
      IV_ACTION    = 'SUBMIT'
      IV_TABNAME   = 'ZCUST_BP_STG_FI'
      IV_FIELDNAME = 'STATUS'
      IV_OLD_VALUE = 'READY'
      IV_NEW_VALUE = 'SUBMITTED'
      IV_MESSAGE   = |FI data SUBMITTED by { SY-UNAME }|
      IV_COMMIT    = ABAP_FALSE ).

    ZCL_FA25SAP07_LOGGER=>CHA_ADD_LOG(
      IV_REQID     = LV_REQID
      IV_ACTION    = 'SUBMIT'
      IV_TABNAME   = 'ZCUST_BP_STG_SA'
      IV_FIELDNAME = 'STATUS'
      IV_OLD_VALUE = 'READY'
      IV_NEW_VALUE = 'SUBMITTED'
      IV_MESSAGE   = |Sales area data SUBMITTED by { SY-UNAME }|
      IV_COMMIT    = ABAP_FALSE ).

    "-----------------------------------------------------
    " 🆕 CR – Update Credit staging if exists
    "   - Only flip READY -> SUBMITTED
    "   - If some CR lines are not READY, do not block;
    "     write a warning log for traceability.
    "-----------------------------------------------------
    IF LS_REQ_AGG-TOT_CR > 0.
      DATA(LV_CR_BEFORE) = LS_REQ_AGG-RDY_CR.

      UPDATE ZCUST_BP_STG_CR SET STATUS = 'SUBMITTED'
        WHERE REQ_ID = @LV_REQID AND STATUS = 'READY'.

      "Log CR posting
      ZCL_FA25SAP07_LOGGER=>CHA_ADD_LOG(
        IV_REQID     = LV_REQID
        IV_ACTION    = 'SUBMIT'
        IV_TABNAME   = 'ZCUST_BP_STG_CR'
        IV_FIELDNAME = 'STATUS'
        IV_OLD_VALUE = 'READY'
        IV_NEW_VALUE = 'SUBMITTED'
        IV_MESSAGE   = |Credit data SUBMITTED by { SY-UNAME } (READY lines only).|
        IV_COMMIT    = ABAP_FALSE ).

      "Warn if not all CR lines were READY
      IF LS_REQ_AGG-RDY_CR < LS_REQ_AGG-TOT_CR.
        ZCL_FA25SAP07_LOGGER=>CHA_ADD_LOG(
          IV_REQID     = LV_REQID
          IV_ACTION    = 'WARN'
          IV_TABNAME   = 'ZCUST_BP_STG_CR'
          IV_FIELDNAME = 'STATUS'
          IV_OLD_VALUE = 'MIXED'
          IV_NEW_VALUE = 'PARTIAL_POST'
          IV_MESSAGE   = |CR exists but not all lines READY ({ LS_REQ_AGG-RDY_CR }/{ LS_REQ_AGG-TOT_CR }). Non-READY CR lines were skipped.|
          IV_COMMIT    = ABAP_FALSE ).
      ENDIF.
    ENDIF.


    COMMIT WORK AND WAIT.
    WAIT UP TO 1 SECONDS.
    LV_COUNT += 1.
  ENDLOOP.

  "=============================================================
  " 4️⃣ Refresh lại ALV
  "=============================================================
  LOOP AT LT_POST_REQ INTO LV_REQID.
    DELETE GT_GEN      WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_GEN_ALV  WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_FI       WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_FI_ALV   WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_SA       WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_SA_ALV   WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_CR       WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
    DELETE GT_CR_ALV   WHERE REQ_ID = LV_REQID AND STATUS = 'READY'.
  ENDLOOP.

  IF GO_ALV_GEN IS BOUND.
    GO_ALV_GEN->REFRESH_TABLE_DISPLAY( ).
  ENDIF.
  IF GO_ALV_FI IS BOUND.
    GO_ALV_FI->REFRESH_TABLE_DISPLAY( ).
  ENDIF.
  IF GO_ALV_SA IS BOUND.
    GO_ALV_SA->REFRESH_TABLE_DISPLAY( ).
  ENDIF.
  IF GO_ALV_CR IS BOUND.
    GO_ALV_CR->REFRESH_TABLE_DISPLAY( ).
  ENDIF.

  "=============================================================
  " 5️⃣ Popup kết quả
  "=============================================================
  IF LV_FAILED > 0.
    LV_MSG = |Successfully SUBMITTED { LV_COUNT } REQ_ID, { LV_FAILED } failed.| .
    PERFORM POPUP_INFO USING 'SUBMIT Partial Success' LV_MSG.
  ELSE.
    DATA(LV_REQ_LIST) = ''.
    LOOP AT LT_POST_REQ INTO LV_REQID.
      IF LV_REQ_LIST IS INITIAL.
        LV_REQ_LIST = LV_REQID.
      ELSE.
        LV_REQ_LIST = LV_REQ_LIST && ',' && LV_REQID.
      ENDIF.
    ENDLOOP.

    LV_MSG = |Posted { LV_COUNT } REQ_ID: { LV_REQ_LIST }.|
           && |CR posted only for READY rows.|.
    PERFORM POPUP_INFO USING 'Done' LV_MSG.
  ENDIF.
ENDFORM.
*---------------------------------------------------------------------*
*  FORM LOAD_RESUBMIT
*---------------------------------------------------------------------*
FORM LOAD_RESUBMIT .

  DATA: LT_REQ TYPE SORTED TABLE OF ZEFA25_REQ_ID WITH UNIQUE KEY TABLE_LINE.

  "===============================================
  " 1️⃣ Gom tất cả REQ_ID đang có trên ALV
  "===============================================
  LOOP AT GT_GEN INTO DATA(LS_GEN). INSERT LS_GEN-REQ_ID INTO TABLE LT_REQ. ENDLOOP.
  LOOP AT GT_FI  INTO DATA(LS_FI). INSERT LS_FI-REQ_ID INTO TABLE LT_REQ. ENDLOOP.
  LOOP AT GT_SA  INTO DATA(LS_SA). INSERT LS_SA-REQ_ID INTO TABLE LT_REQ. ENDLOOP.
  LOOP AT GT_CR  INTO DATA(LS_CR). INSERT LS_CR-REQ_ID INTO TABLE LT_REQ. ENDLOOP.

  IF LT_REQ IS INITIAL.
    RETURN. "Không có gì để bổ sung
  ENDIF.

  "===============================================
  " 2️⃣ Lấy đầy đủ GEN/FI/SA/CR từ Z-staging
  "===============================================
  DATA: LT_DB_GEN TYPE TABLE OF ZCUST_BP_STG_GEN,
        LT_DB_FI  TYPE TABLE OF ZCUST_BP_STG_FI,
        LT_DB_SA  TYPE TABLE OF ZCUST_BP_STG_SA,
        LT_DB_CR  TYPE TABLE OF ZCUST_BP_STG_CR.

  SELECT * FROM ZCUST_BP_STG_GEN INTO TABLE @LT_DB_GEN
    FOR ALL ENTRIES IN @LT_REQ
    WHERE REQ_ID = @LT_REQ-TABLE_LINE.

  SELECT * FROM ZCUST_BP_STG_FI INTO TABLE @LT_DB_FI
    FOR ALL ENTRIES IN @LT_REQ
    WHERE REQ_ID = @LT_REQ-TABLE_LINE.

  SELECT * FROM ZCUST_BP_STG_SA INTO TABLE @LT_DB_SA
    FOR ALL ENTRIES IN @LT_REQ
    WHERE REQ_ID = @LT_REQ-TABLE_LINE.

  SELECT * FROM ZCUST_BP_STG_CR INTO TABLE @LT_DB_CR
    FOR ALL ENTRIES IN @LT_REQ
    WHERE REQ_ID = @LT_REQ-TABLE_LINE.

  "===============================================
  " 3️⃣ Merge: chỉ append REQ_ID chưa có trong GT_*
  "     (giả định 1 REQ_ID = 1 khách hàng / 1 record)
  "===============================================
  FIELD-SYMBOLS: <FS_GEN> TYPE ZCUST_BP_STG_GEN,
                 <FS_FI>  TYPE ZCUST_BP_STG_FI,
                 <FS_SA>  TYPE ZCUST_BP_STG_SA,
                 <FS_CR>  TYPE ZCUST_BP_STG_CR.

  LOOP AT LT_DB_GEN INTO DATA(LG).
    READ TABLE GT_GEN ASSIGNING <FS_GEN> WITH KEY REQ_ID = LG-REQ_ID.
    IF SY-SUBRC <> 0.
      APPEND LG TO GT_GEN.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_DB_FI INTO DATA(LF).
    READ TABLE GT_FI ASSIGNING <FS_FI> WITH KEY REQ_ID = LF-REQ_ID.
    IF SY-SUBRC <> 0.
      APPEND LF TO GT_FI.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_DB_SA INTO DATA(LS).
    READ TABLE GT_SA ASSIGNING <FS_SA> WITH KEY REQ_ID = LS-REQ_ID.
    IF SY-SUBRC <> 0.
      APPEND LS TO GT_SA.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_DB_CR INTO DATA(LC).
    READ TABLE GT_CR ASSIGNING <FS_CR> WITH KEY REQ_ID = LC-REQ_ID.
    IF SY-SUBRC <> 0.
      APPEND LC TO GT_CR.
    ENDIF.
  ENDLOOP.

ENDFORM.
*--------------------------------------------------------------------*
* Form EXPORT_ERROR_DATA (Final Version – Dynamic by Upload Mode)
*--------------------------------------------------------------------*
FORM EXPORT_ERROR_DATA .

  DATA: LT_ERR_ALL TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_GEN TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_FI  TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_SA  TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_CR  TYPE TABLE OF ZCUST_BP_STG_ERR.

  DATA: LT_REQ_ALL TYPE SORTED TABLE OF ZEFA25_REQ_ID WITH UNIQUE KEY TABLE_LINE,
        LV_USER    TYPE SYUNAME,
        LV_MSG     TYPE STRING.

  LV_USER = SY-UNAME.

  "==============================================================
  " 1️⃣ Lấy Error theo đúng chế độ Upload
  "==============================================================
  CASE GV_UPLOAD_MODE.

      "------------------------------------------------------------
      " Upload New (1) và Resubmit (2)
      " -> Chỉ export lỗi của những REQ_ID đang có trên ALV
      "------------------------------------------------------------
    WHEN '1' OR '2'.

      " Gom tất cả REQ_ID từ 4 staging tables đang active
      LOOP AT GT_GEN INTO DATA(LS_GE). INSERT LS_GE-REQ_ID INTO TABLE LT_REQ_ALL. ENDLOOP.
      LOOP AT GT_FI  INTO DATA(LS_FI). INSERT LS_FI-REQ_ID INTO TABLE LT_REQ_ALL. ENDLOOP.
      LOOP AT GT_SA  INTO DATA(LS_SA). INSERT LS_SA-REQ_ID INTO TABLE LT_REQ_ALL. ENDLOOP.
      LOOP AT GT_CR  INTO DATA(LS_CR). INSERT LS_CR-REQ_ID INTO TABLE LT_REQ_ALL. ENDLOOP.

      IF LT_REQ_ALL IS INITIAL.
        PERFORM POPUP_INFO USING 'Export Error' 'Không có REQ_ID nào trong ALV để export lỗi.'.
        RETURN.
      ENDIF.

      " Lấy lỗi đúng theo REQ_ID active
      SELECT *
        FROM ZCUST_BP_STG_ERR
        INTO TABLE @LT_ERR_ALL
        FOR ALL ENTRIES IN @LT_REQ_ALL
        WHERE REQ_ID = @LT_REQ_ALL-TABLE_LINE.

      "------------------------------------------------------------
      " Your Record (3)
      " -> Export tất cả lỗi của user
      "------------------------------------------------------------
    WHEN '3'.

      SELECT *
        FROM ZCUST_BP_STG_ERR
        INTO TABLE @LT_ERR_ALL
        WHERE CREATED_BY = @LV_USER
          AND STATUS     = 'UNFIXED'.

      IF LT_ERR_ALL IS INITIAL.
        SELECT *
          FROM ZCUST_BP_STG_ERR
          INTO TABLE @LT_ERR_ALL
          WHERE CREATED_BY = @LV_USER.
      ENDIF.

      "------------------------------------------------------------
      " Unknown mode → báo lỗi
      "------------------------------------------------------------
    WHEN OTHERS.
      PERFORM POPUP_INFO USING 'Export Error' 'Không xác định được chế độ upload.'.
      RETURN.

  ENDCASE.

  IF LT_ERR_ALL IS INITIAL.
    PERFORM POPUP_INFO USING 'Export Error' 'Không tìm thấy lỗi để export.'.
    RETURN.
  ENDIF.

  "==============================================================
  " 2️⃣ Chia lỗi theo bảng GEN/FI/SA/CR
  "==============================================================
  DATA: LT_REQ_GEN TYPE TABLE OF ZEFA25_REQ_ID,
        LT_REQ_FI  TYPE TABLE OF ZEFA25_REQ_ID,
        LT_REQ_SA  TYPE TABLE OF ZEFA25_REQ_ID,
        LT_REQ_CR  TYPE TABLE OF ZEFA25_REQ_ID.

  LOOP AT LT_ERR_ALL INTO DATA(LS_ERR).
    CASE LS_ERR-TABLE_NAME.
      WHEN 'GEN'.
        APPEND LS_ERR TO LT_ERR_GEN.
        APPEND LS_ERR-REQ_ID TO LT_REQ_GEN.
      WHEN 'FI'.
        APPEND LS_ERR TO LT_ERR_FI.
        APPEND LS_ERR-REQ_ID TO LT_REQ_FI.
      WHEN 'SA'.
        APPEND LS_ERR TO LT_ERR_SA.
        APPEND LS_ERR-REQ_ID TO LT_REQ_SA.
      WHEN 'CR'.
        APPEND LS_ERR TO LT_ERR_CR.
        APPEND LS_ERR-REQ_ID TO LT_REQ_CR.
    ENDCASE.
  ENDLOOP.

  SORT LT_REQ_GEN. DELETE ADJACENT DUPLICATES FROM LT_REQ_GEN.
  SORT LT_REQ_FI.  DELETE ADJACENT DUPLICATES FROM LT_REQ_FI.
  SORT LT_REQ_SA.  DELETE ADJACENT DUPLICATES FROM LT_REQ_SA.
  SORT LT_REQ_CR.  DELETE ADJACENT DUPLICATES FROM LT_REQ_CR.

  "==============================================================
  " 3️⃣ Lấy dữ liệu staging theo lỗi
  "==============================================================
  DATA: LT_GEN TYPE TABLE OF ZCUST_BP_STG_GEN,
        LT_FI  TYPE TABLE OF ZCUST_BP_STG_FI,
        LT_SA  TYPE TABLE OF ZCUST_BP_STG_SA,
        LT_CR  TYPE TABLE OF ZCUST_BP_STG_CR.

  IF LT_REQ_GEN IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_GEN
      INTO TABLE @LT_GEN
      FOR ALL ENTRIES IN @LT_REQ_GEN
      WHERE REQ_ID = @LT_REQ_GEN-TABLE_LINE.
  ENDIF.

  IF LT_REQ_FI IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_FI
      INTO TABLE @LT_FI
      FOR ALL ENTRIES IN @LT_REQ_FI
      WHERE REQ_ID = @LT_REQ_FI-TABLE_LINE.
  ENDIF.

  IF LT_REQ_SA IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_SA
      INTO TABLE @LT_SA
      FOR ALL ENTRIES IN @LT_REQ_SA
      WHERE REQ_ID = @LT_REQ_SA-TABLE_LINE.
  ENDIF.

  IF LT_REQ_CR IS NOT INITIAL.
    SELECT * FROM ZCUST_BP_STG_CR
      INTO TABLE @LT_CR
      FOR ALL ENTRIES IN @LT_REQ_CR
      WHERE REQ_ID = @LT_REQ_CR-TABLE_LINE.
  ENDIF.

  "==============================================================
  " 4️⃣ Tạo workbook Excel + Summary + Chi tiết lỗi
  "==============================================================
  DATA: LO_EXCEL       TYPE REF TO ZCL_EXCEL,
        LO_WRITER      TYPE REF TO ZCL_EXCEL_WRITER_2007,
        LV_PATH        TYPE STRING,
        LV_FULL        TYPE STRING,
        LV_FILE        TYPE STRING,
        LV_USER_ACTION TYPE I,
        LV_XSTR        TYPE XSTRING,
        LT_BIN         TYPE SOLIX_TAB,
        LV_SIZE        TYPE I.

  CREATE OBJECT LO_EXCEL.

  PERFORM ADD_SUMMARY_SHEET USING LO_EXCEL LT_ERR_ALL.
  PERFORM ADD_ERROR_SHEET   USING LO_EXCEL 'GEN Errors' LT_GEN LT_ERR_GEN.
  PERFORM ADD_ERROR_SHEET   USING LO_EXCEL 'FI Errors'  LT_FI  LT_ERR_FI.
  PERFORM ADD_ERROR_SHEET   USING LO_EXCEL 'SA Errors'  LT_SA  LT_ERR_SA.
  PERFORM ADD_ERROR_SHEET   USING LO_EXCEL 'CR Errors'  LT_CR  LT_ERR_CR.

  "==============================================================
  " 5️⃣ Lưu file
  "==============================================================
  CREATE OBJECT LO_WRITER.
  DATA(LV_DATE)   = |{ SY-DATUM+0(4) }-{ SY-DATUM+4(2) }-{ SY-DATUM+6(2) }|.
  DATA(FILENAME) = |BP_Error_FixPack.{ LV_DATE }.xlsx| .
  CALL FUNCTION 'GUI_FILE_SAVE_DIALOG'
    EXPORTING
      DEFAULT_EXTENSION = 'xlsx'
      DEFAULT_FILE_NAME = FILENAME
    IMPORTING
      FILENAME          = LV_FILE
      PATH              = LV_PATH
      FULLPATH          = LV_FULL
      USER_ACTION       = LV_USER_ACTION.

  IF LV_FULL IS INITIAL.
    PERFORM POPUP_INFO USING 'Cancelled' 'User cancelled export.'.
    RETURN.
  ENDIF.

  LV_XSTR = LO_WRITER->ZIF_EXCEL_WRITER~WRITE_FILE( LO_EXCEL ).

  CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
    EXPORTING
      BUFFER        = LV_XSTR
    IMPORTING
      OUTPUT_LENGTH = LV_SIZE
    TABLES
      BINARY_TAB    = LT_BIN.

  CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD(
    EXPORTING FILENAME     = LV_FULL
              FILETYPE     = 'BIN'
              BIN_FILESIZE = LV_SIZE
    CHANGING  DATA_TAB     = LT_BIN ).

  CONCATENATE 'File exported successfully:' LV_FULL INTO LV_MSG SEPARATED BY SPACE.
  PERFORM POPUP_INFO USING 'Done' LV_MSG.

ENDFORM.
*--------------------------------------------------------------------*
* FORM LOAD_USER_RECORD
*--------------------------------------------------------------------*
* Load lại các record của user hiện tại (READY / ERROR)
* từ 3 bảng staging: GEN, FI, SA
*--------------------------------------------------------------------*
FORM LOAD_USER_RECORD .

  CLEAR: GT_GEN, GT_FI, GT_SA, GT_CR.

*--------------------------------------------------------------------*
* 1️⃣ Đọc dữ liệu từ 3 bảng staging
*--------------------------------------------------------------------*
  SELECT *
    FROM ZCUST_BP_STG_GEN
    INTO TABLE @GT_GEN
    WHERE CREATED_BY = @SY-UNAME
      AND STATUS IN ('READY', 'ERROR').

  SELECT *
    FROM ZCUST_BP_STG_FI
    INTO TABLE @GT_FI
    WHERE CREATED_BY = @SY-UNAME
      AND STATUS IN ('READY', 'ERROR').

  SELECT *
    FROM ZCUST_BP_STG_SA
    INTO TABLE @GT_SA
    WHERE CREATED_BY = @SY-UNAME
      AND STATUS IN ('READY', 'ERROR').

  SELECT *
    FROM ZCUST_BP_STG_CR
    INTO TABLE @GT_CR
    WHERE CREATED_BY = @SY-UNAME
      AND STATUS IN ('READY', 'ERROR').

*--------------------------------------------------------------------*
* 2️⃣ Nếu không có dữ liệu -> thông báo và thoát
*--------------------------------------------------------------------*
  IF GT_GEN IS INITIAL AND GT_FI IS INITIAL AND GT_SA IS INITIAL AND GT_CR IS INITIAL.
    PERFORM POPUP_INFO USING 'No Data Found'
                            'You have no READY or ERROR records.'.
    RETURN.
  ENDIF.

*--------------------------------------------------------------------*
* 3️⃣ Hiển thị lên screen 0200 (giống Upload)
*--------------------------------------------------------------------*
  GV_UPLOAD_MODE = '3'.
  GV_ACTIVE_VIEW = 'G'.
  GV_ROW_MODE = ABAP_FALSE.

  CALL SCREEN 0200.

ENDFORM.
*-----------------------------------------------------------------------SINGLE REQUEST-----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Form F4_SALES_ORG
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F4_SALES_ORG .
  DATA: LT_VKORG TYPE TABLE OF TVKOT,
        LS_VKORG TYPE TVKOT.

  " Lấy Sales Org theo Company Code đã nhập
  SELECT *
    FROM TVKOT
    INTO TABLE @LT_VKORG
    WHERE SPRAS = @SY-LANGU
      AND VKORG IN ( SELECT VKORG FROM TVKO WHERE BUKRS = @GV_COMPANY_CODE ).

  IF SY-SUBRC <> 0.
    MESSAGE S051(ZCRP_MSG) DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD    = 'VKORG'
      DYNPPROG    = SY-REPID
      DYNPNR      = SY-DYNNR
      DYNPROFIELD = 'GV_SALES_ORG'
      VALUE_ORG   = 'S'
    TABLES
      VALUE_TAB   = LT_VKORG
    EXCEPTIONS
      OTHERS      = 1.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SETUP_LISTBOX
*&---------------------------------------------------------------------*
*& List box for status
*&---------------------------------------------------------------------*
FORM SETUP_LISTBOX .

  DATA: LT_VALUES_RT TYPE VRM_VALUES,
        LT_VALUES    TYPE VRM_VALUES,
        LT_VALUES_TP TYPE VRM_VALUES.

  LT_VALUES_RT = VALUE VRM_VALUES( ( KEY = 'SINGLE' )
                                   (  KEY = 'MASS_UPLD' ) ).

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GV_REQ_TYPE'
      VALUES          = LT_VALUES_RT
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.


  LT_VALUES = VALUE VRM_VALUES( ( KEY = 'SUBMITTED' )
                                ( KEY = 'APPROVED' )
                                ( KEY = 'REJECTED' )
                                ( KEY = 'REWORK' )
                                ( KEY = 'RESUBMIT') ).

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GV_STATUS'
      VALUES          = LT_VALUES
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.

  LT_VALUES_TP = VALUE VRM_VALUES( ( KEY = '1' TEXT = 'Person' )
                                   ( KEY = '2' TEXT = 'Organization' )
                                   ( KEY = '3' TEXT = 'Group' ) ).

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GV_CUSTOMER_TYPE'
      VALUES          = LT_VALUES_TP
    EXCEPTIONS
      ID_ILLEGAL_NAME = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SUBMIT_REQUEST
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM SUBMIT_REQUEST .
  PERFORM GENERATE_REQUEST_ID.
  PERFORM SAVE_SINGLE_BP.
*  PERFORM TRIGGER_WORKFLOW.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form generate_request_id
*&---------------------------------------------------------------------*
*& Generate REQID for Single Request
*&---------------------------------------------------------------------*
FORM GENERATE_REQUEST_ID .
  DATA: LV_MAX_REQID TYPE ZCUST_BP_REQ_HDR-REQ_ID,
        LV_NUM_PART  TYPE I,
        LV_NEW_NUM   TYPE CHAR9,
        LV_NEW_REQID TYPE ZCUST_BP_REQ_HDR-REQ_ID.

  SELECT MAX( REQ_ID )
    INTO LV_MAX_REQID
    FROM ZCUST_BP_STG_GEN.

  IF LV_MAX_REQID IS INITIAL.
    LV_NEW_REQID = 'REQ000000001'.
  ELSE.
    LV_NUM_PART = LV_MAX_REQID+3(9).
    LV_NEW_NUM = LV_NUM_PART + 1.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        INPUT  = lv_new_NUM
      IMPORTING
        OUTPUT = lv_new_NUM.

    CONCATENATE 'REQ' LV_NEW_NUM INTO LV_NEW_REQID.
  ENDIF.

  GS_REQ_HDR-REQ_ID = LV_NEW_REQID.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form SAVE_SINGLE_BP
*&---------------------------------------------------------------------*
*& Save data into ztable for single request
*&---------------------------------------------------------------------*
FORM SAVE_SINGLE_BP .
  DATA: LV_APPROVER TYPE SYUNAME VALUE 'USDEV-027'.   " TODO: đọc từ config/role
*        LS_RETURN   TYPE BAPIRET2,
*        LV_FAILED   TYPE I.

*  Request header data
  GS_REQ_HDR-MANDT = SY-MANDT.
  GS_REQ_HDR-REQ_TYPE = 'SINGLE'.
  GS_REQ_HDR-REQUESTER = SY-UNAME.
  GS_REQ_HDR-SUBMITTED_ON = SY-DATUM.
  GS_REQ_HDR-STATUS   = 'SUBMITTED'.
  GS_REQ_HDR-CREATED_BY    = SY-UNAME.
  GS_REQ_HDR-CREATED_AT    = SY-DATUM.
*  General data
  GS_GEN-MANDT = SY-MANDT.
  GS_GEN-REQ_ID = GS_REQ_HDR-REQ_ID.
  CASE GS_GEN-BP_TYPE.
    WHEN '1'.
      GS_GEN-FIRST_NAME = GV_NAME1.
      GS_GEN-LAST_NAME  = GV_NAME2.
    WHEN OTHERS.
      GS_GEN-NAME1 = GV_NAME1.
      GS_GEN-NAME2 = GV_NAME2.
  ENDCASE.
  GS_GEN-CREATED_BY = GS_REQ_HDR-CREATED_BY.
  GS_GEN-CREATED_AT = GS_REQ_HDR-CREATED_AT.
*  FI data
  GS_FI-MANDT   = SY-MANDT.
  GS_FI-REQ_ID  = GS_REQ_HDR-REQ_ID.
  GS_FI-CREATED_BY = GS_REQ_HDR-CREATED_BY.
  GS_FI-CREATED_AT = GS_REQ_HDR-CREATED_AT.
*  SA data
  GS_SA-MANDT   = SY-MANDT.
  GS_SA-REQ_ID  = GS_REQ_HDR-REQ_ID.
  GS_SA-CREATED_BY = GS_REQ_HDR-CREATED_BY.
  GS_SA-CREATED_AT = GS_REQ_HDR-CREATED_AT.
*  Tax data
  REFRESH GT_TAX.

  LOOP AT GT_OUTPUT_TAX INTO GS_OUTPUT_TAX.
    CLEAR GS_TAX.
    MOVE-CORRESPONDING GS_OUTPUT_TAX TO GS_TAX.  " copy các field trùng tên
    GS_TAX-ALAND = GS_OUTPUT_TAX-ALAND.
    GS_TAX-MANDT  = SY-MANDT.
    GS_TAX-REQ_ID = GS_REQ_HDR-REQ_ID.
    GS_TAX-CREATED_BY = GS_REQ_HDR-CREATED_BY.
    GS_TAX-CREATED_AT = GS_REQ_HDR-CREATED_AT.
    APPEND GS_TAX TO GT_TAX.
  ENDLOOP.

*  Credit data
  GS_CR-MANDT = SY-MANDT.
  GS_CR-REQ_ID = GS_REQ_HDR-REQ_ID.
  GS_CR-CREATED_BY = GS_REQ_HDR-CREATED_BY.
  GS_CR-CREATED_AT = GS_REQ_HDR-CREATED_AT.

  INSERT ZCUST_BP_REQ_HDR FROM GS_REQ_HDR.
  INSERT ZCUST_BP_STG_GEN FROM GS_GEN.
  INSERT ZCUST_BP_STG_FI  FROM GS_FI.
  INSERT ZCUST_BP_STG_SA  FROM GS_SA.
  INSERT ZCUST_BP_STG_CR  FROM GS_CR.

  LOOP AT GT_TAX ASSIGNING FIELD-SYMBOL(<FS_TAX>).
    INSERT ZCUST_BP_STG_TAX FROM <FS_TAX>.
  ENDLOOP.

*  IF SY-SUBRC = 0.
*    COMMIT WORK AND WAIT.
*    MESSAGE S003(ZCRP_MSG) WITH GS_REQ_HDR-REQ_ID.
*  ELSE.
*    ROLLBACK WORK.
*    MESSAGE E004(ZCRP_MSG).
*  ENDIF.

  TRY.
      ZCL_CRP_WF_LEAD_OBJ=>RAISE_EVENT_CREATED(
        EXPORTING
          IV_REQUEST_ID = GS_REQ_HDR-REQ_ID
*          IV_APPROVER   = LV_APPROVER
        IMPORTING
          ES_RETURN     = DATA(LS_RETURN)
      ).

      IF LS_RETURN-TYPE = 'E' OR LS_RETURN-TYPE = 'A'.
        MESSAGE E024(ZCRP_MSG) WITH LS_RETURN-MESSAGE.
      ELSE.
        COMMIT WORK.
        GD_SCREEN_MODE = GC_MODE_DISPLAY.
        MESSAGE S023(ZCRP_MSG) WITH GS_REQ_HDR-REQ_ID .
      ENDIF.
    CATCH CX_STATIC_CHECK CX_SY_DYN_CALL_ILLEGAL_METHOD.
*      MESSAGE 'Lỗi nghiêm trọng: Class hoặc Method `zz_cust_workflow_crp=>raise_event_created` không tìm thấy.' TYPE 'E'.
      ROLLBACK WORK.
  ENDTRY.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form TRIGGER_WORKFLOW
*&---------------------------------------------------------------------*
*& TRICKGER WORKFLOW
*&---------------------------------------------------------------------*
*FORM TRIGGER_WORKFLOW .
*  DATA: LV_APPROVER TYPE SYUNAME VALUE 'USDEV-027',   " TODO: đọc từ config/role
*        LS_RETURN   TYPE BAPIRET2,
*        LV_FAILED   TYPE I.
*  ZCL_CRP_WF_LEAD_OBJ=>RAISE_EVENT_CREATED(
*        EXPORTING
*          IV_REQUEST_ID = GS_REQ_HDR-REQ_ID
*          IV_APPROVER   = LV_APPROVER
*        IMPORTING
*          ES_RETURN     = LS_RETURN ).
*
*  IF LS_RETURN-TYPE = 'E' OR ls_return-type = 'A'.
*
*  ENDIF.
*ENDFORM.
*&---------------------------------------------------------------------*
*& Form f4_sales_organization
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> FIELD_VKORG
*&      --> FIELD_VTWEG
*&      --> FIELD_SPART
*&---------------------------------------------------------------------*
FORM F4_SALES_ORGANIZATION  USING    I_FIELD_VKORG
                                     I_FIELD_VTWEG
                                     I_FIELD_SPART.

  TYPES: BEGIN OF TY_SALES_DATA,
           VKORG     TYPE VKORG,           " Sales Org
           VKORG_TXT TYPE TVKOT-VTEXT,
           VTWEG     TYPE VTWEG,           " Distribution Channel
           VTWEG_TXT TYPE TVTWT-VTEXT,
           SPART     TYPE SPART,           " Division
           SPART_TXT TYPE TSPAT-VTEXT,
         END OF TY_SALES_DATA.

  DATA: LT_SALES_DATA TYPE TABLE OF TY_SALES_DATA,
        LT_DYNP_FIELD TYPE TABLE OF DSELC,
        LT_RETURN_TAB LIKE DDSHRETVAL OCCURS 0 WITH HEADER LINE,
        LS_DYNP_FIELD LIKE LINE OF LT_DYNP_FIELD.

  SELECT A~VKORG,
         B~VTEXT AS VKORG_TXT,
         A~VTWEG,
         C~VTEXT AS VTWEG_TXT,
         A~SPART,
         D~VTEXT AS SPART_TXT
    FROM ZCRP_WF_APPR AS A
    LEFT JOIN TVKOT AS B ON B~VKORG = A~VKORG AND B~SPRAS = @SY-LANGU
    LEFT JOIN TVTWT AS C ON C~VTWEG = A~VTWEG AND C~SPRAS = @SY-LANGU
    LEFT JOIN TSPAT AS D ON D~SPART = A~SPART AND D~SPRAS = @SY-LANGU
    INTO TABLE @LT_SALES_DATA.

  LS_DYNP_FIELD-FLDNAME = 'F0003'.
  LS_DYNP_FIELD-DYFLDNAME = I_FIELD_VTWEG.
  APPEND LS_DYNP_FIELD TO LT_DYNP_FIELD.
  LS_DYNP_FIELD-FLDNAME = 'F0005'.
  LS_DYNP_FIELD-DYFLDNAME = I_FIELD_SPART.
  APPEND LS_DYNP_FIELD TO LT_DYNP_FIELD.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD        = 'VKORG'
      DYNPPROG        = SY-REPID
      DYNPNR          = SY-DYNNR
      DYNPROFIELD     = I_FIELD_VKORG
      VALUE_ORG       = 'S'
    TABLES
      VALUE_TAB       = LT_SALES_DATA
      RETURN_TAB      = LT_RETURN_TAB
      DYNPFLD_MAPPING = LT_DYNP_FIELD
    EXCEPTIONS
      OTHERS          = 0.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f4_distribution
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM F4_DISTRIBUTION  USING    I_FIELD_VKORG
                               I_FIELD_VTWEG
                               I_FIELD_SPART.
  TYPES: BEGIN OF TY_SALES_DATA,
           VKORG     TYPE VKORG,           " Sales Org
           VKORG_TXT TYPE TVKOT-VTEXT,
           VTWEG     TYPE VTWEG,           " Distribution Channel
           VTWEG_TXT TYPE TVTWT-VTEXT,
           SPART     TYPE SPART,           " Division
           SPART_TXT TYPE TSPAT-VTEXT,
         END OF TY_SALES_DATA.

  DATA: LT_SALES_DATA TYPE TABLE OF TY_SALES_DATA,
        LT_DYNP_FIELD TYPE TABLE OF DSELC,
        LT_RETURN_TAB LIKE DDSHRETVAL OCCURS 0 WITH HEADER LINE,
        LS_DYNP_FIELD LIKE LINE OF LT_DYNP_FIELD.

  DATA: LT_DYNPFIELDS TYPE TABLE OF DYNPREAD,
        LS_DYNPFIELD  TYPE DYNPREAD,
        LV_SALES_ORG  TYPE VKORG.

  " Đọc giá trị country trực tiếp từ screen
  LS_DYNPFIELD-FIELDNAME = 'GS_SA-VKORG'.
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
  LV_SALES_ORG = LS_DYNPFIELD-FIELDVALUE.

  SELECT A~VKORG,
       B~VTEXT AS VKORG_TXT,
       A~VTWEG,
       C~VTEXT AS VTWEG_TXT,
       A~SPART,
       D~VTEXT AS SPART_TXT
  FROM ZCRP_WF_APPR AS A
  LEFT JOIN TVKOT AS B ON B~VKORG = A~VKORG AND B~SPRAS = @SY-LANGU
  LEFT JOIN TVTWT AS C ON C~VTWEG = A~VTWEG AND C~SPRAS = @SY-LANGU
  LEFT JOIN TSPAT AS D ON D~SPART = A~SPART AND D~SPRAS = @SY-LANGU
  INTO TABLE @LT_SALES_DATA
  WHERE A~VKORG = @LV_SALES_ORG.

  LS_DYNP_FIELD-FLDNAME = 'F0001'.
  LS_DYNP_FIELD-DYFLDNAME = I_FIELD_VKORG.
  APPEND LS_DYNP_FIELD TO LT_DYNP_FIELD.
  LS_DYNP_FIELD-FLDNAME = 'F0005'.
  LS_DYNP_FIELD-DYFLDNAME = I_FIELD_SPART.
  APPEND LS_DYNP_FIELD TO LT_DYNP_FIELD.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD        = 'VTWEG'
      DYNPPROG        = SY-REPID
      DYNPNR          = SY-DYNNR
      DYNPROFIELD     = I_FIELD_VTWEG
      VALUE_ORG       = 'S'
    TABLES
      VALUE_TAB       = LT_SALES_DATA
      RETURN_TAB      = LT_RETURN_TAB
      DYNPFLD_MAPPING = LT_DYNP_FIELD
    EXCEPTIONS
      OTHERS          = 0.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f4_division
*&---------------------------------------------------------------------*
*& f4_division
*&---------------------------------------------------------------------*
FORM F4_DIVISION  USING    I_FIELD_VKORG
                           I_FIELD_VTWEG
                           I_FIELD_SPART.
  TYPES: BEGIN OF TY_SALES_DATA,
           VKORG     TYPE VKORG,           " Sales Org
           VKORG_TXT TYPE TVKOT-VTEXT,
           VTWEG     TYPE VTWEG,           " Distribution Channel
           VTWEG_TXT TYPE TVTWT-VTEXT,
           SPART     TYPE SPART,           " Division
           SPART_TXT TYPE TSPAT-VTEXT,
         END OF TY_SALES_DATA.

  DATA: LT_SALES_DATA TYPE TABLE OF TY_SALES_DATA,
        LT_DYNP_FIELD TYPE TABLE OF DSELC,
        LT_RETURN_TAB LIKE DDSHRETVAL OCCURS 0 WITH HEADER LINE,
        LS_DYNP_FIELD LIKE LINE OF LT_DYNP_FIELD.

  DATA: LT_DYNPFIELDS TYPE TABLE OF DYNPREAD,
        LS_DYNPFIELD  TYPE DYNPREAD,
        LV_SALES_ORG  TYPE VKORG.

  " Đọc giá trị country trực tiếp từ screen
  LS_DYNPFIELD-FIELDNAME = 'GS_SA-VKORG'.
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
  LV_SALES_ORG = LS_DYNPFIELD-FIELDVALUE.

  SELECT A~VKORG,
       B~VTEXT AS VKORG_TXT,
       A~VTWEG,
       C~VTEXT AS VTWEG_TXT,
       A~SPART,
       D~VTEXT AS SPART_TXT
  FROM ZCRP_WF_APPR AS A
  LEFT JOIN TVKOT AS B ON B~VKORG = A~VKORG AND B~SPRAS = @SY-LANGU
  LEFT JOIN TVTWT AS C ON C~VTWEG = A~VTWEG AND C~SPRAS = @SY-LANGU
  LEFT JOIN TSPAT AS D ON D~SPART = A~SPART AND D~SPRAS = @SY-LANGU
  INTO TABLE @LT_SALES_DATA
  WHERE A~VKORG = @LV_SALES_ORG.

  LS_DYNP_FIELD-FLDNAME = 'F0001'.
  LS_DYNP_FIELD-DYFLDNAME = I_FIELD_VKORG.
  APPEND LS_DYNP_FIELD TO LT_DYNP_FIELD.
  LS_DYNP_FIELD-FLDNAME = 'F0003'.
  LS_DYNP_FIELD-DYFLDNAME = I_FIELD_VTWEG.
  APPEND LS_DYNP_FIELD TO LT_DYNP_FIELD.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD        = 'SPART'
      DYNPPROG        = SY-REPID
      DYNPNR          = SY-DYNNR
      DYNPROFIELD     = I_FIELD_SPART
      VALUE_ORG       = 'S'
    TABLES
      VALUE_TAB       = LT_SALES_DATA
      RETURN_TAB      = LT_RETURN_TAB
      DYNPFLD_MAPPING = LT_DYNP_FIELD
    EXCEPTIONS
      OTHERS          = 0.

ENDFORM.
*-----------------------------------------------------------------------OVERVIEW-----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Form REFRESH_ALV_DATA_0400
*&   - View Mode = 'A': Admin view, đọc 4 staging table GEN/FI/SA/CR
*&   - View Mode = 'U': User view, đọc ZCUST_BP_REQ_HDR
*&   - Áp dụng filter: GV_FILT_STATUS, GV_FILT_DATE_LOW/HIGH
*&---------------------------------------------------------------------*
FORM REFRESH_ALV_DATA_0400.

  CLEAR GT_REPORT.

  "=== Load decision comments for all REQ_ID ===
  DATA: LT_DECISION TYPE TABLE OF ZCUST_BP_REQ_HDR.

  SELECT REQ_ID,
         DECISION_COMMENTS
    FROM ZCUST_BP_REQ_HDR
    INTO CORRESPONDING FIELDS OF TABLE @LT_DECISION.

  "============================================================
  " 0) Nếu chưa chọn thì mặc định Admin view
  "============================================================
  IF GV_VIEW_MODE IS INITIAL.
    GV_VIEW_MODE = 'A'.
  ENDIF.

  "------------------------------------------------------------
  " 1) USER VIEW MODE
  "------------------------------------------------------------
  IF GV_VIEW_MODE = 'U'.

    DATA: LT_HDR TYPE TABLE OF ZCUST_BP_REQ_HDR.

    SELECT REQ_ID,
           STATUS,
           REQUESTER,
           SUBMITTED_ON
      FROM ZCUST_BP_REQ_HDR
      INTO CORRESPONDING FIELDS OF TABLE @LT_HDR
      WHERE STATUS IN ('APPROVED','REJECTED','REWORK').

    LOOP AT LT_HDR ASSIGNING FIELD-SYMBOL(<HDR>).

      IF GV_FLT_REQID IS NOT INITIAL
         AND <HDR>-REQ_ID <> GV_FLT_REQID.
        CONTINUE.
      ENDIF.

      IF GV_FLT_STATUS IS NOT INITIAL
         AND <HDR>-STATUS <> GV_FLT_STATUS.
        CONTINUE.
      ENDIF.

      APPEND VALUE TY_REPORT(
         REQ_ID       = <HDR>-REQ_ID
         STATUS       = <HDR>-STATUS
         CREATED_BY   = <HDR>-REQUESTER
         CREATED_AT   = <HDR>-SUBMITTED_ON
         ENTITY       = 'HD'
         MESSAGE_TEXT = SPACE ) TO GT_REPORT.
    ENDLOOP.

    "------------------------------------------------------------
    " 2) ADMIN VIEW MODE
    "------------------------------------------------------------
  ELSE.

    DATA: LT_GEN TYPE TABLE OF ZCUST_BP_STG_GEN,
          LT_FI  TYPE TABLE OF ZCUST_BP_STG_FI,
          LT_SA  TYPE TABLE OF ZCUST_BP_STG_SA,
          LT_CR  TYPE TABLE OF ZCUST_BP_STG_CR,
          LT_LOG TYPE TABLE OF ZCUST_BP_REQ_HDR.

    " GEN
    SELECT REQ_ID, STATUS, CREATED_BY, CREATED_AT
      FROM ZCUST_BP_STG_GEN
      INTO CORRESPONDING FIELDS OF TABLE @LT_GEN.

    LOOP AT LT_GEN ASSIGNING FIELD-SYMBOL(<GEN>).

      IF GV_FLT_REQID IS NOT INITIAL
         AND <GEN>-REQ_ID <> GV_FLT_REQID.
        CONTINUE.
      ENDIF.

      IF GV_FLT_STATUS IS NOT INITIAL
         AND <GEN>-STATUS <> GV_FLT_STATUS.
        CONTINUE.
      ENDIF.

      IF GV_FLT_CREATED_BY IS NOT INITIAL
         AND <GEN>-CREATED_BY <> GV_FLT_CREATED_BY.
        CONTINUE.
      ENDIF.

      APPEND VALUE TY_REPORT(
        REQ_ID       = <GEN>-REQ_ID
        STATUS       = <GEN>-STATUS
        CREATED_BY   = <GEN>-CREATED_BY
        CREATED_AT   = <GEN>-CREATED_AT
        ENTITY       = 'GE'
        MESSAGE_TEXT = SPACE ) TO GT_REPORT.
    ENDLOOP.

    " FI
    SELECT REQ_ID, STATUS, CREATED_BY, CREATED_AT
      FROM ZCUST_BP_STG_FI
      INTO CORRESPONDING FIELDS OF TABLE @LT_FI.

    LOOP AT LT_FI ASSIGNING FIELD-SYMBOL(<FI>).

      IF GV_FLT_REQID IS NOT INITIAL
         AND <FI>-REQ_ID <> GV_FLT_REQID.
        CONTINUE.
      ENDIF.

      IF GV_FLT_STATUS IS NOT INITIAL
         AND <FI>-STATUS <> GV_FLT_STATUS.
        CONTINUE.
      ENDIF.

      IF GV_FLT_CREATED_BY IS NOT INITIAL
         AND <FI>-CREATED_BY <> GV_FLT_CREATED_BY.
        CONTINUE.
      ENDIF.

      APPEND VALUE TY_REPORT(
        REQ_ID       = <FI>-REQ_ID
        STATUS       = <FI>-STATUS
        CREATED_BY   = <FI>-CREATED_BY
        CREATED_AT   = <FI>-CREATED_AT
        ENTITY       = 'FI'
        MESSAGE_TEXT = SPACE ) TO GT_REPORT.
    ENDLOOP.

    " SA
    SELECT REQ_ID, STATUS, CREATED_BY, CREATED_AT
      FROM ZCUST_BP_STG_SA
      INTO CORRESPONDING FIELDS OF TABLE @LT_SA.

    LOOP AT LT_SA ASSIGNING FIELD-SYMBOL(<SA>).

      IF GV_FLT_REQID IS NOT INITIAL
         AND <SA>-REQ_ID <> GV_FLT_REQID.
        CONTINUE.
      ENDIF.

      IF GV_FLT_STATUS IS NOT INITIAL
         AND <SA>-STATUS <> GV_FLT_STATUS.
        CONTINUE.
      ENDIF.

      IF GV_FLT_CREATED_BY IS NOT INITIAL
         AND <SA>-CREATED_BY <> GV_FLT_CREATED_BY.
        CONTINUE.
      ENDIF.

      APPEND VALUE TY_REPORT(
        REQ_ID       = <SA>-REQ_ID
        STATUS       = <SA>-STATUS
        CREATED_BY   = <SA>-CREATED_BY
        CREATED_AT   = <SA>-CREATED_AT
        ENTITY       = 'SA'
        MESSAGE_TEXT = SPACE ) TO GT_REPORT.
    ENDLOOP.

    " CR
    SELECT REQ_ID, STATUS, CREATED_BY, CREATED_AT
      FROM ZCUST_BP_STG_CR
      INTO CORRESPONDING FIELDS OF TABLE @LT_CR.

    LOOP AT LT_CR ASSIGNING FIELD-SYMBOL(<CR>).

      IF GV_FLT_REQID IS NOT INITIAL
         AND <CR>-REQ_ID <> GV_FLT_REQID.
        CONTINUE.
      ENDIF.

      IF GV_FLT_STATUS IS NOT INITIAL
         AND <CR>-STATUS <> GV_FLT_STATUS.
        CONTINUE.
      ENDIF.

      IF GV_FLT_CREATED_BY IS NOT INITIAL
         AND <CR>-CREATED_BY <> GV_FLT_CREATED_BY.
        CONTINUE.
      ENDIF.

      APPEND VALUE TY_REPORT(
        REQ_ID       = <CR>-REQ_ID
        STATUS       = <CR>-STATUS
        CREATED_BY   = <CR>-CREATED_BY
        CREATED_AT   = <CR>-CREATED_AT
        ENTITY       = 'CR'
        MESSAGE_TEXT = SPACE ) TO GT_REPORT.
    ENDLOOP.

    " LOG
    SELECT REQ_ID, DECISION_COMMENTS
      FROM ZCUST_BP_REQ_HDR
      INTO CORRESPONDING FIELDS OF TABLE @LT_LOG.

    LOOP AT GT_REPORT ASSIGNING FIELD-SYMBOL(<REP>).
      READ TABLE LT_LOG WITH KEY REQ_ID = <REP>-REQ_ID INTO DATA(LS_LOG).
      IF SY-SUBRC = 0.
        <REP>-MESSAGE_TEXT = LS_LOG-DECISION_COMMENTS.
      ENDIF.
    ENDLOOP.

  ENDIF.

  "=== Merge decision comments into message ===
  LOOP AT GT_REPORT ASSIGNING FIELD-SYMBOL(<M>).

    READ TABLE LT_DECISION INTO DATA(LS_DEC)
         WITH KEY REQ_ID = <M>-REQ_ID.

    <M>-MESSAGE_TEXT = LS_DEC-DECISION_COMMENTS.

    "=== Filter by keyword in message ===
    IF GV_FILT_KEYWORD IS NOT INITIAL
       AND <M>-MESSAGE_TEXT NS GV_FILT_KEYWORD.
      DELETE GT_REPORT INDEX SY-TABIX.
      CONTINUE.
    ENDIF.

  ENDLOOP.

  SORT GT_REPORT BY REQ_ID DESCENDING.

  IF GO_ALV_0400 IS BOUND.
    GO_ALV_0400->REFRESH_TABLE_DISPLAY( ).
  ENDIF.

  MESSAGE S052(ZCRP_MSG).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form APPLY_FILTER_0401 (FINAL)
*&---------------------------------------------------------------------*
FORM apply_filter_0401.

  DATA: lt_hdr TYPE TABLE OF zcust_bp_req_hdr.

  "--- RANGES DECLARATION ---
  RANGES: r_reqid     FOR zcust_bp_req_hdr-req_id,
          r_reqtype   FOR zcust_bp_req_hdr-req_type,
          r_status    FOR zcust_bp_req_hdr-status,
          r_createdby FOR zcust_bp_req_hdr-created_by,
          r_bp        FOR zcust_bp_req_hdr-bp_number,
          r_date      FOR zcust_bp_req_hdr-submitted_on.

  "====================================================
  " BUILD RANGES SAFELY
  "====================================================
  IF gv_flt_reqid IS NOT INITIAL.
    r_reqid-sign   = 'I'.
    r_reqid-option = 'EQ'.
    r_reqid-low    = gv_flt_reqid.
    APPEND r_reqid.
  ENDIF.

  IF gv_flt_reqtype IS NOT INITIAL.
    r_reqtype-sign   = 'I'.
    r_reqtype-option = 'EQ'.
    r_reqtype-low    = gv_flt_reqtype.
    APPEND r_reqtype.
  ENDIF.

  IF gv_flt_status IS NOT INITIAL AND gv_flt_status <> 'ALL'.
    r_status-sign   = 'I'.
    r_status-option = 'EQ'.
    r_status-low    = gv_flt_status.
    APPEND r_status.
  ENDIF.

  IF gv_flt_created_by IS NOT INITIAL.
    r_createdby-sign   = 'I'.
    r_createdby-option = 'EQ'.
    r_createdby-low    = gv_flt_created_by.
    APPEND r_createdby.
  ENDIF.

  IF gv_flt_bp IS NOT INITIAL.
    r_bp-sign   = 'I'.
    r_bp-option = 'EQ'.
    r_bp-low    = gv_flt_bp.
    APPEND r_bp.
  ENDIF.

  IF gv_flt_date_from IS NOT INITIAL.
    r_date-sign   = 'I'.
    r_date-option = 'GE'.
    r_date-low    = gv_flt_date_from.
    APPEND r_date.
  ENDIF.

  IF gv_flt_date_to IS NOT INITIAL.
    r_date-sign   = 'I'.
    r_date-option = 'LE'.
    r_date-low    = gv_flt_date_to.
    APPEND r_date.
  ENDIF.

  "====================================================
  " SELECT – NO STRING WHERE ANYMORE
  "====================================================
  SELECT *
    FROM zcust_bp_req_hdr
    WHERE req_id       IN @r_reqid
      AND req_type     IN @r_reqtype
      AND status       IN @r_status
      AND created_by   IN @r_createdby
      AND bp_number    IN @r_bp
      AND submitted_on IN @r_date
    ORDER BY created_at DESCENDING
    INTO TABLE @lt_hdr.

  "====================================================
  " MAP TO ALV
  "====================================================
  CLEAR gt_mon_0401.

  LOOP AT lt_hdr ASSIGNING FIELD-SYMBOL(<hdr>).

    CLEAR gs_mon_0401.

    gs_mon_0401-req_id       = <hdr>-req_id.
    gs_mon_0401-req_type     = <hdr>-req_type.
    gs_mon_0401-status       = <hdr>-status.
    gs_mon_0401-created_by   = <hdr>-created_by.
    gs_mon_0401-submitted_on = <hdr>-submitted_on.
    gs_mon_0401-bp_number    = <hdr>-bp_number.
    gs_mon_0401-decision_comments = <hdr>-decision_comments.

    CASE <hdr>-status.
      WHEN 'READY'.     gs_mon_0401-icon = icon_led_yellow.
      WHEN 'SUBMITTED'. gs_mon_0401-icon = icon_led_yellow.
      WHEN 'APPROVED' OR 'POSTED'. gs_mon_0401-icon = icon_led_green.
      WHEN 'REJECTED' OR 'ERROR' OR 'FAILED'. gs_mon_0401-icon = icon_led_red.
      WHEN OTHERS.      gs_mon_0401-icon = icon_led_inactive.
    ENDCASE.

    APPEND gs_mon_0401 TO gt_mon_0401.

  ENDLOOP.

  SORT gt_mon_0401 BY req_id DESCENDING.

  MESSAGE |Filtered: { lines( gt_mon_0401 ) } records.| TYPE 'S'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form HANDLE_VIEWMODE_0400
*&---------------------------------------------------------------------*
FORM HANDLE_VIEWMODE_0400 .

  DATA LV_ANS TYPE C.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR      = 'Select View Mode'
      TEXT_QUESTION = 'Choose view mode:'
      TEXT_BUTTON_1 = 'Admin'
      ICON_BUTTON_1 = 'ICON_DISPLAY'
      TEXT_BUTTON_2 = 'User'
      ICON_BUTTON_2 = 'ICON_USER'
    IMPORTING
      ANSWER        = LV_ANS.

  CASE LV_ANS.
    WHEN '1'.
      GV_VIEW_MODE = 'A'.
      MESSAGE 'Switched to ADMIN view mode.' TYPE 'S'.

    WHEN '2'.
      GV_VIEW_MODE = 'U'.
      MESSAGE 'Switched to USER view mode.' TYPE 'S'.

    WHEN OTHERS.
      RETURN.
  ENDCASE.

  "Reset filter
  CLEAR: GV_FILT_STATUS, GV_FILT_DATE_LOW, GV_FILT_DATE_HIGH.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form filter_popup_0400
*&---------------------------------------------------------------------*
FORM FILTER_POPUP_0400.

  DATA: LT_FIELDS TYPE TABLE OF SVAL,
        LS_FIELD  TYPE SVAL,
        LV_RC     TYPE C.

  CLEAR LT_FIELDS.

  "===========================================================
  " 1. REQ_ID - dynamic search help theo view mode
  "===========================================================
  CLEAR LS_FIELD.

  IF GV_VIEW_MODE = 'A'.
    LS_FIELD-TABNAME   = 'ZCUST_BP_STG_GEN'.
  ELSE.
    LS_FIELD-TABNAME   = 'ZCUST_BP_REQ_HDR'.
  ENDIF.

  LS_FIELD-FIELDNAME = 'REQ_ID'.
  LS_FIELD-FIELD_OBL = SPACE.
  LS_FIELD-VALUE     = GV_FLT_REQID.
  APPEND LS_FIELD TO LT_FIELDS.


  "===========================================================
  " 2. STATUS - domain theo bảng
  "   ADMIN: 6 loại
  "   USER : 3 loại (APPROVED / REJECTED / REWORK)
  "===========================================================
  CLEAR LS_FIELD.

  IF GV_VIEW_MODE = 'A'.
    LS_FIELD-TABNAME   = 'ZCUST_BP_STG_GEN'.   "domain đủ 6 status
  ELSE.
    LS_FIELD-TABNAME   = 'ZCUST_BP_REQ_HDR'.   "domain có 3 status
  ENDIF.

  LS_FIELD-FIELDNAME = 'STATUS'.
  LS_FIELD-VALUE     = GV_FLT_STATUS.
  APPEND LS_FIELD TO LT_FIELDS.


  "===========================================================
  " 3. CREATED_BY - chỉ admin dùng
  "===========================================================
  IF GV_VIEW_MODE = 'A'.

    CLEAR LS_FIELD.
    LS_FIELD-TABNAME   = 'USR02'.  "bảng user SAP
    LS_FIELD-FIELDNAME = 'BNAME'.  "username
    LS_FIELD-VALUE     = GV_FLT_CREATED_BY.
    APPEND LS_FIELD TO LT_FIELDS.

  ENDIF.


  "===========================================================
  " POPUP hiển thị
  "===========================================================
  CALL FUNCTION 'POPUP_GET_VALUES'
    EXPORTING
      POPUP_TITLE = 'Filter Report Data'
    IMPORTING
      RETURNCODE  = LV_RC
    TABLES
      FIELDS      = LT_FIELDS.

  "Nếu user bấm Cancel
  IF LV_RC = 'A'.
    RETURN.
  ENDIF.


  "===========================================================
  " Đọc kết quả
  "===========================================================
  DATA IDX TYPE SY-TABIX.

  IDX = 1.
  READ TABLE LT_FIELDS INDEX IDX INTO LS_FIELD.
  GV_FLT_REQID = LS_FIELD-VALUE.

  IDX = IDX + 1.
  READ TABLE LT_FIELDS INDEX IDX INTO LS_FIELD.
  GV_FLT_STATUS = LS_FIELD-VALUE.

  IF GV_VIEW_MODE = 'A'.
    IDX = IDX + 1.
    READ TABLE LT_FIELDS INDEX IDX INTO LS_FIELD.
    GV_FLT_CREATED_BY = LS_FIELD-VALUE.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form validate_filter_status
*&---------------------------------------------------------------------*
FORM VALIDATE_FILTER_STATUS.

  IF GV_VIEW_MODE = 'U'.

    IF GV_FLT_STATUS = 'READY'
    OR GV_FLT_STATUS = 'ERROR'
    OR GV_FLT_STATUS = 'SUBMITTED'.
      MESSAGE 'Status not allowed in User View.' TYPE 'E'.
    ENDIF.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form clear_filter_0400
*&---------------------------------------------------------------------*
FORM CLEAR_FILTER_0400.

  CLEAR: GV_FILT_STATUS,
         GV_FILT_DATE_LOW,
         GV_FILT_DATE_HIGH,
         GV_FLT_REQID.

  GV_VIEW_MODE = 'U'.  " Always to user mode

  PERFORM REFRESH_ALV_DATA_0400.
  PERFORM SHOW_ALV_REPORT_0400.
  PERFORM CREATE_CHART_AREA_0400.

  MESSAGE 'Filter cleared. Switched to User View' TYPE 'S'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form RESUBMIT_REQUEST
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM RESUBMIT_REQUEST .
  DATA: LV_APPROVER TYPE SYUNAME.
  "==== GENERAL ====
  PERFORM COMPARE_AND_LOG USING
          'ZCUST_BP_STG_GEN'
          GS_GEN-REQ_ID
          GS_GEN_OLD
          GS_GEN.

  CASE GS_GEN-BP_TYPE.
    WHEN '1'.
      GS_GEN-FIRST_NAME = GV_NAME1.
      GS_GEN-LAST_NAME  = GV_NAME2.
    WHEN OTHERS.
      GS_GEN-NAME1 = GV_NAME1.
      GS_GEN-NAME2 = GV_NAME2.
  ENDCASE.

  IF GS_GEN <> GS_GEN_OLD.
    GS_GEN-CHANGED_BY = SY-UNAME.
    GS_GEN-CHANGED_AT = SY-DATUM.
  ENDIF.

  UPDATE ZCUST_BP_STG_GEN FROM GS_GEN.


  "==== FI ====
  PERFORM COMPARE_AND_LOG USING
          'ZCUST_BP_STG_FI'
          GS_FI-REQ_ID
          GS_FI_OLD
          GS_FI.

  IF GS_FI <> GS_FI_OLD.
    GS_FI-CHANGED_BY = SY-UNAME.
    GS_FI-CHANGED_AT = SY-DATUM.
  ENDIF.

  UPDATE ZCUST_BP_STG_FI FROM GS_FI.


  "==== SA ====
  PERFORM COMPARE_AND_LOG USING
          'ZCUST_BP_STG_SA'
          GS_SA-REQ_ID
          GS_SA_OLD
          GS_SA.

  IF GS_SA <> GS_SA_OLD.
    GS_SA-CHANGED_BY = SY-UNAME.
    GS_SA-CHANGED_AT = SY-DATUM.
  ENDIF.

  UPDATE ZCUST_BP_STG_SA FROM GS_SA.


  "==== CREDIT ====
  PERFORM COMPARE_AND_LOG USING
          'ZCUST_BP_STG_CR'
          GS_CR-REQ_ID
          GS_CR_OLD
          GS_CR.

  IF GS_CR <> GS_CR_OLD.
    GS_CR-CHANGED_BY = SY-UNAME.
    GS_CR-CHANGED_AT = SY-DATUM.
  ENDIF.

  UPDATE ZCUST_BP_STG_CR FROM GS_CR.


  "==== TAX ====
*DATA: LS_TAX TYPE ZCUST_BP_STG_TAX.
  LOOP AT GT_OUTPUT_TAX ASSIGNING FIELD-SYMBOL(<NEW_TAX>).

    READ TABLE GT_TAX_OLD ASSIGNING FIELD-SYMBOL(<OLD_TAX>)
        WITH KEY REQ_ID = <NEW_TAX>-REQ_ID
                 ALAND = <NEW_TAX>-ALAND
                 TATYP = <NEW_TAX>-TATYP.

    IF SY-SUBRC = 0.
      PERFORM COMPARE_AND_LOG USING
            'ZCUST_BP_STG_TAX'
            GS_TAX-REQ_ID
            <OLD_TAX>
            <NEW_TAX>.

      IF <NEW_TAX>-TAXKD <> <OLD_TAX>-TAXKD.
        <NEW_TAX>-CHANGED_BY = SY-UNAME.
        <NEW_TAX>-CHANGED_AT = SY-DATUM.
      ENDIF.

      MOVE-CORRESPONDING <NEW_TAX> TO <OLD_TAX>.

      UPDATE ZCUST_BP_STG_TAX FROM <OLD_TAX>.
    ENDIF.

  ENDLOOP.


  "==== HEADER ====
  GS_REQ_HDR-STATUS = 'RESUBMIT'.
  GS_REQ_HDR-REQUESTER = SY-UNAME.
  GS_REQ_HDR-SUBMITTED_ON = SY-DATUM.
  GS_REQ_HDR-LAST_ACTION = 'RESUBMIT'.

  PERFORM COMPARE_AND_LOG USING
          'ZCUST_BP_REQ_HDR'
          GS_REQ_HDR-REQ_ID
          GS_REQ_HDR
          GS_REQ_HDR.

  IF GS_REQ_HDR <> GS_REQ_HDR_OLD.
*    CLEAR: GS_REQ_HDR-DECISION_COMMENTS,
*           GS_REQ_HDR-DECIDED_BY,
*           GS_REQ_HDR-DECIDED_ON.
    GS_REQ_HDR-CREATED_BY = SY-UNAME.
    GS_REQ_HDR-CREATED_AT = SY-DATUM.
  ENDIF.
  UPDATE ZCUST_BP_REQ_HDR FROM GS_REQ_HDR.

  TRY.
      ZCL_CRP_WF_LEAD_OBJ=>RAISE_EVENT_CREATED(
        EXPORTING
          IV_REQUEST_ID = GS_REQ_HDR-REQ_ID
*          IV_APPROVER   = LV_APPROVER
        IMPORTING
          ES_RETURN     = DATA(LS_RETURN)
      ).

      IF LS_RETURN-TYPE = 'E' OR LS_RETURN-TYPE = 'A'.
        MESSAGE E026(ZCRP_MSG) WITH LS_RETURN-MESSAGE.
      ELSE.
        COMMIT WORK.
        GD_SCREEN_MODE = GC_MODE_DISPLAY.
*        CALL FUNCTION 'DEQUEUE_EZCUST_BP_REQ_HD'
*         EXPORTING
*           MANDT                       = SY-MANDT
*           REQ_ID                      = GS_REQ_HDR-REQ_ID
*           X_REQ_ID                    = ABAP_ON.

        MESSAGE S025(ZCRP_MSG) WITH GS_REQ_HDR-REQ_ID.
      ENDIF.
    CATCH CX_STATIC_CHECK CX_SY_DYN_CALL_ILLEGAL_METHOD.
      MESSAGE 'Lỗi nghiêm trọng: Class hoặc Method `zz_cust_workflow_crp=>raise_event_created` không tìm thấy.' TYPE 'E'.
      ROLLBACK WORK.
  ENDTRY.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form compare_and_log
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM COMPARE_AND_LOG  USING  P_TABNAME
                              P_REQID
                              P_OLD_DATA
                              P_NEW_DATA.

  DATA: LO_STRUC TYPE REF TO CL_ABAP_STRUCTDESCR,
        LT_COMP  TYPE ABAP_COMPDESCR_TAB,
        LS_COMP  TYPE ABAP_COMPDESCR,
        LV_OLD   TYPE STRING,
        LV_NEW   TYPE STRING.

  LO_STRUC ?= CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA( P_OLD_DATA ).
  LT_COMP = LO_STRUC->COMPONENTS.

  LOOP AT LT_COMP INTO LS_COMP.

    ASSIGN COMPONENT LS_COMP-NAME OF STRUCTURE P_OLD_DATA TO FIELD-SYMBOL(<OLD>).
    ASSIGN COMPONENT LS_COMP-NAME OF STRUCTURE P_NEW_DATA TO FIELD-SYMBOL(<NEW>).

    IF <OLD> IS ASSIGNED AND <NEW> IS ASSIGNED.

      LV_OLD = <OLD>.
      LV_NEW = <NEW>.

      IF LV_OLD <> LV_NEW.
        PERFORM SAVE_LOG USING
                  P_REQID
                  P_TABNAME
                  LS_COMP-NAME
                  LV_OLD
                  LV_NEW.
      ENDIF.

    ENDIF.

  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form save_log
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM SAVE_LOG  USING    P_REQID
                        P_TABNAME
                        P_fieldname
                        P_OLD
                        P_NEW.

  DATA LV_SEQNO TYPE ZEFA25_SEQ_NO.
  PERFORM GET_NEXT_SEQNO USING P_REQID CHANGING LV_SEQNO.

  DATA LS_LOG TYPE ZCUST_BP_CHA_LOG.

  LS_LOG-MANDT       = SY-MANDT.
  LS_LOG-REQ_ID      = P_REQID.
  LS_LOG-SEQNO       = LV_SEQNO.
  LS_LOG-CHANGE_DATE = SY-DATUM.
  LS_LOG-CHANGE_TIME = SY-UZEIT.
  LS_LOG-CHANGED_BY  = SY-UNAME.
  LS_LOG-ACTION      = 'RESUBMIT'.
  LS_LOG-TABNAME     = P_TABNAME.
  LS_LOG-FIELDNAME   = P_FIELDNAME.
  LS_LOG-OLD_VALUE   = P_OLD.
  LS_LOG-NEW_VALUE   = P_NEW.
  LS_LOG-PROGNAME    = SY-REPID.

  INSERT ZCUST_BP_CHA_LOG FROM LS_LOG.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_next_seqno
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM GET_NEXT_SEQNO  USING    P_REQID TYPE ZEFA25_REQ_ID
                     CHANGING P_SEQNO TYPE ZEFA25_SEQ_NO.

  SELECT MAX( SEQNO )
   INTO P_SEQNO
   FROM ZCUST_BP_CHA_LOG
  WHERE REQ_ID = P_REQID.

  IF SY-SUBRC <> 0.
    P_SEQNO = 0.
  ENDIF.

  P_SEQNO = P_SEQNO + 1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form CREDIT_CHECK_SIMU
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
FORM CREDIT_CHECK_SIMU .
  DATA: L_DUMMY,
        L_SEGMENT_CURRENCY TYPE UKM_SGM_CURRENCY.

  CHECK GS_REQ_HDR-BP_NUMBER   IS NOT INITIAL AND
        GS_CR-SEGMENT          IS NOT INITIAL.

  IF GS_CR-CHECK_RULE IS INITIAL.
    MESSAGE E020(ZCRP_MSG) WITH GS_REQ_HDR-BP_NUMBER INTO L_DUMMY.
    CALL FUNCTION 'BUS_MESSAGE_STORE'
      EXPORTING
        ARBGB = SY-MSGID
        MSGTY = SY-MSGTY
        TXTNR = SY-MSGNO
        MSGV1 = SY-MSGV1
        MSGV2 = SY-MSGV2
        MSGV3 = SY-MSGV3
        MSGV4 = SY-MSGV4.
    EXIT.
  ENDIF.

  CALL FUNCTION 'UKM_CREDIT_CHECK_SIMU'
    EXPORTING
      I_PARTNER    = GS_REQ_HDR-BP_NUMBER
      I_SEGMENT    = GS_CR-SEGMENT
      I_LIMIT_RULE = GS_CR-CHECK_RULE
*     I_CHECK_RULE =
*     I_AMOUNT     =
      I_CURRENCY   = L_SEGMENT_CURRENCY.
*   I_NO_DIALOG          =
* IMPORTING
*   E_CHECK_RESULT       =
ENDFORM.
