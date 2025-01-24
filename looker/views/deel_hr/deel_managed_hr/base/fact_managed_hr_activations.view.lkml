view: fact_managed_hr_activations {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.fact_managed_hr_activations
   -- if prod -- analytics.deel_hr.fact_managed_hr_activations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:12/16/24;;
## Updated date:12/16/24;;
## Description:'Model combining country activation and product activation level data.
## One row per country activation per product activation.
## If a product activation does not have any country activations, it will still be included.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    group_label: "IDs"
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model; uses product_activation_id and country_activation_id"
  }

  dimension: country_activation_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.country_activation_id ;;
    description: "Unique ID of each country activation"
  }

  dimension: product_activation_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.product_activation_id ;;
    description: "Unique ID of the product activation that this country activation is linked to"
  }

  dimension: organization_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique ID of the organization who has the product activated"
  }

  dimension: country_status_changed_by_user_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.country_status_changed_by_user_id ;;
    description: "Unique ID of the user who last changed the status"
  }

  dimension: country_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.country_status ;;
    description: "Status of the activation
    INACTIVE
    ACTIVE
    SCHEDULED"
  }

  dimension: product_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.product_status ;;
    description: "Current status"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Two letter country code"
  }

  dimension_group: country_start_at {
    label: "Country-level Activation Start At"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
    ]
    sql: ${TABLE}.country_start_at ;;
    description: "Timestamp when this country activation starts"
  }

  dimension_group: country_end_at {
    label: "Country-level Activation End At"
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.country_end_at ;;
    description: "Timestamp when this country activation ends"
  }

  dimension_group: product_start_at {
    label: "Product-level Activation Start At"
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.product_start_at ;;
    description: "Timestamp when the product activation ends for this organization"
  }

  dimension_group: product_end_at {
    label: "Product-level Activation End At"
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.product_end_at ;;
    description: "Timestamp when the product activation starts for this organization"
  }

  dimension_group: country_created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.country_created_at ;;
    description: "Timestamp when this country activation was created"
  }

  dimension_group: country_updated_at {
    hidden: yes
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.country_updated_at ;;
    description: "Timestamp when this country activation was last created"
  }

#}

}
