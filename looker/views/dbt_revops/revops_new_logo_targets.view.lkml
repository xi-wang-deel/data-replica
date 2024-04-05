view: revops_new_logo_targets {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revops.revops_new_logo_targets
    -- if prod -- analytics.dbt_revops.revops_new_logo_targets
    ;;

  dimension: revops_new_logo_targets_id {
    description: "This is a primary key for this table - needed to perform aggregate measures."
    primary_key: yes
    hidden: yes
    sql: ${region} || ${segment} || ${sub_region} || ${target_month} ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension_group: target {
    type: time
    timeframes: [
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TARGET_MONTH" ;;
  }

  dimension: target_per_ae {
    type: number
    sql: ${TABLE}."TARGET_PER_AE" ;;
  }

  dimension: target_per_org {
    type: number
    sql: ${TABLE}."TARGET_PER_ORG" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  measure: sum_target_per_ae {
    type: sum
    sql: ${TABLE}."TARGET_PER_AE" ;;
  }

  measure: sum_target_per_org {
    type: sum
    sql: ${TABLE}."TARGET_PER_ORG" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  ##############################
  #---   DYNAMIC MEASURES   ---#
  ##############################

  measure: d_coverage_denominator {
    type: number
    group_label: "Dynamic Measures"
    value_format: "#.##"
    sql:
      {% if coverage_group._parameter_value == "'AE'" %}
        ${sum_target_per_ae}
      {% else %}
        ${sum_target_per_org}
      {% endif %};;
  }


  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: coverage_group {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Organization" value:"Org"}
    allowed_value: {label: "AE" value:"AE"}
  }
}
