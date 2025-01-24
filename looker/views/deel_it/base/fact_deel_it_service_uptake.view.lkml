view: fact_deel_it_service_uptake {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_service_uptake
   -- if prod -- analytics.deel_it.fact_deel_it_service_uptake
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

  dimension: avg_service_uptake {
    type: number
    sql: ${TABLE}.avg_service_uptake ;;
    description: "Average number of services table across all active organizations in this month"
  }

  dimension_group: date_month {
    type: time
    label: "Service Update "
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
    description: "Calendar month in which the organizations were invoiced for services"
  }

#}

}

