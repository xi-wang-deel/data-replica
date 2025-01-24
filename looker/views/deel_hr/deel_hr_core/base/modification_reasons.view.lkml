view: modification_reasons {

  sql_table_name:
  -- if dev -- dev_analytics.deel_hr.deel_hr_modification_reasons
  -- if prod -- analytics.deel_hr.deel_hr_modification_reasons
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:31/12/24;;
## Updated date:31/12/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: modification_reason_id {
    type: number
    primary_key: yes
    description: "Primary key"
    sql: ${TABLE}."MODIFICATION_REASON_ID" ;;
  }

  dimension: modification_reason_oid {
    type: string
    sql: ${TABLE}."MODIFICATION_REASON_OID" ;;
    description: "Alphanumeric ID"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "ID of the organization"
  }

  dimension: modification_reason {
    type: string
    sql: ${TABLE}."MODIFICATION_REASON" ;;
    description: "Name of the modification reason"
  }

  dimension: modification_reason_description {
    type: string
    sql: ${TABLE}."MODIFICATION_REASON_DESCRIPTION" ;;
    description: "Description of the modification reason"
  }

  dimension: modified_by {
    type: number
    sql: ${TABLE}."MODIFIED_BY" ;;
    description: "ID of the person who modified the reason"
  }

  dimension_group: modified_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MODIFIED_AT" ;;
    description: "Timestamp of reason last edit"
  }

  dimension_group: deleted_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DELETED_AT" ;;
    description: "Timestamp of the reason deletion"
  }

##################
#---MEASURES---#
##################

#{

  measure: count {
    hidden: no
    type: count
  }

}
