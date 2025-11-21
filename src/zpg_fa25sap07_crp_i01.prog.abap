*&---------------------------------------------------------------------*
*& Include          ZPG_FA25SAP07_CRP_I01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  EXIT_COMMAND_0100_EVENT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE EXIT_COMMAND_0100_EVENT INPUT.
  CASE GV_OKCODE.
    WHEN 'BACK' OR 'EXIT'.
      LEAVE TO SCREEN 0.
    WHEN 'CANC'.
      LEAVE PROGRAM.
    WHEN OTHERS.
  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0100 INPUT.
  CASE GV_OKCODE.
    WHEN 'EXCU'.
      PERFORM GET_REQ_DATA.
      IF SY-SUBRC = 0.
        CALL SCREEN 500.
      ENDIF.
    WHEN 'CREA'.
      PERFORM CREATE_BP_FORM.
    WHEN 'UPLD'.
      DATA: LV_MODE   TYPE CHAR1,
            LV_CANCEL TYPE ABAP_BOOL.

      PERFORM POPUP_SELECT_UPLOAD_MODE CHANGING LV_MODE LV_CANCEL.
      IF LV_CANCEL = ABAP_TRUE.
        RETURN.
      ENDIF.

      CASE LV_MODE.
        WHEN '1'.
          GV_UPLOAD_MODE = '1'.
          " Upload new file
          PERFORM DO_UPLOAD_XLSX.
          CALL SCREEN 0200.
        WHEN '2'.
          GV_UPLOAD_MODE = '2'.
          " Resubmit
          PERFORM DO_UPLOAD_XLSX.
          CALL SCREEN 0200.
        WHEN '3'.
          GV_UPLOAD_MODE = '3'.
          " Your record
          PERFORM LOAD_USER_RECORD.
      ENDCASE.
    WHEN 'DOWN'.
      PERFORM DOWNLOAD_TEMPLATE_FORM.
    WHEN 'OVER'.
      PERFORM OVERVIEW_MAIN.
    WHEN OTHERS.
  ENDCASE.

  CLEAR: GV_OKCODE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_SALES_ORG  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_SALES_ORG INPUT.
  PERFORM F4_SALES_ORG.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0200 INPUT.
  CASE SY-UCOMM.
    WHEN 'VALID'.
      IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->CHECK_CHANGED_DATA( ). ENDIF.
      IF GO_ALV_FI  IS BOUND. GO_ALV_FI->CHECK_CHANGED_DATA( ). ENDIF.
      IF GO_ALV_SA  IS BOUND. GO_ALV_SA->CHECK_CHANGED_DATA( ). ENDIF.
      IF GO_ALV_CR  IS BOUND. GO_ALV_CR->CHECK_CHANGED_DATA( ). ENDIF.
      CALL METHOD CL_GUI_CFW=>FLUSH( ).
      CASE GV_ACTIVE_VIEW.
        WHEN 'G'. PERFORM VALIDATE_FIELD USING 'GEN'. PERFORM SAVE_DATA USING 'GEN'.
        WHEN 'F'. PERFORM VALIDATE_FIELD USING 'FI'. PERFORM SAVE_DATA USING 'FI'.
        WHEN 'S'. PERFORM VALIDATE_FIELD USING 'SA'. PERFORM SAVE_DATA USING 'SA'.
        WHEN 'C'. PERFORM VALIDATE_FIELD USING 'CR'. PERFORM SAVE_DATA USING 'CR'.
        WHEN OTHERS.
          PERFORM POPUP_INFO USING 'Validation' 'No active ALV selected.'.
      ENDCASE.
    WHEN 'CLEA'.
      PERFORM CLEAR_CSV_DATA.
      PERFORM REFRESH_SUMMARY_HEADER.
    WHEN 'SAVE'.
      PERFORM SAVE_DATA USING 'ALL'.
      PERFORM REFRESH_SUMMARY_HEADER.
    WHEN 'GEN'.
      GV_ACTIVE_VIEW = 'G'.
      PERFORM SHOW_ALV_IN_BODY USING 'GEN'.
      PERFORM VALIDATE_FIELD USING 'GEN'.
      PERFORM SAVE_DATA USING 'GEN'.
    WHEN 'FI'.
      GV_ACTIVE_VIEW = 'F'.
      PERFORM SHOW_ALV_IN_BODY USING 'FI'.
      PERFORM VALIDATE_FIELD USING 'FI'.
      PERFORM SAVE_DATA USING 'FI'.
    WHEN 'SA'.
      GV_ACTIVE_VIEW = 'S'.
      PERFORM SHOW_ALV_IN_BODY USING 'SA'.
      PERFORM VALIDATE_FIELD USING 'SA'.
      PERFORM SAVE_DATA USING 'SA'.
    WHEN 'CR'.
      GV_ACTIVE_VIEW = 'C'.
      PERFORM SHOW_ALV_IN_BODY USING 'CR'.
      PERFORM VALIDATE_FIELD USING 'CR'.
      PERFORM SAVE_DATA USING 'CR'.
    WHEN 'EXPT'.
      PERFORM EXPORT_ERROR_DATA.
    WHEN 'POST'.
      PERFORM POST_READY_LINES.
    WHEN 'BACK'.
      PERFORM CLEAR_CSV_DATA.
      CLEAR: GT_GEN, GT_FI, GT_SA, GT_CR,
             GT_GEN_ALV, GT_FI_ALV, GT_SA_ALV, GT_CR_ALV,
             GV_ACTIVE_VIEW, GV_CSV_FULLPATH.

      IF GO_ALV_GEN IS BOUND. GO_ALV_GEN->FREE( ). CLEAR GO_ALV_GEN. ENDIF.
      IF GO_ALV_FI  IS BOUND. GO_ALV_FI->FREE( ).  CLEAR GO_ALV_FI.  ENDIF.
      IF GO_ALV_SA  IS BOUND. GO_ALV_SA->FREE( ).  CLEAR GO_ALV_SA.  ENDIF.
      IF GO_ALV_CR  IS BOUND. GO_ALV_CR->FREE( ).  CLEAR GO_ALV_CR.  ENDIF.

      IF GO_SPLIT_MAIN IS BOUND. GO_SPLIT_MAIN->FREE( ). CLEAR GO_SPLIT_MAIN. ENDIF.
      IF GO_SPLIT_ROW1 IS BOUND. GO_SPLIT_ROW1->FREE( ). CLEAR GO_SPLIT_ROW1. ENDIF.

      IF GO_DOC_HDR_MAIN IS BOUND.
        FREE GO_DOC_HDR_MAIN.
        CLEAR GO_DOC_HDR_MAIN.
      ENDIF.

      CLEAR: GO_CC_MAIN, GO_CONT_HEADER, GO_CONT_BODY, GO_CONT_ALV.

      CALL METHOD CL_GUI_CFW=>FLUSH( ).

      SET SCREEN 0100.
      LEAVE SCREEN.
    WHEN 'EXIT' OR 'CANC'.
      LEAVE PROGRAM.
  ENDCASE.
ENDMODULE.

*&SPWIZARD: INPUT MODULE FOR TS 'GV_TABSTRIP'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: GETS ACTIVE TAB
MODULE GV_TABSTRIP_ACTIVE_TAB_GET INPUT.
  CASE GV_OKCODE.
    WHEN C_GV_TABSTRIP-TAB1.
      G_GV_TABSTRIP-PRESSED_TAB = C_GV_TABSTRIP-TAB1.
    WHEN C_GV_TABSTRIP-TAB3.
      G_GV_TABSTRIP-PRESSED_TAB = C_GV_TABSTRIP-TAB3.
    WHEN C_GV_TABSTRIP-TAB2.
      G_GV_TABSTRIP-PRESSED_TAB = C_GV_TABSTRIP-TAB2.
    WHEN OTHERS.
*&SPWIZARD:      DO NOTHING
  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_INPUT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE VALIDATE_INPUT INPUT.
  PERFORM CHECK_COMPANY_CODE.
  PERFORM CHECK_SALES_ORG.
  PERFORM CHECK_VALID_DATE.
  PERFORM CHECK_USER.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  EXIT_COMMAND_0300_EVENT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE EXIT_COMMAND_0300_EVENT INPUT.
  DATA: lv_answer TYPE c.
  CASE GD_SCREEN_MODE.
    WHEN '1'.
             CASE GV_OKCODE.
           WHEN 'BACK' OR 'CANC'.
             CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
               EXPORTING
                 TITEL         = 'Cancel create'
                 TEXTLINE1     = 'Do you want to cancel create customer registration?'
                 TEXTLINE2     = 'Choose Yes to exit, No to continue create'
                 DEFAULTOPTION = 'N'
               IMPORTING
                 ANSWER        = lv_answer.

             IF LV_ANSWER = 'J'.
               PERFORM CLEAR_SCREEN_DATA.
               LEAVE TO SCREEN 0.
             ELSE.
               EXIT.
             ENDIF.
           WHEN 'EXIT'.
             LEAVE PROGRAM.
           WHEN OTHERS.
         ENDCASE.
    WHEN OTHERS.
      CASE GV_OKCODE.
    WHEN 'BACK' OR 'EXIT'.
      LEAVE TO SCREEN 0.
    WHEN 'CANC'.
      LEAVE PROGRAM.
    WHEN OTHERS.
  ENDCASE.
  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_INPUT_0303  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE VALIDATE_INPUT_0303 INPUT.
  PERFORM VALID_COMPANY_CODE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0300  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0300 INPUT.
  CASE GV_OKCODE.
    WHEN 'SUBMIT'.
      PERFORM SUBMIT_REQUEST.
    WHEN OTHERS.
  ENDCASE.

  CLEAR: GV_OKCODE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  MODIFY_DATA  INPUT
*&---------------------------------------------------------------------*
*       Modify data for GT_OUTPUT_TAX from tc
*----------------------------------------------------------------------*
MODULE MODIFY_DATA INPUT.
  MODIFY GT_OUTPUT_TAX FROM GS_OUTPUT_TAX INDEX TC_OUTPUT_TAX-CURRENT_LINE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_COUNTRY  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_COUNTRY INPUT.
  PERFORM F4_COUNTRY.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_REGION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_REGION INPUT.
  PERFORM F4_REGION.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_SCREEN_301  INPUT
*&---------------------------------------------------------------------*
*       Validate screen 301
*----------------------------------------------------------------------*
MODULE VALIDATE_SCREEN_301 INPUT.
  PERFORM VALIDATE_SCREEN_301.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_TIMEZONE  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_TIMEZONE INPUT.
  PERFORM F4_TIMEZONE.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Form clear_screen_data
*&---------------------------------------------------------------------*
*& Cancel create
*&---------------------------------------------------------------------*
FORM CLEAR_SCREEN_DATA .
  CLEAR: GV_TABSTRIP-ACTIVETAB,
         GS_GEN,
         GV_GEN-NAME1,
         GV_GEN-NAME2,
         GS_FI,
         GS_SA,
         GS_CR,
         GT_PARTNER_FUNC[],
         GT_OUTPUT_TAX[].

  REFRESH: GT_PARTNER_FUNC,  GT_OUTPUT_TAX.
ENDFORM.
*&---------------------------------------------------------------------*
*&      Module  F4_RECON_ACC  INPUT
*&---------------------------------------------------------------------*
*       F4 for reconciliate account
*----------------------------------------------------------------------*
MODULE F4_RECON_ACC INPUT.
  PERFORM F4_RECON_ACC.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_SALES_ORGANIZATION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_SALES_ORGANIZATION INPUT.
  PERFORM f4_sales_organization_header.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_DISTRIBUTION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_DISTRIBUTION INPUT.
  PERFORM f4_distribution_header.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_DIVISION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_DIVISION INPUT.
  PERFORM f4_division_header.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0400  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0400 INPUT.

  CASE gv_okcode.

    WHEN 'VIEWMODE'.
      PERFORM handle_viewmode_0400.
      PERFORM refresh_alv_data_0400.
      PERFORM show_alv_report_0400.
      PERFORM create_chart_area_0400.

    WHEN 'FILTER'.
      PERFORM filter_popup_0400.
      PERFORM refresh_alv_data_0400.
      PERFORM show_alv_report_0400.
      PERFORM create_chart_area_0400.

    WHEN 'CLEARFLT'.
      gv_view_mode = 'U'.     " default user view
      CLEAR: gv_flt_reqid,
             gv_filt_status,
             gv_filt_date_low,
             gv_filt_date_high,
             gv_filt_requester,
             gv_filt_entity,
             gv_filt_keyword.

      PERFORM refresh_alv_data_0400.
      PERFORM show_alv_report_0400.
      PERFORM create_chart_area_0400.

    WHEN 'BACK' OR 'EXIT' OR 'CANC'.
      LEAVE TO SCREEN 0.

  ENDCASE.

  CLEAR gv_okcode.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0401  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0401 INPUT.

  DATA lv_row TYPE i.

  CASE gv_okcode.
    WHEN 'REF'.
      PERFORM apply_filter_0401.
      CLEAR: gv_flt_date_from,
             gv_flt_date_to.
      go_alv_0401->refresh_table_display( ).

    WHEN 'GO'.
      PERFORM apply_filter_0401.
      CLEAR: gv_flt_date_from,
             gv_flt_date_to.
      go_alv_0401->refresh_table_display( ).

    WHEN 'BACK' OR 'CANC'.
      LEAVE TO SCREEN 0.

    WHEN 'EXIT'.
      LEAVE PROGRAM.

  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0411  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0411 INPUT.

  CASE sy-ucomm.

    WHEN 'EXC'.
      PERFORM apply_filter_0411.
      go_alv_log->refresh_table_display( ).

    WHEN 'BAC'.
      PERFORM load_all_log_0411.
      go_alv_log->refresh_table_display( ).

    WHEN 'BACK' OR 'CANC'.
      LEAVE TO SCREEN 0.
    WHEN 'EXIT'.
      LEAVE PROGRAM.

  ENDCASE.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0304  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0304 INPUT.
  IF SY-UCOMM = 'PUSH_UKM_LIMIT' AND GS_CR-LIMIT_NOT_DEFINED = 'X'.
    LOOP AT SCREEN.
    CASE GD_SCREEN_MODE.
      WHEN GC_MODE_CREATE.
        IF SCREEN-GROUP1 = 'CR1'.
          SCREEN-INPUT = '0'.
        ENDIF.
      WHEN OTHERS.
    ENDCASE.
    MODIFY SCREEN.
  ENDLOOP.
  ELSEIF SY-UCOMM = 'PUSH_UKM_LIMIT' AND GS_CR-LIMIT_DEFINED = 'X'..
    LOOP AT SCREEN.
    CASE GD_SCREEN_MODE.
      WHEN GC_MODE_CREATE.
        IF SCREEN-GROUP1 = 'CR1'.
          SCREEN-INPUT = '1'.
        ENDIF.
      WHEN OTHERS.
    ENDCASE.
    MODIFY SCREEN.
  ENDLOOP.
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  EXIT_COMMAND_0500_EVENT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE EXIT_COMMAND_0500_EVENT INPUT.
  CASE GV_OKCODE.
    WHEN 'BACK' OR 'EXIT'.
      LEAVE TO SCREEN 0.
    WHEN 'CANC'.
      LEAVE PROGRAM.
    WHEN OTHERS.
  ENDCASE.
ENDMODULE.
