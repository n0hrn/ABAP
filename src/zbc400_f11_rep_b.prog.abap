*&---------------------------------------------------------------------*
*& Report  BC400_RPT_REP_A
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*
REPORT  zbc400_f11_rep_b.

*TYPE-POOLS:
*     ICON,
*     COL.

CONSTANTS:
  gc_limit_red    TYPE s_flghtocc VALUE 98,
  gc_limit_yellow TYPE s_flghtocc VALUE 75.

DATA:
  gt_flights TYPE bc400_t_flights,
  gs_flight  TYPE bc400_s_flight.

PARAMETERS:
     pa_car TYPE bc400_s_flight-carrid.

SELECT-OPTIONS:
     so_con FOR gs_flight-connid.

TRY.
    CALL METHOD cl_bc400_flightmodel=>get_flights_range
      EXPORTING
        iv_carrid  = pa_car
        it_connid  = so_con[]
      IMPORTING
        et_flights = gt_flights.
  CATCH cx_bc400_no_data.

    WRITE / 'No flights for the selected connection'(non).
*   WRITE / text-non.   "alternative usage of text symbol
  CATCH cx_bc400_no_auth.
ENDTRY.

LOOP AT gt_flights INTO gs_flight.

  NEW-LINE.

  IF gs_flight-percentage >= gc_limit_red.
    WRITE  icon_red_light AS ICON.
  ELSEIF gs_flight-percentage >= gc_limit_yellow.
    WRITE  icon_yellow_light AS ICON.
  ELSE.
    WRITE  icon_green_light AS ICON.
  ENDIF.

  WRITE: gs_flight-carrid    COLOR COL_KEY,
         gs_flight-connid    COLOR COL_POSITIVE,
         gs_flight-fldate    COLOR COL_HEADING,
         gs_flight-seatsmax,
         gs_flight-seatsocc,
         gs_flight-percentage.

ENDLOOP.
