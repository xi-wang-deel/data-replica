view: fact_all_integrations {
  label: "All Integrations Aggregated"

    derived_table: {
      sql:
        select *
        from "DBT_PRODUCT"."FACT_ACCOUNTING_INTEGRATIONS"
        union all
        select *
        from "DBT_PRODUCT"."FACT_HR_INTEGRATIONS"
        order by 1,2
        ;;
    }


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
    #primary_key: yes
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Indicates Organization ID"
  }


  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
    description: "Indicates Organization Name"
  }


  dimension: percent_synced {
    type: number
    value_format: "0.0%"
    sql: ${TABLE}."PERCENT_SYNCED" ;;
    description: "Indicates percentage of Contractors synced for an organization on a given day"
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


  measure: number_of_companies_synced_over_80 {
    type: count_distinct
    sql: ${organization_id};;
    filters: {
      field: is_synced_over_80
      value: "1"
    }
    drill_fields: [synced_detail*]
  }

  set: integrations_detail {
    fields: [organization_id, organization_name]
  }

  set: synced_detail {
    fields: [organization_id, organization_name]
  }


}
