view: dim_custom_termination_reasons {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_custom_termination_reasons
    -- if prod -- analytics.dbt_product.dim_custom_termination_reasons
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/17/23;;
## Updated date:10/17/23;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [organization_id,
    custom_termination_reason_id,
    hiring_types,
    name,
    created_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: custom_termination_reason_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.custom_termination_reason_id ;;
    description: "unique id of the custom termination reason"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "id of the organization that created the custom reason"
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
    description: "Timestamp of record creation"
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
    description: "Timestamp of record last update"
  }

  dimension_group: cancelled_at {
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
    sql: ${TABLE}.cancelled_at ;;
    description: "Timestamp of record cancellation"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "name given by the org to the termination reason"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "description given by the org to the termination reason"
  }

  dimension: suggested_termination_reason {
    type: string
    sql: ${TABLE}.suggested_termination_reason ;;
    description: "suggested termination reason used to create the termination reason"
  }

  dimension: hiring_types {
    type: string
    sql: ${TABLE}.hiring_types ;;
    description: "array with all the selected hiring types to which this termination will apply"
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
