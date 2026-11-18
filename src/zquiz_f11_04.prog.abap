*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_04
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_04.

DATA gv_result TYPE p LENGTH 16 DECIMALS 2.

PARAMETERS : pa_amt TYPE i,
             pa_vat TYPE i.

*gv_result = pa_amt + ( pa_amt * pa_vat / 100 ).
* gv_result = pa_amt * ( 1 + pa_vat / 100 ).

CALL METHOD zcl_calculation_f11=>get_total_amt
  EXPORTING
    iv_amt = pa_amt
    iv_vat = pa_vat
  IMPORTING
   ev_result = gv_result.

WRITE :/ 'Amount : ', gv_result.
