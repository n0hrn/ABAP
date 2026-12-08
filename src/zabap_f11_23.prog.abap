*&---------------------------------------------------------------------*
*& Report ZABAP_F11_23
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_23.

DATA : gt_flights TYPE bc400_t_flights,
       gs_flight  TYPE bc400_s_flight.

DATA go_salv TYPE REF TO cl_salv_table.

SELECT-OPTIONS : so_car FOR gs_flight-carrid MEMORY ID car,
                 so_con FOR gs_flight-connid MEMORY ID con.

SELECT *
  INTO CORRESPONDING FIELDS OF TABLE gt_flights
  FROM sflight
  WHERE carrid IN so_car
    AND connid IN so_con.

*** Report Program에서 데이터 출력 방법은 아래와 같다.
** 1. Write 구문 사용
*LOOP AT gt_flights INTO gs_flight.
*  gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.
*
*  WRITE :/ gs_flight-carrid,
*           gs_flight-connid,
*           gs_flight-fldate,
*           gs_flight-seatsmax,
*           gs_flight-seatsocc,
*           gs_flight-percentage.
*  CLEAR gs_flight.
*ENDLOOP.

** 2. MODIFY 후 cl_demo_output=>display( ). 메소드 사용

LOOP AT gt_flights INTO gs_flight.
  gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.
  MODIFY gt_flights FROM gs_flight.
ENDLOOP.

*cl_demo_output=>display( gt_flights ).

** 3. SALV 메소드 사용 / cl_salv_table=>factory
TRY.
    CALL METHOD cl_salv_table=>factory
      IMPORTING
        r_salv_table = go_salv
      CHANGING
        t_table      = gt_flights.


    CALL METHOD go_salv->if_salv_gui_om_table_action~display.

  CATCH cx_salv_msg.
ENDTRY.
