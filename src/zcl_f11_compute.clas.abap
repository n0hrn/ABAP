class ZCL_F11_COMPUTE definition
  public
  final
  create public .

public section.

  class-methods GET_PERCENTAGE
    importing
      !IV_ACT type I
      !IV_MAX type I
    exporting
      !EV_RESULT type BC400_PERC
    exceptions
      DIVISION_BY_ZERO .
protected section.
private section.
ENDCLASS.



CLASS ZCL_F11_COMPUTE IMPLEMENTATION.


  METHOD get_percentage.
    IF iv_max = 0.
      RAISE division_by_zero.
    ELSE.
      ev_result = iv_act / iv_max * 100.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
