CLASS /z2ui5/cl_util_db DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS delete_by_handle
      IMPORTING
        uname        TYPE clike OPTIONAL
        handle       TYPE clike OPTIONAL
        handle2      TYPE clike OPTIONAL
        handle3      TYPE clike OPTIONAL
        check_commit TYPE abap_bool DEFAULT abap_true.

    CLASS-METHODS save
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
        data          TYPE any
        check_commit  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS load_by_id
      IMPORTING
        id            TYPE clike OPTIONAL
      EXPORTING
        VALUE(result) TYPE any.

    CLASS-METHODS load_by_handle
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
      EXPORTING
        VALUE(result) TYPE any.

    TYPES ty_s_db TYPE /z2ui5/t_91.
    TYPES ty_t_db TYPE STANDARD TABLE OF ty_s_db WITH DEFAULT KEY.

    " only supplied parameters filter the selection, initial values of
    " unsupplied parameters do not restrict the result
    CLASS-METHODS load_multi_by_handle
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_db.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS /z2ui5/cl_util_db IMPLEMENTATION.



  METHOD delete_by_handle.

    DATA temp9 TYPE string.
    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    DATA temp3 TYPE string.
    temp9 = handle3.
    temp1 = handle2.
    temp2 = handle.
    temp3 = uname.
    DELETE FROM /z2ui5/t_91
        WHERE
           uname = temp3
            AND handle = temp2
            AND handle2 = temp1
            AND handle3 = temp9.

    IF check_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

  ENDMETHOD.


  METHOD load_by_handle.

    DATA lv_data TYPE /z2ui5/t_91-data.
    DATA temp3 TYPE string.
    DATA temp4 TYPE string.
    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    temp3 = handle3.
    temp4 = handle2.
    temp1 = handle.
    temp2 = uname.
    SELECT SINGLE data
      FROM /z2ui5/t_91 INTO lv_data
       WHERE
        uname = temp2
        AND handle = temp1
        AND handle2 = temp4
        AND handle3 = temp3 "#EC WARNOK
      .
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_util_error
        EXPORTING
          val = `NO_ENTRY_FOR_HANDLE_EXISTS`.
    ENDIF.

    /z2ui5/cl_util=>xml_parse(
      EXPORTING
        xml = lv_data
      IMPORTING
        any = result ).

  ENDMETHOD.


  METHOD load_multi_by_handle.

    DATA lr_uname   TYPE RANGE OF /z2ui5/t_91-uname.
    DATA lr_handle  TYPE RANGE OF /z2ui5/t_91-handle.
    DATA lr_handle2 TYPE RANGE OF /z2ui5/t_91-handle2.
    DATA lr_handle3 TYPE RANGE OF /z2ui5/t_91-handle3.
      DATA temp10 LIKE lr_uname.
      DATA temp11 LIKE LINE OF temp10.
      DATA temp12 LIKE lr_handle.
      DATA temp13 LIKE LINE OF temp12.
      DATA temp14 LIKE lr_handle2.
      DATA temp15 LIKE LINE OF temp14.
      DATA temp16 LIKE lr_handle3.
      DATA temp17 LIKE LINE OF temp16.

    IF uname IS SUPPLIED.
      CLEAR temp10.
      temp11-sign = `I`.
      temp11-option = `EQ`.
      temp11-low = uname.
      INSERT temp11 INTO TABLE temp10.
      lr_uname = temp10.
    ENDIF.
    IF handle IS SUPPLIED.
      CLEAR temp12.
      temp13-sign = `I`.
      temp13-option = `EQ`.
      temp13-low = handle.
      INSERT temp13 INTO TABLE temp12.
      lr_handle = temp12.
    ENDIF.
    IF handle2 IS SUPPLIED.
      CLEAR temp14.
      temp15-sign = `I`.
      temp15-option = `EQ`.
      temp15-low = handle2.
      INSERT temp15 INTO TABLE temp14.
      lr_handle2 = temp14.
    ENDIF.
    IF handle3 IS SUPPLIED.
      CLEAR temp16.
      temp17-sign = `I`.
      temp17-option = `EQ`.
      temp17-low = handle3.
      INSERT temp17 INTO TABLE temp16.
      lr_handle3 = temp16.
    ENDIF.

    SELECT * FROM /z2ui5/t_91 INTO CORRESPONDING FIELDS OF TABLE result

      WHERE uname   IN lr_uname
        AND handle  IN lr_handle
        AND handle2 IN lr_handle2
        AND handle3 IN lr_handle3 "#EC WARNOK
      .

  ENDMETHOD.


  METHOD load_by_id.

    DATA lv_data TYPE /z2ui5/t_91-data.
    DATA temp4 TYPE string.
    temp4 = id.
    SELECT SINGLE data
      FROM /z2ui5/t_91 INTO lv_data
      WHERE id = temp4  "#EC WARNOK
      .
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_util_error
        EXPORTING
          val = |NO_ENTRY_FOR_ID_EXISTS: { id }|.
    ENDIF.

    /z2ui5/cl_util=>xml_parse(
      EXPORTING
        xml = lv_data
      IMPORTING
        any = result ).

  ENDMETHOD.


  METHOD save.

    " declared up front, not inline: the importing parameter is named data, and
    " abaplint (2.120.142) reads INTO @DATA( ... ) as a write to that parameter
    DATA lv_id TYPE /z2ui5/t_91-id.

    DATA temp2 TYPE string.
    DATA temp5 TYPE string.
    DATA temp6 TYPE string.
    DATA temp3 TYPE string.
    DATA temp18 TYPE /z2ui5/t_91.
    DATA ls_db LIKE temp18.
    temp2 = handle3.
    temp5 = handle2.
    temp6 = handle.
    temp3 = uname.
    SELECT SINGLE id
      FROM /z2ui5/t_91 INTO lv_id
       WHERE
        uname = temp3
        AND handle = temp6
        AND handle2 = temp5 "#EC WARNOK
        AND handle3 = temp2 ##SUBRC_OK.

    CLEAR temp18.
    temp18-uname = uname.
    temp18-handle = handle.
    temp18-handle2 = handle2.
    temp18-handle3 = handle3.
    temp18-data = /z2ui5/cl_util=>xml_stringify( data ).
    ls_db = temp18.

    IF lv_id IS NOT INITIAL.
      ls_db-id = lv_id.
    ELSE.
      ls_db-id = /z2ui5/cl_util=>uuid_get_c32( ).
    ENDIF.

    MODIFY /z2ui5/t_91 FROM ls_db.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_util_error
        EXPORTING
          val = `DB_SAVE_FAILED`.
    ENDIF.

    IF check_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

    result = ls_db-id.

  ENDMETHOD.

ENDCLASS.
