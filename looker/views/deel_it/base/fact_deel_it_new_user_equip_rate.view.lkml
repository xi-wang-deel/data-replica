view: fact_deel_it_new_user_equip_rate {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_new_user_equip_rate
   -- if prod -- analytics.deel_it.fact_deel_it_new_user_equip_rate
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan S' ;;
## Created date:10/23/24;;
## Updated date:03/25/25;;
## Description:'Metric table to compute 2025Q1/2 OKR.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key loaded on org, and the employees and laptop id they have on a given day."
  }

  dimension: hofy_organization_id {
    type: string
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.hofy_organization_id ;;
    description: "Organization ID"
  }

  dimension: organization_country_name {
    type: string
    sql: ${TABLE}.organization_country_name ;;
    description: "Organization billing country name."
  }

  dimension: organization_country_is_core {
    type: yesno
    sql: ${TABLE}.organization_country_is_core ;;
    description: "If the Organization billing country is a core country."
  }

  dimension: employee_id {
    type: number
    sql: ${TABLE}.employee_id ;;
    description: "The employee ID when it is added to the HRIS system. This is synced by Deel IT BE with Deel Platform. Used to count the number of employees added. "
  }

  dimension: laptop_user_id {
    type: number
    sql: ${TABLE}.laptop_user_id ;;
    description: "The user ID for the laptop when it is assigned to an employee. Used to count number of laptops assigned."
  }

  dimension_group: date_day {
    type: time
    label: "Calendar"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_day ;;
    description: "Date (or any less granular time) in which the employees were added / laptops issued"
  }

#}

}
