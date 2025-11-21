REPORT ztest_exposure_calc_simple.

PARAMETERS:
  p_bupa  TYPE bu_partner       OBLIGATORY,
  p_sgm   TYPE ukm_credit_sgmnt OBLIGATORY.

DATA:
  lv_commit_total  TYPE ukm_comm_total,      "E_COMMITMENTS_AMOUNT
  lv_exp_percent   TYPE ukm_credlimit_used,  "E_EXPOSURE_PERCENT
  lv_credit_limit  TYPE ukm_credit_limit,    "E_CREDIT_LIMIT
  lv_currency      TYPE ukm_sgm_currency,    "E_CURRENCY
  lv_days          TYPE ukm_credit_horizon,  "E_DAYS
  lv_date          TYPE datum,               "E_DATE
  lv_amount_actual TYPE ukm_sgm_amount.      "E_AMOUNT_L


CALL FUNCTION 'UKM_GET_COMMTS_RULEBASED'
  EXPORTING
    i_partner = p_bupa
    i_segment = p_sgm
  IMPORTING
    e_commitments_amount = lv_commit_total
    e_exposure_percent   = lv_exp_percent
    e_credit_limit       = lv_credit_limit
    e_currency           = lv_currency
    e_days               = lv_days
    e_date               = lv_date
    e_amount_l           = lv_amount_actual
  EXCEPTIONS
    partner_not_found = 1
    segment_not_found = 2.


WRITE: / 'Currency:', lv_currency.
WRITE: / 'Credit Limit:', lv_credit_limit CURRENCY lv_currency.
WRITE: / 'Exposure Total:', lv_commit_total CURRENCY lv_currency.
WRITE: / 'Exposure Actual:', lv_amount_actual CURRENCY lv_currency.
WRITE: / 'Utilization (%):', lv_exp_percent.
WRITE: / 'Horizon Days:', lv_days.
WRITE: / 'Rule-based Date:', lv_date.
