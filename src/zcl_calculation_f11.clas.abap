class ZCL_CALCULATION_F11 definition
  public
  final
  create public .

public section.

  class-methods GET_TOTAL_AMT
    importing
      !IV_AMT type I
      !IV_VAT type I
    exporting
      !EV_RESULT type BC400_PERC .
  class-methods GET_CIRCLE
    importing
      !IV_RADI type I
      !IV_TYPE type CHAR1
    exporting
      !EV_RESULT type BC400_PERC
    exceptions
      INVALID_TYPE .
protected section.
private section.
ENDCLASS.



CLASS ZCL_CALCULATION_F11 IMPLEMENTATION.


  METHOD get_circle.

    CONSTANTS lc_pi TYPE p LENGTH 3 DECIMALS 2 VALUE '3.141592'.

* lv_type parameter 값이 S 또는 R일 경우
    IF iv_type = 'S' OR iv_type = 'R'.
      CASE iv_type.
        WHEN 'S'.
          ev_result = lc_pi * iv_radi ** 2.
        WHEN 'R'.
          ev_result = lc_pi * iv_radi * 2.
      ENDCASE.

* lv_type Parameter 값이 S 또는 R이 아닐 경우
    ELSE.
* Exception 발생
      RAISE invalid_type.

    ENDIF.

  ENDMETHOD.


  method GET_TOTAL_AMT.

    ev_result = iv_amt + ( iv_amt * iv_vat / 100 ).

  endmethod.
ENDCLASS.
