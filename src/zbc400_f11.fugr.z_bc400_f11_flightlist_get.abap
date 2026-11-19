FUNCTION z_bc400_f11_flightlist_get.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_CARRID) TYPE  BC400_S_FLIGHT-CARRID
*"     REFERENCE(IV_CONNID) TYPE  BC400_S_FLIGHT-CONNID
*"  EXPORTING
*"     REFERENCE(ET_FLIGHTS) TYPE  BC400_T_FLIGHTS
*"  EXCEPTIONS
*"      NO_DATA
*"----------------------------------------------------------------------

  DATA : ls_flight TYPE bc400_s_flight.

  SELECT *
    INTO CORRESPONDING FIELDS OF ls_flight
    FROM sflight
    WHERE carrid = iv_carrid AND connid = iv_connid.

    ls_flight-percentage = ls_flight-seatsocc / ls_flight-seatsmax * 100.

    APPEND ls_flight TO et_flights.
  ENDSELECT.

  SORT et_flights BY percentage DESCENDING.

  IF sy-subrc <> 0.
    RAISE no_data.
  ENDIF.

ENDFUNCTION.
