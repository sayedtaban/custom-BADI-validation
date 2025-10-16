*&---------------------------------------------------------------------*
*& Exception Class: MM Validation Error
*& Purpose: Custom exception for cost center validation errors
*&---------------------------------------------------------------------*

CLASS zcx_mm_validation_error DEFINITION
  INHERITING FROM cx_static_check
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF characteristic_not_found,
        msgid TYPE symsgid VALUE 'ZMM_CC_VALIDATION',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE 'ATNAM',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF characteristic_not_found,

      BEGIN OF no_cost_centers_found,
        msgid TYPE symsgid VALUE 'ZMM_CC_VALIDATION',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE 'MATNR',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF no_cost_centers_found,

      BEGIN OF invalid_cost_center,
        msgid TYPE symsgid VALUE 'ZMM_CC_VALIDATION',
        msgno TYPE symsgno VALUE '003',
        attr1 TYPE scx_attrname VALUE 'KOSTL',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF invalid_cost_center.

    INTERFACES:
      if_t100_message.

    METHODS:
      constructor
        IMPORTING
          textid   LIKE if_t100_message=>t100key OPTIONAL
          previous LIKE previous OPTIONAL
          msgv1    TYPE symsgv OPTIONAL
          msgv2    TYPE symsgv OPTIONAL
          msgv3    TYPE symsgv OPTIONAL
          msgv4    TYPE symsgv OPTIONAL.

    DATA:
      atnam TYPE atnam READ-ONLY,
      matnr TYPE matnr READ-ONLY,
      kostl TYPE kostl READ-ONLY,
      msgv1 TYPE symsgv READ-ONLY,
      msgv2 TYPE symsgv READ-ONLY,
      msgv3 TYPE symsgv READ-ONLY,
      msgv4 TYPE symsgv READ-ONLY.

ENDCLASS.

CLASS zcx_mm_validation_error IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    CALL METHOD super->constructor
      EXPORTING
        previous = previous.

    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

    me->atnam = msgv1.
    me->matnr = msgv1.
    me->kostl = msgv1.

    " Set message variables
    me->msgv1 = msgv1.
    me->msgv2 = msgv2.
    me->msgv3 = msgv3.
    me->msgv4 = msgv4.

  ENDMETHOD.

ENDCLASS.


