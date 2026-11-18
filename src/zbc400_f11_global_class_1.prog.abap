*&---------------------------------------------------------------------*
*& Report ZBC400_F11_COMPUTE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zbc400_f11_global_class_1 MESSAGE-ID zmessage_f11.

TYPES ty_result TYPE p LENGTH 16 DECIMALS 2.

* Exception Class Object reference Variable
DATA gx_root TYPE REF TO cx_root.

* Exception Class에 Exception Text를 할당할 변수
DATA gv_msgtext TYPE string.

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
      TRY.
          CALL METHOD cl_bc400_compute=>get_power
            EXPORTING
              iv_base   = pa_int1
              iv_power  = pa_int2
            IMPORTING
              ev_result = gv_result.
        CATCH cx_bc400_power_too_high INTO gx_root.
          gv_msgtext = gx_root->get_text( ).
        CATCH cx_bc400_result_too_high INTO gx_root.
          gv_msgtext = gx_root->get_text( ).
      ENDTRY.

      IF gv_msgtext IS NOT INITIAL.
        MESSAGE gv_msgtext TYPE 'I'.
      ENDIF.

  ENDCASE.

  WRITE :/ 'Result : '(res), gv_result.

ELSEIF pa_op = '/' AND pa_int2 = 0.
  MESSAGE i005.
ELSE.
  MESSAGE i004.
ENDIF.
