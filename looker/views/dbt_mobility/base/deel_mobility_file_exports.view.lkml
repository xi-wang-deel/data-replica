view: deel_mobility_file_exports {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_mobility.deel_mobility_file_exports
   -- if prod -- analytics.dbt_mobility.deel_mobility_file_exports
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/27/24;;
## Updated date:06/27/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: file_export_id {
    type: string
    sql: ${TABLE}.file_export_id ;;
    primary_key: yes
    description: "unique id for the record"
  }

  dimension: external_pdf_template_id {
    type: string
    sql: ${TABLE}.external_pdf_template_id ;;
    description: "External key to the pdf templates table"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "External key to the mobility process table"
  }

  dimension: document_id {
    type: string
    sql: ${TABLE}.document_id ;;
    description: "Unique Id of the document"
  }

  dimension: submission_ids {
    type: string
    sql: ${TABLE}.submission_ids ;;
    description: "id for the submission"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Type of export"
  }

  dimension: template_type {
    type: string
    sql: ${TABLE}.template_type ;;
    description: "type of template used"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "timestamp for record creation"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "timestamp for record last update"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
