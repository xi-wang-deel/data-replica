view: fact_paygroup_entity_data {
  label: "fact_paygroup_entity_data"
  sql_table_name:
       -- if dev -- dev_analytics.payroll.fact_paygroup_entity_data
       -- if prod -- analytics.payroll.fact_paygroup_entity_data
       ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Aleksandra Plentsova ;;
## Created date:29/10/2024;;
## Updated date:29/10/24;;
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

  dimension: company_group_name {
    type: string
    sql: ${TABLE}."COMPANY_GROUP_NAME" ;;
  }

  dimension_group: fivetran_synced {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIVETRAN_SYNCED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: legal_entity_country {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: month {
    type: string
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: pyg_subsidiary {
    type: string
    sql: ${TABLE}."PYG_SUBSIDIARY" ;;
  }

  dimension: unique_key {
    type: number
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

#}

##################
#---MEASURES---#
##################


  measure: count {
    type: count
    drill_fields: [legal_entity_name, company_group_name]
  }

  measure: count_contracts {
    type: sum
    sql: ${TABLE}."COUNT_EMPLOYEES" ;;
  }

  measure: count_payslips {
    type: sum
    sql: ${TABLE}."COUNT_PAYSLIPS" ;;
  }

}
