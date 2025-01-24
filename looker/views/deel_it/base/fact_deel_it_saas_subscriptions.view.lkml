view: fact_deel_it_saas_subscriptions {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_saas_subscriptions
   -- if prod -- analytics.deel_it.fact_deel_it_saas_subscriptions
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Tracker for organization SaaS subscription status by month';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: organization_id {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key for the organization"
  }

  dimension: organization_size {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_size ;;
    description: "Organization size category using legacy hofy categories."
  }

  dimension: has_activated {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.has_activated ;;
    description: "Whether the organization activated in this month (started to be a saas subscriber)"
  }

  dimension: has_churned {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.has_churned ;;
    description: "Whether the organization churned in this month (ceased to be a saas subscriber)"
  }

  dimension: is_currently_churned {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.is_currently_churned ;;
    description: "Whether the org was once a subscriber and is now churned"
  }

  dimension: is_latest_date_month {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.is_latest_date_month ;;
    description: "Whether the date_month is the current month. Used in the visualisation layer."
  }

  dimension: was_subscribed {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.was_subscribed ;;
    description: "Whether the organization was a subscriber in this month"
  }

  dimension: was_subscribed_prior_month {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.was_subscribed_prior_month ;;
    description: "Whether the organization was a subscriber in the month prior to this one, used to detect churn / activation events"
  }

  dimension_group: date_month {
    type: time
    label: "Reporting "
    group_label: "Subscription"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_month ;;
    description: "Calender month on which we determine whether the org was a subscriber or not"
  }

  dimension_group: latest_activation_date {
    type: time
    label: "Latest Activation "
    group_label: "Subscription"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_activation_date ;;
    description: "The most recent date this organization became a subscriber"
  }

  dimension_group: latest_churn_date {
    type: time
    label: "Latest Churn "
    group_label: "Subscription"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_churn_date ;;
    description: "The most recent date this organization churned"
  }

#}

}

