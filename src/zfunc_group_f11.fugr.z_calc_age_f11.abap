FUNCTION z_calc_age_f11.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_BIRTH) TYPE  DATS
*"  EXPORTING
*"     REFERENCE(EV_KAGE) TYPE  INT4
*"     REFERENCE(EV_LAGE) TYPE  INT4
*"----------------------------------------------------------------------

* 한국 나이 = 현재 연도 - 출생연도 + 1
* 특정 문자열을 읽어올 때 : Data Object+위치(길이)
* 만약 0번째 자리부터 시작하려면 Data Object(길이)
  ev_kage = sy-datum+0(4) - iv_birth(4) + 1.

* 만나이 = 생일 전 / 후 로직 따로
  IF iv_birth+4(4) >= sy-datum+4(4).
    ev_lage = ev_kage - 2.
  ELSE.
    ev_lage = ev_kage - 1.
  ENDIF.

ENDFUNCTION.
