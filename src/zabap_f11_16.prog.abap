*&---------------------------------------------------------------------*
*& Report ZABAP_F11_16
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_16.
*&---------------------------------------------------------------------*
** Local Table

* Local Table Type Declare
TYPES tt_flight TYPE TABLE OF bc400_s_flight WITH NON-UNIQUE KEY carrid connid fldate. "" 구조체 타입 -> 테이블 타입1

* Work Area (Structure Variable) Declare - Reference of Local Table Type
DATA gs_itab1 TYPE LINE OF tt_flight.                                                  "" 테이블 타입1 -> 새 구조체 변수

* Internal Table Declare - Reference of Local Table Type
DATA itab1 TYPE tt_flight.                                                             "" 테이블 타입1 -> 새 테이블 변수

* Work Area (Structure Variable) Declare - Reference of Internal Table Variable
DATA gs_itab2 LIKE LINE OF itab1.                                                      "" 테이블 변수 -> 새 구조체 변수
*&---------------------------------------------------------------------*


*&---------------------------------------------------------------------*
** Local Structure

* Local Structure Type Declare
TYPES : BEGIN OF ts_flight,
          carrid     TYPE s_carr_id,
          connid     TYPE s_conn_id,
          fldate     TYPE s_date,
          seatsmax   TYPE s_seatsmax,
          seatsocc   TYPE s_seatsocc,
          percentage TYPE p LENGTH 3 DECIMALS 2,
        END OF ts_flight.                                                         "" 로컬 구조체 타입 정의

* Work Area (Structure Variable) Declare - Reference of Local Structure Type
DATA gs_itab3 TYPE ts_flight.                                                     "" 로컬 구조체 타입 -> 새 구조체 변수

* Internal Table Declare - Reference of Local Structure Type
DATA itab2 TYPE TABLE OF ts_flight.                                               "" 로컬 구조체 타입 -> 새 테이블 변수
*&---------------------------------------------------------------------*


*&---------------------------------------------------------------------*
** Global Type

* Work Area (Structure Variable) Declare - Reference of Global Structure Type
DATA gs_itab4 TYPE bc400_s_flight.                                              "" 글로벌 구조체 타입 -> 새 구조체 변수

* Work Area (Structure Variable) Declare - Reference of Global Table Type
DATA gs_itab5 TYPE LINE OF bc400_t_flights.                                     "" 글로벌 테이블 타입 -> 새 구조체 변수

* Internal Table Declare - Reference of Global Table Type
DATA gt_flights TYPE bc400_t_flights.                                           "" 글로벌 테이블 타입 -> 새 테이블 변수

* Internal Table Declare - Reference of Global Structure Type
DATA itab3 TYPE TABLE OF bc400_s_flight.                                        "" 글로벌 구조체 타입 -> 새 테이블 변수

* Internal Table Declare - Reference of Structure Variable
DATA itab4 LIKE TABLE OF gs_itab4.                                              "" 새 구조체 변수 -> 새 테이블 변수
*&---------------------------------------------------------------------*
