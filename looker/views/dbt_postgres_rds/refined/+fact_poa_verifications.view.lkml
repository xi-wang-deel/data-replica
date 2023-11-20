include: "/looker/views/dbt_postgres_rds/base/fact_poa_verifications.view.lkml"
view: +fact_poa_verifications {

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 11/14/23
## Updated date: 11/14/23
## Description: This model saves the results of proof of address verification process

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      card_user.admin_user_link,
      poa_verification_id,
      created_date,
      profile_id,
      status
    ]
  }

#}

##################
#---CUSTOM DIMENSIONS---#
##################

#{

  dimension: dynamic_timeframe_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
    END ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: median_time_to_decision_hours {
    type: median
    label: "In hours"
    group_label: "Median time to decision"
    sql: datediff(hour, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [detail*]
  }

  measure: median_time_to_decision_minutes {
    type: median
    label: "In minutes"
    group_label: "Median time to decision"
    sql: datediff(minute, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [detail*]
  }

  measure: average_time_to_decision_hours {
    type: average
    label: "In hours"
    value_format: "0.00"
    group_label: "Average time to decision"
    sql: datediff(hour, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [detail*]
  }

  measure: average_time_to_decision_minutes {
    type: average
    label: "In minutes"
    value_format: "0.00"
    group_label: "Average time to decision"
    sql: datediff(minute, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [detail*]
  }

  measure: count_distinct {
    type: count_distinct
    drill_fields: [detail*]
  }

  measure: max_updated_date {
    type: date
    sql: MAX(${updated_raw}) ;;
    drill_fields: [detail*]
    convert_tz: no
  }

#}

}
