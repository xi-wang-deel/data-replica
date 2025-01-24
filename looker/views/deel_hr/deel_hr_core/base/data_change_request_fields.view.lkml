view: data_change_request_fields {
  sql_table_name:
     -- if dev -- dev_analytics.deel_hr.data_change_request_fields
     -- if prod -- analytics.deel_hr.data_change_request_fields
     ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:05/12/24;;
## Updated date:05/12/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: data_change_approval_request_field_id {
    type: string
    primary_key: yes
    hidden: yes
    description: "Primary key"
    sql: ${TABLE}."DATA_CHANGE_APPROVAL_REQUEST_FIELD_ID" ;;
  }
  dimension: approval_request_id {
    type: number
    sql: ${TABLE}."APPROVAL_REQUEST_ID" ;;
    description: "FK for Approval Requests."
  }
  dimension: data_change_request_field {
    type: string
    sql: ${TABLE}."DATA_CHANGE_REQUEST_FIELD" ;;
    description: "The field that was edited through the data change request."
  }
#}

##################
#---MEASURES---#
##################

#{

    measure: count {
      hidden: no
      type: count
    }

    measure: count_fields {
      hidden: no
      type: count_distinct
      sql: ${data_change_request_field} ;;
    }
  }
