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
        PERFORM refresh_alv.
        CALL SCREEN 500.
      ELSE.
        MESSAGE S027(ZCRP_MSG) DISPLAY LIKE 'E'.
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
      PERFORM download_option_form.
    WHEN 'OVER'.
      PERFORM OVERVIEW_MAIN.
    WHEN OTHERS.
  ENDCASE.

  CLEAR: GV_OKCODE.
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
      DATA lv_has_sel TYPE abap_bool.
      lv_has_sel = abap_false.
      CASE gv_active_view.
        WHEN 'G'. PERFORM check_single_row USING 'GEN' CHANGING lv_has_sel.
        WHEN 'F'. PERFORM check_single_row USING 'FI'  CHANGING lv_has_sel.
        WHEN 'S'. PERFORM check_single_row USING 'SA'  CHANGING lv_has_sel.
        WHEN 'C'. PERFORM check_single_row USING 'CR'  CHANGING lv_has_sel.
      ENDCASE.
      IF lv_has_sel = abap_true.
        RETURN.
      ENDIF.
      CASE GV_ACTIVE_VIEW.
        WHEN 'G'. PERFORM VALIDATE_FIELD USING 'GEN'.
        WHEN 'F'. PERFORM VALIDATE_FIELD USING 'FI'.
        WHEN 'S'. PERFORM VALIDATE_FIELD USING 'SA'.
        WHEN 'C'. PERFORM VALIDATE_FIELD USING 'CR'.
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
      PERFORM flush_current_view.
      GV_ACTIVE_VIEW = 'G'.
      PERFORM SHOW_ALV_IN_BODY USING 'GEN'.
      PERFORM VALIDATE_FIELD USING 'GEN'.
    WHEN 'FI'.
      PERFORM flush_current_view.
      GV_ACTIVE_VIEW = 'F'.
      PERFORM SHOW_ALV_IN_BODY USING 'FI'.
      PERFORM VALIDATE_FIELD USING 'FI'.
    WHEN 'SA'.
      PERFORM flush_current_view.
      GV_ACTIVE_VIEW = 'S'.
      PERFORM SHOW_ALV_IN_BODY USING 'SA'.
      PERFORM VALIDATE_FIELD USING 'SA'.
    WHEN 'CR'.
      PERFORM flush_current_view.
      GV_ACTIVE_VIEW = 'C'.
      PERFORM SHOW_ALV_IN_BODY USING 'CR'.
      PERFORM VALIDATE_FIELD USING 'CR'.
    WHEN 'EXPT'.
      PERFORM SAVE_DATA USING 'ALL'.
      PERFORM EXPORT_ERROR_DATA.
    WHEN 'POST'.
      PERFORM SAVE_DATA USING 'ALL'.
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
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0300  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0300 INPUT.
  DATA: lv_ans TYPE C.
  CASE GV_OKCODE.
    WHEN 'SUBMIT'.
      CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = TEXT-028
        text_question         = TEXT-029
        text_button_1         = TEXT-030
        text_button_2         = TEXT-031
        default_button        = '2'   " Sets focus on 'No' to prevent accidental exit
        display_cancel_button = ' '   " Hides the 'Cancel' button (only Yes/No)
      IMPORTING
        answer                = lv_ans.

      IF lv_ans = '1'.
        PERFORM SUBMIT_REQUEST.
      ELSE.
        EXIT.
      ENDIF.
    WHEN 'RESUB'.
      PERFORM RESUBMIT_REQUEST.
    WHEN 'CHECK_CRE_SI'.
      PERFORM CREDIT_CHECK_SIMU.
    WHEN OTHERS.
  ENDCASE.

  CLEAR: GV_OKCODE.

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
*&      Module  F4_SALES_ORG  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_SALES_ORG INPUT.
  PERFORM F4_SALES_ORG.
ENDMODULE.
*&SPWIZARD: INPUT MODULE FOR TS 'GV_TABSTRIP'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: GETS ACTIVE TAB
MODULE GV_TABSTRIP_ACTIVE_TAB_GET INPUT.
  G_GV_TABSTRIP-PRESSED_TAB = GV_TABSTRIP-ACTIVETAB.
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
  DATA: lv_answer TYPE C.
  CASE GD_SCREEN_MODE.
  WHEN '1'.
    CASE GV_OKCODE.
    WHEN 'BACK' OR 'CANC'.
      CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Cancel create'
        text_question         = 'Do you want to cancel create customer registration? Choose Yes to exit, No to continue create'
        text_button_1         = 'Yes'
        text_button_2         = 'No'
        default_button        = '2'   " Sets focus on 'No' to prevent accidental exit
        display_cancel_button = ' '   " Hides the 'Cancel' button (only Yes/No)
      IMPORTING
        answer                = lv_answer.

      " Note: The return value checks change!
      " '1' = Button 1 (Yes)
      " '2' = Button 2 (No)
      " 'A' = Cancel (if displayed)

      IF lv_answer = '1'.  " Changed from 'J' to '1'
        PERFORM clear_screen_data.
        LEAVE TO SCREEN 0.
      ELSE.
        EXIT.
      ENDIF.
    WHEN 'EXIT'.
      LEAVE PROGRAM.
    WHEN OTHERS.
    ENDCASE.
  WHEN '2'.
    CASE GV_OKCODE.
    WHEN 'BACK' OR 'EXIT'.
      LEAVE TO SCREEN 0.
    WHEN 'CANC'.
      LEAVE PROGRAM.
    WHEN 'DISPLAY'.
      IF GS_GEN <> GS_GEN_OLD
        OR GS_FI <> GS_FI_OLD
        OR GS_SA <> GS_SA_OLD
        OR GS_CR <> GS_CR_OLD
        OR GT_TAX <> GT_TAX_OLD.
        CALL FUNCTION 'POPUP_TO_CONFIRM'
        EXPORTING
          TITLEBAR              = 'Cancel edit'
          text_question         = 'Do you want to cancel edit customer registration? Choose Yes to exit, No to continue edit'
          text_button_1         = 'Yes'
          text_button_2         = 'No'
          default_button        = '2'   " Sets focus on 'No' to prevent accidental exit
          display_cancel_button = ' '   " Hides the 'Cancel' button (only Yes/No)
        IMPORTING
          answer                = lv_answer.

        " Note: The return value checks change!
        " '1' = Button 1 (Yes)
        " '2' = Button 2 (No)
        " 'A' = Cancel (if displayed)

        IF lv_answer = '1'.  " Changed from 'J' to '1'
          GD_SCREEN_MODE = GC_MODE_DISPLAY.
          LEAVE SCREEN.
        ELSE.
          EXIT.
        ENDIF.
      ELSE.
        GD_SCREEN_MODE = GC_MODE_DISPLAY.
        LEAVE SCREEN.
      ENDIF.
    WHEN OTHERS.
    ENDCASE.
  WHEN '3'.
    CASE GV_OKCODE.
    WHEN 'BACK' OR 'EXIT'.
*      LEAVE TO SCREEN 0.
      PERFORM GET_REQ_DATA.
      IF SY-SUBRC = 0.
        PERFORM refresh_alv.
        LEAVE TO SCREEN 0.
      ENDIF.
    WHEN 'CANC'.
      LEAVE PROGRAM.
    WHEN 'EDIT'.
      CALL FUNCTION 'ENQUEUE_EZCUST_BP_REQ_HD'
      EXPORTING
        MODE_ZCUST_BP_REQ_HDR       = 'E'
        MANDT                       = SY-MANDT
        REQ_ID                      = GS_REQ_HDR-REQ_ID
        X_REQ_ID                    = ABAP_ON
      EXCEPTIONS
        FOREIGN_LOCK                = 1
        SYSTEM_FAILURE              = 2
        OTHERS                      = 3.
      IF SY-SUBRC = 1.
*        gv_lock_failed = abap_true.
        MESSAGE S021(ZCRP_MSG) DISPLAY LIKE 'E' WITH SY-MSGV1 GS_REQ_HDR-REQ_ID.
        LEAVE TO SCREEN 0.
      ELSEIF SY-SUBRC = 2 OR SY-SUBRC = 3.
        MESSAGE S022(ZCRP_MSG) DISPLAY LIKE 'E'.
      ENDIF.
*      MOVE DATA to DATA OLD.
*      IF gv_lock_failed = abap_true.
*        gv_lock_failed = abap_false.
*        LEAVE SCREEN.
*      ELSE.
      MOVE-CORRESPONDING GS_REQ_HDR TO GS_REQ_HDR_OLD.
      MOVE-CORRESPONDING GS_GEN     TO GS_GEN_OLD.
      MOVE-CORRESPONDING GS_FI      TO GS_FI_OLD.
      MOVE-CORRESPONDING GS_SA      TO GS_SA_OLD.
      MOVE-CORRESPONDING GS_CR      TO GS_CR_OLD.
      MOVE-CORRESPONDING GT_TAX     TO GT_TAX_OLD.
      GD_SCREEN_MODE = GC_MODE_CHANGE.
      LEAVE SCREEN.
*      ENDIF.
    WHEN OTHERS.
    ENDCASE.
  WHEN OTHERS.

  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_INPUT_0303  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE VALIDATE_INPUT_0303 INPUT.
*  IF GD_SCREEN_MODE = GC_MODE_CREATE.
*    PERFORM VALID_COMPANY_CODE.
*  ENDIF.
  PERFORM VALID_COMPANY_CODE.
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
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_TAX  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE VALIDATE_TAX INPUT.
  PERFORM VALIDATE_OUTPUT_TAX.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_ZTERM  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_ZTERM INPUT.
    data: lv_customer  type koart_z   value 'D',
    lv_status type c,
    lv_xshow  type rfcu4-flagx.

  call function 'BUS_FMOD_STATUS_GET'
    exporting
      i_fldgr  = '1933'     "Customer: Payment Conditions
    importing
      e_status = lv_status.

* If fieldgroup is display only call F4 help with i_xshow = true
  if lv_status = fstat_display.
    lv_xshow = true.
  else.
    lv_xshow = false.
  endif.

  call function 'FI_F4_ZTERM'
    exporting
      i_koart = LV_customer
      i_xshow = lv_xshow
    importing
      e_zterm = gs_sa-zterm
    exceptions
      others  = 0.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_302  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_302 INPUT.
  IF GS_SA-VKORG IS NOT INITIAL
    AND GD_SCREEN_MODE = GC_MODE_CREATE.
    PERFORM GET_COUNTRY.
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0500  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0500 INPUT.
  CASE GV_OKCODE.
    WHEN 'LOG_SHOW'.
      PERFORM HANDLE_BUTTON_CLICK.
    WHEN 'CHECK_CRE'.
      PERFORM HANDLE_CHECK_CRE_CLICK.
    WHEN 'REVISE'.
      PERFORM HANDLE_REVISE_CLICK.
    WHEN 'PRNT'.
      PERFORM PRINT_BP.
    WHEN OTHERS.
  ENDCASE.
  CLEAR: GV_OKCODE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_302  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE VALIDATE_302 INPUT.
  PERFORM VALIDATE_302.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_KDGRP  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_KDGRP INPUT.
  PERFORM F4_KDGRP.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_KALKS  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_KALKS INPUT.
  PERFORM F4_KALKS.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_DELIVERING_PLANT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_DELIVERING_PLANT INPUT.
  PERFORM F4_DELIVERING_PLANT.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_SALES_DISTRICT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_SALES_DISTRICT INPUT.
  PERFORM F4_SALES_DISTRICT.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_SALES_OFFICE  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_SALES_OFFICE INPUT.
  PERFORM F4_SALES_OFFICE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_SHPNG_CON  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_SHPNG_CON INPUT.
  PERFORM F4_SHPNG_CON.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_INCOTERM  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_INCOTERM INPUT.
  PERFORM F4_INCOTERM.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_ACC_ASSM  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_ACC_ASSM INPUT.
  PERFORM F4_ACC_ASSM.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_TAX_CLASS  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_TAX_CLASS INPUT.
  PERFORM F4_TAX_CLASS.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_304  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE VALIDATE_304 INPUT.
  PERFORM VALIDATE_304.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  F4_BLOCK_REASON  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE F4_BLOCK_REASON INPUT.
  PERFORM F4_BLOCK_REASON.
ENDMODULE.
