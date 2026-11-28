*&---------------------------------------------------------------------*
*& Report ZABAP_F11_18
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_18.

DATA : gs_carrier  TYPE scarr,
       gt_carriers TYPE TABLE OF scarr.

DATA : gs_flight  TYPE zsflight_free_f11,
       gt_flights TYPE TABLE OF zsflight_free_f11.

PARAMETERS : pa_car TYPE zsflight_free_f11-carrid DEFAULT 'LH',
             pa_con TYPE zsflight_free_f11-connid DEFAULT '0400'.

SELECT-OPTIONS : so_fdt FOR gs_flight-fldate.

INITIALIZATION.
  IF  sy-datum >= '20261201'.
    pa_car = 'AA'.
    pa_con = '0017'.
  ENDIF.

SELECT *
  INTO CORRESPONDING FIELDS OF TABLE gt_carriers
  FROM scarr.

START-OF-SELECTION.
  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE gt_flights
    FROM sflight AS a
   INNER JOIN spfli AS b
      ON a~carrid = b~carrid
    WHERE a~carrid = pa_car
      AND a~connid = pa_con
      AND a~fldate IN so_fdt.


LOOP AT gt_flights INTO gs_flight.
  gs_flight-seatsfree = gs_flight-seatsmax - gs_flight-seatsocc.

  READ TABLE gt_carriers INTO gs_carrier WITH KEY carrid = gs_flight-carrid.

  IF sy-subrc = 0.
    gs_flight-airline-carrname = gs_carrier-carrname.
    gs_flight-airline-currcode = gs_carrier-currcode.
  ENDIF.

  WRITE :/ gs_flight-carrid,
           gs_flight-connid,
           gs_flight-fldate,
           gs_flight-seatsmax,
           gs_flight-seatsocc,
           gs_flight-seatsfree,
           gs_flight-airline-carrname,
           gs_flight-airline-currcode,
           gs_flight-cityfrom,
           gs_flight-airpfrom,
           gs_flight-cityto,
           gs_flight-airpto.
  CLEAR gs_flight.
ENDLOOP.
