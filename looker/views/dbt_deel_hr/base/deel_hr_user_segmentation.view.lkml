view: deel_hr_user_segmentation {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_user_segmentation
   -- if prod -- analytics.dbt_deel_hr.deel_hr_user_segmentation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO_GARCIA' ;;
## Created date:08/07/24;;
## Updated date:08/07/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_record_id {
    type: string
    sql: ${TABLE}.unique_record_id ;;
    description: "Primary key"
    hidden: yes
    primary_key: yes
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: habit_month {
    type: date
    group_label: "Dates"
    sql: ${TABLE}.habit_month ;;
    description: "Month on which the Deel HR Habit moment was reached for an organization"
  }

  dimension: reporting_month {
    type: date
    group_label: "Dates"
    sql: ${TABLE}.reporting_month ;;
    description: "Reporting month of the activity model"
  }

  dimension: month_diff_normalized {
    type: number
    sql: ${TABLE}.month_diff_normalized ;;
    hidden: yes
    description: "Difference in months between habit month and reporting month (Any difference >= 12 is grouped into same bucket)"
  }

  dimension: sum_total_actions {
    type: number
    group_label: "Actions"
    sql: ${TABLE}.sum_total_actions ;;
    description: "Sum of total Deel HR actions in the reporting month for a given org"
  }

  dimension: count_distinct_features_used {
    type: number
    sql: ${TABLE}.count_features_used ;;
    group_label: "Actions"
    description: "Count of the distinct Deel HR features used in the reporting month by a given org"
  }

  dimension: p25_total_actions {
    type: number
    group_label: "Percentiles of Cohort"
    sql: ${TABLE}.p25_total_actions ;;
    description: "Percentile 25 of the total number of deel hr actions for a given month difference and company segment (cohort)"
  }

  dimension: p50_total_actions {
    type: number
    group_label: "Percentiles of Cohort"
    sql: ${TABLE}.p50_total_actions ;;
    description: "Percentile 50 of the total number of deel hr actions for a given month difference and company segment (cohort)"
  }

  dimension: p75_total_actions {
    type: number
    group_label: "Percentiles of Cohort"
    sql: ${TABLE}.p75_total_actions ;;
    description: "Percentile 75 of the total number of deel hr actions for a given month difference and company segment (cohort)"
  }

  dimension: p25_features_used {
    type: number
    group_label: "Percentiles of Cohort"
    sql: ${TABLE}.p25_features_used ;;
    description: "Percentile 25 of the count of deel hr features used for a given month difference and company segment (cohort)"
  }

  dimension: p50_features_used {
    type: number
    group_label: "Percentiles of Cohort"
    sql: ${TABLE}.p50_features_used ;;
    description: "Percentile 50 of the count of deel hr features used for a given month difference and company segment (cohort)"
  }

  dimension: p75_features_used {
    type: number
    group_label: "Percentiles of Cohort"
    sql: ${TABLE}.p75_features_used ;;
    description: "Percentile 75 of the count of deel hr features used for a given month difference and company segment (cohort)"
  }

  dimension: user_segment {
    type: string
    sql: ${TABLE}.user_segment ;;
    description: "Deel HR user segment that the organization belongs to on a given month"
  }

#}

}
