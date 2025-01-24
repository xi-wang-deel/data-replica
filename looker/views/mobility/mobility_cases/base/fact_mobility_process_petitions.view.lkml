view: fact_mobility_process_petitions {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_petitions
   -- if prod -- analytics.mobility.fact_mobility_process_petitions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/09/25;;
## Updated date:01/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique ID for the record"
  }

  dimension: petition_id {
    type: string
    sql: ${TABLE}.petition_id ;;
    description: "unique id for the record"
  }

  dimension: s3_file_id {
    type: string
    sql: ${TABLE}.s3_file_id ;;
    description: "unique id for the file"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "record name"
  }

  dimension: address {
    type: string
    sql: ${TABLE}.address ;;
    description: "address of the petition"
  }

  dimension: classification_description {
    type: string
    sql: ${TABLE}.classification_description ;;
    description: "record description"
  }

  dimension: petition_exhibit_id {
    type: string
    sql: ${TABLE}.petition_exhibit_id ;;
    description: "unique id for the record"
  }

  dimension: exhibit_summary {
    type: string
    sql: ${TABLE}.exhibit_summary ;;
    description: "record summary"
  }

  dimension: exhibit_position {
    type: number
    sql: ${TABLE}.exhibit_position ;;
    description: "position of the exhibit in the petition"
  }

  dimension: is_manually_uploaded {
    type: yesno
    sql: ${TABLE}.is_manually_uploaded ;;
    description: "boolean for the petition being manually uploaded"
  }

  dimension: finished_ai_check {
    type: yesno
    sql: ${TABLE}.finished_ai_check ;;
    description: "boolean for the petition having an AI check"
  }

  dimension: petition_has_exhibit {
    type: yesno
    sql: ${TABLE}.petition_has_exhibit ;;
    description: "is the petition divided into exhibits"
  }

  dimension: petition_has_file {
    type: yesno
    sql: ${TABLE}.petition_has_file ;;
    description: "does the petition have a file uploaded"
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
    description: "timestamp of record creation"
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
    description: "timestamp of record last update"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "timestamp of record soft deletion"
  }

#}

}
