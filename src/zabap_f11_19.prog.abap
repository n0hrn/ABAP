*&---------------------------------------------------------------------*
*& Report ZABAP_F11_19
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_19.

* Deep Structure에 대한 Internal Table & Wokr Area

DATA : gt_airlines TYPE zyairline_f11,
       gs_airline  TYPE zsairline_f11.

* Deep Structure의 Schedule Component (Internal Table)
*  - work area.
DATA : gs_connect LIKE LINE OF gs_airline-schedule.

* DB Table - Scarr에서 데이터 Read
SELECT *
  INTO CORRESPONDING FIELDS OF TABLE gt_airlines
  FROM scarr.

LOOP AT gt_airlines INTO gs_airline.
* DB Table - spfli에서 데이터 Read, Schedule component에 할당
  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE gs_airline-schedule
    FROM spfli
    WHERE carrid = gs_airline-carrid.

  MODIFY gt_airlines FROM gs_airline.
  CLEAR gs_airline.
ENDLOOP.

LOOP AT gt_airlines INTO gs_airline.
  WRITE :/ gs_airline-carrid,
           gs_airline-carrname,
           gs_airline-currcode.
  ULINE.
  LOOP AT gs_airline-schedule INTO gs_connect.
    WRITE : AT /10 gs_connect-connid, '|',
                   gs_connect-cityfrom, '|',
                   gs_connect-airpfrom, '|',
                   gs_connect-cityto, '|',
                   gs_connect-airpto, '|'.
  ENDLOOP.
  ULINE.
ENDLOOP.
