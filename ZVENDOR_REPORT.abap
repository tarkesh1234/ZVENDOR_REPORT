*&---------------------------------------------------------------------*
*& Report  ZVENDOR_REPORT
*&---------------------------------------------------------------------*
*& Purpose: Vendor Master Report with ALV display
*&---------------------------------------------------------------------*

REPORT zvendor_report.

TABLES: lfa1, t001k, mara.

TYPE-POOLS: slis.

*----------------------------------------------------------------------*
* Internal Tables & Structures
*----------------------------------------------------------------------*
DATA: gt_vendor TYPE TABLE OF lfa1,
      gs_vendor TYPE lfa1,
      gt_mara   TYPE TABLE OF mara,
      gs_mara   TYPE mara,
      gt_alv    TYPE TABLE OF lfa1,
      gs_layout TYPE slis_layout_alv,
      gt_fieldcat TYPE slis_t_fieldcat_alv,
      gs_fieldcat TYPE slis_fieldcat_alv.

*----------------------------------------------------------------------*
* Selection Screen
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.

SELECT-OPTIONS: s_lifnr FOR lfa1-lifnr,
                s_bukrs FOR lfa1-bukrs,
                s_akont FOR lfa1-akont,
                s_matnr FOR mara-matnr.

PARAMETERS: p_land1 TYPE lfa1-land1,
            p_status TYPE lfa1-sperr.

SELECTION-SCREEN END OF BLOCK b1.

*----------------------------------------------------------------------*
* Event: Initialization
*----------------------------------------------------------------------*
INITIALIZATION.
  PERFORM set_default_values.

*----------------------------------------------------------------------*
* Event: Start of Selection
*----------------------------------------------------------------------*
START-OF-SELECTION.
  PERFORM fetch_data.
  PERFORM build_fieldcatalog.
  PERFORM display_alv.

*----------------------------------------------------------------------*
* FORM: Set Default Values
*----------------------------------------------------------------------*
FORM set_default_values.
  CLEAR: s_lifnr, s_bukrs, s_akont, s_matnr, p_land1, p_status.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: Fetch Data from LFA1
*----------------------------------------------------------------------*
FORM fetch_data.
  CLEAR gt_vendor.

  SELECT * FROM lfa1
    INTO TABLE gt_vendor
    WHERE lifnr IN s_lifnr
      AND bukrs IN s_bukrs
      AND akont IN s_akont
      AND ( p_land1 IS INITIAL OR land1 = p_land1 )
      AND ( p_status IS INITIAL OR sperr = p_status ).

  IF sy-subrc NE 0.
    MESSAGE i001 WITH 'No data found'.
    STOP.
  ENDIF.

  gt_alv = gt_vendor.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: Build Field Catalog
*----------------------------------------------------------------------*
FORM build_fieldcatalog.
  CLEAR gt_fieldcat.

  " Vendor Number
  PERFORM add_fieldcat USING 'LIFNR' 'Vendor Number' 12.

  " Vendor Name
  PERFORM add_fieldcat USING 'NAME1' 'Vendor Name' 35.

  " Street & City
  PERFORM add_fieldcat USING 'STRAS' 'Street' 35.
  PERFORM add_fieldcat USING 'ORT01' 'City' 35.

  " Country & Region
  PERFORM add_fieldcat USING 'LAND1' 'Country' 3.
  PERFORM add_fieldcat USING 'REGIO' 'Region' 3.

  " Postal Code & Phone
  PERFORM add_fieldcat USING 'PSTLZ' 'Postal Code' 10.
  PERFORM add_fieldcat USING 'TELF1' 'Phone' 16.

  " Email
  PERFORM add_fieldcat USING 'SMTP_ADDR' 'Email' 241.

  " Payment Terms
  PERFORM add_fieldcat USING 'ZTERM' 'Payment Terms' 4.

  " Currency
  PERFORM add_fieldcat USING 'WAERS' 'Currency' 5.

  " Tax Number
  PERFORM add_fieldcat USING 'STCD1' 'Tax Number' 16.

  " Vendor Status
  PERFORM add_fieldcat USING 'SPERR' 'Blocked Status' 1.

  " Deletion Flag
  PERFORM add_fieldcat USING 'LOEVM' 'Marked for Deletion' 1.

  " Company Code
  PERFORM add_fieldcat USING 'BUKRS' 'Company Code' 4.

  " Accounting Clerks
  PERFORM add_fieldcat USING 'AKONT' 'Acct. Clerks' 4.

  " Material Number
  PERFORM add_fieldcat USING 'MATNR' 'Material Number' 18.

  " Material Description
  PERFORM add_fieldcat USING 'MAKTX' 'Material Description' 40.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: Add Field to Catalog
*----------------------------------------------------------------------*
FORM add_fieldcat
  USING p_fieldname TYPE slis_fieldcat_alv-fieldname
        p_seltext   TYPE slis_fieldcat_alv-seltext_l
        p_outputlen TYPE slis_fieldcat_alv-outputlen.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname  = p_fieldname.
  gs_fieldcat-seltext_l  = p_seltext.
  gs_fieldcat-outputlen  = p_outputlen.
  gs_fieldcat-key        = 'X'.

  IF p_fieldname = 'LIFNR'.
    gs_fieldcat-key = 'X'.
  ELSE.
    gs_fieldcat-key = ''.
  ENDIF.

  APPEND gs_fieldcat TO gt_fieldcat.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: Display ALV Report
*----------------------------------------------------------------------*
FORM display_alv.
  CLEAR gs_layout.
  gs_layout-colwidth_optimize = 'X'.
  gs_layout-window_titlebar = 'Vendor Master Report'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      is_layout     = gs_layout
      it_fieldcat   = gt_fieldcat
      i_default     = 'X'
      i_save        = 'A'
    TABLES
      t_outtab      = gt_alv
    EXCEPTIONS
      program_error = 1
      OTHERS        = 2.

  IF sy-subrc NE 0.
    MESSAGE e002 WITH 'Error displaying ALV report'.
  ENDIF.
ENDFORM.
