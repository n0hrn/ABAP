FUNCTION z_get_connection_f11.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_CARRID) TYPE  SPFLI-CARRID
*"     REFERENCE(IV_CONNID) TYPE  S_CONN_ID
*"  EXPORTING
*"     REFERENCE(ES_CONNECT) TYPE  BC400_S_CONNECTION
*"     REFERENCE(ES_SPFLI) TYPE  SPFLI
*"  EXCEPTIONS
*"      NO_DATA
*"----------------------------------------------------------------------

* Database Table에서 1건의 Data Read
  SELECT SINGLE *
    FROM spfli
*    INTO es_spfli
*    INTO es_connect      "" spfli 스트럭쳐 타입의 16개 필드와 bc400_s_connection 9개 필드끼리 구조가 맞지 않아 오류가 발생
    INTO CORRESPONDING FIELDS OF es_connect
                          "" 따라서 필드값이 서로 다르면 CORRESPONDING FIELDS OF 구문을 사용 or SELECT 필드 직접 입력
    WHERE carrid = iv_carrid
      AND connid = iv_connid.

  IF sy-subrc <> 0.
    RAISE no_data.
  ENDIF.

ENDFUNCTION.

*** SELECT + INTO 방식
** ① SELECT * + INTO CORRESPONDING FIELDS OF
*SELECT SINGLE *
*  FROM spfli
*  INTO CORRESPONDING FIELDS OF es_connect
*  WHERE carrid = iv_carrid AND connid = iv_connid.
*
** ② 필드를 직접 나열 (필드 이름은 예시)                        "" 단점 : 나열한 필드의 순서와 타입이 대상 구조체와 정확히 맞아야 함
*SELECT SINGLE carrid connid cityfrom cityto
*  FROM spfli
*  INTO es_connect
*  WHERE carrid = iv_carrid AND connid = iv_connid.
