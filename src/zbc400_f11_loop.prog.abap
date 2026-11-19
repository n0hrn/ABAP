*&---------------------------------------------------------------------*
*& Report ZBC400_F11_LOOP
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zbc400_f11_loop.

DATA : gs_connections TYPE bc400_s_connection,
       gt_connections TYPE bc400_t_connections.

TRY.
    CALL METHOD cl_bc400_flightmodel=>get_connections
      IMPORTING
        et_connections = gt_connections.
  CATCH cx_bc400_no_data.
    WRITE :/ 'Data was not found!'.
ENDTRY.

SORT gt_connections ASCENDING BY deptime.

    LOOP AT gt_connections INTO gs_connections.
      WRITE : / gs_connections-carrid,
                gs_connections-connid,
                gs_connections-cityfrom,
                gs_connections-airpfrom,
                gs_connections-cityto,
                gs_connections-airpto,
                gs_connections-fltime,
                gs_connections-deptime,
                gs_connections-arrtime,
                sy-uline.
    ENDLOOP.
