*&---------------------------------------------------------------------*
*& Report ZBC400_F11_COMPUTE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZBC400_F11_COMPUTE MESSAGE-ID ZMESSAGE_F11.

PARAMETERS : pa_int1 TYPE i,
             pa_op   TYPE c LENGTH 1,
             pa_int2 TYPE i.

DATA gv_result TYPE p LENGTH 16 DECIMALS 2.
IF ( pa_op = '+' OR
     pa_op = '-' OR
     pa_op = '*' OR
     pa_op = '/' AND pa_int2 NE 0 ).

  CASE pa_op.
    WHEN '+'.
      gv_result = pa_int1 + pa_int2.
    WHEN '-'.
      gv_result = pa_int1 - pa_int2.
    WHEN '*'.
      gv_result = pa_int1 * pa_int2.
    WHEN '/'.
      gv_result = pa_int1 / pa_int2.
  ENDCASE.

  WRITE :/ 'Result : ', gv_result.
ELSEIF pa_op = '/' AND pa_int2 EQ 0.
  MESSAGE i005.
ELSE.
  MESSAGE i004.
ENDIF.
