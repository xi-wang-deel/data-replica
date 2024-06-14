view: fact_gp_integration_metrics {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_integrations.fact_gp_integration_metrics
   -- if prod -- analytics.dbt_deel_integrations.fact_gp_integration_metrics
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    hidden: yes
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension_group: activity_month {
    type: time
    timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
    sql: ${TABLE}.activity_month ;;
    description: "The month of activity."
  }

  dimension: revenue_usd {
    type: string
    sql: ${TABLE}.revenue_usd ;;
    description: "The revenue of Global Payroll.
    Organization-level revenue recording began in September 2023 and was automated in December 2023."
  }

  dimension: gmv_usd {
    type: number
    sql: ${TABLE}.gmv_usd ;;
    description: "The GMV of Global Payroll associated with paid and processing invoices."
  }

  dimension: integration_names {
    type: string
    sql: ${TABLE}.integration_names ;;
    description: "The name of GP/HRIS integrations comma separated."
  }

  dimension: has_gp_integration_activated {
    type: yesno
    sql: ${TABLE}.has_gp_integration_activated ;;
    description: "Boolean if the organization has a GP integration activated."
  }

#}

##################
#----MEASURES----#
##################

#{
#}

}
