view: integrations {
  label: "Integrations"
  sql_table_name: "DBT_PRODUCT"."FACT_INTEGRATIONS"

      ;;

    dimension_group: day{
      type: time
      timeframes: [
        week,
        month,
        quarter,
        year
      ]
      convert_tz: yes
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

  dimension: has_accounting_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACCOUNTING_INTEGRATION" = 1   ;;
    description: "Is true if org has an accounting integration"
  }

  dimension: has_hr_integration {
    type: yesno
    sql: ${TABLE}."HAS_HR_INTEGRATION" = 1   ;;
    description: "Is true if org has an HR integration"
  }

  dimension: has_onboarding_integration {
    type: yesno
    sql: ${TABLE}."HAS_ONBOARDING_INTEGRATION" = 1   ;;
    description: "Is true if org has an Onboarding integration"
  }

  dimension: has_any_integration {
    type: yesno
    sql: ${TABLE}."HAS_ONBOARDING_INTEGRATION" = 1
        OR ${TABLE}."HAS_HR_INTEGRATION" = 1
        OR ${TABLE}."HAS_ACCOUNTING_INTEGRATION" = 1;;
    description: "Is true if org has any kind of integration"
  }

    dimension: accounting_integration_type {
      type: string
      sql: ${TABLE}."ACCOUNTING_INTEGRATION_TYPE" ;;
      description: "Indicates Accounting Integration Type"
    }

    dimension: hr_integration_type {
      type: string
      sql: ${TABLE}."HR_INTEGRATION_TYPE" ;;
      description: "Indicates HR Integration Type"
    }

  dimension: onboarding_integration_type {
    type: string
    sql: ${TABLE}."ONBOARDING_INTEGRATION_TYPE" ;;
    description: "Indicates HR Integration Type"
  }

    dimension: accounting_contractors_synced {
      type: number
      sql: ${TABLE}."ACCOUNTING_CONTRACTORS_SYNCED" ;;
      description: "Indicates number of contractors synced for an accounting integrations for an organization"
    }

    dimension: accounting_contractors_not_synced {
      type: number
      sql: ${TABLE}."ACCOUNTING_CONTRACTORS_NOT_SYNCED" ;;
      description: "Indicates number of contractors not synced for an accounting integrations for an organization"
    }

    dimension: accounting_contractors_percent_synced {
      type: number
      value_format: "0.0%"
      sql: ${TABLE}."ACCOUNTING_PERCENT_SYNCED" ;;
      description: "Indicates percentage of Contractors synced for an accounting integrations for an organization"
    }

    dimension: hr_contractors_synced {
      type: number
      sql: ${TABLE}."HR_CONTRACTORS_SYNCED" ;;
      description: "Indicates number of contractors synced for an HR integrations for an organization"
    }

    dimension: hr_contractors_not_synced {
      type: number
      sql: ${TABLE}."HR_CONTRACTORS_NOT_SYNCED" ;;
      description: "Indicates number of contractors not synced for an HR integrations for an organization"
    }

    dimension: hr_contractors_percent_synced {
      type: number
      value_format: "0.0%"
      sql: ${TABLE}."HR_PERCENT_SYNCED" ;;
      description: "Indicates percentage of Contractors synced for an HR integrations for an organization"
    }

    dimension: is_accounting_synced_over_80 {
      type: number
      sql: case when ${TABLE}."ACCOUNTING_PERCENT_SYNCED" >= 0.8 then 1 else 0
        end;;
      description: "Indicates  if  an organization has more than 80% of contractors synced in the accounting integration"
    }

    dimension: is_hr_synced_over_80 {
      type: number
      sql: case when ${TABLE}."HR_PERCENT_SYNCED" >= 0.8 then 1 else 0
        end;;
      description: "Indicates  if  an organization has more than 80% of HR synced in the  integration"
    }

    dimension: is_org_synced_over_80 {
      type: number
      sql: case when ${TABLE}."ACCOUNTING_PERCENT_SYNCED" >= 0.8
            or ${TABLE}."HR_PERCENT_SYNCED" >= 0.8
            then 1 else 0
        end;;
      description: "Indicates  if  an organization has more than 80% of contractors synced in any integration"
    }


    measure: count {
      type: count
    }

    measure: count_distinct {
      type: count_distinct
      sql: ${organization_id}  ;;
      drill_fields: [integrations_detail*]
    }

  measure: count_distinct_accounting_integrations {
    type: count_distinct
    sql: case when ${has_accounting_integration} = 'Yes' then ${organization_id} end ;;
    drill_fields: [accounting_detail*]
  }

  measure: count_distinct_hr_integrations {
    type: count_distinct
    sql: case when ${has_hr_integration} = 'Yes' then ${organization_id} end ;;
    drill_fields: [accounting_detail*]
  }

  measure: count_distinct_onboarding_integrations {
    type: count_distinct
    sql: case when ${has_onboarding_integration} = 'Yes' then ${organization_id} end ;;
    drill_fields: [onboarding_detail*]
  }


    measure: number_of_orgs_accounting_synced_over_80 {
      type: count
      filters: {
        field: is_accounting_synced_over_80
        value: "1"
      }
      drill_fields: [accounting_detail*]
    }

    measure: number_of_orgs_hr_synced_over_80 {
      type: count
      filters: {
        field: is_hr_synced_over_80
        value: "1"
      }
      drill_fields: [hr_detail*]
    }

    measure: number_of_orgs_synced_over_80 {
      type: count
      filters: {
        field: is_org_synced_over_80
        value: "1"
      }
      drill_fields: [integrations_detail*]
    }



    set: accounting_detail {
      fields: [organization_name, accounting_integration_type, accounting_contractors_synced,accounting_contractors_not_synced, accounting_contractors_percent_synced]
    }

    set: hr_detail {
      fields: [organization_name, hr_integration_type, hr_contractors_synced,hr_contractors_not_synced, hr_contractors_percent_synced]
    }

  set: onboarding_detail {
    fields: [organization_name, onboarding_integration_type]
  }

    set: integrations_detail {
      fields: [organization_name, accounting_integration_type,accounting_contractors_percent_synced, hr_integration_type, hr_contractors_percent_synced,onboarding_integration_type]
    }

}

  view: derived_monthly_integrations_count {

    derived_table: {
      sql:
        select
           date_trunc('month', "DATE") as month,
          "ORGANIZATION_ID" as organization_id,
          "HAS_ACCOUNTING_INTEGRATION" as has_accounting_integration,
          count(*) as total_count
        from "DBT_PRODUCT"."FACT_INTEGRATIONS"
        group by 1,2,3
        order by 2 desc
        ;;
    }

    dimension_group: month{
      type: time
      timeframes: [
        month
      ]
      convert_tz: yes
      datatype: date
      sql: ${TABLE}.month ;;
    }

    dimension: organization_id {
      type: number
      primary_key: yes
      hidden:  yes
      sql: ${TABLE}.organization_id ;;
      description: "Indicates Organization ID"
    }

    dimension: has_accounting_integration {
      type: yesno
      sql: ${TABLE}.has_accounting_integration = 1   ;;
      description: "Is true if org has an accounting integration"
    }

  }
