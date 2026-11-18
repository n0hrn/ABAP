FUNCTION Z_CALCU_CIRCLE_F11.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_RADI) TYPE  I
*"     REFERENCE(IV_TYPE) TYPE  CHAR1
*"  EXPORTING
*"     REFERENCE(EV_RESULT) TYPE  BC400_PERC
*"  EXCEPTIONS
*"      INVALID_TYPE
*"----------------------------------------------------------------------

* Function Module Local Constants Declaire
CONSTANTS lc_pi TYPE p LENGTH 3 DECIMALS 2 VALUE '3.141592'.

* lv_type parameter 값이 S 또는 R일 경우
IF iv_type = 'S' or iv_type = 'R'.
  CASE iv_type.
    WHEN 'S'.
      ev_result = gc_pi * iv_radi ** 2.
    WHEN 'R'.
      ev_result = gc_pi * iv_radi * 2.
  ENDCASE.

* lv_type Parameter 값이 S 또는 R이 아닐 경우
ELSE.
* Exception 발생
  RAISE invalid_type.

ENDIF.

ENDFUNCTION.
