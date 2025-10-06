view: fact_mastertax_company_tax {
  label: "fact_mastertax_company_tax"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_mastertax_company_tax
   -- if prod -- analytics.payroll.fact_mastertax_company_tax
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date:08/22/25;;
## Updated date:08/22/25;;
## Description:'Analytics model with MasterTax's system data for company taxes for USP companies.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Table UK. It is the concat of entity ID and tax code"
  }

  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "The ID of the entity in the MasterTax's system"
  }

  dimension: tax_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.tax_id ;;
    description: "The ID of tax. FK for tax models"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Report Data"
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name in the MasterTax's system"
  }

  dimension: tax_code {
    type: string
    group_label: "Report Data"
    sql: ${TABLE}.tax_code ;;
    description: "The tax code"
  }

  dimension: tax_status {
    type: string
    group_label: "Report Data"
    sql: ${TABLE}.tax_status ;;
    description: "Status of the tax"
  }

  dimension: ein {
    type: string
    group_label: "Report Data"
    sql: ${TABLE}.ein ;;
    description: "The tax registration number as provided by the agency to this entity"
  }

  dimension: ein_type {
    type: string
    group_label: "Report Data"
    sql: ${TABLE}.ein_type ;;
    description: "Registration status - could be either of (Registered, Common Pay, Federal, Exempt, Reimbursable, 501 Alliance and Applied For)"
  }

  dimension: file_name {
    type: string
    group_label: "Report Data"
    sql: ${TABLE}.file_name ;;
    description: "The name of the reporting file in S3"
  }

  dimension: tax_rate {
    type: number
    group_label: "Report Data"
    sql: ${TABLE}.tax_rate ;;
    description: "Tax rate specific for the entity and tax code.
    Different entities may have different rates for the same tax code"
  }

  dimension: reporting_date {
    type: date
    sql: ${TABLE}.reporting_date ;;
    description: "Reporting date"
  }

  dimension_group: effective_from {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_from ;;
    description: "First time the tax code comes into effect"
  }

  dimension_group: data_ingested_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.data_ingested_at ;;
    description: "Timestamp of when the data was ingested in snowflake from S3"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_distinct_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
  }

  measure: count_distinct_taxes {
    type: count_distinct
    sql: ${tax_id} ;;
  }

#}

}
