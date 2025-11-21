*&---------------------------------------------------------------------*
*& Include          ZPG_FA25SAP07_CRP_TOP
*&---------------------------------------------------------------------*
TABLES: BS001, RF02D, SSCRFIELDS, T001.
CLASS lcl_event_handler DEFINITION DEFERRED.
TYPE-POOLS: ICON, LVC.


"Tables

TABLES: ZCUST_BP_LOG,
        ZCUST_BP_REQ_HDR,
        ZCUST_BP_STG_FI,
        ZCUST_BP_STG_GEN,
        ZCUST_BP_STG_SA,
        ZCUST_BP_STG_CR.

DATA: GV_COMPANY_CODE  TYPE BUKRS,
      GV_CODE_NAME     TYPE BUTXT,
      GV_SALES_ORG     TYPE VKORG,
      GV_CUSTOMER_TYPE TYPE ZCUST_BP_STG_GEN-BP_TYPE,
      GV_STATUS        TYPE ZCUST_BP_REQ_HDR-STATUS,
      GV_CREATE_BY     TYPE ZCUST_BP_REQ_HDR-REQUESTER,
      GV_DATE_LOW      TYPE ZCUST_BP_REQ_HDR-SUBMITTED_ON,
      GV_DATE_HIGH     TYPE ZCUST_BP_REQ_HDR-SUBMITTED_ON,
      GV_FILE          TYPE STRING,
      GV_OKCODE        TYPE SYST-UCOMM.

"-----------------Declare Tabstrip-----------------"

*&SPWIZARD: FUNCTION CODES FOR TABSTRIP 'GV_TABSTRIP'
CONSTANTS: BEGIN OF C_GV_TABSTRIP,
             TAB1 LIKE SY-UCOMM VALUE 'GV_TABSTRIP_FC1',
             TAB3 LIKE SY-UCOMM VALUE 'GV_TABSTRIP_FC3',
             TAB2 LIKE SY-UCOMM VALUE 'GV_TABSTRIP_FC2',
             TAB4 LIKE SY-UCOMM VALUE 'GV_TABSTRIP_FC4',
           END OF C_GV_TABSTRIP.
*&SPWIZARD: DATA FOR TABSTRIP 'GV_TABSTRIP'
CONTROLS:  GV_TABSTRIP TYPE TABSTRIP.
DATA: BEGIN OF G_GV_TABSTRIP,
        SUBSCREEN   LIKE SY-DYNNR,
        PROG        LIKE SY-REPID VALUE 'ZPG_FA25SAP07_CRP',
        PRESSED_TAB LIKE SY-UCOMM  VALUE C_GV_TABSTRIP-TAB1,
      END OF G_GV_TABSTRIP.


"-----------------Mass upload data-----------------"

CONSTANTS:
  C_SEP         TYPE CHAR1  VALUE ';',
  C_TMPL_SINGLE TYPE CHAR10 VALUE 'SINGLE'.

CONSTANTS:
  C_TAB_GEN TYPE TABNAME VALUE 'ZCUST_BP_STG_GEN',
  C_TAB_FI  TYPE TABNAME VALUE 'ZCUST_BP_STG_FI',
  C_TAB_SA  TYPE TABNAME VALUE 'ZCUST_BP_STG_SA',
  C_TAB_CR  TYPE TABNAME VALUE 'ZCUST_BP_STG_CR'.

CONSTANTS:
  C_PFX_GEN TYPE STRING VALUE 'GEN: ',
  C_PFX_FI  TYPE STRING VALUE 'FI: ',
  C_PFX_SA  TYPE STRING VALUE 'SA: ',
  C_PFX_CR  TYPE STRING VALUE 'CR: '.

TYPES: TY_STRING_TAB TYPE STANDARD TABLE OF STRING WITH DEFAULT KEY.
DATA:  GV_FULLPATH   TYPE STRING.
DATA: GO_ALV  TYPE REF TO CL_GUI_ALV_GRID.
PARAMETERS P_FILE TYPE RLGRAP-FILENAME LOWER CASE.

"=== Staging structures ===
TYPES: TY_GEN TYPE ZCUST_BP_STG_GEN,
       TY_FI  TYPE ZCUST_BP_STG_FI,
       TY_SA  TYPE ZCUST_BP_STG_SA,
       TY_CR  TYPE ZCUST_BP_STG_CR,
       TY_TAX TYPE ZCUST_BP_STG_TAX.

DATA: GT_GEN TYPE STANDARD TABLE OF TY_GEN WITH DEFAULT KEY,
      GT_FI  TYPE STANDARD TABLE OF TY_FI  WITH DEFAULT KEY,
      GT_SA  TYPE STANDARD TABLE OF TY_SA  WITH DEFAULT KEY,
      GT_CR  TYPE STANDARD TABLE OF TY_CR  WITH DEFAULT KEY,
      GT_TAX TYPE STANDARD TABLE OF TY_TAX WITH DEFAULT KEY..

"=== ALV & containers ===
DATA: GO_CC_MAIN     TYPE REF TO CL_GUI_CUSTOM_CONTAINER,
      GO_SPLIT_MAIN  TYPE REF TO CL_GUI_SPLITTER_CONTAINER,
      GO_CONT_HEADER TYPE REF TO CL_GUI_CONTAINER,
      GO_CONT_BODY   TYPE REF TO CL_GUI_CONTAINER,
      GO_CONT_ROW1   TYPE REF TO CL_GUI_CONTAINER,
      GO_CONT_ALV    TYPE REF TO CL_GUI_CONTAINER,
      GO_SPLIT_ROW1  TYPE REF TO CL_GUI_SPLITTER_CONTAINER,
      GO_CONT_GEN    TYPE REF TO CL_GUI_CONTAINER,
      GO_CONT_FI     TYPE REF TO CL_GUI_CONTAINER,
      GO_CONT_SA     TYPE REF TO CL_GUI_CONTAINER,
      GO_CONT_CR     TYPE REF TO CL_GUI_CONTAINER,
      GO_ALV_GEN     TYPE REF TO CL_GUI_ALV_GRID,
      GO_ALV_FI      TYPE REF TO CL_GUI_ALV_GRID,
      GO_ALV_SA      TYPE REF TO CL_GUI_ALV_GRID,
      GO_ALV_CR      TYPE REF TO CL_GUI_ALV_GRID,
      GO_ALV_EVENT   TYPE REF TO ZCL_FA25SAP07_ALV_HANDLER.

DATA: GT_HEADER TYPE SLIS_T_LISTHEADER,
      GS_HEADER TYPE SLIS_LISTHEADER.

DATA: GO_DOC_HDR_MAIN TYPE REF TO CL_DD_DOCUMENT,
      GO_DOC_HDR_GEN  TYPE REF TO CL_DD_DOCUMENT,
      GO_DOC_HDR_FI   TYPE REF TO CL_DD_DOCUMENT,
      GO_DOC_HDR_SA   TYPE REF TO CL_DD_DOCUMENT,
      GO_DOC_HDR_CR   TYPE REF TO CL_DD_DOCUMENT.


"=== Field catalogs ===
DATA: GT_FCAT_GEN TYPE LVC_T_FCAT,
      GT_FCAT_FI  TYPE LVC_T_FCAT,
      GT_FCAT_SA  TYPE LVC_T_FCAT,
      GT_FCAT_CR  TYPE LVC_T_FCAT.

TYPES: BEGIN OF TY_GEN_ALV,
         MANDT           TYPE MANDT,
         REQ_ID          TYPE ZZEL_REQ_ID,
         STATUS          TYPE ZEFA25_STATUS,
         BP_TYPE         TYPE BU_TYPE,
         GROUPING        TYPE BU_GROUP,
         CUSTOMER_ROLE   TYPE ZEFA25_CUROLE,
         TITLE           TYPE AD_TITLETX,
         FIRST_NAME      TYPE NAME_FIRST,
         LAST_NAME       TYPE NAME_LAST,
         NAME1           TYPE BU_NAMEOR1,
         NAME2           TYPE BU_NAMEOR2,
         COMPLIMENTS     TYPE BU_TITLE_LET,
         SORT1           TYPE BU_SORT1_TXT,
         SORT2           TYPE BU_SORT2_TXT,
         STREET          TYPE AD_STREET,
         HOUSE_NUM       TYPE AD_HSNM1,
         CITY2           TYPE AD_CITY2,
         POST_CODE       TYPE AD_PSTCD1,
         CITY1           TYPE AD_CITY1,
         COUNTRY         TYPE LAND1,
         REGION          TYPE REGIO,
         TIME_ZONE       TYPE AD_TZONE,
         TAXJURCODE      TYPE AD_TXJCD,
         LANGU           TYPE SPRAS,
         TEL_NUMBER      TYPE AD_TLNMBR1,
         MOB_NUMBER      TYPE AD_MBNMBR1,
         FAX_NUMBER      TYPE AD_FXNMBR1,
         EMAIL           TYPE AD_SMTPADR,
         ADDR_VALID_FROM TYPE BU_ADDR_VALID_FROM,
         CREATED_BY      TYPE ERNAM,
         CREATED_AT      TYPE ERDAT,
         CHANGED_BY      TYPE AENAM,
         CHANGED_AT      TYPE AEDAT,
         CELLTAB         TYPE LVC_T_SCOL,
         ROWCOLOR        TYPE CHAR4,
       END OF TY_GEN_ALV.


TYPES: BEGIN OF TY_FI_ALV,
         MANDT      TYPE MANDT,
         REQ_ID     TYPE ZZEL_REQ_ID,
         STATUS     TYPE ZEFA25_STATUS,
         BUKRS      TYPE BUKRS,
         KUNNR      TYPE KUNNR,
         AKONT      TYPE AKONT,
         CREATED_BY TYPE ERNAM,
         CREATED_AT TYPE ERDAT,
         CHANGED_BY TYPE AENAM,
         CHANGED_AT TYPE AEDAT,
         CELLTAB    TYPE LVC_T_SCOL,
         ROWCOLOR   TYPE CHAR4,
       END OF TY_FI_ALV.


TYPES: BEGIN OF TY_SA_ALV,
         MANDT      TYPE MANDT,
         REQ_ID     TYPE ZZEL_REQ_ID,
         STATUS     TYPE ZEFA25_STATUS,
         VKORG      TYPE VKORG,
         VTWEG      TYPE VTWEG,
         SPART      TYPE SPART,
         BZIRK      TYPE BZIRK,
         KDGRP      TYPE KDGRP,
         VKBUR      TYPE VKBUR,
         AWAHR      TYPE AWAHR_DI,
         WAERS      TYPE WAERS,
         KALKS      TYPE KALKS,
         LPRIO      TYPE LPRIO_DI,
         VWERK      TYPE DWERK_EXT,
         VSBED      TYPE VSBED,
         KZTLF      TYPE KZTLF,
         INCO1      TYPE INCO1,
         INCO2_L    TYPE INCO2_L,
         KTGRD      TYPE KTGRD,
         CREATED_BY TYPE ERNAM,
         CREATED_AT TYPE ERDAT,
         CHANGED_BY TYPE AENAM,
         CHANGED_AT TYPE AEDAT,
         CELLTAB    TYPE LVC_T_SCOL,
         ROWCOLOR   TYPE CHAR4,
       END OF TY_SA_ALV.

TYPES: BEGIN OF TY_CR_ALV,
         MANDT         TYPE MANDT,
         REQ_ID        TYPE ZEFA25_REQ_ID,
         STATUS        TYPE ZEFA25_STATUS,
         PARTNER       TYPE BU_PARTNER,
         LIMIT_RULE    TYPE UKM_LIMIT_RULE,
         SEGMENT       TYPE UKM_CREDIT_SGMNT,
         CHECK_RULE    TYPE UKM_CHECK_RULE,
         VALID_TO      TYPE UKM_RATING_VALID_DATE,
         RISK_CLASS    TYPE UKM_RISK_CLASS,
         SCORING_RULE  TYPE UKM_FORMULA,
         SCORE         TYPE UKM_OWN_RATING,
         CREDIT_GROUP  TYPE UKM_CRED_GROUP,
         CHANGED_ON    TYPE DATS,
         LIMIT_NOT_DEFINED TYPE UKM_LIMIT_NOT_SET,
         LIMIT_DEFINED TYPE UKM_LIMIT_IS_SET,
         LIMIT         TYPE UKM_CREDIT_LIMIT,
         VALID_TO_LIM  TYPE UKM_VALID_DATE,
         XCRITICAL     TYPE UKM_CRITICAL_ACCOUNT,
         XBLOCKED      TYPE UKM_XBLOCKED,
         LIM_VAL_DATE_REQ TYPE UKM_VALID_DATE_REQ,
         RESUBMISSION_ON TYPE DATS,
         BLOCK_REASON  TYPE UKM_BLOCK_REASON,
         CREATED_BY    TYPE ERNAM,
         CREATED_AT    TYPE ERDAT,
         CHANGED_BY    TYPE AENAM,
         CHANGED_AT    TYPE AEDAT,
         CELLTAB       TYPE LVC_T_SCOL,
         ROWCOLOR      TYPE CHAR4,
       END OF TY_CR_ALV.


DATA: GS_GEN_ALV TYPE TY_GEN_ALV,
      GT_GEN_ALV TYPE STANDARD TABLE OF TY_GEN_ALV,
      GT_FI_ALV  TYPE STANDARD TABLE OF TY_FI_ALV,
      GT_SA_ALV  TYPE STANDARD TABLE OF TY_SA_ALV,
      GT_CR_ALV  TYPE STANDARD TABLE OF TY_CR_ALV WITH DEFAULT KEY.

DATA: gt_tstl TYPE TABLE OF tstl,
      gt_req_for_tax TYPE TABLE OF zefa25_req_id.

DATA: gv_upload_mode TYPE char1,
      gv_active_save TYPE char1.

"=== CSV working ===
DATA: GV_CSV_FULLPATH TYPE STRING,
      GT_CSV_LINES    TYPE STANDARD TABLE OF STRING WITH DEFAULT KEY.

TYPES: BEGIN OF TY_COLMAP,
         COL_IDX TYPE I,
         GRP     TYPE CHAR2,
         FIELD   TYPE FIELDNAME,
       END OF TY_COLMAP.
TYPES: TY_COLMAP_TAB TYPE STANDARD TABLE OF TY_COLMAP WITH DEFAULT KEY.

TYPES: BEGIN OF TY_EXCEL_CELL_DATA,
         ROW    TYPE I,
         COLUMN TYPE I,
         VALUE  TYPE STRING,
       END OF TY_EXCEL_CELL_DATA,
       TY_T_EXCEL_CELL_DATA TYPE STANDARD TABLE OF TY_EXCEL_CELL_DATA WITH DEFAULT KEY.

TYPES: BEGIN OF TY_REQMAP,
         EXCEL_ROW TYPE I,
         REQ_ID    TYPE ZEFA25_REQ_ID,
       END OF TY_REQMAP.
DATA: GT_REQMAP TYPE STANDARD TABLE OF TY_REQMAP WITH DEFAULT KEY.

TYPES: ty_t_stg_err TYPE STANDARD TABLE OF zcust_bp_stg_err.

DATA: LT_DATA TYPE TY_T_EXCEL_CELL_DATA,
      LS_DATA TYPE TY_EXCEL_CELL_DATA.
DATA: LT_REQUIRED TYPE STANDARD TABLE OF STRING WITH EMPTY KEY.
DATA GV_ACTIVE_VIEW TYPE C.
TYPES: ZEXCEL_SHEETNAME       TYPE STRING,
       ZEXCEL_WORKSHEETS_NAME TYPE STANDARD TABLE OF ZEXCEL_SHEETNAME WITH DEFAULT KEY.

"-----------------------------------------Single request data-----------------------------------------------------------------------"
"----------------------Data for screen 300----------------------"
TABLES: TB002.

TYPES: TY_LOG     TYPE ZCUST_BP_LOG,
       TY_REQ_HDR TYPE ZCUST_BP_REQ_HDR.

DATA: GS_LOG     TYPE TY_LOG,
      GS_REQ_HDR TYPE TY_REQ_HDR,
      GS_GEN     TYPE TY_GEN,
      GS_FI      TYPE TY_FI,
      GS_SA      TYPE TY_SA,
      GS_CR      TYPE TY_CR,
      GS_TAX     TYPE TY_TAX.


TYPES: BEGIN OF GTY_GROUPING,
         BU_GROUP TYPE TB002-BU_GROUP,
         TXT40    TYPE TB002-TXT40,
       END OF GTY_GROUPING.

DATA: GT_GROUPING    TYPE STANDARD TABLE OF GTY_GROUPING,
      GS_GROUPING    TYPE GTY_GROUPING.

DATA: GD_SCREEN_MODE TYPE C.
CONSTANTS: GC_MODE_CREATE  TYPE C VALUE '1',
           GC_MODE_CHANGE  TYPE C VALUE '2',
           GC_MODE_DISPLAY TYPE C VALUE '3'.

"-----------------Data for subscreen 301-----------------"
TABLES: T002, T002T.

DATA: GV_GEN-NAME1   TYPE ZCUST_BP_STG_GEN-FIRST_NAME,
      GV_GEN-NAME2   TYPE ZCUST_BP_STG_GEN-LAST_NAME,
      GV_CTRY_NAME   TYPE T005T-LANDX,
      GV_REGION_NAME TYPE T005U-BEZEI.

TYPES: BEGIN OF GTY_LANGU,
          spras TYPE spras,
          LAISO TYPE T002-LAISO,
          SPTXT TYPE T002T-SPTXT,
       END OF GTY_LANGU.

DATA: GT_LANGU TYPE STANDARD TABLE OF GTY_LANGU,
      GS_LANGU TYPE GTY_LANGU,
      GS_BP-LANGU TYPE T002-LAISO.

TYPES: BEGIN OF GTY_RULES,
        LIMIT_RULE TYPE UKM_LIMIT_RULES-LIMIT_RULE,
        TEXT50     TYPE TEXT50,
       END OF GTY_RULES.
DATA: GT_RULES TYPE STANDARD TABLE OF GTY_RULES,
      GS_RULES TYPE GTY_RULES.

TYPES: BEGIN OF GTY_RISK_CLASS,
          RISK_CLASS TYPE UKM_RISK_CL0T-RISK_CLASS,
          RISK_CLASS_TXT TYPE UKM_RISK_CL0T-RISK_CLASS_TXT,
       END OF GTY_RISK_CLASS.

DATA: GT_RISK_CLASS TYPE STANDARD TABLE OF GTY_RISK_CLASS,
      GS_RISK_CLASS TYPE GTY_RISK_CLASS.

"-----------------Data for subscreen 302-----------------"
DATA: GV_DIS_CHANL TYPE VTWEG,
      GV_DIVISION TYPE SPART.

DATA: gv_data_loaded TYPE abap_bool VALUE abap_false.

*OUTPUT TAX

TYPES: BEGIN OF GTY_OUTPUT_TAX,
         TALND TYPE TSTL-TALND,
         LANDX TYPE T005T-LANDX,
         TATYP TYPE TSTL-TATYP,
         VTEXT TYPE T685T-VTEXT,
         TAXKD TYPE TSKD-TAXKD,
         TTEXT TYPE TSKDT-VTEXT,
       END OF GTY_OUTPUT_TAX.


CONTROLS: TC_OUTPUT_TAX TYPE TABLEVIEW USING SCREEN 302.

DATA: GS_OUTPUT_TAX TYPE GTY_OUTPUT_TAX,
      GT_OUTPUT_TAX TYPE STANDARD TABLE OF GTY_OUTPUT_TAX.

*PARTNER FUNCTION

TYPES: BEGIN OF GTY_PARTNER_FUNC,
         KTOKD   TYPE TPAKD-KTOKD,
         PARVW   TYPE TPAKD-PARVW,
         VTEXT   TYPE TPART-VTEXT,
         BP_NAME TYPE CHAR40,
       END OF GTY_PARTNER_FUNC.

CONTROLS: TC_PARTNER_FUNC TYPE TABLEVIEW USING SCREEN 302.

DATA: GS_PARTNER_FUNC TYPE GTY_PARTNER_FUNC,
      GT_PARTNER_FUNC TYPE STANDARD TABLE OF GTY_PARTNER_FUNC.

"-----------------Data for subscreen 303-----------------"

DATA: GV_COM_CODE TYPE BUKRS,
      GV_COMP_NAME TYPE BUTXT.

CONSTANTS: field_grp_reconacc  type tbz3w-fldgr        value '1848',
           fstat_display       type bus000flds-fldstat value '*',
           bupa_objap          type tbz1-objap         value 'BUPA'.

"-----------------Data for subscreen 304-----------------"
TYPES: BEGIN OF TY_CRM_SGM,
        CREDIT_SGMNT TYPE UKMCRED_SGM0T-CREDIT_SGMNT,
        CREDIT_SGMNT_TXT TYPE UKMCRED_SGM0T-CREDIT_SGMNT_TXT,
       END OF TY_CRM_SGM.

DATA: GT_CRM_SGM TYPE STANDARD TABLE OF TY_CRM_SGM,
      GS_CRM_SGM TYPE TY_CRM_SGM.

"-----------------------------------------Overview data-----------------------------------------------------------------------"
"----------------------Data for screen 400 401 411----------------------"
DATA gv_action TYPE char20.
TYPES: ty_obj_tab TYPE STANDARD TABLE OF gfwdcpres WITH DEFAULT KEY.
"======================================================================
"   GLOBAL VARIABLES & CONTROL FLAGS
"======================================================================
DATA: gv_okcode_u   TYPE syucomm,
      gv_built_0400 TYPE abap_bool,
      gv_built_0401 TYPE abap_bool.

"======================================================================
"   SCREEN 0400 - REPORT DASHBOARD
"======================================================================

"--- GUI Containers ---
DATA: go_cc_main_0400    TYPE REF TO cl_gui_custom_container,
      go_split_main_0400 TYPE REF TO cl_gui_splitter_container,
      go_cont_chart_0400 TYPE REF TO cl_gui_container,
      go_cont_alv_0400   TYPE REF TO cl_gui_container.

"--- Chart Engine ---
DATA: go_chart_engine TYPE REF TO cl_gui_gp_pres.

"--- ALV Object ---
DATA: go_alv_0400 TYPE REF TO cl_gui_alv_grid.

"--- Data Structure for ALV + Chart ---
TYPES: BEGIN OF ty_report,
         req_id       TYPE zefa25_req_id,
         status       TYPE zefa25_status,
         created_by   TYPE syuname,
         created_at   TYPE sydatum,   " <= chỉnh lại đúng type
         entity       TYPE char2,     " 'GE','FI','SA'
         message_text TYPE string,
       END OF ty_report.

DATA: gt_report TYPE STANDARD TABLE OF ty_report WITH EMPTY KEY.

"--- Chart helper tables ---
DATA: gt_val TYPE TABLE OF gprval WITH HEADER LINE,
      gt_txt TYPE TABLE OF gprtxt WITH HEADER LINE.

*---------------------------------------------------------------------*
*  Global internal tables for Overview Chart / Summary
*---------------------------------------------------------------------*
TYPES: BEGIN OF ty_gen_rpt,
         req_id TYPE zefa25_req_id,
         status TYPE zefa25_status,
       END OF ty_gen_rpt.

TYPES: BEGIN OF ty_fi_rpt,
         req_id TYPE zefa25_req_id,
         status TYPE zefa25_status,
       END OF ty_fi_rpt.

TYPES: BEGIN OF ty_sa_rpt,
         req_id TYPE zefa25_req_id,
         status TYPE zefa25_status,
       END OF ty_sa_rpt.

DATA: gt_gen_rpt TYPE STANDARD TABLE OF ty_gen_rpt,
      gt_fi_rpt  TYPE STANDARD TABLE OF ty_fi_rpt,
      gt_sa_rpt  TYPE STANDARD TABLE OF ty_sa_rpt.

"======================================================================
"   SCREEN 0401 - MONITORING DASHBOARD (ALV LIST)
"======================================================================

"--- GUI Layout Objects ---
DATA: go_cc_main_0401 TYPE REF TO cl_gui_custom_container,
      go_alv_0401     TYPE REF TO cl_gui_alv_grid.

DATA gv_dc_trigger TYPE abap_bool.      " Flag double click
DATA gv_dc_row     TYPE sy-tabix.       " Row index được double click
DATA gv_dc_reqid   TYPE zefa25_req_id.  " ReqID lấy ra từ row

"--- Dataset cho Monitoring (ALV outtab) ---
" NOTE: Cấu trúc này chỉ dùng nội bộ ALV, không cần DDIC.
"       - ICON dùng type ICON_D (cần TYPE-POOLS: ICON ở TOP include).
"       - Các field còn lại đọc từ ZCUST_BP_REQ_HDR, kiểm tra lại
"         tên SUBMITTED_ON / BP_NUMBER / DECISION_COMMENTS cho đúng.
TYPES: BEGIN OF ty_mon_0401,
         icon              TYPE icon_d,                            " NOTE
         req_id            TYPE zefa25_req_id,
         req_type          TYPE ZEFA25_REQ_TY,
         status            TYPE zefa25_status,
         bp_number         TYPE bu_partner,        " NOTE: nếu field tên khác thì chỉnh lại
         created_by        TYPE syuname,
         submitted_on      TYPE ERDAT,     " NOTE
         decision_comments TYPE c LENGTH 255," NOTE
       END OF ty_mon_0401.

DATA: gt_mon_0401 TYPE STANDARD TABLE OF ty_mon_0401,
      gs_mon_0401 TYPE ty_mon_0401.

"======================================================================
"   CONSTANTS / SHARED LAYOUT
"======================================================================
CONSTANTS: c_status_submitted TYPE zefa25_status VALUE 'SUBMITTED',
           c_status_ready  TYPE zefa25_status VALUE 'READY',
           c_status_error  TYPE zefa25_status VALUE 'ERROR',
           c_status_failed TYPE zefa25_status VALUE 'FAILED'.

"--- Layout reuse for ALVs ---
DATA: gs_layout TYPE lvc_s_layo.

DATA: gv_reqid  TYPE zefa25_req_id,
      gv_user   TYPE syuname.

DATA: go_inp_reqid TYPE REF TO cl_gui_input_field,
      go_cmb_status TYPE REF TO cl_gui_combobox,
      go_inp_user   TYPE REF TO cl_gui_input_field.

"======================================================================
"   SCREEN 0411 - CHANGED LOG OVERVIEW
"======================================================================

DATA: go_cc_log TYPE REF TO cl_gui_custom_container,
      go_alv_log TYPE REF TO cl_gui_alv_grid.

DATA: p_date_from TYPE d,
      p_date_to   TYPE d.

"--- Persist ALV Setup ---
DATA: gt_log_all   TYPE STANDARD TABLE OF zcust_bp_cha_log,
      gt_log_fcat  TYPE lvc_t_fcat,
      gs_log_layo  TYPE lvc_s_layo,
      gt_log_sort  TYPE lvc_t_sort.

"========= FILTER VARIABLES =========
DATA: gv_flt_reqid        TYPE zzel_req_id,
      gv_flt_reqtype      TYPE zefa25_req_ty,
      gv_flt_status       TYPE zefa25_status,
      gv_flt_created_by   TYPE syuname,
      gv_flt_bp           TYPE bu_partner,
      gv_flt_date_from    TYPE d,
      gv_flt_date_to      TYPE d.

DATA: gv_view_mode     TYPE char1 VALUE 'A', " 'A' = Admin, 'U' = User
      gv_filt_status   TYPE zcust_bp_req_hdr-status,
      gv_filt_date_low TYPE datum,
      gv_filt_date_high TYPE datum,
      gv_filt_requester TYPE syuname,
      gv_filt_entity    TYPE char2,
      gv_filt_keyword   TYPE string,
      gv_filt_user      TYPE usnam.


"======================================================================
"   SCREEN 0500 - REQUEST INFORMATION LIST
"======================================================================

TYPES: BEGIN OF TY_REQ_INF,
        REQ_ID   TYPE ZCUST_BP_REQ_HDR-REQ_ID,
        REQ_TYPE TYPE ZCUST_BP_REQ_HDR-REQ_TYPE,
        BUKRS    TYPE BUKRS,
        VKORG    TYPE VKORG,
        CUSTOMER_ROLE TYPE ZCUST_BP_STG_GEN-CUSTOMER_ROLE,
        CREATED_BY TYPE ZCUST_BP_REQ_HDR-CREATED_BY,
        CREATED_AT TYPE ZCUST_BP_REQ_HDR-CREATED_AT,
        DECIDED_BY TYPE ZCUST_BP_REQ_HDR-DECIDED_BY,
        DECIDED_ON TYPE ZCUST_BP_REQ_HDR-DECIDED_ON,
        STATUS     TYPE ZCUST_BP_REQ_HDR-STATUS,
        DECISION_COMMENTS TYPE ZCUST_BP_REQ_HDR-DECISION_COMMENTS,
        BP_NUMBER  TYPE ZCUST_BP_REQ_HDR-BP_NUMBER,
       END OF TY_REQ_INF.

DATA: GT_REQ_HDR TYPE STANDARD TABLE OF TY_REQ_INF,
      GS_REQ_INF TYPE TY_REQ_INF.

DATA: GV_GRID_TITLE TYPE LVC_TITLE,
      GS_VARIANT    TYPE DISVARIANT,
      GT_EXCLUDE    TYPE UI_FUNCTIONS,
      GT_SORT       TYPE LVC_T_SORT,
      GT_FILTER     TYPE LVC_T_FILT,
      GT_FIELDCAT   TYPE LVC_T_FCAT.

DATA: GO_GRID_01  TYPE REF TO CL_GUI_ALV_GRID,
      GO_LOGO     TYPE REF TO cl_gui_picture,
      GO_DESCRIBE TYPE REF TO CL_GUI_textedit,
      GO_EVENT_HANDLER TYPE REF TO LCL_EVENT_HANDLER.
