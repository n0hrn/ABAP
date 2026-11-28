*&---------------------------------------------------------------------*
*& Report ZABAP_F11_22
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_22.

PARAMETERS : pa_sno1 TYPE zstudent_f11-std_no,
             pa_sno2 TYPE zsstudent_f11-std_no,
             pa_sno3 TYPE zstdno_f11,
             pa_birth TYPE gbdat.

PARAMETERS : pa_cust TYPE zscustomer_f11-id MATCHCODE OBJECT zsh_customer_f11.

PARAMETERS : pa_gen TYPE zstudent_f11-gender AS LISTBOX VISIBLE LENGTH 10.

PARAMETERS : pa_all TYPE char1 AS CHECKBOX,
             pa_dom TYPE char1 AS CHECKBOX DEFAULT 'X',
             pa_int TYPE char1 AS CHECKBOX DEFAULT 'X'.

PARAMETERS : pa_rb1 RADIOBUTTON GROUP rg1 DEFAULT 'X',
             pa_rb2 RADIOBUTTON GROUP rg1,
             pa_rb3 RADIOBUTTON GROUP rg1.
