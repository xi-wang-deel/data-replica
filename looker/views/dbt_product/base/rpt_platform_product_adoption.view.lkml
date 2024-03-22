view: rpt_platform_product_adoption {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.rpt_platform_product_adoption
    -- if prod -- analytics.dbt_product.rpt_platform_product_adoption
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/18/24;;
## Updated date:01/18/24;;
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

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "unique key for the record"
  }

  dimension_group: month {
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
    sql: ${TABLE}.month  ;;
    description: "Timestamp of record creation"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "id of the organization"
  }

  dimension: num_background_checks {
    type: number
    sql: ${TABLE}.num_background_checks ;;
    description: "Number of activated bgc in that month"
  }

  dimension: total_background_checks {
    type: number
    sql: ${TABLE}.total_background_checks ;;
    description: "Rolling sum of activated bgc"
  }

  dimension: num_registration_submissions {
    type: number
    sql: ${TABLE}.num_registration_submissions ;;
    description: "Number of activated registration submissions in that month"
  }

  dimension: total_registration_submissions {
    type: number
    sql: ${TABLE}.total_registration_submissions ;;
    description: "Rolling sum of activated registration submissions"
  }

  dimension: num_sv_files {
    type: number
    sql: ${TABLE}.num_sv_files ;;
    description: "Number of activated sv files in that month"
  }

  dimension: total_sv_files {
    type: number
    sql: ${TABLE}.total_sv_files ;;
    description: "Rolling sum of activated sv files"
  }

  dimension: num_custom_documents {
    type: number
    sql: ${TABLE}.num_custom_documents ;;
    description: "Number of activated custom documents in that month"
  }

  dimension: total_custom_documents {
    type: number
    sql: ${TABLE}.total_custom_documents ;;
    description: "Rolling sum of activated custom documents"
  }

  dimension: num_termination_reasons {
    type: number
    sql: ${TABLE}.num_termination_reasons ;;
    description: "Number of activated termination reasons in that month"
  }

  dimension: total_termination_reasons {
    type: number
    sql: ${TABLE}.total_termination_reasons ;;
    description: "Rolling sum of activated termination reasons"
  }

  dimension: num_termination_letters {
    type: number
    sql: ${TABLE}.num_termination_letters ;;
    description: "Number of activated termination letters in that month"
  }

  dimension: total_termination_letters {
    type: number
    sql: ${TABLE}.total_termination_letters ;;
    description: "Rolling sum of activated termination letters"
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
