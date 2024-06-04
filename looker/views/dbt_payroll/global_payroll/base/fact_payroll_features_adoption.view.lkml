view: fact_payroll_features_adoption {
  label: "fact_payroll_features_adoption"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_payroll_features_adoption
   -- if prod -- analytics.dbt_payroll.fact_payroll_features_adoption
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksandra Plentsova ;;
## Created date: 05/23/24;;
## Updated date: 05/23/24;;
## Description: 'Fact table with calculated adoption rate for rolled our features';;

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

  dimension: adoption_metric_name {
    type: string
    sql: ${TABLE}."ADOPTION_METRIC_NAME" ;;
  }
  dimension: adoption_rate_denominator {
    type: number
    hidden: yes
    sql: ${TABLE}."ADOPTION_RATE_DENOMINATOR" ;;
  }
  dimension: adoption_rate_numerator {
    type: number
    hidden: yes
    sql: ${TABLE}."ADOPTION_RATE_NUMERATOR" ;;
  }
  dimension_group: date {
    type: time
    label: "Date"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }
  dimension: feature_name {
    type: string
    sql: ${TABLE}."FEATURE_NAME" ;;
  }
  dimension: feature_users {
    type: string
    sql: ${TABLE}."FEATURE_USERS" ;;
  }
  dimension: is_last_day_month {
    type: yesno
    sql: ${TABLE}."IS_LAST_DAY_MONTH" ;;
  }
  dimension: is_last_day_quarter {
    type: yesno
    sql: ${TABLE}."IS_LAST_DAY_QUARTER" ;;
  }
  dimension: is_last_day_week {
    type: yesno
    sql: ${TABLE}."IS_LAST_DAY_WEEK" ;;
  }
  dimension: is_last_day_year {
    type: yesno
    sql: ${TABLE}."IS_LAST_DAY_YEAR" ;;
  }

  dimension: gtm_epic_code {
    type: string
    hidden: yes
    sql: ${TABLE}."GTM_EPIC" ;;
  }

  dimension: gtm_epic {
    type: string
    label: "GTM Epic Key"
    sql: ${gtm_epic_code} ;;
    link: {
      label: "Go to Jira"
      url: "https://letsdeel.atlassian.net/browse/{{value}}"
    }
  }

  dimension: gtm_data_task_code {
    type: string
    label: "GTM Data Task Key"
    hidden: yes
    sql: ${TABLE}."GTM_DATA_TASK" ;;
  }

  dimension: gtm_data_task{
    type: string
    sql: ${gtm_data_task_code} ;;
    link: {
      label: "Go to Jira"
      url: "https://letsdeel.atlassian.net/browse/{{value}}"
    }
  }

  #}

##################
#----MEASURES----#
##################

#{

  measure: adoption_rate {
    type: number
    value_format: "0.0%"
    sql: case when sum(${adoption_rate_denominator}) = 0 then 0 else sum(${adoption_rate_numerator}) / sum(${adoption_rate_denominator}) end ;;
  }

  measure: ar_numerator {
    type: number
    label: "Adoption Rate Numerator"
    sql: sum(${TABLE}."ADOPTION_RATE_NUMERATOR") ;;
  }

  measure: ar_denominator {
    type: number
    label: "Adoption Rate Denominator"
    sql: sum(${TABLE}."ADOPTION_RATE_DENOMINATOR") ;;
  }

#}
}
