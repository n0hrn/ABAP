*&---------------------------------------------------------------------*
*& Report  SAPBC430S_STRUCT_NESTED                                     *
*&                                                                     *
*&---------------------------------------------------------------------*
*&                                                                     *
*&                                                                     *
*&---------------------------------------------------------------------*

REPORT  zbc430_f11_struct_deep                                     .

*Replace ## by Your group- or screennumber and
*uncomment the ABAP-coding

DATA : wa_person TYPE zpersonf11,
       wa_phone  TYPE str_phone.

START-OF-SELECTION.

  wa_person-name-firstname = 'Harry'.
  wa_person-name-lastname = 'Potter'.

  wa_person-street = 'Privet Drive'.
  wa_person-nr = '3'.
  wa_person-zip = 'GB-10889'.
  wa_person-city = 'London'.

  wa_phone-p_type = 'TEL'.
  wa_phone-p_number = '+82-10-1577-8282'.
  INSERT wa_phone INTO TABLE wa_person-phone.

  wa_phone-p_type = 'MOB'.
  wa_phone-p_number = '+82-10-5882-3915'.
  APPEND wa_phone TO wa_person-phone.

  wa_phone-p_type = 'FAX'.
  wa_phone-p_number = '+82-10-3761-1098'.
  INSERT wa_phone INTO TABLE wa_person-phone.

  WRITE: /  wa_person-name-firstname ,
            wa_person-name-lastname ,
            wa_person-street ,
            wa_person-nr ,
            wa_person-zip ,
            wa_person-city .

  LOOP AT wa_person-phone INTO wa_phone.
    WRITE : AT /20 wa_phone-p_type,
                   wa_phone-p_number.
    NEW-LINE.
  ENDLOOP.
