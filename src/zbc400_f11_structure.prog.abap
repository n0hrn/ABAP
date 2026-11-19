*&---------------------------------------------------------------------*
*& Report ZBC400_F11_STRUCTURE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zbc400_f11_structure.

PARAMETERS : pa_car  TYPE bc400_s_flight-carrid,
             pa_con  TYPE bc400_s_flight-connid,
             pa_date TYPE bc400_s_flight-fldate.

DATA : gs_carrier TYPE bc400_s_carrier,  "" Local Structure Data Type
       gs_flight  TYPE bc400_s_flight.   "" Global Structure Data Type

TYPES : BEGIN OF ts_carrierflight,
          carrid     TYPE bc400_s_flight-carrid,
          connid     TYPE bc400_s_flight-connid,
          fldate     TYPE bc400_s_flight-fldate,
          seatsmax   TYPE bc400_s_flight-seatsmax,
          seatsocc   TYPE bc400_s_flight-seatsocc,
          percentage TYPE bc400_s_flight-percentage,
          carrname   TYPE bc400_s_carrier-carrname,
          currcode   TYPE bc400_s_carrier-currcode,
          url        TYPE bc400_s_carrier-url,
        END OF ts_carrierflight.

DATA gs_carrierflight TYPE ts_carrierflight.

* Get_data
TRY.
CALL METHOD cl_bc400_flightmodel=>get_carrier
  EXPORTING
    iv_carrid  = pa_car
  IMPORTING
    es_carrier = gs_carrier.

CALL METHOD cl_bc400_flightmodel=>get_flight
  EXPORTING
    iv_carrid = pa_car
    iv_connid = pa_con
    iv_fldate = pa_date
  IMPORTING
    es_flight = gs_flight.

  CATCH cx_bc400_no_data.
  CATCH cx_bc400_no_auth.
ENDTRY.

MOVE-CORRESPONDING gs_carrier TO gs_carrierflight.
MOVE-CORRESPONDING gs_flight TO gs_carrierflight.

IF gs_carrierflight IS NOT INITIAL.
WRITE :/ gs_carrierflight-carrid, '|',
         gs_carrierflight-connid, '|',
         gs_carrierflight-fldate, '|',
         gs_carrierflight-seatsmax, '|',
         gs_carrierflight-seatsocc, '|',
         gs_carrierflight-percentage, '%', '|',
         gs_carrierflight-carrname, '|',
         gs_carrierflight-currcode, '|',
         sy-uline,
         gs_carrierflight-url, '|'.
cl_demo_output=>display( gs_carrierflight ).
ENDIF.
