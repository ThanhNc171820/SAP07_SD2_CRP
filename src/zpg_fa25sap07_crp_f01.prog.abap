*&---------------------------------------------------------------------*
*& Include          ZPG_FA25SAP07_CRP_F01
*&---------------------------------------------------------------------*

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
    |📘 PURPOSE{ LV_NL }This template is used for Mass Upload of Business Partners.{ LV_NL }|
    && |Please fill data in sheets: GEN, FI, SA as instructed below.{ LV_NL }{ LV_NL }|
    && |⚙️ HOW TO USE{ LV_NL }1. Fill in all white cells only.{ LV_NL }|
    && |2. Do not change column names or order.{ LV_NL }|
    && |3. Mandatory fields are marked with *.{ LV_NL }|
    && |4. After completion, upload file via "Mass Upload" screen in SAP.{ LV_NL }{ LV_NL }|
    && |🧾 ALLOWED VALUES{ LV_NL }Country: VN, SG, TH, US{ LV_NL }|
    && |Region: 01=HCM, 02=HN, 03=DN{ LV_NL }|
    && |Language: EN, VI, DE, FR{ LV_NL }|
    && |Partner Function: SP=Sold-to, SH=Ship-to, PY=Payer, BP=Bill-to{ LV_NL }{ LV_NL }|
    && |✅ TIP: Use "GEN" for general info, "FI" for company code data, "SA" for sales area data.|.

  LO_WS_INSTR->SET_MERGE(
    IP_ROW          = 3
    IP_ROW_TO       = 20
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
  APPEND 'NAME2'         TO LT_REQUIRED.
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
  APPEND 'INCO1'         TO LT_REQUIRED.
  APPEND 'INCO2_L'       TO LT_REQUIRED.

  " --- FI ---
  APPEND 'BUKRS'         TO LT_REQUIRED.
  APPEND 'AKONT'         TO LT_REQUIRED.

  " --- Credit ---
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
    MESSAGE 'User cancelled' TYPE 'I'.
    RETURN.
  ENDIF.

  CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD(
    EXPORTING FILENAME = LV_FULL FILETYPE = 'BIN' BIN_FILESIZE = LV_SIZE
    CHANGING  DATA_TAB = LT_BIN ).

  MESSAGE |Excel template created successfully: { LV_FULL }| TYPE 'S'.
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
    MESSAGE 'No file selected' TYPE 'I'.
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

  DATA: LT_GEN TYPE STANDARD TABLE OF TY_GEN,
        LT_FI  TYPE STANDARD TABLE OF TY_FI,
        LT_SA  TYPE STANDARD TABLE OF TY_SA,
        LT_CR  TYPE STANDARD TABLE OF TY_CR.

*--------------------------------------------------------------------*
* 1️⃣  Đồng bộ từ ALV về staging nội bộ theo scope
*--------------------------------------------------------------------*
  IF IV_TYPE = 'GEN' OR IV_TYPE = 'ALL'.
    LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<G_ALV>).
      APPEND INITIAL LINE TO LT_GEN ASSIGNING FIELD-SYMBOL(<G_STG>).
      MOVE-CORRESPONDING <G_ALV> TO <G_STG>.
    ENDLOOP.
  ENDIF.

  IF IV_TYPE = 'FI' OR IV_TYPE = 'ALL'.
    LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<F_ALV>).
      APPEND INITIAL LINE TO LT_FI ASSIGNING FIELD-SYMBOL(<F_STG>).
      MOVE-CORRESPONDING <F_ALV> TO <F_STG>.
    ENDLOOP.
  ENDIF.

  IF IV_TYPE = 'SA' OR IV_TYPE = 'ALL'.
    LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<S_ALV>).
      APPEND INITIAL LINE TO LT_SA ASSIGNING FIELD-SYMBOL(<S_STG>).
      MOVE-CORRESPONDING <S_ALV> TO <S_STG>.
    ENDLOOP.
  ENDIF.

  IF IV_TYPE = 'CR' OR IV_TYPE = 'ALL'.
    LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<C_ALV>).
      APPEND INITIAL LINE TO LT_CR ASSIGNING FIELD-SYMBOL(<C_STG>).
      MOVE-CORRESPONDING <C_ALV> TO <C_STG>.
    ENDLOOP.
  ENDIF.

*--------------------------------------------------------------------*
* 2️⃣  Ghi staging (UPSERT/UPDATE tuỳ mode) + Changed Log khi Resubmit
*--------------------------------------------------------------------*
  PERFORM DERIVE_REQID_FOR_LOG CHANGING LV_REQID.

*--------------------------------------------------------------------*
* --- GEN UPSERT / UPDATE ---
*--------------------------------------------------------------------*
  IF LT_GEN IS NOT INITIAL.
    " lấy full dòng trong DB để so sánh field-level
    SELECT * FROM ZCUST_BP_STG_GEN
      FOR ALL ENTRIES IN @LT_GEN
      WHERE REQ_ID = @LT_GEN-REQ_ID
      INTO TABLE @DATA(LT_GEN_DB).   " type table of TY_GEN

    LOOP AT LT_GEN ASSIGNING FIELD-SYMBOL(<GEN>).
      READ TABLE LT_GEN_DB WITH KEY REQ_ID = <GEN>-REQ_ID INTO DATA(LS_DB_GEN).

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

          " 🔎 Log chi tiết từng field thay đổi trước khi UPDATE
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

          " 🔎 Log diff field-level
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

          " 🔎 Log diff field-level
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
      LS_TAX_NEW-TAXKD      = SPACE.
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
    LV_TOTAL = LV_INS_GEN + LV_UPD_GEN + LV_INS_FI + LV_UPD_FI + LV_INS_SA + LV_UPD_SA + LV_INS_CR  + LV_UPD_CR.

    DATA(LV_MSG) =
      |GEN: { LV_INS_GEN } inserted, { LV_UPD_GEN } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |FI : { LV_INS_FI } inserted, { LV_UPD_FI } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |SA : { LV_INS_SA } inserted, { LV_UPD_SA } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |CR : { LV_INS_CR } inserted, { LV_UPD_CR } updated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |TAX: { LV_GEN_TAX } generated{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }| &&
      |Total processed: { LV_TOTAL } lines.|.

    IF LV_SKIP > 0.
      LV_MSG = LV_MSG && |{ CL_ABAP_CHAR_UTILITIES=>NEWLINE }{ LV_SKIP } record(s) skipped due to permission check.| .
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
*& Form record_history_data
*&---------------------------------------------------------------------*
FORM RECORD_HISTORY_DATA.
  DATA: LT_REQIDS   TYPE STANDARD TABLE OF ZEFA25_REQ_ID WITH DEFAULT KEY,
        LV_CNT_GEN  TYPE I,
        LV_CNT_FI   TYPE I,
        LV_CNT_SA   TYPE I,
        LV_CNT_CR   TYPE I,
        LV_RECID_EX TYPE ZEFA25_REQ_ID,
        LV_UNAME    TYPE STRING.

  LV_UNAME    = SY-UNAME.
  LV_RECID_EX = |REC{ LV_UNAME }|.
  IF STRLEN( LV_RECID_EX ) > 12.
    LV_RECID_EX = |REC{ LV_UNAME(9) }|.
  ENDIF.

  SELECT DISTINCT REQ_ID
    FROM ZCUST_BP_LOG
    WHERE UNAME  = @SY-UNAME
      AND REQ_ID IS NOT NULL
      AND REQ_ID <> ''
      AND REQ_ID <> @LV_RECID_EX
    INTO TABLE @LT_REQIDS.

  IF LT_REQIDS IS INITIAL.
    CLEAR: GT_GEN, GT_FI, GT_SA, GT_CR.
    IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->REFRESH_TABLE_DISPLAY( ). ENDIF.
    IF GO_ALV_FI  IS BOUND. GO_ALV_FI->REFRESH_TABLE_DISPLAY( ). ENDIF.
    IF GO_ALV_SA  IS BOUND. GO_ALV_SA->REFRESH_TABLE_DISPLAY( ). ENDIF.
    IF GO_ALV_CR  IS BOUND. GO_ALV_CR->REFRESH_TABLE_DISPLAY( ). ENDIF.
    LOG-POINT ID ZBP_UPL SUBKEY 'RECORD_EMPTY' FIELDS SY-UNAME.
    PERFORM LOG_RECORD USING 'FAILED'.
    MESSAGE S000(00) WITH |Không tìm thấy lịch sử dữ liệu của { SY-UNAME }.|.
    RETURN.
  ENDIF.

  "2) Load dữ liệu staging theo danh sách REQ_ID
  CLEAR: GT_GEN, GT_FI, GT_SA, GT_CR.

  SELECT * FROM ZCUST_BP_STG_GEN
    FOR ALL ENTRIES IN @LT_REQIDS
    WHERE REQ_ID = @LT_REQIDS-TABLE_LINE
    INTO TABLE @GT_GEN.
  IF SY-SUBRC = 0. SORT GT_GEN BY REQ_ID . LV_CNT_GEN = LINES( GT_GEN ). ENDIF.

  SELECT * FROM ZCUST_BP_STG_FI
    FOR ALL ENTRIES IN @LT_REQIDS
    WHERE REQ_ID = @LT_REQIDS-TABLE_LINE
    INTO TABLE @GT_FI.
  IF SY-SUBRC = 0. SORT GT_FI BY REQ_ID . LV_CNT_FI = LINES( GT_FI ). ENDIF.

  SELECT * FROM ZCUST_BP_STG_SA
    FOR ALL ENTRIES IN @LT_REQIDS
    WHERE REQ_ID = @LT_REQIDS-TABLE_LINE
    INTO TABLE @GT_SA.
  IF SY-SUBRC = 0. SORT GT_SA BY REQ_ID . LV_CNT_SA = LINES( GT_SA ). ENDIF.

  SELECT * FROM ZCUST_BP_STG_CR
     FOR ALL ENTRIES IN @LT_REQIDS
     WHERE REQ_ID = @LT_REQIDS-TABLE_LINE
     INTO TABLE @GT_CR.
  IF SY-SUBRC = 0.
    SORT GT_CR BY REQ_ID.
    LV_CNT_CR = LINES( GT_CR ).
  ENDIF.

  IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_FI  IS BOUND. GO_ALV_FI->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_SA  IS BOUND. GO_ALV_SA->REFRESH_TABLE_DISPLAY( ). ENDIF.
  IF GO_ALV_CR  IS BOUND. GO_ALV_CR->REFRESH_TABLE_DISPLAY( ). ENDIF.

  "3) Ghi log RECORD với REQ_ID cố định của user ('REC' + UNAME)
  LOG-POINT ID ZBP_UPL SUBKEY 'RECORD_OK' FIELDS SY-UNAME LINES( LT_REQIDS ).
  PERFORM LOG_RECORD USING 'SUCCESS'.

  DATA: LV_HIST  TYPE STRING.

  LV_HIST = |Người dùng { SY-UNAME } đã tải lại lịch sử dữ liệu thành công.|.

  PERFORM POPUP_INFO USING 'Đã tải lịch sử' LV_HIST.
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

  CLEAR: ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.

  CASE IV_TYPE.
    WHEN 'GEN'.
      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
      "=== Đồng bộ từ ALV về staging ===
      CLEAR GT_GEN.
      LOOP AT GT_GEN_ALV ASSIGNING FIELD-SYMBOL(<ALV>).
        APPEND INITIAL LINE TO GT_GEN ASSIGNING FIELD-SYMBOL(<STG>).
        MOVE-CORRESPONDING <ALV> TO <STG>.
      ENDLOOP.

      "------------------------------------------------------------
      " Validate GENERAL DATA
      "------------------------------------------------------------
      LOOP AT GT_GEN ASSIGNING FIELD-SYMBOL(<GEN>).
        LV_CHECKED += 1. LV_LINE = SY-TABIX. LV_REQID = <GEN>-REQ_ID.

        "--- Required fields ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'BP_TYPE'        IV_VALUE = CONV STRING( <GEN>-BP_TYPE )        IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'GROUPING'       IV_VALUE = CONV STRING( <GEN>-GROUPING )       IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'CUSTOMER_ROLE'  IV_VALUE = CONV STRING( <GEN>-CUSTOMER_ROLE )  IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'STREET'         IV_VALUE = CONV STRING( <GEN>-STREET )         IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'HOUSE_NUM'      IV_VALUE = CONV STRING( <GEN>-HOUSE_NUM )      IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'POST_CODE'      IV_VALUE = CONV STRING( <GEN>-POST_CODE )      IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'CITY1'          IV_VALUE = CONV STRING( <GEN>-CITY1 )          IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'COUNTRY'        IV_VALUE = CONV STRING( <GEN>-COUNTRY )        IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'REGION'         IV_VALUE = CONV STRING( <GEN>-REGION )         IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'LANGU'          IV_VALUE = CONV STRING( <GEN>-LANGU )          IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'TEL_NUMBER'     IV_VALUE = CONV STRING( <GEN>-TEL_NUMBER )     IV_REQID = LV_REQID IV_LINE = LV_LINE ).
*    zcl_fa25sap07_validator=>check_required( iv_field = 'ADDR_VALID_FROM' iv_value = CONV string( <gen>-addr_valid_from ) iv_reqid = lv_reqid iv_line = lv_line ).

        "--- Domain checks ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'BP_TYPE'   IV_VALUE = CONV STRING( <GEN>-BP_TYPE )   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'GROUPING'  IV_VALUE = CONV STRING( <GEN>-GROUPING )  IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'POST_CODE' IV_VALUE = CONV STRING( <GEN>-POST_CODE ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'COUNTRY'   IV_VALUE = CONV STRING( <GEN>-COUNTRY )   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'REGION'    IV_VALUE = CONV STRING( <GEN>-REGION )    IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_GEN' IV_FIELD = 'LANGU'     IV_VALUE = CONV STRING( <GEN>-LANGU )     IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        "--- Title logic ---
        CASE <GEN>-BP_TYPE.
          WHEN '1' OR '3'. "Person / Group
            IF <GEN>-TITLE IS INITIAL OR ( <GEN>-TITLE <> 'Mr.' AND <GEN>-TITLE <> 'Ms.' ).
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR( IV_REQID = LV_REQID IV_FIELD = 'TITLE'
                IV_MSG = |For BP Type { <GEN>-BP_TYPE }, Title must be 'Mr.' or 'Ms.'.| ).
            ENDIF.
          WHEN '2'. "Organization
            IF <GEN>-TITLE <> 'Company'.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR( IV_REQID = LV_REQID IV_FIELD = 'TITLE'
                IV_MSG = |For Organization (Type 2), Title must be 'Company' only.| ).
            ENDIF.
        ENDCASE.

        "--- Name logic by BP Type ---
        CASE <GEN>-BP_TYPE.
          WHEN '1'.
            IF <GEN>-FIRST_NAME IS INITIAL OR <GEN>-LAST_NAME IS INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR( IV_REQID = LV_REQID IV_FIELD = 'FIRST_NAME'
                IV_MSG = |For Person, First and Last Name are mandatory.| ).
            ENDIF.
            IF <GEN>-NAME1 IS NOT INITIAL OR <GEN>-NAME2 IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR( IV_REQID = LV_REQID IV_FIELD = 'NAME1'
                IV_MSG = |For Person, Name1/Name2 must be blank.| ).
            ENDIF.
          WHEN '2' OR '3'.
            IF <GEN>-NAME1 IS INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR( IV_REQID = LV_REQID IV_FIELD = 'NAME1'
                IV_MSG = |For Organization/Group, Name1 is required.| ).
            ENDIF.
            IF <GEN>-FIRST_NAME IS NOT INITIAL OR <GEN>-LAST_NAME IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR( IV_REQID = LV_REQID IV_FIELD = 'FIRST_NAME'
                IV_MSG = |For Organization/Group, First/Last Name must be blank.| ).
            ENDIF.
        ENDCASE.

        "--- Check length & special (text/contact) ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'NAME1'      IV_VALUE = CONV STRING( <GEN>-NAME1 )      IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'NAME1'      IV_VALUE = CONV STRING( <GEN>-NAME1 )      IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'NAME2'      IV_VALUE = CONV STRING( <GEN>-NAME2 )      IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'NAME2'      IV_VALUE = CONV STRING( <GEN>-NAME2 )      IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'FIRST_NAME'  IV_VALUE = CONV STRING( <GEN>-FIRST_NAME )  IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'FIRST_NAME'  IV_VALUE = CONV STRING( <GEN>-FIRST_NAME )  IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'LAST_NAME'   IV_VALUE = CONV STRING( <GEN>-LAST_NAME )   IV_MAXLEN = 40 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'LAST_NAME'   IV_VALUE = CONV STRING( <GEN>-LAST_NAME )   IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'STREET'  IV_VALUE = CONV STRING( <GEN>-STREET )  IV_MAXLEN = 60  IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'EMAIL'   IV_VALUE = CONV STRING( <GEN>-EMAIL )   IV_MAXLEN = 241 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'TEL_NUMBER' IV_VALUE = CONV STRING( <GEN>-TEL_NUMBER ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
      ENDLOOP.

      PERFORM LOG_VALIDATION_ERRORS USING 'GEN'.

    WHEN 'FI'.
      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
      CLEAR GT_FI.
      LOOP AT GT_FI_ALV ASSIGNING FIELD-SYMBOL(<ALV_FI>).
        APPEND INITIAL LINE TO GT_FI ASSIGNING FIELD-SYMBOL(<STG_FI>).
        MOVE-CORRESPONDING <ALV_FI> TO <STG_FI>.
      ENDLOOP.
      "------------------------------------------------------------
      " Validate FI DATA
      "------------------------------------------------------------
      LOOP AT GT_FI ASSIGNING FIELD-SYMBOL(<FI>).
        LV_CHECKED += 1. LV_LINE = SY-TABIX. LV_REQID = <FI>-REQ_ID.

        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'BUKRS' IV_VALUE = CONV STRING( <FI>-BUKRS ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'AKONT' IV_VALUE = CONV STRING( <FI>-AKONT ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_FI' IV_FIELD = 'BUKRS' IV_VALUE = CONV STRING( <FI>-BUKRS ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_FI' IV_FIELD = 'AKONT' IV_VALUE = CONV STRING( <FI>-AKONT ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'KUNNR' IV_VALUE = CONV STRING( <FI>-KUNNR ) IV_MAXLEN = 10 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'KUNNR' IV_VALUE = CONV STRING( <FI>-KUNNR ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
      ENDLOOP.

      PERFORM LOG_VALIDATION_ERRORS USING 'FI'.

    WHEN 'SA'.
      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
      CLEAR GT_SA.
      LOOP AT GT_SA_ALV ASSIGNING FIELD-SYMBOL(<ALV_SA>).
        APPEND INITIAL LINE TO GT_SA ASSIGNING FIELD-SYMBOL(<STG_SA>).
        MOVE-CORRESPONDING <ALV_SA> TO <STG_SA>.
      ENDLOOP.
      "------------------------------------------------------------
      " Validate SALES AREA DATA
      "------------------------------------------------------------
      LOOP AT GT_SA ASSIGNING FIELD-SYMBOL(<SA>).
        LV_CHECKED += 1. LV_LINE = SY-TABIX. LV_REQID = <SA>-REQ_ID.

        "--- Required fields ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'VKORG' IV_VALUE = CONV STRING( <SA>-VKORG ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'VTWEG' IV_VALUE = CONV STRING( <SA>-VTWEG ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'SPART' IV_VALUE = CONV STRING( <SA>-SPART ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'VKBUR' IV_VALUE = CONV STRING( <SA>-VKBUR ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'WAERS' IV_VALUE = CONV STRING( <SA>-WAERS ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'KALKS' IV_VALUE = CONV STRING( <SA>-KALKS ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'LPRIO' IV_VALUE = CONV STRING( <SA>-LPRIO ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'VWERK' IV_VALUE = CONV STRING( <SA>-VWERK ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'VSBED' IV_VALUE = CONV STRING( <SA>-VSBED ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'INCO1' IV_VALUE = CONV STRING( <SA>-INCO1 ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'INCO2_L' IV_VALUE = CONV STRING( <SA>-INCO2_L ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        "--- Domain + relationship ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'VKORG' IV_VALUE = CONV STRING( <SA>-VKORG ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'VTWEG' IV_VALUE = CONV STRING( <SA>-VTWEG ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'SPART' IV_VALUE = CONV STRING( <SA>-SPART ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN( IV_TABNAME = 'ZCUST_BP_STG_SA' IV_FIELD = 'VWERK' IV_VALUE = CONV STRING( <SA>-VWERK ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        SELECT SINGLE VKORG FROM TVTA
          WHERE VKORG = @<SA>-VKORG AND VTWEG = @<SA>-VTWEG AND SPART = @<SA>-SPART
          INTO @DATA(LV_TVTA).
        IF SY-SUBRC <> 0.
          ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR_MULTI(
            IV_REQID = LV_REQID
            IT_FIELDS = VALUE #( ( 'VKORG' ) ( 'VTWEG' ) ( 'SPART' ) )
            IV_MSG = |Invalid Sales Area combination ({ <SA>-VKORG }, { <SA>-VTWEG }, { <SA>-SPART }) not found in TVTA.| ).
        ENDIF.

        "--- Length + special checks ---
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'BZIRK' IV_VALUE = CONV STRING( <SA>-BZIRK ) IV_MAXLEN = 6 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'BZIRK' IV_VALUE = CONV STRING( <SA>-BZIRK ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'KDGRP' IV_VALUE = CONV STRING( <SA>-KDGRP ) IV_MAXLEN = 2 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'KDGRP' IV_VALUE = CONV STRING( <SA>-KDGRP ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'AWAHR' IV_VALUE = CONV STRING( <SA>-AWAHR ) IV_MAXLEN = 3 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'AWAHR' IV_VALUE = CONV STRING( <SA>-AWAHR ) IV_REQID = LV_REQID IV_LINE = LV_LINE ).
      ENDLOOP.

      PERFORM LOG_VALIDATION_ERRORS USING 'SA'.

*    --------------------------------------------------------------------*
*     Validate Credit (CR) Section
*    --------------------------------------------------------------------*
    WHEN 'CR'.
      CLEAR ZCL_FA25SAP07_VALIDATOR=>GT_ERROR.
      CLEAR GT_CR.

      "Đưa dữ liệu ALV về staging format
      LOOP AT GT_CR_ALV ASSIGNING FIELD-SYMBOL(<ALV_CR>).
        APPEND INITIAL LINE TO GT_CR ASSIGNING FIELD-SYMBOL(<STG_CR>).
        MOVE-CORRESPONDING <ALV_CR> TO <STG_CR>.
      ENDLOOP.

      LOOP AT GT_CR ASSIGNING FIELD-SYMBOL(<CR>).
        LV_CHECKED += 1.
        LV_LINE = SY-TABIX.
        LV_REQID = <CR>-REQ_ID.

*    --------------------------------------------------------------------*
*     1️⃣ Check Required Fields (các field bắt buộc)
*    --------------------------------------------------------------------*
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'SEGMENT'
                                                 IV_VALUE = CONV STRING( <CR>-SEGMENT )
                                                 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'LIMIT_RULE'
                                                 IV_VALUE = CONV STRING( <CR>-LIMIT_RULE )
                                                 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'CHECK_RULE'
                                                 IV_VALUE = CONV STRING( <CR>-CHECK_RULE )
                                                 IV_REQID = LV_REQID IV_LINE = LV_LINE ).
        ZCL_FA25SAP07_VALIDATOR=>CHECK_REQUIRED( IV_FIELD = 'CREDIT_GROUP'
                                                 IV_VALUE = CONV STRING( <CR>-CREDIT_GROUP )
                                                 IV_REQID = LV_REQID IV_LINE = LV_LINE ).

*    --------------------------------------------------------------------*
*     2️⃣ Check forbidden / system fields (user không được nhập)
*    --------------------------------------------------------------------*
        DATA: LT_FORBIDDEN TYPE ZCL_FA25SAP07_VALIDATOR=>TY_FIELD.

*        APPEND 'REQ_ID'          TO LT_FORBIDDEN.
        APPEND 'PARTNER'         TO LT_FORBIDDEN.
        APPEND 'CREATED_BY'      TO LT_FORBIDDEN.
        APPEND 'CREATED_AT'      TO LT_FORBIDDEN.
        APPEND 'CHANGED_BY'      TO LT_FORBIDDEN.
        APPEND 'CHANGED_AT'      TO LT_FORBIDDEN.
        APPEND 'RATING_CHG_DATE' TO LT_FORBIDDEN.
*        APPEND 'LIM_VAL_DATE_REQ'  TO LT_FORBIDDEN.

        LOOP AT LT_FORBIDDEN INTO DATA(LV_FIELD).
          ASSIGN COMPONENT LV_FIELD OF STRUCTURE <CR> TO FIELD-SYMBOL(<FVAL>).
          IF SY-SUBRC = 0 AND <FVAL> IS NOT INITIAL.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
              IV_REQID = LV_REQID IV_FIELD = LV_FIELD
              IV_MSG   = |Field { LV_FIELD } is system-controlled. Do not fill.| ).
          ENDIF.
        ENDLOOP.

*    --------------------------------------------------------------------*
*     3️⃣ Domain / existence validation
*    --------------------------------------------------------------------*
        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN(
           IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'CREDIT_GROUP'
           IV_VALUE   = CONV STRING( <CR>-CREDIT_GROUP )
           IV_REQID   = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN(
           IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'CHECK_RULE'
           IV_VALUE   = CONV STRING( <CR>-CHECK_RULE )
           IV_REQID   = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_DOMAIN(
           IV_TABNAME = 'ZCUST_BP_STG_CR' IV_FIELD = 'LIMIT_RULE'
           IV_VALUE   = CONV STRING( <CR>-LIMIT_RULE )
           IV_REQID   = LV_REQID IV_LINE = LV_LINE ).

*    --------------------------------------------------------------------*
*     4️⃣ Text field format check
*    --------------------------------------------------------------------*
        ZCL_FA25SAP07_VALIDATOR=>CHECK_LENGTH( IV_FIELD = 'BLOCK_REASON'
                                               IV_VALUE = CONV STRING( <CR>-BLOCK_REASON )
                                               IV_MAXLEN = 2
                                               IV_REQID = LV_REQID IV_LINE = LV_LINE ).

        ZCL_FA25SAP07_VALIDATOR=>CHECK_SPECIAL( IV_FIELD = 'BLOCK_REASON'
                                                IV_VALUE = CONV STRING( <CR>-BLOCK_REASON )
                                                IV_REQID = LV_REQID IV_LINE = LV_LINE ).

*    --------------------------------------------------------------------*
*     5️⃣ Logic cho Scoring & Risk Class
*    --------------------------------------------------------------------*
        IF <CR>-LIMIT_RULE IS NOT INITIAL.

          IF <CR>-LIMIT_RULE = 'STANDARD'.
            "Cho phép nhập tay, nhưng nếu nhập Score mà thiếu Risk_Class -> auto-derive
            IF <CR>-SCORE IS NOT INITIAL AND <CR>-RISK_CLASS IS INITIAL.
              PERFORM EVALUATE_CREDIT_SCORE USING <CR>-REQ_ID
                                                  <CR>-SEGMENT
                                                  <CR>-LIMIT_RULE
                                                  <CR>-CHECK_RULE
                                                  <CR>-CREDIT_GROUP
                                            CHANGING <CR>-SCORE
                                                     <CR>-RISK_CLASS
                                                     <CR>-VALID_TO.
            ENDIF.

          ELSE.
            "Non-standard: không được nhập tay score/risk
            IF <CR>-SCORE IS NOT INITIAL OR <CR>-RISK_CLASS IS NOT INITIAL.
              ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
                 IV_REQID = LV_REQID IV_FIELD = 'SCORE'
                 IV_MSG   = 'For non-STANDARD rules, Score and Risk Class must be system-calculated.' ).
            ENDIF.

            "Tự evaluate bằng class
            IF <CR>-CREDIT_GROUP IS NOT INITIAL AND
               <CR>-CHECK_RULE   IS NOT INITIAL AND
               <CR>-SEGMENT      IS NOT INITIAL.
              PERFORM EVALUATE_CREDIT_SCORE USING <CR>-REQ_ID
                                                  <CR>-SEGMENT
                                                  <CR>-LIMIT_RULE
                                                  <CR>-CHECK_RULE
                                                  <CR>-CREDIT_GROUP
                                            CHANGING <CR>-SCORE
                                                     <CR>-RISK_CLASS
                                                     <CR>-VALID_TO.
            ENDIF.
          ENDIF.
        ENDIF.

*    --------------------------------------------------------------------*
*     6️⃣ Validate cờ hạn mức (LIMIT_DEFINED / LIMIT_NOT_DEFINED)
*    --------------------------------------------------------------------*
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
            <CR>-LIMIT = 0.  "auto-fill
          ENDIF.

          IF <CR>-LIM_VAL_DATE_REQ IS INITIAL.
            <CR>-LIM_VAL_DATE_REQ = SY-DATUM + 365.
            ZCL_FA25SAP07_VALIDATOR=>ADD_ERROR(
              IV_REQID = LV_REQID IV_FIELD = 'LIM_VAL_DATE_REQ'
              IV_MSG   = 'Limit Valid-To auto-set to +365 days (default).' ).
          ENDIF.
        ENDIF.

*    --------------------------------------------------------------------*
*     7️⃣ Validate Block Reason relationship
*    --------------------------------------------------------------------*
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

*    --------------------------------------------------------------------*
*     8️⃣ Validate date / numeric consistency
*    --------------------------------------------------------------------*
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
      ENDLOOP.

*--------------------------------------------------------------------*
* 🔟 Log result
*--------------------------------------------------------------------*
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
  " Nếu lỗi quá 100 dòng → bắt upload lại file
  "------------------------------------------------------------
  IF LV_ERRCNT >= 100.
    DATA(lv_msg_over) =
          |There are { lv_errcnt } errors detected.| &&
          | The data does not meet the validation requirements.| &&
          | ❗ Please correct them in the Excel file and upload again.|.

    PERFORM POPUP_INFO USING 'Validation Failed' LV_MSG_OVER.

    CASE IV_TYPE.
      WHEN 'GEN'.
        CLEAR GT_GEN.
        IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->REFRESH_TABLE_DISPLAY( ). ENDIF.
      WHEN 'FI'.
        CLEAR GT_FI.
        IF GO_ALV_FI IS BOUND. GO_ALV_FI->REFRESH_TABLE_DISPLAY( ). ENDIF.
      WHEN 'SA'.
        CLEAR GT_SA.
        IF GO_ALV_SA IS BOUND. GO_ALV_SA->REFRESH_TABLE_DISPLAY( ). ENDIF.
      WHEN 'CR'.
        CLEAR GT_CR.
        IF GO_ALV_CR IS BOUND. GO_ALV_CR->REFRESH_TABLE_DISPLAY( ). ENDIF.
    ENDCASE.

    RETURN.
  ENDIF.

  "------------------------------------------------------------
  " Nếu số lỗi < 100: hiển thị highlight trên ALV
  "------------------------------------------------------------
  IF LV_ERRCNT > 0.
    DATA(lv_msg_warn) = |{ lv_errcnt } errors detected.| &&
                        | Please check the rows highlighted in red in the ALV.|.

    PERFORM POPUP_INFO USING 'Validation Warning' LV_MSG_WARN.
    PERFORM HIGHLIGHT_CELLS USING LT_ERRS.

  ELSE.
    DATA(lv_msg_ok)   = |All { iv_type } data is valid.|.
    PERFORM POPUP_INFO USING 'Validation OK' LV_MSG_OK.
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
    MESSAGE 'Please validate first before SUBMIT' TYPE 'I'.
    RETURN.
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
        IV_APPROVER   = LV_APPROVER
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
  IF lv_failed > 0.
    lv_msg = |Successfully SUBMITTED { lv_count } REQ_ID, { lv_failed } failed.| .
    PERFORM popup_info USING 'SUBMIT Partial Success' lv_msg.
  ELSE.
    DATA(lv_req_list) = ''.
    LOOP AT lt_post_req INTO lv_reqid.
      IF lv_req_list IS INITIAL.
        lv_req_list = lv_reqid.
      ELSE.
        lv_req_list = lv_req_list && ',' && lv_reqid.
      ENDIF.
    ENDLOOP.

    lv_msg = |Posted { lv_count } REQ_ID: { lv_req_list }.|
           && |CR posted only for READY rows.|.
    PERFORM popup_info USING 'Done' lv_msg.
  ENDIF.
ENDFORM.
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
    MESSAGE 'No Sales Organization found for this Company Code' TYPE 'I'.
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

  DATA: LT_VALUES    TYPE VRM_VALUES,
        LT_VALUES_BP TYPE VRM_VALUES.

  LT_VALUES = VALUE VRM_VALUES( ( KEY = 'SUBMITTED' )
                                ( KEY = 'IMPORTED' )
                                ( KEY = 'REJECTED' )
                                ( KEY = 'REWORK' ) ).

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

  LT_VALUES_BP = VALUE VRM_VALUES( ( KEY = '1' TEXT = 'Person' )
                                ( KEY = '2' TEXT = 'Organization')
                                ( KEY = '3' TEXT = 'Group') ).

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      ID              = 'GV_CREATE_BY'
      VALUES          = LT_VALUES_BP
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
*--------------------------------------------------------------------*
* Form EXPORT_ERROR_DATA (Design Enhanced)
*--------------------------------------------------------------------*
FORM EXPORT_ERROR_DATA .

  DATA: LT_ERR_ALL TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_GEN TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_FI  TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_SA  TYPE TABLE OF ZCUST_BP_STG_ERR,
        LT_ERR_CR  TYPE TABLE OF ZCUST_BP_STG_ERR.

  DATA: LT_REQ_GEN TYPE TABLE OF ZEFA25_REQ_ID,
        LT_REQ_FI  TYPE TABLE OF ZEFA25_REQ_ID,
        LT_REQ_SA  TYPE TABLE OF ZEFA25_REQ_ID,
        LT_REQ_CR  TYPE TABLE OF ZEFA25_REQ_ID.

  DATA: LO_EXCEL       TYPE REF TO ZCL_EXCEL,
        LO_WRITER      TYPE REF TO ZCL_EXCEL_WRITER_2007,
        LV_PATH        TYPE STRING,
        LV_FULL        TYPE STRING,
        LV_USER        TYPE SYUNAME,
        LV_MSG         TYPE STRING,
        LV_FILE        TYPE STRING,
        LV_USER_ACTION TYPE I.

  LV_USER = SY-UNAME.

  "==============================================================
  " 1️⃣ Lấy toàn bộ lỗi UNFIXED của user
  "==============================================================
  SELECT * FROM ZCUST_BP_STG_ERR
    INTO TABLE LT_ERR_ALL
    WHERE CREATED_BY = LV_USER
      AND STATUS     = 'UNFIXED'.

  IF LT_ERR_ALL IS INITIAL.
    SELECT * FROM ZCUST_BP_STG_ERR
      INTO TABLE LT_ERR_ALL
      WHERE CREATED_BY = LV_USER.
  ENDIF.

  IF LT_ERR_ALL IS INITIAL.
    PERFORM POPUP_INFO USING 'No Errors' 'Không có lỗi nào để export.'.
    RETURN.
  ENDIF.

  "==============================================================
  " 2️⃣ Chia theo bảng GEN/FI/SA
  "==============================================================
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
  " 3️⃣ Đọc dữ liệu staging tương ứng
  "==============================================================
  DATA: LT_GEN TYPE TABLE OF ZCUST_BP_STG_GEN,
        LT_FI  TYPE TABLE OF ZCUST_BP_STG_FI,
        LT_SA  TYPE TABLE OF ZCUST_BP_STG_SA,
        LT_CR  TYPE TABLE OF ZCUST_BP_STG_CR.

  IF NOT LT_REQ_GEN IS INITIAL.
    SELECT * FROM ZCUST_BP_STG_GEN
      FOR ALL ENTRIES IN @LT_REQ_GEN
      WHERE REQ_ID = @LT_REQ_GEN-TABLE_LINE
      INTO TABLE @LT_GEN.
  ENDIF.

  IF NOT LT_REQ_FI IS INITIAL.
    SELECT * FROM ZCUST_BP_STG_FI
      FOR ALL ENTRIES IN @LT_REQ_FI
      WHERE REQ_ID = @LT_REQ_FI-TABLE_LINE
      INTO TABLE @LT_FI.
  ENDIF.

  IF NOT LT_REQ_SA IS INITIAL.
    SELECT * FROM ZCUST_BP_STG_SA
      FOR ALL ENTRIES IN @LT_REQ_SA
      WHERE REQ_ID = @LT_REQ_SA-TABLE_LINE
      INTO TABLE @LT_SA.
  ENDIF.

  IF NOT LT_REQ_CR IS INITIAL.
    SELECT * FROM ZCUST_BP_STG_CR
      FOR ALL ENTRIES IN @LT_REQ_CR
      WHERE REQ_ID = @LT_REQ_CR-TABLE_LINE
      INTO TABLE @LT_CR.
  ENDIF.

  "==============================================================
  " 4️⃣ Tạo workbook và sheet
  "==============================================================
  CREATE OBJECT LO_EXCEL.

  "=== Add styled summary sheet ===
  PERFORM ADD_SUMMARY_SHEET USING LO_EXCEL LT_ERR_ALL.

  "=== Add detailed error sheets ===
  PERFORM ADD_ERROR_SHEET USING LO_EXCEL 'GEN Errors' LT_GEN LT_ERR_GEN.
  PERFORM ADD_ERROR_SHEET USING LO_EXCEL 'FI Errors'  LT_FI  LT_ERR_FI.
  PERFORM ADD_ERROR_SHEET USING LO_EXCEL 'SA Errors'  LT_SA  LT_ERR_SA.
  PERFORM ADD_ERROR_SHEET USING LO_EXCEL 'CR Errors'  LT_CR  LT_ERR_CR.

  "==============================================================
  " 5️⃣ Ghi file Excel
  "==============================================================
  CREATE OBJECT LO_WRITER.

  CALL FUNCTION 'GUI_FILE_SAVE_DIALOG'
    EXPORTING
      DEFAULT_EXTENSION = 'xlsx'
      DEFAULT_FILE_NAME = 'BP_Error_FixPack.xlsx'
    IMPORTING
      FILENAME          = LV_FILE
      PATH              = LV_PATH
      FULLPATH          = LV_FULL
      USER_ACTION       = LV_USER_ACTION.

  IF LV_FULL IS INITIAL.
    PERFORM POPUP_INFO USING 'Cancelled' 'User cancelled export.'.
    RETURN.
  ENDIF.

  DATA: LV_XSTR TYPE XSTRING,
        LT_BIN  TYPE SOLIX_TAB,
        LV_SIZE TYPE I.

  LV_XSTR = LO_WRITER->ZIF_EXCEL_WRITER~WRITE_FILE( LO_EXCEL ).

  CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
    EXPORTING
      BUFFER        = LV_XSTR
    IMPORTING
      OUTPUT_LENGTH = LV_SIZE
    TABLES
      BINARY_TAB    = LT_BIN.

  CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD(
    EXPORTING FILENAME = LV_FULL FILETYPE = 'BIN' BIN_FILESIZE = LV_SIZE
    CHANGING  DATA_TAB = LT_BIN ).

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

  CALL SCREEN 0200.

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
      GS_GEN-FIRST_NAME = GV_GEN-NAME1.
      GS_GEN-LAST_NAME  = GV_GEN-NAME2.
    WHEN OTHERS.
      GS_GEN-NAME1 = GV_GEN-NAME1.
      GS_GEN-NAME2 = GV_GEN-NAME2.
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
    GS_TAX-ALAND = GS_OUTPUT_TAX-TALND.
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

  IF SY-SUBRC = 0.
    COMMIT WORK AND WAIT.
    MESSAGE S003(ZCRP_MSG) WITH GS_REQ_HDR-REQ_ID.
  ELSE.
    ROLLBACK WORK.
    MESSAGE E004(ZCRP_MSG).
  ENDIF.

  TRY.
      ZCL_CRP_WF_LEAD_OBJ=>raise_event_created(
        EXPORTING
          iv_request_id = GS_REQ_HDR-REQ_ID
          iv_approver   = LV_APPROVER
        IMPORTING
          es_return     = DATA(ls_return)
      ).

      IF ls_return-type = 'E' OR ls_return-type = 'A'.
        MESSAGE |Dữ liệu đã được tạo, nhưng gặp lỗi khi gọi method raise: { ls_return-message }| TYPE 'E'.
      ELSE.
        COMMIT WORK.
        GD_SCREEN_MODE = GC_MODE_DISPLAY.
        MESSAGE |Tạo dữ liệu và gửi tín hiệu workflow thành công cho REQ_ID: { GS_REQ_HDR-REQ_ID }| TYPE 'S'.
      ENDIF.
    CATCH cx_static_check cx_sy_dyn_call_illegal_method.
      MESSAGE 'Lỗi nghiêm trọng: Class hoặc Method `zz_cust_workflow_crp=>raise_event_created` không tìm thấy.' TYPE 'E'.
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
    FROM TVTA AS A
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
  FROM TVTA AS A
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
  FROM TVTA AS A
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
*&---------------------------------------------------------------------*
*& Form REFRESH_ALV_DATA_0400
*&   - View Mode = 'A': Admin view, đọc 4 staging table GEN/FI/SA/CR
*&   - View Mode = 'U': User view, đọc ZCUST_BP_REQ_HDR
*&   - Áp dụng filter: GV_FILT_STATUS, GV_FILT_DATE_LOW/HIGH
*&---------------------------------------------------------------------*
FORM refresh_alv_data_0400.

  CLEAR gt_report.

  "=== Load decision comments for all REQ_ID ===
  DATA: lt_decision TYPE TABLE OF zcust_bp_req_hdr.

  SELECT req_id,
         decision_comments
    FROM zcust_bp_req_hdr
    INTO CORRESPONDING FIELDS OF TABLE @lt_decision.

  "============================================================
  " 0) Nếu chưa chọn thì mặc định Admin view
  "============================================================
  IF gv_view_mode IS INITIAL.
    gv_view_mode = 'A'.
  ENDIF.

  "------------------------------------------------------------
  " 1) USER VIEW MODE
  "------------------------------------------------------------
  IF gv_view_mode = 'U'.

    DATA: lt_hdr TYPE TABLE OF zcust_bp_req_hdr.

    SELECT req_id,
           status,
           requester,
           submitted_on
      FROM zcust_bp_req_hdr
      INTO CORRESPONDING FIELDS OF TABLE @lt_hdr
      WHERE status IN ('APPROVED','REJECTED','REWORK').

    LOOP AT lt_hdr ASSIGNING FIELD-SYMBOL(<hdr>).

      IF gv_flt_reqid IS NOT INITIAL
         AND <hdr>-req_id <> gv_flt_reqid.
        CONTINUE.
      ENDIF.

      IF gv_flt_status IS NOT INITIAL
         AND <hdr>-status <> gv_flt_status.
        CONTINUE.
      ENDIF.

      APPEND VALUE ty_report(
         req_id       = <hdr>-req_id
         status       = <hdr>-status
         created_by   = <hdr>-requester
         created_at   = <hdr>-submitted_on
         entity       = 'HD'
         message_text = space ) TO gt_report.
    ENDLOOP.

  "------------------------------------------------------------
  " 2) ADMIN VIEW MODE
  "------------------------------------------------------------
  ELSE.

    DATA: lt_gen TYPE TABLE OF zcust_bp_stg_gen,
          lt_fi  TYPE TABLE OF zcust_bp_stg_fi,
          lt_sa  TYPE TABLE OF zcust_bp_stg_sa,
          lt_cr  TYPE TABLE OF zcust_bp_stg_cr,
          lt_log TYPE TABLE OF zcust_bp_log.

    " GEN
    SELECT req_id, status, created_by, created_at
      FROM zcust_bp_stg_gen
      INTO CORRESPONDING FIELDS OF TABLE @lt_gen.

    LOOP AT lt_gen ASSIGNING FIELD-SYMBOL(<gen>).

      IF gv_flt_reqid IS NOT INITIAL
         AND <gen>-req_id <> gv_flt_reqid.
        CONTINUE.
      ENDIF.

      IF gv_flt_status IS NOT INITIAL
         AND <gen>-status <> gv_flt_status.
        CONTINUE.
      ENDIF.

      IF gv_flt_created_by IS NOT INITIAL
         AND <gen>-created_by <> gv_flt_created_by.
        CONTINUE.
      ENDIF.

      APPEND VALUE ty_report(
        req_id       = <gen>-req_id
        status       = <gen>-status
        created_by   = <gen>-created_by
        created_at   = <gen>-created_at
        entity       = 'GE'
        message_text = space ) TO gt_report.
    ENDLOOP.

    " FI
    SELECT req_id, status, created_by, created_at
      FROM zcust_bp_stg_fi
      INTO CORRESPONDING FIELDS OF TABLE @lt_fi.

    LOOP AT lt_fi ASSIGNING FIELD-SYMBOL(<fi>).

      IF gv_flt_reqid IS NOT INITIAL
         AND <fi>-req_id <> gv_flt_reqid.
        CONTINUE.
      ENDIF.

      IF gv_flt_status IS NOT INITIAL
         AND <fi>-status <> gv_flt_status.
        CONTINUE.
      ENDIF.

      IF gv_flt_created_by IS NOT INITIAL
         AND <fi>-created_by <> gv_flt_created_by.
        CONTINUE.
      ENDIF.

      APPEND VALUE ty_report(
        req_id       = <fi>-req_id
        status       = <fi>-status
        created_by   = <fi>-created_by
        created_at   = <fi>-created_at
        entity       = 'FI'
        message_text = space ) TO gt_report.
    ENDLOOP.

    " SA
    SELECT req_id, status, created_by, created_at
      FROM zcust_bp_stg_sa
      INTO CORRESPONDING FIELDS OF TABLE @lt_sa.

    LOOP AT lt_sa ASSIGNING FIELD-SYMBOL(<sa>).

      IF gv_flt_reqid IS NOT INITIAL
         AND <sa>-req_id <> gv_flt_reqid.
        CONTINUE.
      ENDIF.

      IF gv_flt_status IS NOT INITIAL
         AND <sa>-status <> gv_flt_status.
        CONTINUE.
      ENDIF.

      IF gv_flt_created_by IS NOT INITIAL
         AND <sa>-created_by <> gv_flt_created_by.
        CONTINUE.
      ENDIF.

      APPEND VALUE ty_report(
        req_id       = <sa>-req_id
        status       = <sa>-status
        created_by   = <sa>-created_by
        created_at   = <sa>-created_at
        entity       = 'SA'
        message_text = space ) TO gt_report.
    ENDLOOP.

    " CR
    SELECT req_id, status, created_by, created_at
      FROM zcust_bp_stg_cr
      INTO CORRESPONDING FIELDS OF TABLE @lt_cr.

    LOOP AT lt_cr ASSIGNING FIELD-SYMBOL(<cr>).

      IF gv_flt_reqid IS NOT INITIAL
         AND <cr>-req_id <> gv_flt_reqid.
        CONTINUE.
      ENDIF.

      IF gv_flt_status IS NOT INITIAL
         AND <cr>-status <> gv_flt_status.
        CONTINUE.
      ENDIF.

      IF gv_flt_created_by IS NOT INITIAL
         AND <cr>-created_by <> gv_flt_created_by.
        CONTINUE.
      ENDIF.

      APPEND VALUE ty_report(
        req_id       = <cr>-req_id
        status       = <cr>-status
        created_by   = <cr>-created_by
        created_at   = <cr>-created_at
        entity       = 'CR'
        message_text = space ) TO gt_report.
    ENDLOOP.

    " LOG
    SELECT req_id, message
      FROM zcust_bp_log
      INTO CORRESPONDING FIELDS OF TABLE @lt_log.

    LOOP AT gt_report ASSIGNING FIELD-SYMBOL(<rep>).
      READ TABLE lt_log WITH KEY req_id = <rep>-req_id INTO DATA(ls_log).
      IF sy-subrc = 0.
        <rep>-message_text = ls_log-message.
      ENDIF.
    ENDLOOP.

  ENDIF.

  "=== Merge decision comments into message ===
  LOOP AT gt_report ASSIGNING FIELD-SYMBOL(<m>).

    READ TABLE lt_decision INTO DATA(ls_dec)
         WITH KEY req_id = <m>-req_id.

    IF sy-subrc = 0 AND ls_dec-decision_comments IS NOT INITIAL.

      IF <m>-message_text IS INITIAL.
        <m>-message_text = ls_dec-decision_comments.
      ELSE.
        CONCATENATE <m>-message_text
                    ` | Note: `
                    ls_dec-decision_comments
               INTO <m>-message_text.
      ENDIF.

    ENDIF.

    "=== Filter by keyword in message ===
    IF gv_filt_keyword IS NOT INITIAL
       AND <m>-message_text NS gv_filt_keyword.
      DELETE gt_report INDEX sy-tabix.
      CONTINUE.
    ENDIF.

  ENDLOOP.

  IF go_alv_0400 IS BOUND.
    go_alv_0400->refresh_table_display( ).
  ENDIF.

  MESSAGE |Report loaded successfully ({ lines( gt_report ) } rows).| TYPE 'S'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form APPLY_FILTER_0401 (FINAL)
*&---------------------------------------------------------------------*
FORM apply_filter_0401.

  DATA: lt_hdr   TYPE TABLE OF zcust_bp_req_hdr,
        ls_where TYPE string,
        lv_and   TYPE string.

  lv_and = ` AND `.

  "===============================================================
  " BUILD WHERE CONDITION
  "===============================================================
  IF gv_flt_reqid IS NOT INITIAL.
    ls_where = ls_where && lv_and &&
               | req_id = '{ gv_flt_reqid }' |.
  ENDIF.

  IF gv_flt_reqtype IS NOT INITIAL.
    ls_where = ls_where && lv_and &&
               | req_type = '{ gv_flt_reqtype }' |.
  ENDIF.

  IF gv_flt_status IS NOT INITIAL AND gv_flt_status <> 'ALL'.
    ls_where = ls_where && lv_and &&
               | status = '{ gv_flt_status }' |.
  ENDIF.

  IF gv_flt_created_by IS NOT INITIAL.
    ls_where = ls_where && lv_and &&
               | created_by = '{ gv_flt_created_by }' |.
  ENDIF.

  IF gv_flt_bp IS NOT INITIAL.
    ls_where = ls_where && lv_and &&
               | bp_number = '{ gv_flt_bp }' |.
  ENDIF.

  IF gv_flt_date_from IS NOT INITIAL.
    ls_where = ls_where && lv_and &&
               | submitted_on >= '{ gv_flt_date_from }' |.
  ENDIF.

  IF gv_flt_date_to IS NOT INITIAL.
    ls_where = ls_where && lv_and &&
               | submitted_on <= '{ gv_flt_date_to }' |.
  ENDIF.

  "Xóa AND đầu tiên nếu có
  IF ls_where CS lv_and.
    SHIFT ls_where BY 5 PLACES.
  ENDIF.

  "===============================================================
  " SELECT DATA
  "===============================================================
  IF ls_where IS INITIAL.
    SELECT *
      FROM zcust_bp_req_hdr
      ORDER BY created_at DESCENDING
      INTO TABLE @lt_hdr.
  ELSE.
    SELECT *
      FROM zcust_bp_req_hdr
      WHERE (ls_where)
      ORDER BY created_at DESCENDING
      INTO TABLE @lt_hdr.
  ENDIF.

  "===============================================================
  " MAP SANG GT_MON_0401 (OUTTAB CHO ALV GRID)
  "===============================================================
  CLEAR gt_mon_0401.

  LOOP AT lt_hdr ASSIGNING FIELD-SYMBOL(<hdr>).

    CLEAR gs_mon_0401.

    gs_mon_0401-req_id            = <hdr>-req_id.
    gs_mon_0401-req_type          = <hdr>-req_type.
    gs_mon_0401-status            = <hdr>-status.
    gs_mon_0401-created_by        = <hdr>-created_by.
    gs_mon_0401-submitted_on      = <hdr>-submitted_on.
    gs_mon_0401-bp_number         = <hdr>-bp_number.
    gs_mon_0401-decision_comments = <hdr>-decision_comments.

    "=== ICON MAPPING ===
    CASE <hdr>-status.
      WHEN 'READY'.
        gs_mon_0401-icon = icon_led_yellow.
      WHEN 'SUBMITTED'.
        gs_mon_0401-icon = icon_led_yellow.
      WHEN 'APPROVED' OR 'POSTED'.
        gs_mon_0401-icon = icon_led_green.
      WHEN 'REJECTED' OR 'ERROR' OR 'FAILED'.
        gs_mon_0401-icon = icon_led_red.
      WHEN OTHERS.
        gs_mon_0401-icon = icon_led_inactive.
    ENDCASE.

    APPEND gs_mon_0401 TO gt_mon_0401.

  ENDLOOP.

  MESSAGE |Filtered: { lines( gt_mon_0401 ) } records.| TYPE 'S'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form HANDLE_VIEWMODE_0400
*&---------------------------------------------------------------------*
FORM handle_viewmode_0400 .

  DATA lv_ans TYPE c.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar        = 'Select View Mode'
      text_question   = 'Choose view mode:'
      text_button_1   = 'Admin'
      icon_button_1   = 'ICON_DISPLAY'
      text_button_2   = 'User'
      icon_button_2   = 'ICON_USER'
    IMPORTING
      answer          = lv_ans.

  CASE lv_ans.
    WHEN '1'.
      gv_view_mode = 'A'.
      MESSAGE 'Switched to ADMIN view mode.' TYPE 'S'.

    WHEN '2'.
      gv_view_mode = 'U'.
      MESSAGE 'Switched to USER view mode.' TYPE 'S'.

    WHEN OTHERS.
      RETURN.
  ENDCASE.

  "Reset filter
  CLEAR: gv_filt_status, gv_filt_date_low, gv_filt_date_high.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form filter_popup_0400
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form FILTER_POPUP_0400 (FINAL VERSION)
*&---------------------------------------------------------------------*
*---------------------------------------------------------------------*
* FORM FILTER_POPUP_0400  (FINAL VERSION – USING TABLE ZCRP_FILTER)
*---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form FILTER_POPUP_0400 (FINAL VERSION)
*&---------------------------------------------------------------------*
FORM filter_popup_0400.

  DATA: lt_fields TYPE TABLE OF sval,
        ls_field  TYPE sval,
        lv_rc     TYPE c.

  CLEAR lt_fields.

  "===========================================================
  " 1. REQ_ID - dynamic search help theo view mode
  "===========================================================
  CLEAR ls_field.

  IF gv_view_mode = 'A'.
    ls_field-tabname   = 'ZCUST_BP_STG_GEN'.
  ELSE.
    ls_field-tabname   = 'ZCUST_BP_REQ_HDR'.
  ENDIF.

  ls_field-fieldname = 'REQ_ID'.
  ls_field-field_obl = space.
  ls_field-value     = gv_flt_reqid.
  APPEND ls_field TO lt_fields.


  "===========================================================
  " 2. STATUS - domain theo bảng
  "   ADMIN: 6 loại
  "   USER : 3 loại (APPROVED / REJECTED / REWORK)
  "===========================================================
  CLEAR ls_field.

  IF gv_view_mode = 'A'.
    ls_field-tabname   = 'ZCUST_BP_STG_GEN'.   "domain đủ 6 status
  ELSE.
    ls_field-tabname   = 'ZCUST_BP_REQ_HDR'.   "domain có 3 status
  ENDIF.

  ls_field-fieldname = 'STATUS'.
  ls_field-value     = gv_flt_status.
  APPEND ls_field TO lt_fields.


  "===========================================================
  " 3. CREATED_BY - chỉ admin dùng
  "===========================================================
  IF gv_view_mode = 'A'.

    CLEAR ls_field.
    ls_field-tabname   = 'USR02'.  "bảng user SAP
    ls_field-fieldname = 'BNAME'.  "username
    ls_field-value     = gv_flt_created_by.
    APPEND ls_field TO lt_fields.

  ENDIF.


  "===========================================================
  " POPUP hiển thị
  "===========================================================
  CALL FUNCTION 'POPUP_GET_VALUES'
    EXPORTING
      popup_title = 'Filter Report Data'
    IMPORTING
      returncode  = lv_rc
    TABLES
      fields      = lt_fields.

  "Nếu user bấm Cancel
  IF lv_rc = 'A'.
    RETURN.
  ENDIF.


  "===========================================================
  " Đọc kết quả
  "===========================================================
  DATA idx TYPE sy-tabix.

  idx = 1.
  READ TABLE lt_fields INDEX idx INTO ls_field.
  gv_flt_reqid = ls_field-value.

  idx = idx + 1.
  READ TABLE lt_fields INDEX idx INTO ls_field.
  gv_flt_status = ls_field-value.

  IF gv_view_mode = 'A'.
    idx = idx + 1.
    READ TABLE lt_fields INDEX idx INTO ls_field.
    gv_flt_created_by = ls_field-value.
  ENDIF.

ENDFORM.

FORM validate_filter_status.

  IF gv_view_mode = 'U'.

    IF gv_flt_status = 'READY'
    OR gv_flt_status = 'ERROR'
    OR gv_flt_status = 'SUBMITTED'.
      MESSAGE 'Status not allowed in User View.' TYPE 'E'.
    ENDIF.

  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form clear_filter_0400
*&---------------------------------------------------------------------*
FORM clear_filter_0400.

  CLEAR: gv_filt_status,
         gv_filt_date_low,
         gv_filt_date_high,
         gv_flt_reqid.

  gv_view_mode = 'U'.  " Always to user mode

  PERFORM refresh_alv_data_0400.
  PERFORM show_alv_report_0400.
  PERFORM create_chart_area_0400.

  MESSAGE 'Filter cleared. Switched to User View' TYPE 'S'.

ENDFORM.
