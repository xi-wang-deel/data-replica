view: fact_partner_portal_users_activity {
  sql_table_name: 
   -- if dev -- dev_analytics.connectivity.fact_partner_portal_users_activity
   -- if prod -- analytics.connectivity.fact_partner_portal_users_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:08/06/25;;
## Updated date:08/21/25;;
## Description:'Tracks user activity and pageviews on the partner portal.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    hidden: yes
    description: "Surrogate key with unique combination of fields"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization."
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "ID of the user profile."
  }

  dimension: event_uuid {
    type: string
    sql: ${TABLE}.event_uuid ;;
    description: "Unique identifier for the pageview event."
  }

  dimension: role {
    type: string
    sql: ${TABLE}.role ;;
    description: "User role in the organization."
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "User department in the organization."
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "User job title in the organization."
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Boolean indicating whether the user has been active on the partner portal (has pageview events)."
  }

  dimension: page_path {
    type: string
    sql: ${TABLE}.page_path ;;
    description: "Path of the page that was viewed."
  }

  dimension: page_url {
    type: string
    sql: ${TABLE}.page_url ;;
    description: "Full URL of the page that was viewed."
  }

  dimension_group: partner_portal_enabled_at {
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
    sql: ${TABLE}.partner_portal_enabled_at ;;
    description: "Timestamp when the partner portal was enabled for the organization."
  }

  dimension_group: event_at {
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
    sql: ${TABLE}.event_at ;;
    description: "Timestamp when the pageview event occurred."
  }

#}


##################
#---MEASUERS---#
##################

#{
  measure: total_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    description: "Count of eligible Partner Portal users."
  }

  measure: active_profiles {
    type: count_distinct
    filters: [is_active: "yes"]
    sql: ${profile_id};;
    description: "Count of unique user profiles that have been active on the partner portal."
  }

  measure: total_orgs {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of organizations with Partner Portal access."
  }

  measure: active_orgs {
    type: count_distinct
    filters: [is_active: "yes"]
    sql: ${organization_id} ;;
    description: "Count of unique organizations with active user profiles on the partner portal."
  }

  measure: active_profile_pct {
    type: number
    sql: ${active_profiles} / NULLIF(${total_profiles}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of user profiles that have been active on the partner portal."
  }

  measure: active_org_pct {
    type: number
    sql: ${active_orgs} / NULLIF(${total_orgs}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of organizations with active user profiles on the partner portal."
  }

  measure: first_pageview_at {
    type: date
    sql: min(${event_at_raw}) ;;
    description: "Earliest pageview event timestamp for the user."
  }

  measure: last_pageview_at {
    type: date
    sql: max(${event_at_raw}) ;;
    description: "Latest pageview event timestamp for the user."
  }
  
#}
}
