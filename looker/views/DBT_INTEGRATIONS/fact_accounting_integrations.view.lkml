view: fact_accounting_integrations {
  sql_table_name: "DBT_PRODUCT"."FACT_ACCOUNTING_INTEGRATIONS"
  ;;

  dimension_group: day{
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension: organization_id {
    type: number
    primary_key: yes
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Indicates Organization ID"
  }


  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
    description: "Indicates Organization Name"
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}."INTEGRATION_TYPE" ;;
    description: "Indicates Integration Type"
  }

  dimension: count_number_synced {
    type: number
    sql: ${TABLE}."SYNCED" ;;
    description: "Indicates number of contractors synced for an organization on a given day"
  }

  dimension: count_number_not_synced {
    type: number
    sql: ${TABLE}."NOT_SYNCED" ;;
    description: "Indicates number of contractors not synced for an organization on a given day"
  }

  dimension: percent_synced {
    type: number
    value_format: "0.0%"
    sql: ${TABLE}."PERCENT_SYNCED" ;;
    description: "Indicates percentage of Contractors synced for an organization on a given day"
  }

  dimension: is_company_active {
    type: yesno
    sql: ${TABLE}."IS_COMPANY_ACTIVE" = 1 ;;
    description: "Indicates  if  an organization was still active on a given day"
  }

  dimension: is_synced_over_80 {
    type: number
    sql: case when ${TABLE}."PERCENT_SYNCED" >= 0.8 then 1 else 0
    end;;
    description: "Indicates  if  an organization has more than 80% of contractors synced"
  }


  measure: count {
    type: count
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${organization_id}  ;;
    drill_fields: [integrations_detail*]
  }

  measure: count_distinct_integrations {
    type: count_distinct
    sql:coalesce(${organization_id},${fact_hr_integrations.organization_id})  ;;
    drill_fields: [integrations_detail*]
  }


  measure: number_of_active_companies {
    type: count

    filters: {
      field: is_company_active
      value: "Yes"
    }
  }

  measure: number_of_companies_synced_over_80 {
    type: count

    filters: {
      field: is_synced_over_80
      value: "1"
    }
    drill_fields: [integrations_detail*]
  }


  measure: distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [integrations_detail*]
  }


  measure: synced_over_80_vs_total {
    type: number
    value_format: "0.0%"
    sql:${number_of_companies_synced_over_80}/NULLIF(sum(${count_distinct},${fact_hr_integrations.count_distinct}),0);;
    drill_fields: [integrations_detail*]
  }


  set: integrations_detail {
    fields: [organization_name, integration_type, count_number_synced,count_number_not_synced, percent_synced]
  }



 }
