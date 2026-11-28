*&---------------------------------------------------------------------*
*& Report ZABAP_F11_21
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_21.

DATA : BEGIN OF gs_data,
  carrid TYPE sbook-carrid,
  connid TYPE sbook-connid,
  fldate TYPE sbook-fldate,
  END OF gs_data.

  gs_data-carrid = 'AA'.
  gs_data-connid = '0017'.
  gs_data-fldate = sy-datum.

  WRITE :/ gs_data-carrid, '|',
           gs_data-connid, '|',
           gs_data-fldate, '|',
           sy-uline.

  WRITE gs_data.
