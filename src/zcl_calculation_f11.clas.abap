class ZCL_CALCULATION_F11 definition
  public
  final
  create public .

public section.

  methods GET_TOTAL_AMT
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

  constants GC_PI type BC400_PERC value '3.141592' ##NO_TEXT.
ENDCLASS.



CLASS ZCL_CALCULATION_F11 IMPLEMENTATION.


  METHOD get_circle.

    CONSTANTS lc_pi TYPE p LENGTH 3 DECIMALS 2 VALUE '3.141592'.

* lv_type parameter 값이 S 또는 R일 경우
    IF iv_type = 'S' OR iv_type = 'R'.
      CASE iv_type.
        WHEN 'S'.  "" gc_pi : Attribute에 상수를 선언하여 사용
          ev_result = gc_pi * iv_radi ** 2.  "" 넓이 = 원주율 x 반지름의 제곱
        WHEN 'R'.  "" lc_pi : Method 내에서 선언하여 사용.
          ev_result = lc_pi * iv_radi * 2.   "" 둘레 = 원주율 x 반지름 x 2
      ENDCASE.

* lv_type Parameter 값이 S 또는 R이 아닐 경우
    ELSE.
* Classic Exception 발생
      RAISE invalid_type.

    ENDIF.

  ENDMETHOD.


  method GET_TOTAL_AMT.

    ev_result = iv_amt + ( iv_amt * iv_vat / 100 ).

  endmethod.
ENDCLASS.
