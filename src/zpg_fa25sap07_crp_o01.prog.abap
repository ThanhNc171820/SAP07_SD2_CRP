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

  GV_DATE_LOW = SY-DATUM.
  GV_DATE_HIGH = SY-DATUM.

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
  CALL METHOD cl_gui_cfw=>flush( ).
  IF go_cc_main IS INITIAL.
    PERFORM build_screen_0200.
  ENDIF.
  PERFORM REFRESH_SUMMARY_HEADER.
ENDMODULE.

*&SPWIZARD: OUTPUT MODULE FOR TS 'GV_TABSTRIP'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: SETS ACTIVE TAB
MODULE GV_TABSTRIP_ACTIVE_TAB_SET OUTPUT.
  IF GV_TABSTRIP-ACTIVETAB IS INITIAL.
    " Đặt tab 301 làm tab mặc định
    GV_TABSTRIP-ACTIVETAB = C_GV_TABSTRIP-TAB1.
  ENDIF.
  GV_TABSTRIP-ACTIVETAB = G_GV_TABSTRIP-PRESSED_TAB.
  CASE G_GV_TABSTRIP-PRESSED_TAB.
    WHEN C_GV_TABSTRIP-TAB1.
      G_GV_TABSTRIP-SUBSCREEN = '0301'.
    WHEN C_GV_TABSTRIP-TAB3.
      G_GV_TABSTRIP-SUBSCREEN = '0303'.
    WHEN C_GV_TABSTRIP-TAB2.
      G_GV_TABSTRIP-SUBSCREEN = '0302'.
    WHEN C_GV_TABSTRIP-TAB2.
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
      SET PF-STATUS 'ZSTATUS_003_DISPLAY'.
      SET TITLEBAR 'ZCRP_TITLE_DISPLAY'.
      PERFORM DISPLAY_REQ_INF USING GS_REQ_HDR-REQ_ID.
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

  PERFORM SET_TITLE_DROPDOWN.
  PERFORM SET_LANGU_DROPDOWN.
  PERFORM SET_RULES_DROPDOWN.
  PERFORM SET_RISK_DROPDOWN.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module GET_GROUP_DATA OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE GET_GROUP_DATA OUTPUT.
* SET PF-STATUS 'xxxxxxxx'.
* SET TITLEBAR 'xxx'.

  IF GS_SA-VKORG IS NOT INITIAL
    AND GD_SCREEN_MODE = GC_MODE_CREATE
    AND gv_data_loaded = abap_false.

    PERFORM GET_COUNTRY.

    gv_data_loaded = abap_true.
  ENDIF.

  PERFORM GET_tpakd.

  DESCRIBE TABLE GT_OUTPUT_TAX LINES TC_OUTPUT_TAX-LINES.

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
        WHEN GC_MODE_CREATE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
          WHEN OTHERS.
      ENDCASE.

    ENDIF.

    IF SCREEN-GROUP1 = 'GR1' AND GS_SA-VKORG IS NOT INITIAL.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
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
*& Module MODIFY_TABLE_FIELDS OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE MODIFY_TABLE_FIELDS OUTPUT.
  LOOP AT SCREEN.
    CASE GD_SCREEN_MODE.
      WHEN GC_MODE_CREATE.
        IF SCREEN-GROUP1 = 'DT3' AND GS_SA-VKORG IS NOT INITIAL.
          SCREEN-INPUT = '1'.
*          SCREEN-REQUIRED = '1'.
          SET CURSOR FIELD 'GS_OUTPUT_TAX-TAXKD' LINE 1.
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
        WHEN GC_MODE_CREATE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
    IF SCREEN-GROUP1 = 'RQ1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

     IF SCREEN-GROUP1 = 'GR1' OR SCREEN-GROUP1 = 'NM2'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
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
MODULE status_0400 OUTPUT.
 SET PF-STATUS 'ST0400'.
 SET TITLEBAR 'TI0400'.

  PERFORM build_dropdown_status_0400.
  PERFORM build_dropdown_entity_0400.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_0400 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form BUILD_SCREEN_0400
*&---------------------------------------------------------------------*
MODULE build_screen_0400 OUTPUT.

  IF gv_built_0400 IS INITIAL.

    "=== Container chính ===
    CREATE OBJECT go_cc_main_0400
      EXPORTING container_name = 'CC_MAIN_0400'.

    "=== Split layout chính: Header (1) / Data (2) ===
    CREATE OBJECT go_split_main_0400
      EXPORTING
        parent  = go_cc_main_0400
        rows    = 2
        columns = 1.

    DATA(go_cont_header_0400) = go_split_main_0400->get_container( row = 1 column = 1 ).
    DATA(go_cont_data_0400)   = go_split_main_0400->get_container( row = 2 column = 1 ).

    go_split_main_0400->set_row_height( id = 1 height = 35 ). " Header Area
    go_split_main_0400->set_row_height( id = 2 height = 65 ). " Data Area

    "===================================================================="
    " Header area: chia làm 2 cột (Logo - Chart)"
    "===================================================================="
    DATA(lo_split_header) = NEW cl_gui_splitter_container(
      parent  = go_cont_header_0400
      rows    = 1
      columns = 2 ).

    DATA(lo_cont_logo)  = lo_split_header->get_container( row = 1 column = 1 ).
    DATA(lo_cont_chart) = lo_split_header->get_container( row = 1 column = 2 ).

    lo_split_header->set_column_width( id = 1 width = 20 ). " Logo trái
    lo_split_header->set_column_width( id = 2 width = 60 ). " Chart phải

    "===================================================================="
    " 1️⃣ Hiển thị logo ở cột trái
    "===================================================================="
    DATA lo_pic TYPE REF TO cl_gui_picture.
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
      CREATE OBJECT lo_pic EXPORTING parent = lo_cont_logo.
      lo_pic->load_picture_from_url( url = lv_url ).
      lo_pic->set_display_mode( display_mode = cl_gui_picture=>display_mode_fit_center ).
    ELSE.
      MESSAGE 'Logo not found in SE78 (Z_LOGO_SD_SAP07)' TYPE 'I'.
    ENDIF.

    "===================================================================="
    " 2️⃣ Cột bên phải: chứa tiêu đề + biểu đồ
    "===================================================================="
    DATA(lo_split_chart) = NEW cl_gui_splitter_container(
      parent  = lo_cont_chart
      rows    = 2
      columns = 1 ).

    DATA(lo_cont_chart_title) = lo_split_chart->get_container( row = 1 column = 1 ).
    DATA(lo_cont_chart_body)  = lo_split_chart->get_container( row = 2 column = 1 ).

    lo_split_chart->set_row_height( id = 1 height = 15 ).
    lo_split_chart->set_row_height( id = 2 height = 85 ).

    "=== Thêm tiêu đề Chart ===
    DATA(lo_doc_chart) = NEW cl_dd_document( ).
    lo_doc_chart->initialize_document( ).
    lo_doc_chart->add_text(
     text = 'Status Distribution'
     sap_style = cl_dd_document=>heading ).
    lo_doc_chart->display_document( parent = lo_cont_chart_title ).

    "=== Ghi nhớ container chart thực để vẽ biểu đồ ===
    go_cont_chart_0400 = lo_cont_chart_body.

    "===================================================================="
    " 3️⃣ Khu vực data (ALV)
    "===================================================================="
    go_cont_alv_0400 = go_cont_data_0400.

    gv_built_0400 = abap_true.

    PERFORM refresh_alv_data_0400.
    PERFORM show_alv_report_0400.
    PERFORM create_chart_area_0400.
  ENDIF.
ENDMODULE.

*&---------------------------------------------------------------------*
*& Module STATUS_0401 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0401 OUTPUT.
  SET PF-STATUS 'ST0401'.
  SET TITLEBAR  'TI0401'.

  "=== Populate dropdown: Request Type ===
  PERFORM build_reqtype_dropdown.

  "=== Populate dropdown: Status ===
  PERFORM build_status_dropdown.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_0401 OUTPUT
*&---------------------------------------------------------------------*
MODULE build_screen_0401 OUTPUT.

  IF gv_built_0401 IS INITIAL.

    "=== Container chính cho ALV ===
    CREATE OBJECT go_cc_main_0401
      EXPORTING
        container_name = 'CC_MAIN_0401'.

    "=== ALV Grid cho Monitoring ===
    CREATE OBJECT go_alv_0401
      EXPORTING
        i_parent = go_cc_main_0401.

    IF go_alv_event IS INITIAL.
      CREATE OBJECT go_alv_event.
    ENDIF.

    SET HANDLER zcl_fa25sap07_mon_handler=>handle_double_click FOR go_alv_0401.

    "=== Load dữ liệu ban đầu (không filter hoặc theo filter đang nhập) ===
    PERFORM apply_filter_0401.          " chỉ build GT_MON_0401

    "=== Lần hiển thị đầu tiên ===
    PERFORM show_monitoring_alv_0401.

    gv_built_0401 = abap_true.

  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_0411 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0411 OUTPUT.
 SET PF-STATUS 'ST0411'.
 SET TITLEBAR 'TI0411'.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module BUILD_SCREEN_0411 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE build_screen_0411 OUTPUT.
  IF go_cc_log IS INITIAL.
    CREATE OBJECT go_cc_log
      EXPORTING container_name = 'CC_LOG'.

    CREATE OBJECT go_alv_log
      EXPORTING i_parent = go_cc_log.

    PERFORM load_all_log_0411.
    PERFORM display_log_0411.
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
      WHEN GC_MODE_CREATE.
        IF SCREEN-GROUP1 = 'CR1' AND GS_CR-LIMIT_NOT_DEFINED = 'X'.
          SCREEN-INPUT = '0'.
        ENDIF.

        IF SCREEN-GROUP1 = 'CR1' AND GS_CR-LIMIT_DEFINED = 'X'.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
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
 SET TITLEBAR 'ZCRP_TITLE_005'.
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
        WHEN GC_MODE_DISPLAY.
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
        WHEN GC_MODE_CREATE.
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
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'CS1'.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
          SCREEN-INPUT = '1'.
          SCREEN-REQUIRED = '1'.
          PERFORM SET_SEGMENT_DROPDOWN.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.

    IF SCREEN-GROUP1 = 'CL1' AND GS_CR-SEGMENT IS NOT INITIAL.
      CASE GD_SCREEN_MODE.
        WHEN GC_MODE_CREATE.
          SCREEN-INPUT = '1'.
        WHEN GC_MODE_DISPLAY.
          SCREEN-INPUT = '0'.
        WHEN OTHERS.
      ENDCASE.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.
