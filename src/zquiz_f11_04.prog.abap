*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_04
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_04.
*&---------------------------------------------------------------------*
*& Call Static Method*
DATA gv_result TYPE p LENGTH 16 DECIMALS 2.

PARAMETERS : pa_amt TYPE i,
             pa_vat TYPE i.

*gv_result = pa_amt + ( pa_amt * pa_vat / 100 ).
* gv_result = pa_amt * ( 1 + pa_vat / 100 ).


*** Call Static Method
*CALL METHOD zcl_calculation_f11=>get_total_amt
*  EXPORTING
*    iv_amt    = pa_amt
*    iv_vat    = pa_vat
*  IMPORTING
*    ev_result = gv_result.
*
*WRITE :/ 'Amount : ', gv_result.
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*** Call Instance Method

*** Class의 Object를 할당받을 변수 - Referance Variable(참조 변수) 선언
DATA go_calc TYPE REF TO zcl_calculation_f11.

***PARAMETERS : pa_amt TYPE i,
***             pa_vat TYPE i.

*** Class의 Object 생성 -> Class를 Drag & Drop
***                      or Pattern -> ABAP Objects Patterns -> Create Object
***                                 -> Instance 필드에는 [REF VAR] 이름, Class에는 Global Class 이름
CREATE OBJECT go_calc. "" CREATE OBJECT [REF VAR]

* Call Instance Method
CALL METHOD go_calc->get_total_amt
  EXPORTING
    iv_amt    = pa_amt
    iv_vat    = pa_vat
  IMPORTING
    ev_result = gv_result.

WRITE :/ 'Amount : ', gv_result.
*&---------------------------------------------------------------------*
