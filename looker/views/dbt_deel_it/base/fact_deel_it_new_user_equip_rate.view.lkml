view: fact_deel_it_new_user_equip_rate {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_new_user_equip_rate
   -- if prod -- analytics.deel_it.fact_deel_it_new_user_equip_rate
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Metric table to compute 2024Q4 OKR. To be deprecated once Deel IT platform source tables migrated.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for Hofy revenue data load on organization, revenue stream and date."
  }

  dimension: hofy_organization_id {
    type: string
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.hofy_organization_id ;;
    description: "Organization ID"
  }

  dimension: count_employees_added {
    type: number
    sql: ${TABLE}.count_employees_added ;;
    description: "Count of employees added to the customer organization according to HRIS integration data"
  }

  dimension: count_first_laptops_issued {
    type: number
    sql: ${TABLE}.count_first_laptops_issued ;;
    description: "Count of first laptops per user issued to this customer. We dont count laptops that are issued to employees that have already had one laptop from hofy."
  }

  dimension: frac_new_employees_issued_with_laptops {
    type: number
    sql: ${TABLE}.frac_new_employees_issued_with_laptops ;;
    description: "Metric of count_first_laptops_issued / count_employees added. This gives a measure of how much the customer is using Hofy to equip it's new hires."
  }

  dimension_group: date_month {
    type: time
    label: "Calendar "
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
    description: "Month in which the employees were added / laptops issued"
  }

#}

}

