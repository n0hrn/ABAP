*&---------------------------------------------------------------------*
*& Report ZABAP_F11_24
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_24.

DATA : gv_carrid TYPE scarr-carrid VALUE 'AA',
       gv_connid TYPE sbook-connid VALUE '0400',
       gv_fldate TYPE sbook-fldate VALUE '20261203',
       gv_fname  TYPE string.

FIELD-SYMBOLS : <fs_comp> TYPE any.

gv_fname = 'gv_carrid'.

ASSIGN (gv_fname) TO <fs_comp>.

WRITE :/ 'Result : ', <fs_comp>.
