*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_01
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZQUIZ_F11_01.

*PARAMETERS PA_NAME TYPE STRING.
*PARAMETERS PA_MAJOR TYPE STRING.
*PARAMETERS PA_HOBY TYPE STRING.
*PARAMETERS PA_AGE TYPE I.

PARAMETERS: PA_NAME  TYPE STRING,
            PA_MAJOR TYPE STRING,
            PA_HOBY  TYPE STRING,
            PA_AGE   TYPE I.

*WRITE 'My name : '.
*WRITE PA_NAME.
*
*NEW-LINE.
*WRITE 'My Marjor : '.
*WRITE PA_MAJOR.
*
*NEW-LINE.
*WRITE 'My Hobby : '.
*WRITE PA_HOBY.
*
*NEW-LINE.
*WRITE 'My age : '.
*WRITE PA_AGE.

WRITE: 'My name : ', PA_NAME.
WRITE:/ 'My marjor : ', PA_MAJOR.
WRITE:/ 'My hobby : ', PA_HOBY.
WRITE:/ 'My age : ', PA_AGE.
