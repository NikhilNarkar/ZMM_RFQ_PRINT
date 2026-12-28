*
*CLASS zcl_rfq_print_ve DEFINITION PUBLIC FINAL CREATE PUBLIC.
*  PUBLIC SECTION.
*    INTERFACES if_sadl_exit_calc_element_read .
*  PRIVATE SECTION.
*    METHODS get_pdf
*      IMPORTING iv_doc   TYPE mblnr
*      EXPORTING ev_error TYPE string
*                ev_pdf   TYPE xstring.
*ENDCLASS.
*
*
*
*CLASS zcl_rfq_print_ve IMPLEMENTATION.
*
*
*METHOD if_sadl_exit_calc_element_read~get_calculation_info.
*    INSERT `REQUESTFORQUOTATION` INTO TABLE et_requested_orig_elements.
*  ENDMETHOD.
*
*
*  METHOD if_sadl_exit_calc_element_read~calculate.
*    " 1. Create a strongly typed internal table to prevent ASSIGN dumps
*    DATA lt_typed_data TYPE STANDARD TABLE OF zc_rfq_print.
*    lt_typed_data = CORRESPONDING #( it_original_data ).
*
*    " 2. Perform calculations
*    LOOP AT lt_typed_data ASSIGNING FIELD-SYMBOL(<ls_data>).
*      <ls_data>-FileName  = |RFQ_{ <ls_data>-RequestForQuotation }.pdf|.
*      <ls_data>-MimeType  = 'application/pdf'.
*      <ls_data>-PdfStatus = 'Click to view PDF'.
*
*      IF line_exists( it_requested_calc_elements[ table_line = 'ATTACHMENT' ] ).
*        get_pdf( EXPORTING iv_doc   = <ls_data>-RequestForQuotation
*                 IMPORTING ev_error = DATA(lv_err)
*                           ev_pdf   = DATA(lv_pdf) ).
*
*        <ls_data>-Attachment = lv_pdf.
*        IF lv_err IS NOT INITIAL.
*          <ls_data>-PdfStatus = lv_err.
*        ENDIF.
*      ENDIF.
*    ENDLOOP.
*
*    " 3. Move data back row-by-row to prevent sorting dumps
*    LOOP AT ct_calculated_data ASSIGNING FIELD-SYMBOL(<fs_calc>).
*      DATA(lv_index) = sy-tabix.
*      READ TABLE lt_typed_data INTO DATA(ls_mod) INDEX lv_index.
*      IF sy-subrc = 0.
*        MOVE-CORRESPONDING ls_mod TO <fs_calc>.
*      ENDIF.
*    ENDLOOP.
*  ENDMETHOD.
*
*
*  METHOD get_pdf.
*    DATA lv_step TYPE string.
*    CLEAR: ev_error, ev_pdf.
*
*    TRY.
*        lv_step = 'FDP get_instance (ZSD_RFQ_FDP)'.
*        DATA(lo_fdp) = cl_fp_fdp_services=>get_instance(
*          iv_service_definition = `ZSD_RFQ_FDP`
*          iv_max_depth          = 2 ).
*
*        lv_step = 'Set keys MATERIALDOCUMENT and YEAR'.
*        DATA(lt_keys) = lo_fdp->get_keys( ).
*
*        ASSIGN lt_keys[ name = 'REQUESTFORQUOTATION' ] TO FIELD-SYMBOL(<ls_key2>).
*        IF <ls_key2> IS ASSIGNED. <ls_key2>-value = iv_doc. ENDIF.
*
*        lv_step = 'FDP read_to_xml_v2'.
*        DATA(lv_xml) = lo_fdp->read_to_xml_v2( it_select = lt_keys ).
*
*        lv_step = 'ADS render_pdf (ZFORM_RFQ)'.
*        DATA(lo_reader)     = cl_fp_form_reader=>create_form_reader( `ZFORM_RFQ` ).
*        DATA(lv_xdp_layout) = lo_reader->get_layout( ).
*
*        cl_fp_ads_util=>render_pdf(
*          EXPORTING iv_xml_data   = lv_xml
*                    iv_xdp_layout = lv_xdp_layout
*                    iv_locale     = 'en_US'
*          IMPORTING ev_pdf        = ev_pdf ).
*
*      CATCH cx_root INTO DATA(lx_error).
*        CLEAR ev_pdf.
*        ev_error = |ERROR [{ lv_step }]: { lx_error->get_text( ) }|.
*    ENDTRY.
*  ENDMETHOD.
*ENDCLASS.



CLASS zcl_rfq_print_ve DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
  PRIVATE SECTION.
    METHODS get_pdf
      IMPORTING iv_rfq   TYPE zc_rfq_print-RequestForQuotation
      EXPORTING ev_error TYPE string
                ev_pdf   TYPE xstring.
ENDCLASS.



CLASS ZCL_RFQ_PRINT_VE IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `REQUESTFORQUOTATION` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA lt_data  TYPE STANDARD TABLE OF zc_rfq_print WITH EMPTY KEY.
    DATA lv_error TYPE string.
    DATA lv_pdf   TYPE xstring.

    lt_data = CORRESPONDING #( it_original_data ).

    DATA(lv_need_pdf) = xsdbool( line_exists( it_requested_calc_elements[ table_line = `ATTACHMENT` ] ) ).

    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<ls_data>).
      <ls_data>-FileName  = |RFQ_{ <ls_data>-RequestForQuotation }.pdf|.
      <ls_data>-MimeType  = 'application/pdf'.
      <ls_data>-PdfStatus = 'Click to view PDF'.

      IF lv_need_pdf = abap_true.
        get_pdf( EXPORTING iv_rfq   = <ls_data>-RequestForQuotation
                 IMPORTING ev_error = lv_error
                           ev_pdf   = lv_pdf ).
        <ls_data>-Attachment = lv_pdf.
        IF lv_error IS NOT INITIAL.
          <ls_data>-PdfStatus = lv_error.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " Copy back by index (ct_calculated_data is aligned with it_original_data)
    LOOP AT ct_calculated_data ASSIGNING FIELD-SYMBOL(<ls_calc>).
      READ TABLE lt_data INTO DATA(ls_mod) INDEX sy-tabix.
      IF sy-subrc = 0.
        MOVE-CORRESPONDING ls_mod TO <ls_calc>.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_pdf.
    DATA lv_step TYPE string.
    CLEAR: ev_error, ev_pdf.

    TRY.
        lv_step = 'FDP get_instance (ZSD_RFQ_FDP)'.
        DATA(lo_fdp) = cl_fp_fdp_services=>get_instance(
                         iv_service_definition = `ZSD_RFQ_FDP`
                         iv_max_depth          = 2 ).

        lv_step = 'Set key REQUESTFORQUOTATION'.
        DATA(lt_keys) = lo_fdp->get_keys( ).
        ASSIGN lt_keys[ name = 'REQUESTFORQUOTATION' ] TO FIELD-SYMBOL(<ls_key>).
        IF sy-subrc <> 0.
          ev_error = |ERROR [{ lv_step }]: key REQUESTFORQUOTATION not found in ZSD_RFQ_FDP|.
          RETURN.
        ENDIF.
        <ls_key>-value = iv_rfq.

        lv_step = 'FDP read_to_xml_v2'.
        DATA(lv_xml) = lo_fdp->read_to_xml_v2( it_select = lt_keys ).

        lv_step = 'Read form layout (ZFORM_RFQ)'.
        DATA(lo_reader)     = cl_fp_form_reader=>create_form_reader( `ZFORM_RFQ` ).
        DATA(lv_xdp_layout) = lo_reader->get_layout( ).

        lv_step = 'ADS render_pdf'.
        cl_fp_ads_util=>render_pdf(
          EXPORTING iv_xml_data   = lv_xml
                    iv_xdp_layout = lv_xdp_layout
                    iv_locale     = 'en_US'
          IMPORTING ev_pdf        = ev_pdf ).

      CATCH cx_root INTO DATA(lx_error).
        CLEAR ev_pdf.
        ev_error = |ERROR [{ lv_step }]: { lx_error->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
