view: fact_deel_it_arr_contributions {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_arr_contributions
   -- if prod -- analytics.deel_it.fact_deel_it_arr_contributions
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Daily Annualised Run Rate contributions at a fine grain for exploratory data analysis. This allows us to understand where our ARR is coming from and investigate changes across rollups over time.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for Hofy revenue data load on organization, revenue stream and date."
  }

  dimension: hofy_organization_id {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.hofy_organization_id ;;
    description: "Hofy's internal platform identifier for a customer organization. These are incrementing integers. We have an organization entry for every organization that has ever had an account, including those who do trials and then churn. One organization can have multiple subsidiaries which we refer to in our data model as billing entities."
  }

  dimension: revenue_stream_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Identifier of a revenue stream. This is the primary key of this table"
  }

  dimension: arr_type {
    type: string
    label: "ARR Type (Rental, Purchase, Addon, Invoiced)"
    group_label: "Financial"
    sql: ${TABLE}.arr_type ;;
    description: "Top level ARR type - rental, purchase, invoiced or addon"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.company_size_segment ;;
    description: "Hofys internal banding for customer size segments, included here so we can reconcile reports back to Hofys existing BI reports."
  }

  dimension: new_revenue_type {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.new_revenue_type ;;
    description: "New revenue type describes how this revenue streams works. The values are: 
- Payment Processing
- Services
- SaaS Subscription
- FX
- Revenue Share
- Client funds Interests
- Other"
  }

  dimension: organization_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.organization_name ;;
    description: "Display name of the overarching customer organization."
  }

  dimension: revenue_stream_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.revenue_stream_name ;;
    description: "The name for the revenue stream as owned by the finance team"
  }

  dimension: arr_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.arr_gbp ;;
    description: "Annualised Run Rate in GBP computed at a daily aggregation based on the rolling monthly sum of the revenue records"
  }

  dimension: arr_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.arr_usd ;;
    description: "Annualised Run Rate in USD computed at a daily aggregation based on the rolling monthly sum of the revenue records"
  }

  dimension: is_last_day_of_month {
    type: yesno
    group_label: "Calendar"
    sql: ${TABLE}.is_last_day_of_month ;;
    description: "Whether this date is the last day of the month. Use in the visualisation layer to get a view of monthly ARR by just showing the last day of each month"
  }

  dimension_group: date_day {
    type: time
    label: "Calendar "
    group_label: "Calendar"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_day ;;
    description: "The date on which we compute the ARR by taking the rolling monthly sum of the revenue records"
  }

  dimension_group: cohort_start_date {
    type: time
    label: "Organization First Order Month"
    group_label: "Customer"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cohort_start_date ;;
    description: "For the organization in question, in which month did they place their first order. Used for cohorting ARR contributions"
  }

#}

}

