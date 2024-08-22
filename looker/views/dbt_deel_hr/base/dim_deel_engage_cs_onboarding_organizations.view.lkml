view: dim_deel_engage_cs_onboarding_organizations {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_engage.dim_deel_engage_cs_onboarding_organizations
   -- if prod -- analytics.dbt_deel_engage.dim_deel_engage_cs_onboarding_organizations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:08/15/24;;
## Updated date:08/15/24;;
## Description:'';;


#}

##################
#---PARAMETERS---#
##################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "This allows you to set a dynamic timeframe that is choosable in a filter on Dashboard"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }


##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The unique identifier for the organization being onboarded"
  }

  dimension: onboarding_step {
    type:  string
    sql: ${TABLE}.onboarding_step ;;
    description: "The specific step within the onboarding process that the organization is currently in or has completed"
  }

  dimension: days_spent_in_step {
    type: number
    sql: ${TABLE}.days_spent_in_step  ;;
    description: "The number of days the organization spent in the respective onboarding step"
  }

  dimension_group: onboarding_step_completed_date {
    group_label: "Onboarding Step Completed Date"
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
    sql: ${TABLE}.onboarding_step_completed_date ;;
    description: "The date on which the organization completed the respective onboarding step"
  }

  dimension_group: previous_onboarding_step_completed_date {
    group_label: "Previous Onboarding Step Completed Date"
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
    sql: ${TABLE}.previous_onboarding_step_completed_date ;;
    description: "The completion date of the previous onboarding step for the organization"
  }

  dimension_group: start_of_onboarding_date {
    group_label: "Start Of Onboarding"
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
    sql: ${TABLE}.start_of_onboarding_date ;;
    description: "The date on which the organization started the onboarding funnel"
  }


  dimension: dynamic_timeframe_created {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${onboarding_step_completed_date_date}
      when {% parameter timeframe_picker %} = 'Week' then ${onboarding_step_completed_date_week}
      when {% parameter timeframe_picker %} = 'Month' then ${onboarding_step_completed_date_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${onboarding_step_completed_date_quarter}
    end ;;
  }

##################
#---MEASURES---#
##################


#}

}
