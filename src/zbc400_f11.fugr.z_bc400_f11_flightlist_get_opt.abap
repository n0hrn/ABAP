FUNCTION z_bc400_f11_flightlist_get_opt.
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
    INTO CORRESPONDING FIELDS OF TABLE et_flights
    FROM sflight
    WHERE carrid = iv_carrid AND connid = iv_connid.

  IF sy-subrc <> 0.
    RAISE no_data.
  ELSE.
    LOOP AT et_flights INTO ls_flight.
      ls_flight-percentage = ls_flight-seatsocc / ls_flight-seatsmax * 100.

      MODIFY et_flights FROM ls_flight TRANSPORTING percentage.
    ENDLOOP.

    SORT et_flights BY percentage DESCENDING.
  ENDIF.

ENDFUNCTION.
