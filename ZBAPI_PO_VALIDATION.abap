*&---------------------------------------------------------------------*
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_PO_HEADER) TYPE BAPIEKKOL OPTIONAL
*"     VALUE(IT_PO_ITEMS) TYPE BAPIEKPOT OPTIONAL
*"  EXPORTING
*"     VALUE(EV_SUCCESS) TYPE BAPIFLAG
*"     VALUE(ET_RETURN) TYPE BAPIRET2_T
*"----------------------------------------------------------------------

FUNCTION zbapi_po_validation.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_PO_HEADER) TYPE BAPIEKKOL OPTIONAL
*"     VALUE(IT_PO_ITEMS) TYPE BAPIEKPOT OPTIONAL
*"  EXPORTING
*"     VALUE(EV_SUCCESS) TYPE BAPIFLAG
*"     VALUE(ET_RETURN) TYPE BAPIRET2_T
*"----------------------------------------------------------------------

  DATA: ls_return TYPE bapiret2,
        ls_item TYPE bapiekpo,
        lv_valid TYPE abap_bool,
        lv_message TYPE string.

  CLEAR: ev_success, et_return.

  " Loop through PO items
  LOOP AT it_po_items INTO ls_item.
    " Skip if no cost center
    IF ls_item-cost_center IS INITIAL.
      CONTINUE.
    ENDIF.

    " Validate cost center
    TRY.
        zcl_mm_cost_center_validation=>validate_cost_center(
          EXPORTING
            iv_cost_center = ls_item-cost_center
            iv_material    = ls_item-material
            iv_plant       = ls_item-plant
          IMPORTING
            ev_is_valid    = lv_valid
            ev_error_message = lv_message
        ).

        IF lv_valid = abap_false.
          " Add error to return table
          CLEAR ls_return.
          ls_return-type = 'E'.
          ls_return-id = 'ZMM_CC_VALIDATION'.
          ls_return-number = '001'.
          ls_return-message_v1 = ls_item-cost_center.
          ls_return-message_v2 = ls_item-material.
          ls_return-message = lv_message.
          APPEND ls_return TO et_return.
        ENDIF.

      CATCH zcx_mm_validation_error INTO DATA(lx_error).
        " Add exception to return table
        CLEAR ls_return.
        ls_return-type = 'E'.
        ls_return-id = 'ZMM_CC_VALIDATION'.
        ls_return-number = '002'.
        ls_return-message = lv_error->get_text( ).
        APPEND ls_return TO et_return.
    ENDTRY.

  ENDLOOP.

  " Set success flag
  IF lines( et_return ) = 0.
    ev_success = abap_true.
  ELSE.
    ev_success = abap_false.
  ENDIF.

ENDFUNCTION.

