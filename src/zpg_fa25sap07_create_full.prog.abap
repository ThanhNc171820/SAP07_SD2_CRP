*---------------------------------------------------------------------*
* Report  ZPG_FA25SAP07_BUPA_CREATE_FULL_FINAL_TX
*---------------------------------------------------------------------*
* Purpose : Create Business Partner (BP) and extend to Customer (FI+SD)
*           + Create Credit Management Role (UKM000)
* Author  : FA25SAP07 - Graduation Project
*---------------------------------------------------------------------*
REPORT zpg_fa25sap07_create_full_final_tx.

TABLES: tpakd, tstl.

PARAMETERS:
  p_test TYPE abap_bool AS CHECKBOX DEFAULT abap_false. "Test Run flag

DATA:
  lt_data        TYPE cvis_ei_extern_t,
  ls_data        LIKE LINE OF lt_data,
  lt_return      TYPE bapiretm,
  ls_return      TYPE bapireti,
  ls_retmsg      TYPE LINE OF bapiretct,
  lv_guid        TYPE guid_32,
  lv_partner     TYPE bu_partner,
  lv_text        TYPE string.

*--------------------------------------------------------------------*
* 1️⃣ Create BP structure (General + Address)
*--------------------------------------------------------------------*
WRITE: / '--- Step 1: Create Business Partner ---'.

CALL METHOD cl_system_uuid=>if_system_uuid_static~create_uuid_c32
  RECEIVING uuid = lv_guid.

ls_data-partner-header-object_task = 'I'.
ls_data-partner-header-object_instance-bpartnerguid = lv_guid.

ls_data-partner-central_data-common-data-bp_control-category = '2'.  "Organization
ls_data-partner-central_data-common-data-bp_control-grouping = 'ZS25'.
ls_data-partner-central_data-common-data-bp_organization-name1 = 'FA25 Company'.
ls_data-partner-central_data-common-data-bp_organization-name2 = 'Test Credit BP'.
ls_data-partner-central_data-common-datax-bp_organization-name1 = abap_true.
ls_data-partner-central_data-common-datax-bp_organization-name2 = abap_true.

DATA(ls_addr) = VALUE bus_ei_bupa_address(
  task = 'I'
  data_key-operation = 'XXDFLT'
  data-postal-data-city       = 'HO CHI MINH'
  data-postal-data-postl_cod1 = '700000'
  data-postal-data-street     = 'Khu Cong Nghe Cao'
  data-postal-data-country    = 'VN'
  data-postal-data-langu      = 'EN'
  data-postal-datax-city      = abap_true
  data-postal-datax-postl_cod1 = abap_true
  data-postal-datax-street    = abap_true
  data-postal-datax-country   = abap_true
  data-postal-datax-langu     = abap_true
  currently_valid = abap_true
).
APPEND ls_addr TO ls_data-partner-central_data-address-addresses.

*--------------------------------------------------------------------*
* 2️⃣ Add BP Roles: FLCU00 + FLCU01
*--------------------------------------------------------------------*
WRITE: / '--- Step 2: Add Roles ---'.

DATA(ls_role) = VALUE bus_ei_bupa_roles(
  task = 'I'
  data_key = 'FLCU00'
  data-rolecategory = 'FLCU00'
  data-valid_from = sy-datum
  data-valid_to   = '99991231'
  datax-valid_from = abap_true
  datax-valid_to   = abap_true
  currently_valid  = abap_true
).
APPEND ls_role TO ls_data-partner-central_data-role-roles.

ls_role-data_key = 'FLCU01'.
ls_role-data-rolecategory = 'FLCU01'.
APPEND ls_role TO ls_data-partner-central_data-role-roles.

ls_role-data_key = 'UKM000'.
ls_role-data-rolecategory = 'UKM000'.
APPEND ls_role TO ls_data-partner-central_data-role-roles.

*--------------------------------------------------------------------*
* 3️⃣ Extend FI (Company Code)
*--------------------------------------------------------------------*
WRITE: / '--- Step 3: Extend FI (Company Code) ---'.

DATA(ls_fi) = VALUE cmds_ei_company(
  task = 'I'
  data_key-bukrs = 'FU24'
  data-akont     = '1200000'
  datax-akont    = abap_true
).
CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
  EXPORTING input  = ls_fi-data-akont
  IMPORTING output = ls_fi-data-akont.
APPEND ls_fi TO ls_data-customer-company_data-company.

*--------------------------------------------------------------------*
* 4️⃣ Extend SD (Sales Area)
*--------------------------------------------------------------------*
WRITE: / '--- Step 4: Extend SD (Sales Area) ---'.

DATA(ls_sales) = VALUE cmds_ei_sales(
  task = 'I'
  data_key-vkorg = 'FU24'
  data_key-vtweg = 'FU'
  data_key-spart = 'ED'
  data-waers     = 'VND'
  data-kalks     = '1'
  data-vwerk     = 'FU24'
  data-inco1     = 'CFR'
  data-inco2_l   = 'Factory'
  data-vsbed     = '01'
  data-kzazu     = 'X'
  datax-waers    = abap_true
  datax-kalks    = abap_true
  datax-vwerk    = abap_true
  datax-inco1    = abap_true
  datax-inco2_l  = abap_true
  datax-vsbed    = abap_true
  datax-kzazu    = abap_true
).
APPEND ls_sales TO ls_data-customer-sales_data-sales.

*--------------------------------------------------------------------*
* 5️⃣ Finalize Customer Section
*--------------------------------------------------------------------*
ls_data-customer-header-object_task = 'I'.
ls_data-customer-header-object_instance-kunnr = space.
ls_data-ensure_create-create_customer = abap_true.
APPEND ls_data TO lt_data.

*--------------------------------------------------------------------*
* 6️⃣ Validate and Maintain BP
*--------------------------------------------------------------------*
WRITE: / '--- Step 5: Validate and Maintain ---'.

DATA ls_msgmap TYPE mdg_bs_bp_msgmap_t.

CALL METHOD cl_md_bp_maintain=>validate_single
  EXPORTING i_data = ls_data
  IMPORTING et_return_map = ls_msgmap.

IF ls_msgmap IS INITIAL.
  CALL METHOD cl_md_bp_maintain=>maintain
    EXPORTING
      i_data     = lt_data
      i_test_run = p_test
    IMPORTING
      e_return   = lt_return.

  IF p_test = abap_false.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = abap_true.
    IMPORT lv_partner TO lv_partner FROM MEMORY ID 'BUP_MEMORY_PARTNER'.
    WRITE: / |✅ BP Created Successfully: { lv_partner }|.
  ELSE.
    WRITE: / '🧪 TEST RUN ONLY - No data committed.'.
    EXIT.
  ENDIF.
ELSE.
  WRITE: / '❌ Validation failed:'.
  LOOP AT ls_msgmap INTO DATA(ls_valmsg).
    MESSAGE ID ls_valmsg-id TYPE 'S' NUMBER ls_valmsg-number
      WITH ls_valmsg-message_v1 ls_valmsg-message_v2
           ls_valmsg-message_v3 ls_valmsg-message_v4
      INTO lv_text.
    WRITE: / lv_text.
  ENDLOOP.
  EXIT.
ENDIF.

*--------------------------------------------------------------------*
* 6️⃣ Create Credit Master (UKM000) – Clean version (structure accurate)
*--------------------------------------------------------------------*
WRITE: / '--- Step 6: Create Credit Master (UKM000) ---'.

DATA: lo_facade   TYPE REF TO cl_ukm_facade,
      lo_factory  TYPE REF TO cl_ukm_bupa_factory,
      lo_partner  TYPE REF TO cl_ukm_business_partner,
      lo_account  TYPE REF TO cl_ukm_account,
      lo_calc     TYPE REF TO if_ukm_calculator,
      ls_cms      TYPE ukm_s_bp_cms,
      ls_sgm      TYPE ukm_s_bp_cms_sgm,
      lt_chk      TYPE bapiret2_t,
      lv_score    TYPE ukm_own_rating,
      lv_limit    TYPE wrbtr VALUE '15000000',     "💡 sample limit
      lv_valid_to TYPE dats VALUE '20251231',      "💡 valid to date
      lv_followup TYPE dats.   "💡 resubmission date

lv_followup = sy-datum + 30.

TRY.
    "================= 1️⃣ Facade / Factory / Partner =================
    lo_facade  = cl_ukm_facade=>create( i_activity = cl_ukm_cnst_eventing=>bp_maintenance ).
    lo_factory = lo_facade->get_bupa_factory( ).
    lo_partner = lo_factory->get_business_partner( i_partner = lv_partner ).

    "================= 2️⃣ Ensure UKM000 role exists ===================
    CALL FUNCTION 'BUPA_ROLE_EXISTENCE_CHECK_2'
      EXPORTING
        iv_partner             = lv_partner
        iv_partnerrolecategory = 'UKM000'
      TABLES
        et_return              = lt_chk.

    IF lt_chk IS INITIAL OR line_exists( lt_chk[ type = 'E' ] ).
      CALL FUNCTION 'BUPA_ROLE_ADD_2'
        EXPORTING
          iv_partner             = lv_partner
          iv_partnerrolecategory = 'UKM000'.
      WRITE: / '🔹 UKM000 role added successfully.'.
    ENDIF.

    "================= 3️⃣ Credit Profile Header =======================
    lo_partner->get_bp_cms( IMPORTING es_bp_cms = ls_cms ).

    ls_cms-limit_rule       = 'STANDARD'.   "Z-LIMIT_RULE
    "ls_cms-limit_rule       = 'B2B-EXIST'.   "Z-LIMIT_RULE
    ls_cms-check_rule       = '01'.          "Z-CHECK_RULE
    ls_cms-credit_group     = '2'.           "Z-CREDIT_GROUP
    ls_cms-rating_val_date  = lv_valid_to.   "Z-VALID_TO
    ls_cms-rating_chg_date  = sy-datum.      "Z-RATING_CHG_DATE
    ls_cms-own_rating       = ''.            "will be calculated
    ls_cms-risk_class       = ''.            "will be calculated

    lo_partner->set_bp_cms( is_bp_cms = ls_cms ).

    "================= 4️⃣ Auto Scoring & Risk Class ===================
    TRY.
        lo_calc = lo_facade->get_calculator( ).
        lo_partner->evaluate_own_rating( io_calculator = lo_calc ).
        lo_partner->evaluate_risk_class( io_calculator = lo_calc ).
        lo_partner->get_bp_cms( IMPORTING es_bp_cms = ls_cms ).
        lv_score = ls_cms-own_rating_calc.
        WRITE: / |🔹 Auto scoring done (Score: { lv_score }, Risk: { ls_cms-risk_class })|.
      CATCH cx_root INTO DATA(lx_calc).
        WRITE: / '⚠️ Scoring or risk evaluation failed:', lx_calc->get_text( ).
    ENDTRY.

    "================= 5️⃣ Credit Segment ==============================
    lo_account = lo_factory->get_credit_account(
                    i_partner      = lv_partner
                    i_credit_sgmnt = 'ZFU1' ).  "Z-SEGMENT

    lo_account->get_bp_cms_sgm( IMPORTING es_bp_cms_sgm = ls_sgm ).

    "== Map fields exactly by structure UKM_S_BP_CMS_SGM
    ls_sgm-credit_limit     = lv_limit.           "Z-LIMIT
    ls_sgm-limit_valid_date = lv_valid_to.        "Z-LIM_VAL_DATE_REQ
    ls_sgm-limit_chg_date   = sy-datum.           "auto change date
    ls_sgm-cust_group       = ls_cms-credit_group.
    ls_sgm-follow_up_dt     = lv_followup.        "Z-RESUBMISSION_ON
    ls_sgm-xblocked         = abap_false.         "Z-XBLOCKED
    ls_sgm-block_reason     = ''.                 "Z-BLOCK_REASON
    ls_sgm-xcritical        = abap_false.         "Z-XCRITICAL
*    ls_sgm-cred_lim_calc    = lv_limit.           "optional mirror
*    ls_sgm-cred_lim_req     = lv_limit.           "Z-CRED_LIM_REQ
    ls_sgm-lim_val_date_req = lv_valid_to.        "Z-LIM_VAL_DATE_REQ
    ls_sgm-req_date         = sy-datum.           "Z-REQ_DATE (auto)
    ls_sgm-coordinator      = sy-uname.           "credit analyst (optional)

    lo_account->set_bp_cms_sgm( is_bp_cms_sgm = ls_sgm ).
    lo_account->recalc_commitments( ).

    WRITE: / |🔹 Credit Segment updated (Limit { lv_limit }, ValidTo { lv_valid_to }, Risk { ls_cms-risk_class })|.

    "================= 6️⃣ Save & Commit ===============================
    lo_factory->save_all( i_upd_task = abap_false ).
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = abap_true.

    WRITE: / |✅ Credit Master (UKM000) created successfully for BP { lv_partner }.|.

  CATCH cx_root INTO DATA(lx_err).
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    WRITE: / '❌ Error during Credit creation:', lx_err->get_text( ).
ENDTRY.
*--------------------------------------------------------------------*
* END
*--------------------------------------------------------------------*
WRITE: / '🎯 Process completed.'.
