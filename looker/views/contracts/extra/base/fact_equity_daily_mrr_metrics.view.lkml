view: fact_equity_daily_mrr_metrics {
  sql_table_name:
   -- if dev -- dev_analytics.extras.fact_equity_daily_mrr_metrics
   -- if prod -- analytics.extras.fact_equity_daily_mrr_metrics
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:25/09/25;;
## Updated date:25/09/25;;
## Description:"View that stores daily MRR metrics for equity';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: equity_daily_mrr_metrics_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.equity_daily_mrr_metrics_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the organization entity"
    group_label: "IDs"
  }

  dimension: total_mrr_amount {
    type: number
    sql: ${TABLE}.total_mrr_amount ;;
    description: "Total MRR amount for this day"
    group_label: "MRR Details"
  }

  dimension: active_profiles_count {
    type: number
    sql: ${TABLE}.active_profiles_count ;;
    description: "Number of active billable profiles contributing to MRR"
    group_label: "MRR Details"
  }


  dimension: mrr_calculation_date {
    type: date
    sql: ${TABLE}.mrr_calculation_date ;;
    description: "The date for which this MRR was calculated"
    group_label: "Dates"
  }

  dimension: metadata {
    type: string
    sql: ${TABLE}.metadata ;;
    description: "JSON metadata containing MRR calculation breakdown and details"
    group_label: "MRR Details"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date when the MRR record was created"
    group_label: "Dates"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date when the MRR record was updated"
    group_label: "Dates"
  }



#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_mrr_amount {
    type: sum
    label: "Total MRR Amount"
    sql: ${total_mrr_amount} ;;
    description: "Total MRR Amount"
  }

  measure: total_active_profiles {
    type: sum
    label: "Total Active profiles"
    sql: ${active_profiles_count} ;;
    description: "Total number of active billable profiles contributing to MRR"
  }

  measure: count_organizations {
    type: count_distinct
    label: "Count distinct organizations"
    sql: ${organization_id} ;;
    description: "Count distinct organizations"
  }
#}
}
