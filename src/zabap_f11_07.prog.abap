*&---------------------------------------------------------------------*
*& Report ZABAP_F11_07
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_07 MESSAGE-ID zmessage_f11.

* Structure Variable Declare
DATA gs_carrier TYPE scarr.

* Message Text Variable Delcare

DATA gv_msg TYPE string.
* Selection Screen - Screen Number : 1000
* Input / Output Field.
PARAMETERS pa_car TYPE scarr-carrid.

*Database Table : SCARR 테이블에서 1건의 데이터 read
* OPEN SQL SELECT Statement
SELECT SINGLE *
  INTO gs_carrier
  FROM scarr
  WHERE carrid = pa_car.

* SELECT 구문(Query)에 의해 DB TABLE에서 데이터를 READ 하면 sy-subrc의 값은 0. 아니면 값은 0이 아님.
IF sy-subrc = 0.
* 데이터를 읽어 왔을 경우 해당 데이터 표시
  WRITE :/ gs_carrier-carrid,
         / gs_carrier-carrname,
         / gs_carrier-currcode,
         / gs_carrier-url.
ELSE.
** 데이터를 읽어오지 못 한 경우.
*  WRITE : 'Sorry, Data not found!'.
*  MESSAGE i002 WITH sy-datum sy-uzeit 'ABAP' sy-subrc.
** 만약 최상단에 MESSAGE-ID를 부여하지 않은 경우
*  MESSAGE x000(ZMESSAGE_F00).
*  MESSAGE i001 WITH pa_car.
*  MESSAGE i001 WITH 'pa_car'.
*  MESSAGE i001 WITH sy-uname.
*  MESSAGE i001 WITH TEXT-T01.
*  MESSAGE i003 WITH 'ABAP' sy-dayum sy-uzeit sy-subrc.
*
*  gv_msg = pa_car && 'Code Data not Found!'.
  CONCATENATE pa_car 'code Data not Found!'
        INTO gv_msg SEPARATED BY space.
  MESSAGE gv_msg TYPE 'I'.
ENDIF.
