view: fact_deel_it_service_uptake {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_service_uptake
   -- if prod -- analytics.deel_it.fact_deel_it_service_uptake
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan' ;;
## Created date:27/03/25;;
## Updated date:17/06/25;;
## Description:'restored Metric table to compute 2025 q2 OKR. To be deprecated once Deel IT platform source tables migrated.';;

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
      month
    ]
    sql: ${TABLE}.date_month ;;
    description: "Calendar month in which the organizations were invoiced for services"
  }

#}

}
