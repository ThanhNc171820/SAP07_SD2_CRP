FUNCTION zfm_crp_create_bp.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_REQUEST_ID) TYPE  ZZEL_REQ_ID
*"  EXPORTING
*"     VALUE(EV_GUID) TYPE  GUID_32
*"     VALUE(ET_RETURN) TYPE  BAPIRET2_T
*"----------------------------------------------------------------------

  DATA:
    lt_data        TYPE cvis_ei_extern_t,
    ls_data        LIKE LINE OF lt_data,
    lt_bapiretm    TYPE bapiretm,
    ls_msgmap      TYPE mdg_bs_bp_msgmap_t,
    lv_error       TYPE abap_bool,
    ls_general     TYPE zcust_bp_stg_gen,
    lt_fi          TYPE ztt_crp_fi,
    lt_sa          TYPE ztt_crp_sa,
    lt_tax         TYPE TABLE OF zcust_bp_stg_tax,
    ls_credit      TYPE zcust_bp_stg_cr,
    lv_text        TYPE string,
    lv_partner     TYPE bu_partner,
    lv_credit_limit TYPE ukm_credit_limit,
    lo_facade      TYPE REF TO cl_ukm_facade,
    lo_factory     TYPE REF TO cl_ukm_bupa_factory,
    lo_partner     TYPE REF TO cl_ukm_business_partner,
    lo_account     TYPE REF TO cl_ukm_account,
    lo_calc        TYPE REF TO if_ukm_calculator,
    ls_cms         TYPE ukm_s_bp_cms,
    ls_sgm         TYPE ukm_s_bp_cms_sgm,
    lt_chk         TYPE bapiret2_t,
    lv_score       TYPE ukm_own_rating,
    lv_followup    TYPE dats,
    ls_addr_comm    TYPE bus_ei_communication.

  "====================================================================
  " STEP 1: READ STAGING DATA
  "====================================================================
  SELECT SINGLE * FROM zcust_bp_stg_gen
    INTO @ls_general
    WHERE req_id = @iv_request_id.
  IF sy-subrc <> 0.
    APPEND VALUE #( type = 'E' message = |General data for Request ID { iv_request_id } not found.| ) TO et_return.
    RETURN.
  ENDIF.

  SELECT * FROM zcust_bp_stg_fi
    INTO TABLE @lt_fi
    WHERE req_id = @iv_request_id.

  SELECT * FROM zcust_bp_stg_sa
    INTO TABLE @lt_sa
    WHERE req_id = @iv_request_id.

  SELECT * FROM zcust_bp_stg_tax
    INTO TABLE @lt_tax
    WHERE req_id = @iv_request_id.

  SELECT SINGLE * FROM zcust_bp_stg_cr
    INTO @ls_credit
    WHERE req_id = @iv_request_id.

  IF ls_credit IS INITIAL.
    APPEND VALUE #( type = 'E' message = |Credit management data for Request ID { iv_request_id } not found.| ) TO et_return.
    RETURN.
  ENDIF.

  "====================================================================
  " STEP 2: GENERATE GUID
  "====================================================================
  TRY.
      CALL METHOD cl_system_uuid=>if_system_uuid_static~create_uuid_c32
        RECEIVING
          uuid = ev_guid.
    CATCH cx_uuid_error.
      APPEND VALUE #( type = 'E' message = 'Critical error: Could not generate GUID.' ) TO et_return.
      RETURN.
  ENDTRY.

  "====================================================================
  " STEP 3: BUILD BP STRUCTURE - HEADER
  "====================================================================
  ls_data-partner-header-object_task = 'I'.
  ls_data-partner-header-object_instance-bpartnerguid = ev_guid.

  "====================================================================
  " STEP 4: CENTRAL DATA - COMMON
  "====================================================================
  ls_data-partner-central_data-common-data-bp_control-category = ls_general-bp_type.
  ls_data-partner-central_data-common-data-bp_control-grouping = 'ZS25'.

  ls_data-partner-central_data-common-data-bp_centraldata-searchterm1 = ls_general-sort1.
  ls_data-partner-central_data-common-datax-bp_centraldata-searchterm1 = abap_true.

  ls_data-partner-central_data-common-data-bp_centraldata-searchterm2 = ls_general-sort2.
  ls_data-partner-central_data-common-datax-bp_centraldata-searchterm2 = abap_true.

  "ls_data-partner-central_data-common-data-bp_centraldata-title_key = ls_general-title.
  "ls_data-partner-central_data-common-datax-bp_centraldata-title_key = abap_true.

  ls_data-partner-central_data-common-data-bp_centraldata-titleletter = ls_general-compliments.
  ls_data-partner-central_data-common-datax-bp_centraldata-titleletter = abap_true.

  ls_data-partner-central_data-common-data-bp_centraldata-partnerlanguage = ls_general-langu.
  ls_data-partner-central_data-common-datax-bp_centraldata-partnerlanguage = abap_true.

  CASE ls_general-bp_type.
    WHEN '1'. " PERSON
      ls_data-partner-central_data-common-data-bp_person-firstname = ls_general-first_name.
      ls_data-partner-central_data-common-datax-bp_person-firstname = abap_true.

      ls_data-partner-central_data-common-data-bp_person-lastname = ls_general-last_name.
      ls_data-partner-central_data-common-datax-bp_person-lastname = abap_true.

      ls_data-partner-central_data-common-data-bp_person-correspondlanguage = ls_general-langu.
      ls_data-partner-central_data-common-datax-bp_person-correspondlanguage = abap_true.


    WHEN '2'. " ORGANIZATION
      ls_data-partner-central_data-common-data-bp_organization-name1 = ls_general-name1.
      ls_data-partner-central_data-common-datax-bp_organization-name1 = abap_true.

      ls_data-partner-central_data-common-data-bp_organization-name2 = ls_general-name2.
      ls_data-partner-central_data-common-datax-bp_organization-name2 = abap_true.

      ls_data-partner-central_data-common-data-bp_organization-name3 = ls_general-name3.
      ls_data-partner-central_data-common-datax-bp_organization-name3 = abap_true.

      ls_data-partner-central_data-common-data-bp_organization-name4 = ls_general-name4.
      ls_data-partner-central_data-common-datax-bp_organization-name4 = abap_true.



    WHEN '3'. " GROUP
      ls_data-partner-central_data-common-data-bp_group-namegroup1 = ls_general-name1.
      ls_data-partner-central_data-common-datax-bp_group-namegroup1 = abap_true.

      ls_data-partner-central_data-common-data-bp_group-namegroup2 = ls_general-name2.
      ls_data-partner-central_data-common-datax-bp_group-namegroup2 = abap_true.



  ENDCASE.

  "====================================================================
  " STEP 5: ADDRESS
  "====================================================================
  " --- 5A. Telephone (Landline) ---
  IF ls_general-tel_number IS NOT INITIAL.
    APPEND VALUE #(
      contact-task            = 'I'  " FIX 3: Task nằm trong contact
      contact-data-telephone  = ls_general-tel_number
      contact-data-country    = ls_general-country
      contact-data-r_3_user   = '1'  " 1 = Landline
      contact-datax-telephone = abap_true
      contact-datax-country   = abap_true
      contact-datax-r_3_user  = abap_true
    ) TO ls_addr_comm-phone-phone.
  ENDIF.

  " --- 5B. Mobile Phone ---
  IF ls_general-mob_number IS NOT INITIAL.
    APPEND VALUE #(
      contact-task            = 'I'
      contact-data-telephone  = ls_general-mob_number
      contact-data-country    = ls_general-country
      contact-data-r_3_user   = '2'  " FIX 3: 2 = Mobile Phone
      contact-datax-telephone = abap_true
      contact-datax-country   = abap_true
      contact-datax-r_3_user  = abap_true
    ) TO ls_addr_comm-phone-phone.   " Vẫn dùng bảng phone-phone, hệ thống tự tách dựa vào r_3_user
  ENDIF.

  " --- 5C. Fax ---
  IF ls_general-fax_number IS NOT INITIAL.
    APPEND VALUE #(
      contact-task            = 'I'
      contact-data-fax        = ls_general-fax_number
      contact-data-country    = ls_general-country
      contact-datax-fax       = abap_true
      contact-datax-country   = abap_true
    ) TO ls_addr_comm-fax-fax.
  ENDIF.

  " --- 5D. Email ---
  IF ls_general-email IS NOT INITIAL.
    APPEND VALUE #(
      contact-task         = 'I'
      contact-data-e_mail  = ls_general-email
      contact-data-std_no  = abap_true
      contact-datax-e_mail = abap_true
      contact-datax-std_no = abap_true
    ) TO ls_addr_comm-smtp-smtp.
  ENDIF.
  ""
  APPEND VALUE bus_ei_bupa_address(
    task = 'I'
    data_key-operation = 'XXDFLT'
    data-postal-data-city = ls_general-city1
    data-postal-data-district = ls_general-city2
    data-postal-data-postl_cod1 = ls_general-post_code
    data-postal-data-street = ls_general-street
    data-postal-data-house_no = ls_general-house_num
    data-postal-data-country = ls_general-country
    data-postal-data-region = ls_general-region
    data-postal-data-time_zone = ls_general-time_zone
    data-postal-data-taxjurcode = ls_general-taxjurcode
    data-postal-data-langu = ls_general-langu
    data-communication          = ls_addr_comm
    data-postal-datax-city = abap_true
    data-postal-datax-district = abap_true
    data-postal-datax-postl_cod1 = abap_true
    data-postal-datax-street = abap_true
    data-postal-datax-house_no = abap_true
    data-postal-datax-country = abap_true
    data-postal-datax-region = abap_true
    data-postal-datax-langu = abap_true
    data-postal-datax-time_zone = abap_true
    data-postal-datax-taxjurcode = abap_true
    currently_valid = abap_true
  ) TO ls_data-partner-central_data-address-addresses.




  "====================================================================
  " STEP 6: BP ROLES (FLCU00, FLCU01, UKM000)
  "====================================================================
  APPEND VALUE bus_ei_bupa_roles(
    task = 'I'
    data_key = 'FLCU00'
    data-rolecategory = 'FLCU00'
    data-valid_from = sy-datum
    data-valid_to = '99991231'
    datax-valid_from = abap_true
    datax-valid_to = abap_true
    currently_valid = abap_true
  ) TO ls_data-partner-central_data-role-roles.

  APPEND VALUE bus_ei_bupa_roles(
    task = 'I'
    data_key = 'FLCU01'
    data-rolecategory = 'FLCU01'
    data-valid_from = sy-datum
    data-valid_to = '99991231'
    datax-valid_from = abap_true
    datax-valid_to = abap_true
    currently_valid = abap_true
  ) TO ls_data-partner-central_data-role-roles.

  APPEND VALUE bus_ei_bupa_roles(
    task = 'I'
    data_key = 'UKM000'
    data-rolecategory = 'UKM000'
    data-valid_from = sy-datum
    data-valid_to = '99991231'
    datax-valid_from = abap_true
    datax-valid_to = abap_true
    currently_valid = abap_true
  ) TO ls_data-partner-central_data-role-roles.

  "====================================================================
  " STEP 7: FI DATA (COMPANY CODE)
  "====================================================================
  LOOP AT lt_fi ASSIGNING FIELD-SYMBOL(<fs_fi>).
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input = <fs_fi>-akont
      IMPORTING
        output = <fs_fi>-akont.

    APPEND VALUE cmds_ei_company(
      task = 'I'
      data_key-bukrs = <fs_fi>-bukrs
      data-akont = <fs_fi>-akont
      datax-akont = abap_true
    ) TO ls_data-customer-company_data-company.
  ENDLOOP.

  "====================================================================
  " STEP 8: SD DATA (SALES AREA)
  "====================================================================
  LOOP AT lt_sa ASSIGNING FIELD-SYMBOL(<fs_sa>).
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input = <fs_sa>-vsbed
      IMPORTING
        output = <fs_sa>-vsbed.

    DATA(ls_sales) = VALUE cmds_ei_sales(
      task = 'I'
      data_key-vkorg = <fs_sa>-vkorg
      data_key-vtweg = <fs_sa>-vtweg
      data_key-spart = <fs_sa>-spart

*      data-waers = <fs_sa>-waers
*      data-kalks = <fs_sa>-kalks
*      data-vwerk = <fs_sa>-vwerk
*      data-inco1 = <fs_sa>-inco1
*      data-inco2_l = <fs_sa>-inco2_l
*      data-vsbed = <fs_sa>-vsbed
*      data-zterm = <fs_sa>-zterm
*      data-kzazu = 'X'
      "--- Order
      data-bzirk   = <fs_sa>-bzirk
      data-kdgrp   = <fs_sa>-kdgrp
      "data-vkbur   = <fs_sa>-vkbur
      data-awahr   = <fs_sa>-awahr
      data-waers = <fs_sa>-waers
      data-kalks = <fs_sa>-kalks
      "--- Shipping
      data-lprio   = <fs_sa>-lprio
      data-vwerk   = <fs_sa>-vwerk
      data-vsbed   = <fs_sa>-vsbed
      data-kztlf = <fs_sa>-kztlf
      data-kzazu = 'X'
      "--- Billing
      data-inco1   = <fs_sa>-inco1
      data-inco2_l = <fs_sa>-inco2_l
      data-zterm   = <fs_sa>-zterm
      data-ktgrd   = <fs_sa>-ktgrd


      "---Flag
      datax-bzirk   = abap_true
      datax-kdgrp   = abap_true
      datax-vkbur   = abap_true
      datax-awahr   = abap_true
      datax-waers   = abap_true
      datax-kalks   = abap_true
      datax-kzazu   = abap_true
      datax-lprio   = abap_true
      datax-vwerk   = abap_true
      datax-vsbed   = abap_true
      datax-kztlf   = abap_true
      datax-inco1   = abap_true
      datax-inco2_l = abap_true
      datax-zterm   = abap_true
      datax-ktgrd   = abap_true
    ).

    APPEND ls_sales TO ls_data-customer-sales_data-sales.
  ENDLOOP.

  "====================================================================
  " STEP 9: TAX DATA (BP OUTPUT TAX) - MULTIPLE TAX CLASSIFICATIONS
  "====================================================================
  " Each request can have multiple tax records for different:
  " - Countries (ALAND): VN, US, JP, etc.
  " - Tax Types (TATYP): MWST (VAT), UST, etc.
  " Example: 1 BP may have VAT tax for VN, US, and JP
  "====================================================================
  IF lt_tax IS NOT INITIAL.
    DATA(lv_tax_count) = 0.

    LOOP AT lt_tax ASSIGNING FIELD-SYMBOL(<fs_tax>).
      " Validate mandatory fields
      IF <fs_tax>-aland IS INITIAL OR <fs_tax>-tatyp IS INITIAL.
        APPEND VALUE #(
          type = 'W'
          message = |Tax record skipped: ALAND or TATYP is empty|
        ) TO et_return.
        CONTINUE.
      ENDIF.

      " Apply alpha conversion for tax classification
      IF <fs_tax>-taxkd IS NOT INITIAL.
        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
          EXPORTING
            input = <fs_tax>-taxkd
          IMPORTING
            output = <fs_tax>-taxkd.
      ENDIF.

      " Add tax classification to customer master
      APPEND VALUE cmds_ei_tax_ind(
        task = 'I'
        data_key-aland = <fs_tax>-aland    " Country: VN, US, JP...
        data_key-tatyp = <fs_tax>-tatyp    " Tax Type: MWST (VAT)...
        data-taxkd = <fs_tax>-taxkd        " Tax Classification: 0, 1...
        datax-taxkd = abap_true
      ) TO ls_data-customer-central_data-tax_ind-tax_ind.

      lv_tax_count = lv_tax_count + 1.

      " Log each tax added
      APPEND VALUE #(
        type = 'I'
        message = |Tax added: Country={ <fs_tax>-aland } Type={ <fs_tax>-tatyp } Classification={ <fs_tax>-taxkd }|
      ) TO et_return.

    ENDLOOP.

    IF lv_tax_count > 0.
      APPEND VALUE #(
        type = 'S'
        message = |Total { lv_tax_count } tax classification(s) successfully added|
      ) TO et_return.
    ELSE.
      APPEND VALUE #(
        type = 'W'
        message = |No valid tax classifications found for Request ID { iv_request_id }|
      ) TO et_return.
    ENDIF.
  ELSE.
    " No tax data provided - this is acceptable
    APPEND VALUE #(
      type = 'I'
      message = |No tax data provided for this BP|
    ) TO et_return.
  ENDIF.

  "====================================================================
  " STEP 10: FINALIZE CUSTOMER SECTION
  "====================================================================
  ls_data-customer-header-object_task = 'I'.
  ls_data-customer-header-object_instance-kunnr = ' '.
  ls_data-ensure_create-create_customer = abap_true.

  APPEND ls_data TO lt_data.

  "====================================================================
  " STEP 11: VALIDATE
  "====================================================================
  CALL METHOD cl_md_bp_maintain=>validate_single
    EXPORTING
      i_data = ls_data
    IMPORTING
      et_return_map = ls_msgmap.

  IF ls_msgmap IS NOT INITIAL.
    LOOP AT ls_msgmap INTO DATA(ls_valmsg).
      MESSAGE ID ls_valmsg-id TYPE 'S' NUMBER ls_valmsg-number
         WITH ls_valmsg-message_v1 ls_valmsg-message_v2
              ls_valmsg-message_v3 ls_valmsg-message_v4
         INTO lv_text.

      APPEND VALUE #(
        type = ls_valmsg-type
        id = ls_valmsg-id
        number = ls_valmsg-number
        message = lv_text
        message_v1 = ls_valmsg-message_v1
        message_v2 = ls_valmsg-message_v2
        message_v3 = ls_valmsg-message_v3
        message_v4 = ls_valmsg-message_v4
      ) TO et_return.
    ENDLOOP.
    RETURN.
  ENDIF.

  "====================================================================
  " STEP 12: CREATE BP (MAINTAIN)
  "====================================================================
  cl_md_bp_maintain=>maintain(
    EXPORTING
      i_data = lt_data
      i_test_run = abap_false
    IMPORTING
      e_return = lt_bapiretm
  ).

  "====================================================================
  " STEP 13: PROCESS RETURN MESSAGES
  "====================================================================
  LOOP AT lt_bapiretm INTO DATA(ls_return_obj).
    LOOP AT ls_return_obj-object_msg INTO DATA(ls_msg).
      APPEND VALUE #(
        type = ls_msg-type
        id = ls_msg-id
        number = ls_msg-number
        message = ls_msg-message
        message_v1 = ls_msg-message_v1
        message_v2 = ls_msg-message_v2
        message_v3 = ls_msg-message_v3
        message_v4 = ls_msg-message_v4
      ) TO et_return.

      IF ls_msg-type = 'E' OR ls_msg-type = 'A'.
        lv_error = abap_true.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  IF lv_error = abap_true.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    RETURN.
  ENDIF.

  "====================================================================
  " STEP 14: COMMIT BP CREATION & RETRIEVE BP NUMBER
  "====================================================================
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING
      wait = abap_true.

  "" Retrieve created BP number from memory
 IMPORT lv_partner TO lv_partner FROM MEMORY ID 'BUP_MEMORY_PARTNER'.

 IF lv_partner IS INITIAL.
   " If memory import fails, try to get from return messages
   LOOP AT lt_bapiretm INTO DATA(ls_ret_search).
    READ TABLE ls_ret_search-object_msg INTO DATA(ls_msg_search) WITH KEY type = 'S'.
     IF sy-subrc = 0.
      " Try to extract BP number from success message
               FIND REGEX '\d{10}' IN ls_msg_search-message MATCH OFFSET DATA(lv_offset) MATCH LENGTH DATA(lv_length).
        IF sy-subrc = 0.
         lv_partner = ls_msg_search-message+lv_offset(lv_length).
          EXIT.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF lv_partner IS INITIAL.
    APPEND VALUE #( type = 'E' message = 'BP created but partner number not retrieved. Cannot create Credit data.' ) TO et_return.
    RETURN.
  ENDIF.

  APPEND VALUE #( type = 'S' message = |BP { lv_partner } created successfully.| ) TO et_return.

  "====================================================================
  " STEP 15: CREATE CREDIT MANAGEMENT DATA (UKM000)
  "====================================================================
  TRY.
      " Calculate follow-up date
      IF ls_credit-resubmission_on IS INITIAL.
        lv_followup = sy-datum + 30.
      ELSE.
        lv_followup = ls_credit-resubmission_on.
      ENDIF.

      " Initialize UKM Facade
      lo_facade = cl_ukm_facade=>create( i_activity = cl_ukm_cnst_eventing=>bp_maintenance ).
      lo_factory = lo_facade->get_bupa_factory( ).
      lo_partner = lo_factory->get_business_partner( i_partner = lv_partner ).

      " Ensure UKM000 role exists
      CALL FUNCTION 'BUPA_ROLE_EXISTENCE_CHECK_2'
        EXPORTING
          iv_partner = lv_partner
          iv_partnerrolecategory = 'UKM000'
        TABLES
          et_return = lt_chk.

      IF lt_chk IS INITIAL OR line_exists( lt_chk[ type = 'E' ] ).
        CALL FUNCTION 'BUPA_ROLE_ADD_2'
          EXPORTING
            iv_partner = lv_partner
            iv_partnerrolecategory = 'UKM000'.
      ENDIF.

      " Set Credit Profile Header
      lo_partner->get_bp_cms( IMPORTING es_bp_cms = ls_cms ).

      ls_cms-limit_rule = ls_credit-limit_rule.
      ls_cms-check_rule = ls_credit-check_rule.
      ls_cms-credit_group = ls_credit-credit_group.
      ls_cms-rating_val_date = ls_credit-valid_to.
      ls_cms-rating_chg_date = ls_credit-rating_chg_date.
      IF ls_cms-rating_chg_date IS INITIAL.
        ls_cms-rating_chg_date = sy-datum.
      ENDIF.
      ls_cms-own_rating = ls_credit-score.
      ls_cms-risk_class = ls_credit-risk_class.

      lo_partner->set_bp_cms( is_bp_cms = ls_cms ).

      " Auto Scoring & Risk Class (if needed)
      IF ls_credit-scoring_rule IS NOT INITIAL.
        TRY.
            lo_calc = lo_facade->get_calculator( ).
            lo_partner->evaluate_own_rating( io_calculator = lo_calc ).
            lo_partner->evaluate_risk_class( io_calculator = lo_calc ).
            lo_partner->get_bp_cms( IMPORTING es_bp_cms = ls_cms ).
            lv_score = ls_cms-own_rating_calc.
          CATCH cx_root INTO DATA(lx_calc).
            APPEND VALUE #( type = 'W' message = |Scoring warning: { lx_calc->get_text( ) }| ) TO et_return.
        ENDTRY.
      ENDIF.

      " Set Credit Segment
      lo_account = lo_factory->get_credit_account(
        i_partner = lv_partner
        i_credit_sgmnt = ls_credit-segment
      ).

      lo_account->get_bp_cms_sgm( IMPORTING es_bp_cms_sgm = ls_sgm ).

      lv_credit_limit = ls_credit-limit / 100.

      ls_sgm-credit_limit = lv_credit_limit.
      ls_sgm-limit_valid_date = ls_credit-lim_val_date_req.
      ls_sgm-limit_chg_date = sy-datum.
      ls_sgm-cust_group = ls_credit-credit_group.
      ls_sgm-follow_up_dt = lv_followup.
      ls_sgm-xblocked = ls_credit-xblocked.
      ls_sgm-block_reason = ls_credit-block_reason.
      ls_sgm-xcritical = ls_credit-xcritical.
      ls_sgm-lim_val_date_req = ls_credit-lim_val_date_req.
      ls_sgm-req_date = sy-datum.
      ls_sgm-coordinator = sy-uname.

      lo_account->set_bp_cms_sgm( is_bp_cms_sgm = ls_sgm ).
      lo_account->recalc_commitments( ).

      " Save Credit Data
      lo_factory->save_all( i_upd_task = abap_false ).

      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait = abap_true.

      APPEND VALUE #( type = 'S' message = |Credit Master (UKM000) created for BP { lv_partner }.| ) TO et_return.

    CATCH cx_root INTO DATA(lx_err).
      CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
      APPEND VALUE #( type = 'E' message = |Credit creation error: { lx_err->get_text( ) }| ) TO et_return.
  ENDTRY.

ENDFUNCTION.
