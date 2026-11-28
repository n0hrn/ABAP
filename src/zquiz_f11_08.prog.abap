*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_08
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_08.

TYPES : BEGIN OF ty_s_cust,
          id        TYPE scustom-id,
          name      TYPE scustom-name,
          bookcnt   TYPE int4,
          grade     TYPE char1,
          postcode  TYPE scustom-postcode,
          city      TYPE scustom-city,
          country   TYPE scustom-country,
          street    TYPE scustom-street,
          telephone TYPE scustom-telephone,
          custtype  TYPE scustom-custtype,
        END OF ty_s_cust, ty_t_cust TYPE TABLE OF ty_s_cust.

DATA : gs_customer TYPE ty_s_cust,
       gt_customer TYPE ty_t_cust,
       gs_search   TYPE sbook.

SELECT-OPTIONS : so_id FOR gs_search-customid,
                 so_dt FOR gs_search-fldate.

INITIALIZATION.
so_id-sign = 'I'.
so_id-option = 'BT'.
so_id-low = '1'.
so_id-high = '50'.
APPEND so_id.

so_dt-sign = 'I'.
so_dt-option = 'BT'.
so_dt-high = sy-datum(4) && '1231'.
so_dt-low = sy-datum(4) && '0101'.
APPEND so_dt.

START-OF-SELECTION.
  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE gt_customer
    FROM scustom AS a
    JOIN sbook   AS b
      ON a~id = b~customid
   WHERE b~customid IN so_id.

cl_demo_output=>display( gt_customer ).
