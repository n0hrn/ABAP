*&---------------------------------------------------------------------*
*& Report ZABAP_F11_13
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_13.

* Local Structure Data Type Declaire.
TYPES : BEGIN OF ts_info,
          carrid   TYPE s_carr_id,
          carrname TYPE s_carrname,
          currcode TYPE s_currcode,
          connid   TYPE s_conn_id,
          cityfrom TYPE s_from_cit,
          cityto   TYPE s_to_city,
          airpfrom TYPE s_fromairp,
          airpto   TYPE s_toairp,
        END OF ts_info.

DATA : gs_info    TYPE ts_info,                "" Local Structure Data Type
       gs_connect TYPE bc400_s_connection.  "" Global Structure Data Type

* Elementary Variable 선언 시 Sturcture의 Component가 올 수 있음
DATA gv_percentage TYPE bc400_s_flight-percentage.

* Input/Output Field 선언 시 Structure의 Component가 올 수 있음
PARAMETERS : pa_car TYPE ts_info-carrid,
             pa_con TYPE bc400_s_connection-connid.

* Data Read - Call Method
TRY.
    CALL METHOD cl_bc400_flightmodel=>get_connection
      EXPORTING
        iv_carrid     = pa_car
        iv_connid     = pa_con
      IMPORTING
        es_connection = gs_connect.

    WRITE :/ gs_connect-carrid,
             gs_connect-connid,
             gs_connect-cityfrom,
             gs_connect-airpfrom,
             gs_connect-cityto,
             gs_connect-airpto,
             gs_connect-fltime,
             gs_connect-deptime,
             gs_connect-arrtime.
    ULINE.
* gs_connect 변수에 할당되어 있는 데이터를 gs_info 변수에 똑같은 이름으로 되어 있는 component에 할당.
    MOVE-CORRESPONDING gs_connect TO gs_info.

    WRITE :/ gs_info-carrid,
             gs_info-carrname,
             gs_info-currcode,
             gs_info-connid,
             gs_info-cityfrom,
             gs_info-cityto,
             gs_info-airpfrom,
             gs_info-airpto.
    ULINE.

  CATCH cx_bc400_no_data.
  CATCH cx_bc400_no_auth.
ENDTRY.
