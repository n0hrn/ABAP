*&---------------------------------------------------------------------*
*& Report ZABAP_F11_15
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_15.

* Internal Table 선언 -> Wa와 Table 이름을 같게 (비권장)
* Work Area : gs_flights
* Internal Table : gt_flights

DATA gt_flights TYPE bc400_t_flights WITH HEADER LINE.

gt_flights-carrid = 'AA'.
gt_flights-connid = '0017'.
APPEND gt_flights.

IF sy-subrc = 0.

ENDIF.
