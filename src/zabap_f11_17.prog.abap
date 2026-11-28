*&---------------------------------------------------------------------*
*& Report ZABAP_F11_17
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_17.

* Internal Table & Work Area Declare
DATA : gt_connections TYPE TABLE OF spfli,
       gs_connection  LIKE LINE OF gt_connections.

* Seletion Screen - Screen Number : 1000
* Input/Output Field
* SELECT-OPTIONS는 FOR 다음에 Data Object의 필드가 온다
* Elementary Variable or Structure Variable의 Component로 Declare
SELECT-OPTIONS : so_car FOR gs_connection-carrid,
                 so_con FOR gs_connection-connid.

INITIALIZATION.
  so_car-sign = 'I'.
  so_car-option = 'EQ'.
  so_car-low = 'AA'.
  APPEND so_car.

  CLEAR so_car.
  so_car-sign = 'I'.
  so_car-option = 'BT'.
  so_car-low = 'DL'.
  so_car-high = 'LH'.
  APPEND so_car.

AT SELECTION-SCREEN.
  READ TABLE so_car WITH KEY sign = 'I' low = 'AZ'.

  IF sy-subrc = 0.
    MESSAGE 'AZ 이외의 데이터를 입력하세요' TYPE 'E'.
  ENDIF.


START-OF-SELECTION.
* Open SQL의 WHERE절의 condition의 operator는 IN
  SELECT *
  INTO CORRESPONDING FIELDS OF TABLE gt_connections
  FROM spfli
  WHERE carrid IN so_car
    AND connid IN so_con.

* Popup으로 List Display
  cl_demo_output=>display( gt_connections ).

* CALL METHOD dl_demo_output=>display
*   EXPORTING DATA = gt_connections.
