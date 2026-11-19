FUNCTION Z_GET_BOOKING_LIST_01_F11 .
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_CARRID) TYPE  SBOOK-CARRID
*"     REFERENCE(IV_CONNID) TYPE  SBOOK-CONNID
*"     REFERENCE(IV_FLDATE) TYPE  SBOOK-FLDATE
*"  EXPORTING
*"     REFERENCE(ET_BOOKINGS) TYPE  ZBC400_T_BOOKINGS
*"  EXCEPTIONS
*"      NO_DATA
*"----------------------------------------------------------------------

* Work Area Declare
  DATA ls_booking LIKE LINE OF et_bookings.

* DB Table에서 n건의 Data Read
  SELECT *
    INTO CORRESPONDING FIELDS OF ls_booking
    FROM sbook
    WHERE carrid = iv_carrid
      AND connid = iv_connid
      AND fldate = iv_fldate.

    ls_booking-days_ahead = ls_booking-fldate - ls_booking-order_date.

    APPEND ls_booking TO et_bookings.
  ENDSELECT.

  IF sy-subrc <> 0.
    RAISE no_data.
  ENDIF.

  SORT et_bookings BY days_ahead DESCENDING.

ENDFUNCTION.
