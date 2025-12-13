*&---------------------------------------------------------------------*
*& Include          ZPG_FA25SAP07_CRP_O01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_0100 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0100 OUTPUT.
  SET PF-STATUS 'ZSTATUS_001'.
  SET TITLEBAR 'ZCRP_TITLE'.

  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'GR1'.
      SCREEN-INPUT = 0.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.

*  GV_CREATE_BY = SY-UNAME.
*  GV_DATE_LOW  = SY-DATUM.
*  GV_DATE_HIGH = SY-DATUM.

  PERFORM SETUP_LISTBOX.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0200 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0200 OUTPUT.
  SET PF-STATUS 'ZSTATUS_002'.
  SET TITLEBAR 'ZMUP_TITLE'.
  CALL METHOD CL_GUI_CFW=>FLUSH( ).
  IF GO_CC_MAIN IS INITIAL.
    PERFORM BUILD_SCREEN_0200.
  ENDIF.
  PERFORM REFRESH_SUMMARY_HEADER.
ENDMODULE.

*&SPWIZARD: OUTPUT MODULE FOR TS 'GV_TABSTRIP'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: SETS ACTIVE TAB
MODULE GV_TABSTRIP_ACTIVE_TAB_SET OUTPUT.
  IF GV_TABSTRIP-ACTIVETAB IS INITIAL.
*     Đặt tab 301 làm tab mặc định
    GV_TABSTRIP-ACTIVETAB = C_GV_TABSTRIP-TAB1.
  ENDIF.
  IF G_GV_TABSTRIP-PRESSED_TAB IS NOT INITIAL.
    GV_TABSTRIP-ACTIVETAB = G_GV_TABSTRIP-PRESSED_TAB.
  ENDIF.
*  CASE G_GV_TABSTRIP-PRESSED_TAB.
  CASE GV_TABSTRIP-ACTIVETAB.
    WHEN C_GV_TABSTRIP-TAB1.
      G_GV_TABSTRIP-SUBSCREEN = '0301'.
    WHEN C_GV_TABSTRIP-TAB3.
      G_GV_TABSTRIP-SUBSCREEN = '0303'.
    WHEN C_GV_TABSTRIP-TAB2.
      G_GV_TABSTRIP-SUBSCREEN = '0302'.
    WHEN C_GV_TABSTRIP-TAB4.
      G_GV_TABSTRIP-SUBSCREEN = '0304'.
    WHEN OTHERS.
*&SPWIZARD:      DO NOTHING
  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0300 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0300 OUTPUT.

  CASE GD_SCREEN_MODE.
    WHEN GC_MODE_CREATE.
      SET PF-STATUS 'ZSTATUS_003'.
      SET TITLEBAR 'ZCRP_TITLE_CREATE'.
      IF GS_GEN-GROUPING IS INITIAL.
        GS_GEN-GROUPING = 'ZS25'.
      ENDIF.
      PERFORM SET_GROUP_DROPDOWN.
    WHEN GC_MODE_DISPLAY.
      IF GS_REQ_HDR-STATUS = 'REWORK'.
        SET PF-STATUS 'ZSTATUS_003_DISPLAY'.
        SET TITLEBAR 'ZCRP_TITLE_DISPLAY'.
      ELSE.
        SET PF-STATUS 'ZSTATUS_003_VIEW'.
        SET TITLEBAR 'ZCRP_TITLE_DISPLAY'.
      ENDIF.

      PERFORM DISPLAY_REQ_INF USING GS_REQ_HDR-REQ_ID.
    WHEN GC_MODE_CHANGE.
      SET PF-STATUS 'ZSTATUS_003_CHANGE'.
      SET TITLEBAR 'ZCRP_TITLE_EDIT'.
    WHEN OTHERS.

  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0301 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0301 OUTPUT.
* SET PF-STATUS 'xxxxxxxx'.
* SET TITLEBAR 'xxx'.
  GS_CR-RATING_CHG_DATE = SY-DATUM.
  GS_CR-CHANGED_ON = SY-DATUM.

  PERFORM SET_TITLE_DROPDOWN.
  PERFORM SET_LANGU_DROPDOWN.
  PERFORM SET_RULES_DROPDOWN.
  PERFORM SET_RISK_DROPDOWN.
  PERFORM SET_CHECK_RULE_DROPDOWN.
  PERFORM SET_CRE_GRP_DROPDOWN.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module GET_GROUP_DATA OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE GET_GROUP_DATA OUTPUT.
* SET PF-STATUS 'xxxxxxxx'.
* SET TITLEBAR 'xxx'.
  IF GS_VKORG_OLD IS NOT INITIAL.
    IF GS_SA-VKORG <> GS_VKORG_OLD.
      GV_DATA_LOADED = ABAP_FALSE.
    ENDIF.
  ENDIF.

  IF GS_SA-VKORG IS NOT INITIAL.
    GS_VKORG_OLD = GS_SA-VKORG.
  ENDIF.

  IF GS_SA-VKORG IS NOT INITIAL
    AND GD_SCREEN_MODE = GC_MODE_CREATE
    AND GV_DATA_LOADED = ABAP_FALSE.

    PERFORM GET_COUNTRY.

    GV_DATA_LOADED = ABAP_TRUE.
  ENDIF.

  IF GD_SCREEN_MODE = GC_MODE_CHANGE.
    GV_DATA_LOADED = ABAP_TRUE.
  ENDIF.

  IF GS_SA-VKORG IS NOT INITIAL
    AND GD_SCREEN_MODE = GC_MODE_CHANGE
    AND GV_DATA_LOADED = ABAP_FALSE.

    PERFORM GET_COUNTRY.

    GV_DATA_LOADED = ABAP_TRUE.
  ENDIF.

  PERFORM GET_tpakd.

  DESCRIBE TABLE GT_PARTNER_FUNC LINES TC_PARTNER_FUNC-LINES.

ENDMODULE.

*&---------------------------------------------------------------------*
*& Module MODIFY_HEADER_FIELDS OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE MODIFY_HEADER_FIELDS OUTPUT.
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'HD1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.

    ENDIF.
*
    IF SCREEN-GROUP1 = 'GR1'
       AND GS_SA-VKORG IS NOT INITIAL.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.

    ENDIF.

    IF SCREEN-GROUP1 = 'RQ2'
       AND GS_SA-VKORG IS NOT INITIAL.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          IF G_GV_TABSTRIP-SUBSCREEN = '0302'.
            SET CURSOR FIELD 'GS_OUTPUT_TAX-TAXKD' LINE 1.
          ENDIF.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.

    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module MODIFY_TABLE_FIELDS OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE MODIFY_TABLE_FIELDS OUTPUT.
  IF SY-STEPL = 1.
    DESCRIBE TABLE GT_OUTPUT_TAX LINES TC_OUTPUT_TAX-LINES.
  ENDIF.

  LOOP AT SCREEN.
    CASE GD_SCREEN_MODE.
      WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
        IF SCREEN-GROUP1 = 'DT3'
           AND GS_SA-VKORG IS NOT INITIAL AND GT_OUTPUT_TAX IS NOT INITIAL.
*          SET CURSOR FIELD 'GS_OUTPUT_TAX-TAXKD' LINE 1.
          gv_load_screen = true.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        ENDIF.

        IF SCREEN-GROUP1 = 'DT1' OR SCREEN-GROUP1 = 'DT2'.
          SCREEN-INPUT = '0'.
        ENDIF.
      WHEN GC_MODE_DISPLAY.
        IF SCREEN-GROUP1 = 'DT1' OR SCREEN-GROUP1 = 'DT2' OR SCREEN-GROUP1 = 'DT3'.
          SCREEN-INPUT = '0'.
        ENDIF.
      WHEN OTHERS.
    ENDCASE.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module REQUIRED_FIELD OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE REQUIRED_FIELD OUTPUT.
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'NM2' AND GS_GEN-BP_TYPE = '1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'NME' AND GS_GEN-BP_TYPE = '2'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'NME' AND GS_GEN-BP_TYPE = '3'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'RQ1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'GR1' OR SCREEN-GROUP1 = 'NM2'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0400 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0400 OUTPUT.
  SET PF-STATUS 'ST0400'.
  SET TITLEBAR 'TI0400'.

  PERFORM BUILD_DROPDOWN_STATUS_0400.
  PERFORM BUILD_DROPDOWN_ENTITY_0400.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_0400 OUTPUT
*&---------------------------------------------------------------------*
MODULE BUILD_SCREEN_0400 OUTPUT.

  IF GV_BUILT_0400 IS INITIAL.

    "=== Container chính ===
    CREATE OBJECT GO_CC_MAIN_0400
      EXPORTING
        CONTAINER_NAME = 'CC_MAIN_0400'.

    "=== Split layout chính: Header (1) / Data (2) ===
    CREATE OBJECT GO_SPLIT_MAIN_0400
      EXPORTING
        PARENT  = GO_CC_MAIN_0400
        ROWS    = 2
        COLUMNS = 1.

    DATA(GO_CONT_HEADER_0400) = GO_SPLIT_MAIN_0400->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
    DATA(GO_CONT_DATA_0400)   = GO_SPLIT_MAIN_0400->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

    GO_SPLIT_MAIN_0400->SET_ROW_HEIGHT( ID = 1 HEIGHT = 35 ). " Header Area
    GO_SPLIT_MAIN_0400->SET_ROW_HEIGHT( ID = 2 HEIGHT = 65 ). " Data Area

    "===================================================================="
    " Header area: chia làm 2 cột (Logo - Chart)"
    "===================================================================="
    DATA(LO_SPLIT_HEADER) = NEW CL_GUI_SPLITTER_CONTAINER(
      PARENT  = GO_CONT_HEADER_0400
      ROWS    = 1
      COLUMNS = 2 ).

    DATA(LO_CONT_LOGO)  = LO_SPLIT_HEADER->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
    DATA(LO_CONT_CHART) = LO_SPLIT_HEADER->GET_CONTAINER( ROW = 1 COLUMN = 2 ).

    LO_SPLIT_HEADER->SET_COLUMN_WIDTH( ID = 1 WIDTH = 15 ). " Logo trái
    LO_SPLIT_HEADER->SET_COLUMN_WIDTH( ID = 2 WIDTH = 40 ). " Chart phải

    "===================================================================="
    " 1️⃣ Hiển thị logo ở cột trái
    "===================================================================="
    DATA LO_PIC TYPE REF TO CL_GUI_PICTURE.
    DATA LV_URL TYPE CNDP_URL.

    CALL FUNCTION 'DP_PUBLISH_WWW_URL'
      EXPORTING
        OBJID    = 'Z_LOGO_SD_SAP07'   " 👈 Tên logo trong SE78
        LIFETIME = 'T'
      IMPORTING
        URL      = LV_URL
      EXCEPTIONS
        OTHERS   = 1.

    IF SY-SUBRC = 0 AND LV_URL IS NOT INITIAL.
      CREATE OBJECT LO_PIC EXPORTING PARENT = LO_CONT_LOGO.
      LO_PIC->LOAD_PICTURE_FROM_URL( URL = LV_URL ).
      LO_PIC->SET_DISPLAY_MODE( DISPLAY_MODE = CL_GUI_PICTURE=>DISPLAY_MODE_FIT_CENTER ).
    ELSE.
      MESSAGE 'Logo not found in SE78 (Z_LOGO_SD_SAP07)' TYPE 'I'.
    ENDIF.

    "===================================================================="
    " 2️⃣ Cột bên phải: chứa tiêu đề + biểu đồ
    "===================================================================="
    "=== Ghi nhớ container chart thực để vẽ biểu đồ ===
    GO_CONT_CHART_0400 = LO_CONT_CHART.

    "===================================================================="
    " 3️⃣ Khu vực data (ALV)
    "===================================================================="
    GO_CONT_ALV_0400 = GO_CONT_DATA_0400.

    GV_BUILT_0400 = ABAP_TRUE.

    PERFORM REFRESH_ALV_DATA_0400.
    PERFORM SHOW_ALV_REPORT_0400.
    PERFORM CREATE_CHART_AREA_0400.
  ENDIF.
ENDMODULE.

*&---------------------------------------------------------------------*
*& Module STATUS_0401 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0401 OUTPUT.
  SET PF-STATUS 'ST0401'.
  SET TITLEBAR  'TI0401'.

  "=== Populate dropdown: Request Type ===
  PERFORM BUILD_REQTYPE_DROPDOWN.

  "=== Populate dropdown: Status ===
  PERFORM BUILD_STATUS_DROPDOWN.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_0401 OUTPUT
*&---------------------------------------------------------------------*
MODULE build_screen_0401 OUTPUT.

  IF gv_built_0401 IS INITIAL.

    CREATE OBJECT go_cc_main_0401
      EXPORTING
        container_name = 'CC_MAIN_0401'.

    CREATE OBJECT go_split_main_0401
      EXPORTING
        parent  = go_cc_main_0401
        rows    = 1
        columns = 1.

    go_cont_alv_0401 = go_split_main_0401->get_container(
                         row    = 1
                         column = 1 ).

    CREATE OBJECT go_alv_0401
      EXPORTING
        i_parent = go_cont_alv_0401.

    IF go_alv_event IS INITIAL.
      CREATE OBJECT go_alv_event.
    ENDIF.

    SET HANDLER zcl_fa25sap07_mon_handler=>handle_double_click FOR go_alv_0401.

    PERFORM apply_filter_0401.
    PERFORM show_monitoring_alv_0401.

    gv_built_0401 = abap_true.

  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0411 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0411 OUTPUT.
  SET PF-STATUS 'ST0411'.
  SET TITLEBAR 'TI0411'.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_0411 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE BUILD_SCREEN_0411 OUTPUT.
  IF GO_CC_LOG IS INITIAL.
    CREATE OBJECT GO_CC_LOG
      EXPORTING
        CONTAINER_NAME = 'CC_LOG'.

    CREATE OBJECT GO_ALV_LOG
      EXPORTING
        I_PARENT = GO_CC_LOG.

*    PERFORM load_all_log_0411.
    PERFORM DISPLAY_LOG_0411.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module MODIFY_CREDIT_LIMIT OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE MODIFY_CREDIT_LIMIT OUTPUT.
  LOOP AT SCREEN.
    CASE GD_SCREEN_MODE.
      WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
        IF SCREEN-GROUP1 = 'CR1'
          AND GS_CR-LIMIT_NOT_DEFINED = 'X'
          AND G_GV_TABSTRIP-SUBSCREEN = '0304'.
          SET CURSOR FIELD 'GS_CR-LIMIT_NOT_DEFINED'.
          SCREEN-INPUT = '0'.
          SCREEN-REQUIRED = '0'.
          CLEAR: GS_CR-LIMIT.

        ELSEIF SCREEN-GROUP1 = 'CR1'
          AND GS_CR-LIMIT_DEFINED = 'X'
          AND G_GV_TABSTRIP-SUBSCREEN = '0304'.
          SET CURSOR FIELD 'GS_CR-LIMIT'.
          SCREEN-INPUT = '1'.
        ENDIF.
      WHEN OTHERS.
    ENDCASE.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_500 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE BUILD_SCREEN_500 OUTPUT.
  CHECK GO_GRID_01 IS NOT BOUND.
  PERFORM: ALV_CREATE_100_CONT,
           DISPLAY_LOGO,
           ALV_GRID_DISPLAY USING 'GO_GRID_01'.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0500 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE STATUS_0500 OUTPUT.
  SET PF-STATUS 'ZSTATUS_005'.
  SET TITLEBAR 'ZCRP_TITLE_500'.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module SET_TABLE_CURSOR OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE SET_TABLE_CURSOR OUTPUT.
  SET CURSOR FIELD 'GS_OUTPUT_TAX-TAXKD' LINE 1.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module SET_DISPLAY_MODE OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE SET_DISPLAY_MODE OUTPUT.
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'GR1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY OR GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module MODIFY_SCREEN_303 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE MODIFY_SCREEN_303 OUTPUT.
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'RQ1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module MODIFY_SCREEN_0304 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE MODIFY_SCREEN_0304 OUTPUT.
  SELECT SINGLE CURRENCY
    FROM UKMCRED_SGM0C
    INTO GV_CUR
    WHERE CREDIT_SGMNT = GS_CR-SEGMENT.
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'CS1' AND GT_OUTPUT_TAX IS NOT INITIAL
      AND GS_SA-VSBED IS NOT INITIAL
       AND GV_CURSOR_SET = ABAP_FALSE.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
          SET CURSOR FIELD 'GS_CR-SEGMENT'.
*          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
*          PERFORM SET_SEGMENT_DROPDOWN.
          GV_CURSOR_SET = ABAP_TRUE.
        WHEN GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'CS1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
          PERFORM SET_SEGMENT_DROPDOWN.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'CL1' AND GS_CR-SEGMENT IS NOT INITIAL.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE OR GC_MODE_CHANGE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module CHECK_PROCESSING_2 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE CHECK_PROCESSING_2 OUTPUT.
  IF GD_SCREEN_MODE = GC_MODE_CREATE
    AND GV_LOAD_SCREEN = FALSE AND
    GS_SA-VKORG IS NOT INITIAL.

    SET CURSOR FIELD 'GS_OUTPUT_TAX-TAXKD' LINE 1.
    GV_LOAD_SCREEN = TRUE.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module CHECK_PROCESSING_4 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE CHECK_PROCESSING_4 OUTPUT.
* SET PF-STATUS 'xxxxxxxx'.
* SET TITLEBAR 'xxx'.

  IF GS_CR-SEGMENT IS NOT INITIAL.
    SET CURSOR FIELD 'GS_CR-SEGMENT'.
  ENDIF.
ENDMODULE.
