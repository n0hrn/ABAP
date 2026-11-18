*&---------------------------------------------------------------------*
*& Report ZABAP_F11_05
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_05.

* selection screen - screen number : 1000.
* input/output field.
PARAMETERS PA_CAR TYPE S_CARR_ID.

** input/output field에 데이터를 입력하지 않은 경우.
*IF PA_CAR IS INITIAL.
*  WRITE: '데이터를 입력하여 주세요!'.
*ELSE. "input/output field에 데이터를 입력한 경우.
*  WRITE: 'Input 데이터는 ', PA_CAR, '입니다!'.
*ENDIF.

* input/output field에 데이터를 입력한 경우.
IF PA_CAR IS NOT INITIAL.
*IF NOT PA_CAR IS INITIAL.
  WRITE: 'Input 데이터는 ', PA_CAR, '입니다!'.
ELSE. "input/output field에 데이터를 입력하지 않은 경우.
  WRITE: '데이터를 입력하여 주세요!'.
ENDIF.
