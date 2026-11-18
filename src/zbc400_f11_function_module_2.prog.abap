*&---------------------------------------------------------------------*
*& Report ZBC400_F11_COMPUTE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zbc400_f11_function_module_2 MESSAGE-ID zmessage_f11.

TYPES ty_result TYPE p LENGTH 16 DECIMALS 2.

PARAMETERS : pa_int1 TYPE i,
             pa_op   TYPE c LENGTH 1,
             pa_int2 TYPE i.

DATA gv_result TYPE p LENGTH 16 DECIMALS 2.

IF ( pa_op = '+' OR
     pa_op = '-' OR
     pa_op = '*' OR
     pa_op = '/' AND pa_int2 NE 0 OR
     pa_op = '%' OR
     pa_op = 'P' ).

  CASE pa_op.
    WHEN '+'.
      gv_result = pa_int1 + pa_int2.
    WHEN '-'.
      gv_result = pa_int1 - pa_int2.
    WHEN '*'.
      gv_result = pa_int1 * pa_int2.
    WHEN '/'.
      gv_result = pa_int1 / pa_int2.
    WHEN '%'.
      CALL FUNCTION 'Z_BC400_F11_COMP_PERCENTAGE'
        EXPORTING
          iv_act           = pa_int1
          iv_max           = pa_int2
        IMPORTING
          ev_percentage    = gv_result
        EXCEPTIONS
          division_by_zero = 1
          OTHERS           = 2.

      CASE sy-subrc.
        WHEN 0.
        WHEN 1.
          MESSAGE i005.
        WHEN 2.
          WRITE :/ 'Unknown Error.'(uer).
      ENDCASE.

    WHEN 'P'.
      CALL FUNCTION 'BC400_MOS_POWER'
        EXPORTING
          iv_base               = pa_int1
          iv_power              = pa_int2
        IMPORTING
          ev_result             = gv_result
        EXCEPTIONS
          power_value_too_high  = 1
          result_value_too_high = 2
          OTHERS                = 3.

      CASE sy-subrc.
        WHEN 0.
        WHEN 1.
          WRITE :/ 'Max value of Power is 4'(mvp).
        WHEN 2.
          WRITE :/ 'Result Value too high'(rvh).
        WHEN 3.
          WRITE :/ 'Unknown Error'(uer).
      ENDCASE.
  ENDCASE.

  WRITE :/ 'Result : '(res), gv_result.

ELSEIF pa_op = '/' AND pa_int2 = 0.
  MESSAGE i005.
ELSE.
  MESSAGE i004.
ENDIF.
