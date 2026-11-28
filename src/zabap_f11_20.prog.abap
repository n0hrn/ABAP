*&---------------------------------------------------------------------*
*& Report ZABAP_F11_20
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_20.

DATA gs_emp TYPE zemploy_f11.

SELECT SINGLE *
  INTO gs_emp
  FROM zemploy_f11
  WHERE carrier = 'SR'
    AND emp_num = '0000001225'.

WRITE :/ '|', gs_emp-carrier, '|',
              gs_emp-emp_num, '|',
              gs_emp-first_name, '|',
              gs_emp-last_name, '|',
              gs_emp-salary CURRENCY gs_emp-currency, '|',    "" CURRENCY 구문을 빼면 값에서 0이 두 개 빠짐
              gs_emp-currency, '|'.
