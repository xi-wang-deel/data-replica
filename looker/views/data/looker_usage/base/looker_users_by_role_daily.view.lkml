view: looker_users_by_role_daily {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.looker_users_by_role_daily
   -- if prod -- analytics.data_internal.looker_users_by_role_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/25/24;;
## Updated date:11/25/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      reference_date_date,
      highest_value_role_billing_group,
      highest_value_role_price,
      total_users,
      total_price
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "A unique hash key that identifies the record uniqueness. This field is generated based on
    the following fields: reference_date, highest_value_role_name and highest_value_role_price.
    "
  }

  dimension_group: reference_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reference_date ;;
    description: "A date field which represents the day when the lookers users' state was registered."
  }

  dimension: highest_value_role_billing_group {
    type: string
    sql: ${TABLE}.highest_value_role_billing_group ;;
    description: "The billing group name name for the highest priced role that the user is assigned"
  }

  dimension: highest_value_role_price {
    type: number
    sql: ${TABLE}.highest_value_role_price ;;
    description: "Price of the most expensive role the user is assigned"
  }

  dimension: total_users {
    type: number
    sql: ${TABLE}.total_users ;;
    description: "Count of users which have the record's role billing group
    for the given reference_date."
  }

  dimension: total_price {
    type: number
    sql: ${TABLE}.total_price ;;
    description: "Sum of princing of every user within a role billing group, this
    value must be equals to total_users * highest_value_role_price."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: sum_total_price {
    group_label: "Sum Total Price"
    hidden: no
    type: sum
    value_format_name: usd
    sql: ${TABLE}.total_price ;;
    description: "Sum total price for a given date."
    drill_fields: [detail*]
  }

#}

}
