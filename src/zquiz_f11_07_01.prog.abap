*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_07
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_07_01.

TABLES : sbook.

TYPES : BEGIN OF ts_data,
          carrid     TYPE sbook-carrid,
          connid     TYPE sbook-connid,
          smoker_cnt TYPE int4,
          nonsmk_cnt TYPE int4,
        END OF ts_data.

DATA : gt_sbook  TYPE TABLE OF ts_data,
       gs_sbook  LIKE LINE OF gt_sbook,
       iv_datfst TYPE dats,
       iv_datlst TYPE dats.

SELECT-OPTIONS : so_car FOR sbook-carrid,
                 so_fdt FOR sbook-fldate.

INITIALIZATION.
  so_car-sign = 'I'.
  so_car-option = 'BT'.
  so_car-low = 'DL'.
  so_car-high = 'LH'.
  APPEND so_car.

  iv_datlst = sy-datum.
  iv_datlst+6(2) = '01'.
  iv_datlst -= 1.

  iv_datfst = iv_datlst.
  iv_datfst+6(2) = '01'.

  so_fdt-sign = 'I'.
  so_fdt-option = 'BT'.
  so_fdt-low = iv_datfst.
  so_fdt-high = iv_datlst.
  APPEND so_fdt.

AT SELECTION-SCREEN.

START-OF-SELECTION.
SELECT carrid, connid,
       SUM( CASE WHEN smoker = 'X' THEN 1 ELSE 0 END ) AS smoker_cnt,
       SUM( CASE WHEN smoker = ' ' THEN 1 ELSE 0 END ) AS nonsmk_cnt
  FROM sbook
  WHERE carrid IN @so_car
    AND fldate IN @so_fdt
  GROUP BY carrid, connid
  INTO TABLE @gt_sbook.

cl_demo_output=>display( gt_sbook ).
